import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class ChangePasswordService {
  static Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.get(
      '/guest/change-password',
      body: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
      headers: headers,
    );

    if (result.isSuccess && result.data != null) {
      final data = result.data!;
      if (data['data']?['access_token'] != null) {
        await AuthService.saveToken(data['data']['access_token']);
      }
      return {
        'success': true,
        'data': data,
        'message': data['message'] ?? 'Password changed successfully',
      };
    }
    return {
      'success': false,
      'error': result.data?['message'] ??
          result.message ??
          'Failed to change password',
      'statusCode': result.statusCode,
    };
  }
}
