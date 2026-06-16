import 'package:netyark/api_service/api_client.dart';

class CategoryApiService {
  Future<List<dynamic>> fetchCategories() async {
    final result = await ApiClient.get('/guest/shop_product_categories');

    if (result.isSuccess && result.data != null) {
      final jsonData = result.data!;
      final data = jsonData['data'];
      if (data is List<dynamic>) return data;
      return [];
    }
    throw Exception(result.message.isNotEmpty
        ? result.message
        : 'Failed to load categories');
  }
}
