import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/api_pagination.dart';

class ShopProductsApiService {
  Future<List<dynamic>> fetchProducts({
    Map<String, dynamic>? body,
  }) async {
    final allProducts = <dynamic>[];
    var page = 1;
    var lastPage = 1;

    do {
      final result = await ApiClient.get(
        '/guest/shop_products',
        body: {
          ...?body,
          'per_page': ApiLimits.maxPerPage,
          'page': page,
        },
      );

      if (!result.isSuccess || result.data == null) {
        throw Exception(
          result.message.isNotEmpty ? result.message : 'Failed to load products',
        );
      }

      final jsonData = result.data!;
      allProducts.addAll(extractDataList(jsonData));
      lastPage = parseLastPage(jsonData, fallback: page);
      page++;
    } while (page <= lastPage);

    return allProducts;
  }
}
