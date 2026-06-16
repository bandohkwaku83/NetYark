import 'package:netyark/api_service/api_client.dart';

class ResetPasswordApiService {
  static Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
  }) async {
    final result = await ApiClient.post(
      '/guest/reset-with-otp',
      body: {'email': email},
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'OTP sent successfully',
      };
    }
    return {
      'success': false,
      'error': result.data?['message'] ?? result.message,
      'statusCode': result.statusCode,
      'response': result.data,
    };
  }
}
