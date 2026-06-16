import 'package:netyark/api_service/base_url.dart';

/// Fixes API quirks such as `https://host//storage/...` → `https://host/storage/...`.
String normalizeBackendImageUrl(dynamic raw) {
  final value = (raw ?? '').toString().trim();
  if (value.isEmpty) return '';

  final origin = 'https://$apiAssetOriginHost';

  String url;
  if (value.startsWith('http://') || value.startsWith('https://')) {
    url = value;
  } else if (value.startsWith('//')) {
    url = 'https:$value';
  } else if (value.startsWith('/')) {
    url = '$origin$value';
  } else {
    url = '$origin/$value';
  }

  return _collapseSlashesAfterAuthority(url);
}

/// `https://example.com//path` → `https://example.com/path`
String _collapseSlashesAfterAuthority(String url) {
  return url.replaceFirstMapped(
    RegExp(r'^(https?:\/\/[^/?#]+)(\/)+'),
    (m) => '${m[1]}/',
  );
}
