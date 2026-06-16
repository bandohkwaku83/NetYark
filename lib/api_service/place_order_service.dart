import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class PlaceOrderService {
  Future<Map<String, dynamic>> placeOrder({
    required int billingAddressId,
    required int deliveryMethodId,
    required int paymentMethodId,
    int? storeId,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final body = <String, dynamic>{
      'billing_address_id': billingAddressId,
      'delivery_method_id': deliveryMethodId,
      'payment_method_id': paymentMethodId,
    };
    if (storeId != null) body['store_id'] = storeId;

    final result = await ApiClient.post(
      '/guest/complete-checkout',
      body: body,
      headers: headers,
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Order placed successfully',
      };
    }
    return {
      'success': false,
      'message': result.message,
    };
  }
}
