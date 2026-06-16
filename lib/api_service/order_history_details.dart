import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? error;

  ApiResponse._({
    required this.success,
    this.data,
    this.message,
    this.error,
  });

  factory ApiResponse.success({required T data, String? message}) {
    return ApiResponse._(success: true, data: data, message: message);
  }

  factory ApiResponse.error({required String message}) {
    return ApiResponse._(success: false, error: message);
  }

  bool get isSuccess => success;
  bool get isError => !success;
}

class OrderApiService {
  static Future<ApiResponse<Map<String, dynamic>>> getOrderDetails(
      String orderNumber) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.get(
      '/guest/select-order',
      body: {'order_number': orderNumber},
      headers: headers,
    );

    if (result.isSuccess && result.data != null) {
      final data = result.data!;
      if (data['success'] == true) {
        return ApiResponse.success(
          data: data['data'] ?? data,
          message: data['message']?.toString(),
        );
      }
      return ApiResponse.error(
        message: data['message']?.toString() ?? 'Failed to load order',
      );
    }
    return ApiResponse.error(message: result.message);
  }
}
