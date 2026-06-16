import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class ProfileApiService {
  static Future<Map<String, dynamic>> getProfileData() async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.get('/guest/profile', headers: headers);

    if (result.isSuccess && result.data != null) {
      return {
        'success': true,
        'data': result.data!['data'] ?? result.data,
      };
    }
    if (result.statusCode == 401) {
      return {'success': false, 'error': 'Session expired', 'statusCode': 401};
    }
    return {
      'success': false,
      'error': result.message,
      'statusCode': result.statusCode,
    };
  }
}
