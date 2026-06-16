import 'package:netyark/api_service/api_client.dart';

class ShopProductsApiService {

  Future<List<dynamic>> fetchProducts({
    Map<String, dynamic>? body,
  }) async {
    final result = await ApiClient.get(
      '/guest/shop_products',
      body: body ?? {},
    );

    if (result.isSuccess && result.data != null) {
      final jsonData = result.data!;
      if (jsonData['data'] != null) {
        final d = jsonData['data'];
        return d is List ? d : <dynamic>[];
      }
      if (jsonData['status'] == 'success') {
        return jsonData['data'] as List<dynamic>? ?? [];
      }
    }
    throw Exception(
        result.message.isNotEmpty ? result.message : 'Failed to load products');
  }
}
