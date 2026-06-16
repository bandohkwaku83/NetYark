import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/api_pagination.dart';

class HomeApiService {
  Future<Map<String, dynamic>> fetchHomeData({
    int limit = ApiLimits.maxHomeLimit,
    int productsPerCategory = ApiLimits.maxProductsPerCategory,
  }) async {
    final result = await ApiClient.get(
      '/guest/home',
      body: {
        'limit': limit,
        'products_per_category': productsPerCategory,
      },
    );

    if (result.isSuccess && result.data != null) {
      return result.data!;
    }
    throw Exception(result.message.isNotEmpty
        ? result.message
        : 'Failed to load home data');
  }
}
