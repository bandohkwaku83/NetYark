import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/model/product.dart';

class WishlistService {
  Future<List<Product>> getWishlist() async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.get('/guest/wishlist', headers: headers);

    if (result.isSuccess && result.data != null) {
      final data = result.data!;
      if (data['data'] == null) return [];
      final items = data['data'];
      if (items is! List) return [];
      return items
          .map((item) => Product.fromJson(
                (item is Map && item['product'] != null)
                    ? item['product'] as Map<String, dynamic>
                    : item is Map
                        ? item as Map<String, dynamic>
                        : <String, dynamic>{},
              ))
          .toList();
    }
    if (result.statusCode == 401) {
      throw Exception('Unauthorized: Please login to view wishlist');
    }
    throw Exception(
        result.message.isNotEmpty ? result.message : 'Failed to load wishlist');
  }

  Future<bool> addToWishlist(int productId) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/products/add-to-wishlist',
      body: {'product_id': productId},
      headers: headers,
    );
    return result.isSuccess;
  }

  Future<bool> removeFromWishlist(int productId) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/products/remove-from-wishlist',
      body: {'product_id': productId},
      headers: headers,
    );
    return result.isSuccess;
  }

  Future<bool> toggleWishlist(int productId, bool add) async {
    return add ? addToWishlist(productId) : removeFromWishlist(productId);
  }

  Future<Map<String, dynamic>> moveWishlistToCart(int productId) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/products/move-wishlist-to-cart',
      body: {'product_id': productId},
      headers: headers,
    );
    if (result.isSuccess) {
      return {'success': true, 'data': result.data};
    }
    return {'success': false, 'message': result.message};
  }

  Future<Map<String, dynamic>> moveAllWishlistToCart(
      List<int> productIds) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/products/move-all-wishlist-to-cart',
      body: {'product_ids': productIds},
      headers: headers,
    );
    if (result.isSuccess) {
      return {'success': true, 'data': result.data};
    }
    return {'success': false, 'message': result.message};
  }
}
