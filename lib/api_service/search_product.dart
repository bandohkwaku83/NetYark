import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:netyark/api_service/base_url.dart';

class ProductApiService {
  Future<List<dynamic>> searchProducts({
    String searchQuery = "",
    String? categorySlug,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
    int limit = 20,
    int perPage = 20,
  }) async {
    try {
      // Build query parameters
      var queryParameters = {
        'search': searchQuery,
        'limit': limit.toString(),
        'per_page': perPage.toString(),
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

      // Construct URL with query parameters
      final uri = Uri.parse('$baseUrl/guest/shop_products').replace(
        queryParameters: queryParameters,
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'X-API-KEY': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success') {
          return jsonData['data'] ?? [];
        } else {
          throw Exception('Failed to load products: ${jsonData['message']}');
        }
      } else {
        throw Exception('Failed to load products: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<List<dynamic>> getCategoryProducts({
    required String categorySlug,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
    int perPage = 20,
  }) async {
    try {
      // Build query parameters
      var queryParameters = {
        'category_slug': categorySlug,
        'per_page': perPage.toString(),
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

      // Construct URL with query parameters
      final uri = Uri.parse('$baseUrl/guest/shop_products').replace(
        queryParameters: queryParameters,
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'X-API-KEY': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success') {
          return jsonData['data'] ?? [];
        } else {
          throw Exception(
              'Failed to load category products: ${jsonData['message']}');
        }
      } else {
        throw Exception(
            'Failed to load category products: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Failed to load category products: $e');
    }
  }
}
