import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../catalog_cache.dart';
import '../product_api.dart';
import '../sales_api.dart';
import '../startup_trace.dart';
import 'login_screen.dart';
import 'product_form_screen.dart';
import 'sales_screen.dart';
import 'settings_screen.dart';
import 'shopping_assistant_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.api, this.userId});

  final String? userId;

  final ProductApi? api;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductApi _api;
  final _searchController = TextEditingController();
  final _speech = SpeechToText();
  Object? _catalogError;
  _CatalogContents? _lastCatalog;
  CatalogCache? _cache;
  DateTime? _cachedAt;
  bool _canRestore = true;
  String? _tracedSource;
  Future<Map<int, String>>? _formCategories;
  int _catalogRequest = 0;
  String _query = '';
  int? _categoryId;
  bool _fetchingProducts = false;
  bool _startingSpeech = false;
  String? _speechLocale;
  bool _listening = false;
  bool _loadingFormCategories = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ProductApi();
    final userId = widget.userId;
    if (userId != null) {
      _cache = CatalogCache(_api.baseUrl, userId);
      unawaited(_restoreCatalog());
    }
    unawaited(_loadCatalog());
  }

  Future<void> _restoreCatalog() async {
    final saved = await _cache?.read();
    if (!mounted || !_canRestore || saved == null) return;
    setState(() {
      _lastCatalog = _CatalogContents(saved.products);
      _cachedAt = saved.syncedAt;
    });
  }

  void _discardCatalog() {
    _canRestore = false;
    _lastCatalog = null;
    _cachedAt = null;
    final cache = _cache;
    if (cache != null) unawaited(cache.clear());
  }

  void _traceSource(String source) {
    if (StartupTrace.enabled && source != _tracedSource) {
      _tracedSource = source;
      StartupTrace.afterFrame('catalog $source frame');
    }
  }

  Future<void> _loadCatalog() async {
    final request = ++_catalogRequest;
    _fetchingProducts = true;
    _catalogError = null;
    try {
      final products = await _api.getProducts();
      if (!mounted || request != _catalogRequest) return;
      _canRestore = false;
      _lastCatalog = _CatalogContents(products);
      _cachedAt = null;
      final cache = _cache;
      if (cache != null) {
        unawaited(cache.save((syncedAt: DateTime.now(), products: products)));
      }
    } catch (error) {
      if (!mounted || request != _catalogRequest) return;
      _catalogError = error;
      if (error is ProductApiException && error.accessDenied) {
        _discardCatalog();
      }
    } finally {
      if (mounted && request == _catalogRequest) {
        setState(() => _fetchingProducts = false);
      }
    }
  }

  void _retry({bool afterWrite = false}) {
    // A write needs a fresh read even if an older refresh is pending.
    if (_fetchingProducts && !afterWrite) return;
    setState(() {
      if (afterWrite) _discardCatalog();
      _formCategories = null;
      unawaited(_loadCatalog());
    });
  }

  Future<void> _openSales() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SalesScreen(
          products: _api,
          sales: SalesApi(_api.baseUrl),
          onSaleRecorded: () {
            if (mounted) _retry(afterWrite: true);
          },
        ),
      ),
    );
  }

  void _speechStatusChanged(String status) {
    if (mounted) setState(() => _listening = _speech.isListening);
  }

  void _speechError(SpeechRecognitionError error) {
    if (!mounted) return;
    setState(() => _listening = false);
    final silence = {
      'error_no_match',
      'error_speech_timeout',
    }.contains(error.errorMsg);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          silence
              ? 'No se entendió el producto. Pulsa el micrófono e intenta otra vez.'
              : 'Revisa el permiso del micrófono y el servicio de voz.',
        ),
      ),
    );
  }

  Future<void> _toggleSpeech() async {
    if (_startingSpeech) return;
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() => _startingSpeech = true);
    try {
      final ready = await _speech.initialize();
      if (!mounted) return;
      if (!ready) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El reconocimiento de voz no está disponible.'),
          ),
        );
        return;
      }
      // The recognizer survives sign-out. Bind it to the current catalog.
      _speech.statusListener = _speechStatusChanged;
      _speech.errorListener = _speechError;
      if (_speechLocale == null) {
        final supported = await _speech.locales();
        final spanish = supported
            .map((locale) => locale.localeId)
            .where((id) => id.split(RegExp('[-_]')).first == 'es');
        _speechLocale =
            spanish
                .where((id) => id.replaceAll('-', '_') == 'es_MX')
                .firstOrNull ??
            spanish.firstOrNull;
      }
      if (!mounted) return;
      await _speech.listen(
        listenOptions: SpeechListenOptions(localeId: _speechLocale),
        onResult: (result) {
          if (!mounted) return;
          final words = result.recognizedWords
              .replaceFirst(RegExp(r'[.,;:!?…]+\s*$'), '')
              .trim();
          _searchController.text = words;
          _updateQuery(words);
        },
      );
      if (mounted) setState(() => _listening = _speech.isListening);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo iniciar la búsqueda por voz.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _startingSpeech = false);
    }
  }

  Future<void> _signOut() async {
    ++_catalogRequest;
    _canRestore = false;
    await _cache?.clear();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _updateQuery(String value) {
    final next = _searchTerm(value);
    if (next != _query) setState(() => _query = next);
  }

  Future<void> _openForm(
    Map<int, String> categories, [
    Map<String, dynamic>? product,
  ]) async {
    if (_loadingFormCategories) return;
    _loadingFormCategories = true;
    final request = _formCategories ??= Future.sync(_api.getCategories);
    try {
      categories = {...categories, ...await request};
    } catch (_) {
      if (identical(_formCategories, request)) _formCategories = null;
      if (categories.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudieron cargar las categorías.'),
            ),
          );
        }
        return;
      }
    } finally {
      _loadingFormCategories = false;
    }
    if (!mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          api: _api,
          categories: categories,
          product: product,
        ),
      ),
    );
    if (saved == true && mounted) _retry(afterWrite: true);
  }

  Future<void> _delete(Map<String, dynamic> product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Eliminar ${product['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _api.deleteProduct(product['productId'] as int);
      if (mounted) _retry(afterWrite: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo eliminar el producto. Inténtalo de nuevo.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          IconButton(
            tooltip: 'Asistente de compras',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShoppingAssistantScreen(api: _api),
              ),
            ),
            icon: const Icon(Icons.auto_awesome),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(onSignOut: _signOut),
                ),
              );
            },
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: FilledButton.tonalIcon(
          onPressed: _openSales,
          icon: const Icon(Icons.point_of_sale),
          label: const Text('Ventas'),
        ),
      ),
      body: _buildCatalog(),
    );
  }

  Widget _buildCatalog() {
    final loading = _fetchingProducts;
    final catalog = _lastCatalog;
    _traceSource(
      catalog == null
          ? (loading ? 'preview' : 'error')
          : (_cachedAt != null ? 'saved' : 'live'),
    );
    if (catalog == null) {
      final error = _catalogError;
      if (loading) {
        return _CatalogPreview(
          controller: _searchController,
          query: _query,
          onChanged: _updateQuery,
        );
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                error is ProductApiException && error.accessDenied
                    ? 'Tu sesión no tiene acceso al catálogo. Puedes volver a iniciar sesión.'
                    : 'Servidor no disponible. Comprueba tu conexión y vuelve a intentar.',
                textAlign: TextAlign.center,
              ),
            ),
            ElevatedButton(onPressed: _retry, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    final cachedAt = _cachedAt;
    final canEdit = cachedAt == null && _catalogError == null;
    final categories = catalog.categories;
    final visible = catalog.filter(_query, _categoryId);

    return Stack(
      children: [
        Column(
          children: [
            if (loading) const LinearProgressIndicator(),
            if (cachedAt != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  'Última sincronización: '
                  '${MaterialLocalizations.of(context).formatShortDate(cachedAt)} '
                  '${TimeOfDay.fromDateTime(cachedAt).format(context)}',
                ),
              ),
            if (!loading && _catalogError != null)
              ListTile(
                title: const Text('No se pudo actualizar el catálogo.'),
                subtitle: const Text('Se muestran los últimos datos.'),
                trailing: TextButton(
                  onPressed: _retry,
                  child: const Text('Reintentar'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Buscar productos',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: _updateQuery,
              ),
            ),
            IconButton(
              tooltip: _listening
                  ? 'Detener búsqueda por voz'
                  : 'Buscar por voz',
              onPressed: _startingSpeech ? null : _toggleSpeech,
              icon: Icon(_listening ? Icons.mic : Icons.mic_none),
            ),
            if (categories.isNotEmpty)
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    const SizedBox(width: 12),
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: _categoryId == null,
                      onSelected: (_) => setState(() => _categoryId = null),
                    ),
                    ...categories.entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(entry.value),
                          selected: _categoryId == entry.key,
                          onSelected: (_) =>
                              setState(() => _categoryId = entry.key),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: visible.isEmpty
                  ? const Center(child: Text('No hay productos para mostrar.'))
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 680
                            ? 3
                            : constraints.maxWidth >= 420
                            ? 2
                            : 1;
                        final thumbnailHeight =
                            (120 * MediaQuery.devicePixelRatioOf(context))
                                .ceil();
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 84),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 300,
                              ),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final product = visible[index];
                            final category = product['category'];
                            final categoryName = category is Map
                                ? category['category']?.toString() ??
                                      'Sin categoría'
                                : 'Sin categoría';
                            final image = product['imageUrl']?.toString() ?? '';
                            final price =
                                (product['price'] as num?)?.toDouble() ?? 0;
                            final stock =
                                (product['stock'] as num?)?.toInt() ?? 0;
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _CatalogPhoto(
                                    url: _api.imageUrl(image),
                                    preview: ProductApi.previewAsset(image),
                                    cacheHeight: thumbnailHeight,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      8,
                                      12,
                                      0,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product['name']?.toString() ??
                                              'Sin nombre',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        Text(
                                          categoryName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text('\$${price.toStringAsFixed(2)}'),
                                        Text(
                                          stock < 50
                                              ? 'Poco stock: $stock'
                                              : 'Stock: $stock',
                                          style: TextStyle(
                                            color: stock < 50
                                                ? Colors.deepOrange
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        tooltip: 'Editar',
                                        onPressed: canEdit
                                            ? () =>
                                                  _openForm(categories, product)
                                            : null,
                                        icon: const Icon(Icons.edit),
                                      ),
                                      IconButton(
                                        tooltip: 'Eliminar',
                                        onPressed: canEdit
                                            ? () => _delete(product)
                                            : null,
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: canEdit ? () => _openForm(categories) : null,
            icon: const Icon(Icons.add),
            label: const Text('Agregar'),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    if (_speech.statusListener == _speechStatusChanged) {
      _speech.statusListener = null;
      _speech.errorListener = null;
      _speech.cancel();
    }
    _searchController.dispose();
    super.dispose();
  }
}

String _searchTerm(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll(RegExp('[úü]'), 'u');

class _CatalogContents {
  _CatalogContents(this.products) {
    for (final product in products) {
      final id = product['categoryId'];
      final category = product['category'];
      if (id is int && category is Map) {
        categories[id] = category['category']?.toString() ?? 'Categoría $id';
      }
    }
  }

  final List<Map<String, dynamic>> products;
  final categories = <int, String>{};
  late final _searchNames = [
    for (final product in products)
      _searchTerm(product['name']?.toString() ?? ''),
  ];

  List<Map<String, dynamic>> filter(String query, int? categoryId) {
    if (query.isEmpty && categoryId == null) return products;
    return [
      for (var i = 0; i < products.length; i++)
        if ((query.isEmpty || _searchNames[i].contains(query)) &&
            (categoryId == null || products[i]['categoryId'] == categoryId))
          products[i],
    ];
  }
}

class _CatalogPreview extends StatelessWidget {
  const _CatalogPreview({
    required this.controller,
    required this.query,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final photos = ProductApi.samplePhotos.entries
        .where((item) => _searchTerm(item.value).contains(query))
        .toList();
    return Column(
      children: [
        const LinearProgressIndicator(),
        const ListTile(
          title: Text('Vista previa de productos'),
          subtitle: Text(
            'Al conectar se mostrarán los precios y las existencias actuales.',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: const InputDecoration(
              labelText: 'Buscar productos',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: photos.isEmpty
              ? const Center(
                  child: Text('Sin coincidencias en la vista previa.'),
                )
              : ListView.builder(
                  itemCount: photos.length,
                  itemBuilder: (_, index) {
                    final photo = photos[index];
                    return ListTile(
                      leading: Image.asset(
                        'assets/catalog-demo/${photo.key}',
                        width: 64,
                        height: 48,
                        cacheWidth: 160,
                        fit: BoxFit.contain,
                      ),
                      title: Text(photo.value),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CatalogPhoto extends StatelessWidget {
  const _CatalogPhoto({
    required this.url,
    required this.preview,
    required this.cacheHeight,
  });

  final String url;
  final String? preview;
  final int cacheHeight;
  static const _placeholder = Icon(Icons.image_not_supported, size: 48);

  @override
  Widget build(BuildContext context) {
    final asset = preview;
    final fallback = asset == null
        ? _placeholder
        : Image.asset(
            asset,
            cacheHeight: cacheHeight,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          );
    return SizedBox(
      height: 120,
      width: double.infinity,
      child: url.isEmpty
          ? fallback
          : ColoredBox(
              color: const Color(0xFFE9DCCF),
              child: Image.network(
                url,
                cacheHeight: cacheHeight,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                frameBuilder: asset == null
                    ? null
                    : (context, child, frame, synchronous) =>
                          synchronous || frame != null ? child : fallback,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}
