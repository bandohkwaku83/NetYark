import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class ProductApiService {
  Future<Map<String, dynamic>> fetchProductDetails(String productSlug) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.get(
      '/guest/shop_product/$productSlug',
      headers: headers,
    );

    if (result.isSuccess && result.data != null) {
      return result.data!;
    }
    throw Exception(result.message.isNotEmpty
        ? result.message
        : 'Failed to load product details');
  }
}
