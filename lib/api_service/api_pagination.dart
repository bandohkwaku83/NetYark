/// Backend-enforced maximums for list endpoints.
class ApiLimits {
  static const int maxPerPage = 100;
  static const int maxHomeLimit = 100;
  static const int maxProductsPerCategory = 50;
}

int parseLastPage(Map<String, dynamic> json, {int fallback = 1}) {
  final last = json['last_page'];
  if (last is int) return last;
  if (last is String) return int.tryParse(last) ?? fallback;
  return fallback;
}

List<dynamic> extractDataList(Map<String, dynamic> json) {
  final data = json['data'];
  return data is List ? List<dynamic>.from(data) : [];
}
