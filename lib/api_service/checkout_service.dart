import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class CheckoutService {
  Future<Map<String, dynamic>> fetchCheckoutData() async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/checkout',
      body: {},
      headers: headers,
    );

    if (result.isSuccess) {
      return result.data ?? {};
    }
    throw Exception(result.message.isNotEmpty
        ? result.message
        : 'Failed to load checkout data');
  }
}
