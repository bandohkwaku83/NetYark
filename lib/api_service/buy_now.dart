import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class BuyNowService {
  Future<Map<String, dynamic>> placeOrder({
    required int productId,
    required int quantity,
    int? productVariantId,
    required int billingAddressId,
    required int deliveryMethodId,
    required int paymentMethodId,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final body = <String, dynamic>{
      'product_id': productId,
      'quantity': quantity,
      'buy_now': 1,
      'billing_address_id': billingAddressId,
      'delivery_method_id': deliveryMethodId,
      'payment_method_id': paymentMethodId,
    };
    if (productVariantId != null) body['product_variant_id'] = productVariantId;

    final result = await ApiClient.post(
      '/guest/products/add-to-cart',
      body: body,
      headers: headers,
    );

    if (result.isSuccess) {
      return result.data ?? {};
    }
    throw Exception(result.message);
  }
}
