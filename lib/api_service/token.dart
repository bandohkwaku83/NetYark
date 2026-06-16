import 'package:shared_preferences/shared_preferences.dart';
import 'package:netyark/api_service/base_url.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static bool _guestMode = false;


  static bool get isGuestMode => _guestMode;

  static void setGuestMode(bool value) {
    _guestMode = value;
  }

  /// Save bearer token to local storage
  static Future<void> saveToken(String token) async {
    _guestMode = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Retrieve bearer token from local storage
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

 
  static Future<void> removeToken() async {
    _guestMode = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }

  /// Get headers including bearer token
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'X-API-KEY': apiKey,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
