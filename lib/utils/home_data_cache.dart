/// Caches home screen data to avoid reloading when navigating back.
class HomeDataCache {
  HomeDataCache._();

  static Map<String, dynamic>? _data;
  static DateTime? _cachedAt;

  static const _maxAge = Duration(minutes: 10);

  static bool get hasData => _data != null;

  static Map<String, dynamic>? get data => _data;

  static bool get isStale =>
      _cachedAt == null || DateTime.now().difference(_cachedAt!) > _maxAge;

  static void setData(Map<String, dynamic> data) {
    _data = Map<String, dynamic>.from(data);
    _cachedAt = DateTime.now();
  }

  static void clear() {
    _data = null;
    _cachedAt = null;
  }
}
