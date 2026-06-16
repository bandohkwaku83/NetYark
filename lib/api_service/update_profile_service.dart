import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class UpdateProfileApiService {
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String dateOfBirth,
    required String gender,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/edit-profile',
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'date_of_birth': dateOfBirth,
        'gender': gender.toLowerCase(),
      },
      headers: headers,
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Profile updated successfully',
      };
    }
    return {
      'success': false,
      'error': result.message,
      'data': result.data,
      'statusCode': result.statusCode,
    };
  }
}
