import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_river_animation/app.dart';
import 'package:login_river_animation/catalog_cache.dart';
import 'package:login_river_animation/screens/login_screen.dart';
import 'package:login_river_animation/product_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:login_river_animation/screens/products_screen.dart';

class FakeCatalogApi extends ProductApi {
  final results = Queue<Future<List<Map<String, dynamic>>> Function()>();
  int calls = 0;

  @override
  Future<List<Map<String, dynamic>>> getProducts() {
    calls++;
    return results.removeFirst()();
  }
}

class RecordingCatalogApi extends FakeCatalogApi {
  Map<String, dynamic>? savedProduct;
  int? savedId;
  int? deletedId;

  @override
  Future<Map<int, String>> getCategories() async => {
    1: 'Frutas',
    2: 'Lácteos',
    3: 'Sin inventario',
  };

  @override
  Future<void> saveProduct(Map<String, dynamic> product, {int? id}) async {
    savedProduct = product;
    savedId = id;
  }

  @override
  Future<void> deleteProduct(int id) async {
    deletedId = id;
  }
}

final sampleProducts = <Map<String, dynamic>>[
  {
    'productId': 1,
    'name': 'Manzana',
    'categoryId': 1,
    'category': {'category': 'Frutas'},
    'price': 12.5,
    'stock': 8,
    'imageUrl': '',
  },
  {
    'productId': 2,
    'name': 'Leche',
    'categoryId': 2,
    'category': {'category': 'Lácteos'},
    'price': 24.0,
    'stock': 60,
    'imageUrl': '',
  },
];

void main() {
  testWidgets('launch route follows the restored Firebase identity', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final signedIn =
        const MainApp(userId: 'reader').build(context) as MaterialApp;
    expect((signedIn.home as ProductsScreen).userId, 'reader');
    final signedOut = const MainApp().build(context) as MaterialApp;
    expect(signedOut.home, isA<LoginScreen>());
  });

  testWidgets(
    'first visit can search local examples while inventory is pending',
    (tester) async {
      final response = Completer<List<Map<String, dynamic>>>();
      final api = FakeCatalogApi()..results.add(() => response.future);
      await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
      expect(find.text('Vista previa de productos'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'platano');
      await tester.pump(const Duration(seconds: 60));
      expect(find.text('Plátano'), findsOneWidget);
      expect(find.byTooltip('Editar'), findsNothing);
      expect(find.textContaining('Stock:'), findsNothing);
      response.complete([
        {...sampleProducts.first, 'name': 'Platano en tienda'},
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Platano en tienda'), findsOneWidget);
      expect(find.text('Vista previa de productos'), findsNothing);
      expect(api.calls, 1);
    },
  );

  for (final denial in [401, 403]) {
    testWidgets('persisted catalog renders before HTTP and clears on $denial', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      const uid = 'reader-test';
      final pending = Completer<List<Map<String, dynamic>>>();
      final api = FakeCatalogApi()
        ..results.add(() async => sampleProducts)
        ..results.add(() => pending.future)
        ..results.add(() async => throw ProductApiException(denial));
      final catalog = MaterialApp(
        home: ProductsScreen(api: api, userId: uid),
      );
      await tester.pumpWidget(catalog);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(catalog);
      await tester.pump();
      expect(find.text('Manzana'), findsOneWidget);
      expect(find.textContaining('Última sincronización'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.edit).first,
            )
            .onPressed,
        isNull,
      );
      pending.completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(find.text('Manzana'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Manzana'), findsNothing);
      expect(await CatalogCache(api.baseUrl, uid).read(), isNull);
    });
  }

  testWidgets(
    'live response replaces a snapshot including a newly empty store',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final pending = Completer<List<Map<String, dynamic>>>();
      final api = FakeCatalogApi()..results.add(() => pending.future);
      final cache = CatalogCache(api.baseUrl, 'reader');
      await cache.save((syncedAt: DateTime.now(), products: sampleProducts));
      await tester.pumpWidget(
        MaterialApp(
          home: ProductsScreen(api: api, userId: 'reader'),
        ),
      );
      await tester.pump();
      expect(find.text('Manzana'), findsOneWidget);
      pending.complete([]);
      await tester.pumpAndSettle();
      expect(find.text('No hay productos para mostrar.'), findsOneWidget);
      expect(find.textContaining('Última sincronización'), findsNothing);
      expect((await cache.read())!.products, isEmpty);
    },
  );

  test(
    'snapshots isolate users and hosts and ignore expired or damaged data',
    () async {
      SharedPreferences.setMockInitialValues({});
      final cache = CatalogCache('store-a', 'alice');
      await cache.save((syncedAt: DateTime.now(), products: sampleProducts));
      expect(await CatalogCache('store-a', 'bob').read(), isNull);
      expect(await CatalogCache('store-b', 'alice').read(), isNull);
      await cache.save((
        syncedAt: DateTime.now().subtract(const Duration(hours: 25)),
        products: sampleProducts,
      ));
      expect(await cache.read(), isNull);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefs.getKeys().single, '{broken');
      expect(await cache.read(), isNull);
    },
  );

  testWidgets('filters products by name and category', (tester) async {
    final api = FakeCatalogApi()..results.add(() async => sampleProducts);
    await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('Manzana'), findsOneWidget);
    expect(find.text('Leche'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'man');
    await tester.pump();
    expect(find.text('Manzana'), findsOneWidget);
    expect(find.text('Leche'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Lácteos'));
    await tester.pump();
    expect(find.text('Manzana'), findsNothing);
    expect(find.text('Leche'), findsOneWidget);
  });

  testWidgets('spoken Spanish accents match unaccented catalog names', (
    tester,
  ) async {
    final api = FakeCatalogApi()
      ..results.add(
        () async => [
          {...sampleProducts.first, 'name': 'Platano'},
          sampleProducts.last,
        ],
      );
    await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' Plátano ');
    await tester.pump();
    expect(find.text('Platano'), findsOneWidget);
    expect(find.text('Leche'), findsNothing);
  });

  testWidgets('retries after a catalog server error', (tester) async {
    final api = FakeCatalogApi()
      ..results.add(() async => throw Exception('offline'))
      ..results.add(() async => sampleProducts);
    await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Servidor no disponible'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(api.calls, 2);
    expect(find.text('Manzana'), findsOneWidget);
  });

  testWidgets('voice recognition works after reopening the catalog', (
    tester,
  ) async {
    const channel = MethodChannel('plugin.csdcorp.com/speech_to_text');
    final messenger = tester.binding.defaultBinaryMessenger;
    final locales = <String?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'initialize':
          return true;
        case 'locales':
          return ['en_US:English', 'es_MX:Español'];
        case 'listen':
          locales.add((call.arguments as Map)['localeId'] as String?);
          return true;
        case 'cancel':
          return null;
        default:
          throw StateError('Unexpected speech call: ${call.method}');
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> nativeEvent(String method, String value) async {
      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall(method, value)),
        (_) {},
      );
      await tester.pump();
    }

    for (var visit = 0; visit < 2; visit++) {
      final api = FakeCatalogApi()..results.add(() async => sampleProducts);
      await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Buscar por voz'));
      await tester.pump();
      await nativeEvent('notifyStatus', 'listening');
      expect(find.byTooltip('Detener búsqueda por voz'), findsOneWidget);
      await nativeEvent(
        'textRecognition',
        jsonEncode({
          'alternates': [
            {'recognizedWords': 'Leche.', 'confidence': 0.97},
          ],
          'resultType': 2,
        }),
      );
      expect(find.text('Leche'), findsNWidgets(2));
      expect(find.text('Manzana'), findsNothing);
      await nativeEvent('notifyStatus', 'notListening');
      expect(find.byTooltip('Buscar por voz'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
    expect(locales, ['es_MX', 'es_MX']);
  });

  testWidgets('refresh keeps the current catalog and combines repeated taps', (
    tester,
  ) async {
    final pending = Completer<List<Map<String, dynamic>>>();
    final api = FakeCatalogApi()
      ..results.add(() async => sampleProducts)
      ..results.add(() => pending.future)
      ..results.add(() async => sampleProducts.take(1).toList());
    await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
    await tester.pumpAndSettle();

    final refresh = find.byTooltip('Actualizar');
    await tester.tap(refresh);
    await tester.pump();
    await tester.tap(refresh);
    await tester.pump();
    expect(api.calls, 2);
    expect(find.text('Leche'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    pending.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Se muestran los últimos datos.'), findsOneWidget);
    expect(find.text('Leche'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(api.calls, 3);
    expect(find.text('Manzana'), findsOneWidget);
    expect(find.text('Leche'), findsNothing);
  });

  testWidgets(
    'assistant is reachable from the catalog, not the delete dialog',
    (tester) async {
      final api = FakeCatalogApi()..results.add(() async => sampleProducts);
      await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Asistente de compras'), findsOneWidget);
      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();
      expect(find.text('Eliminar producto'), findsOneWidget);
      expect(find.byTooltip('Asistente de compras'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byTooltip('Asistente de compras'),
        ),
        findsNothing,
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Asistente de compras'));
      await tester.pumpAndSettle();
      expect(find.text('Asistente de compras'), findsOneWidget);
    },
  );

  testWidgets('creates a product in an empty category and refreshes', (
    tester,
  ) async {
    final added = {
      'productId': 3,
      'name': 'Pera',
      'categoryId': 3,
      'category': {'category': 'Sin inventario'},
      'price': 19.5,
      'stock': 4,
      'imageUrl': '',
    };
    final api = RecordingCatalogApi()
      ..results.add(() async => sampleProducts)
      ..results.add(() async => [...sampleProducts, added]);
    await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Pera',
    );
    await tester.tap(
      find.widgetWithText(DropdownButtonFormField<int>, 'Categoría'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sin inventario'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio'),
      '19.5',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Stock'), '4');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(api.savedId, isNull);
    expect(api.savedProduct, containsPair('name', 'Pera'));
    expect(api.savedProduct, containsPair('categoryId', 3));
    expect(api.savedProduct, containsPair('price', 19.5));
    expect(api.calls, 2);
    expect(find.text('Pera'), findsOneWidget);
  });

  testWidgets(
    'a successful deletion invalidates stored stock before revalidation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final pending = Completer<List<Map<String, dynamic>>>();
      final api = RecordingCatalogApi()
        ..results.add(() async => sampleProducts)
        ..results.add(() => pending.future);
      final cache = CatalogCache(api.baseUrl, 'operator');
      await tester.pumpWidget(
        MaterialApp(
          home: ProductsScreen(api: api, userId: 'operator'),
        ),
      );
      await tester.pumpAndSettle();
      expect((await cache.read())!.products, hasLength(2));
      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar').last);
      await tester.pump();
      expect(await cache.read(), isNull);
      pending.completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(find.text('Manzana'), findsNothing);
      expect(find.textContaining('Servidor no disponible'), findsOneWidget);
    },
  );

  testWidgets('edits and deletes a product with confirmation', (tester) async {
    final renamed = {...sampleProducts.first, 'name': 'Manzana roja'};
    final api = RecordingCatalogApi()
      ..results.add(() async => sampleProducts)
      ..results.add(() async => [renamed, sampleProducts.last])
      ..results.add(() async => [sampleProducts.last]);
    await tester.pumpWidget(MaterialApp(home: ProductsScreen(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Editar').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Manzana roja',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(api.savedId, 1);
    expect(api.savedProduct, containsPair('name', 'Manzana roja'));
    expect(find.text('Manzana roja'), findsOneWidget);

    await tester.tap(find.byTooltip('Eliminar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(api.deletedId, isNull);

    await tester.tap(find.byTooltip('Eliminar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(api.deletedId, 1);
    expect(api.calls, 3);
    expect(find.text('Manzana roja'), findsNothing);
  });
}
