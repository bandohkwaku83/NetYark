import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class CartService {
  Future<Map<String, dynamic>> getCart() async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.get('/guest/cart', headers: headers);

    if (result.isSuccess && result.data != null) {
      return result.data!;
    }
    throw Exception(
        result.message.isNotEmpty ? result.message : 'Failed to load cart');
  }

  Future<Map<String, dynamic>> addToCart({
    required int productId,
    required int quantity,
    int? productVariantId,
    int buyNow = 0,
    int? billingAddressId,
    int? deliveryMethodId,
    int? paymentMethodId,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final body = <String, dynamic>{
      'product_id': productId,
      'quantity': quantity,
      'buy_now': buyNow,
    };
    if (productVariantId != null) body['product_variant_id'] = productVariantId;
    if (billingAddressId != null) body['billing_address_id'] = billingAddressId;
    if (deliveryMethodId != null) body['delivery_method_id'] = deliveryMethodId;
    if (paymentMethodId != null) body['payment_method_id'] = paymentMethodId;

    final result = await ApiClient.post(
      '/guest/products/add-to-cart',
      body: body,
      headers: headers,
    );

    if (result.isSuccess) {
      return {'success': true, 'data': result.data};
    }
    return {'success': false, 'message': result.message};
  }

  Future<Map<String, dynamic>> removeFromCart({
    required int productId,
    int? productVariantId,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final body = <String, dynamic>{'product_id': productId};
    if (productVariantId != null) body['product_variant_id'] = productVariantId;

    final result = await ApiClient.post(
      '/guest/products/remove-from-cart',
      body: body,
      headers: headers,
    );

    if (result.isSuccess) {
      return {'success': true};
    }
    return {'success': false, 'message': result.message};
  }
}
