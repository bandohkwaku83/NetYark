import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:netyark/api_service/api_pagination.dart';
import 'package:netyark/api_service/base_url.dart';

class ProductApiService {
  Future<List<dynamic>> _fetchAllShopProducts(
    Map<String, String> queryParameters,
  ) async {
    final allProducts = <dynamic>[];
    var page = 1;
    var lastPage = 1;

    do {
      final params = {
        ...queryParameters,
        'per_page': ApiLimits.maxPerPage.toString(),
        'page': page.toString(),
      };

      final uri = Uri.parse('$baseUrl/guest/shop_products').replace(
        queryParameters: params,
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'X-API-KEY': apiKey,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load products: ${response.reasonPhrase}');
      }

      final jsonData = json.decode(response.body) as Map<String, dynamic>;
      if (jsonData['status'] != 'success') {
        throw Exception('Failed to load products: ${jsonData['message']}');
      }

      allProducts.addAll(extractDataList(jsonData));
      lastPage = parseLastPage(jsonData, fallback: page);
      page++;
    } while (page <= lastPage);

    return allProducts;
  }

  Future<List<dynamic>> searchProducts({
    String searchQuery = "",
    String? categorySlug,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final queryParameters = <String, String>{
        'search': searchQuery,
      };
      if (categorySlug != null) {
        queryParameters['category_slug'] = categorySlug;
      }
      if (isFeatured != null) {
        queryParameters['is_featured'] = isFeatured ? 'Yes' : 'No';
      }
      if (minPrice != null) {
        queryParameters['min_price'] = minPrice.toString();
      }
      if (maxPrice != null) {
        queryParameters['max_price'] = maxPrice.toString();
      }

      return await _fetchAllShopProducts(queryParameters);
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<List<dynamic>> getCategoryProducts({
    required String categorySlug,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final queryParameters = <String, String>{
        'category_slug': categorySlug,
      };
      if (isFeatured != null) {
        queryParameters['is_featured'] = isFeatured ? 'Yes' : 'No';
      }
      if (minPrice != null) {
        queryParameters['min_price'] = minPrice.toString();
      }
      if (maxPrice != null) {
        queryParameters['max_price'] = maxPrice.toString();
      }

      return await _fetchAllShopProducts(queryParameters);
    } catch (e) {
      throw Exception('Failed to load category products: $e');
    }
  }
}
