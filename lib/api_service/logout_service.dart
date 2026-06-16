import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class LogoutApiService {
  Future<Map<String, dynamic>> logout() async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/logout',
      body: {},
      headers: headers,
    );

    await AuthService.removeToken();

    if (result.isSuccess) {
      return {
        'success': true,
        'message': result.data?['message'] ?? 'Logged out'
      };
    }
    return {'success': false, 'message': result.message};
  }
}
