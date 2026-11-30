import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef CatalogSnapshot = ({
  DateTime syncedAt,
  List<Map<String, dynamic>> products,
});

class CatalogCache {
  CatalogCache(String origin, String userId)
    : _key = 'ada5.catalog.v1.${jsonEncode([origin, userId])}';

  final String _key;
  static const maxAge = Duration(days: 1);

  Future<CatalogSnapshot?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(_key);
      if (encoded == null) return null;
      final json = jsonDecode(encoded) as Map;
      final syncedAt = DateTime.parse(json['syncedAt'] as String);
      final age = DateTime.now().difference(syncedAt);
      if (age.isNegative || age > maxAge) return null;
      final products = (json['products'] as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
      for (final row in products) {
        if (row['productId'] is! int ||
            row['name'] is! String ||
            row['price'] is! num ||
            row['stock'] is! num) {
          return null;
        }
      }
      return (syncedAt: syncedAt.toLocal(), products: products);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(CatalogSnapshot snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'syncedAt': snapshot.syncedAt.toUtc().toIso8601String(),
          'products': snapshot.products,
        }),
      );
    } catch (_) {
      // Storage is best effort. The live catalog is still usable.
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {
      // A storage failure must not prevent sign-out.
    }
  }
}
