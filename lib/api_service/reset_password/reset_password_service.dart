import 'package:netyark/api_service/api_client.dart';

/// Resets password using OTP received via reset-with-otp.
class ResetPasswordWithOtpService {
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await ApiClient.post(
      '/guest/reset-password',
      body: {
        'email': email,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Password reset successfully',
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
