import 'package:netyark/model/product.dart';

/// In-memory cache for product details. Load from cache first, then silent refresh.
class ProductDetailsCache {
  ProductDetailsCache._();

  static final Map<String, _CacheEntry> _bySlug = {};
  static const _maxAge = Duration(minutes: 15);

  static Product? get(String slug) {
    final entry = _bySlug[slug];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.cachedAt) > _maxAge) {
      _bySlug.remove(slug);
      return null;
    }
    return entry.product;
  }

  static void set(String slug, Product product) {
    _bySlug[slug] = _CacheEntry(product: product, cachedAt: DateTime.now());
  }

  static void remove(String slug) {
    _bySlug.remove(slug);
  }

  static void clear() {
    _bySlug.clear();
  }
}

class _CacheEntry {
  final Product product;
  final DateTime cachedAt;

  _CacheEntry({required this.product, required this.cachedAt});
}
