import '../dart_define.gen.dart';

const String baseUrl = 'https://micromatechnologies.com/api/v1';

const String apiKey = DartDefine.apiKey;

/// Public origin for assets (storage, etc.). Must match host used in image URLs.
const String apiAssetOriginHost = 'micromatechnologies.com';

/// Headers for [CachedNetworkImage] / [Image.network] when the URL is served
/// from our backend and expects the same key as JSON API requests.
Map<String, String>? apiAssetRequestHeaders(String? imageUrl) {
  if (apiKey.isEmpty) return null;
  final raw = (imageUrl ?? '').trim();
  if (raw.isEmpty) return null;

  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.host.isEmpty) return null;
    final host = uri.host.toLowerCase();
    if (host == apiAssetOriginHost ||
        host.endsWith('.$apiAssetOriginHost')) {
      return {'X-API-KEY': apiKey};
    }
    return null;
  }

  if (raw.startsWith('/')) {
    return {'X-API-KEY': apiKey};
  }

  return null;
}
