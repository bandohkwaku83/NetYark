import 'package:netyark/api_service/api_client.dart';

class ApiService {
  /// Registers a new guest user against `POST /guest/register`.
  ///
  /// Matches the backend contract:
  /// ```
  /// {
  ///   "first_name": ..., "last_name": ..., "email": ..., "phone": ...,
  ///   "address": null, "city": null, "state": null, "country": null,
  ///   "password": ..., "password_confirmation": ...
  /// }
  /// ```
  /// The location fields are optional on the client side and default to
  /// `null` when the user hasn't provided them yet.
  static Future<Map<String, dynamic>> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? address,
    String? city,
    String? state,
    String? country,
  }) async {
    String? nullIfEmpty(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final result = await ApiClient.post(
      '/guest/register',
      timeout: const Duration(seconds: 60),
      body: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'address': nullIfEmpty(address),
        'city': nullIfEmpty(city),
        'state': nullIfEmpty(state),
        'country': nullIfEmpty(country),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Registration successful',
      };
    }
    return {
      'success': false,
      'message': result.data?['message'] ?? result.message,
      'error': result.message,
      'statusCode': result.statusCode,
      'response': result.data,
    };
  }
}
