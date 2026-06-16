import 'package:netyark/api_service/token.dart';

/// Shared auth utilities for consistent auth checks across the app.
class AuthUtils {
  AuthUtils._();

  /// Returns true if the user has a valid token (is logged in).
  static Future<bool> get isLoggedIn async {
    final token = await AuthService.getToken();
    return token != null && token.isNotEmpty;
  }

  /// Returns true if [message] indicates an auth/unauthorized error.
  static bool isAuthError(String? message) {
    if (message == null || message.isEmpty) return false;
    final lower = message.toLowerCase();
    return lower.contains('unauthorized') ||
        message.contains('401') ||
        lower.contains('please login') ||
        lower.contains('sign in');
  }
}
