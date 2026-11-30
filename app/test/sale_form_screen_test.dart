import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_river_animation/product_api.dart';
import 'package:login_river_animation/sales_api.dart';
import 'package:login_river_animation/screens/sale_form_screen.dart';

class _SaleCatalog extends ProductApi {
  @override
  Future<List<Map<String, dynamic>>> getProducts() async => [
    for (var i = 0; i < 100; i++)
      {
        'productId': i + 1,
        'name': 'Producto ${i.toString().padLeft(3, '0')}',
        'price': 19.95,
        'stock': 3,
      },
  ];
}

void main() {
  testWidgets(
    'sale rows are built on demand and quantity changes update total',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SaleFormScreen(
            products: _SaleCatalog(),
            sales: SalesApi('http://localhost:8090'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Producto 000'), findsOneWidget);
      expect(find.text('Producto 099'), findsNothing);

      final add = find.byTooltip('Agregar Producto 000');
      await tester.tap(add);
      await tester.pump();
      await tester.tap(add);
      await tester.pump();
      expect(find.text('Total estimado  \$39.90 MXN'), findsOneWidget);

      final remove = find.byTooltip('Quitar Producto 000');
      await tester.tap(remove);
      await tester.pump();
      expect(find.text('Total estimado  \$19.95 MXN'), findsOneWidget);
      await tester.tap(remove);
      await tester.pump();
      expect(find.text('Total estimado  \$0.00 MXN'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Registrar venta'),
            )
            .onPressed,
        isNull,
      );
    },
  );
}
