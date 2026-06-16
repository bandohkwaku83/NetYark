import 'package:netyark/api_service/api_client.dart';

class HomeApiService {
  Future<Map<String, dynamic>> fetchHomeData({int limit = 60}) async {
    final result = await ApiClient.get(
      '/guest/home',
      body: {'limit': limit},
    );

    if (result.isSuccess && result.data != null) {
      return result.data!;
    }
    throw Exception(result.message.isNotEmpty
        ? result.message
        : 'Failed to load home data');
  }
}
