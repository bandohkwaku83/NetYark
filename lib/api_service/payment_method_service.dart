import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class PaymentMethodService {
  Future<Map<String, dynamic>> createPaymentMethod({
    required String paymentType,
    required String provider,
    required String accountNumber,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/edit-create-payment-method',
      body: {
        'payment_type': paymentType,
        'provider': provider,
        'account_number': accountNumber,
      },
      headers: headers,
    );

    if (result.isSuccess) {
      return {'success': true, 'data': result.data};
    }
    return {
      'success': false,
      'message': result.data?['message'] ?? result.message,
      'statusCode': result.statusCode,
    };
  }
}
