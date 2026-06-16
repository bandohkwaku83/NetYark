import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/error_messages.dart';

/// Supported login identifiers accepted by the `/guest/login` endpoint.
enum LoginMethod { emailPassword, phone }

class LoginApiService {
  /// `loginUser` return map includes API body under `data` (same shape as server JSON).
  static bool isEmailVerified(Map<String, dynamic> loginResponse) {
    final root = loginResponse['data'];
    if (root is! Map<String, dynamic>) return true;
    final payload = root['data'];
    if (payload is! Map<String, dynamic>) return true;
    final user = payload['user'];
    if (user is! Map<String, dynamic>) return true;
    final v = user['is_verified'];
    if (v is bool) return v;
    return true;
  }

  /// Email from `data.user` in API JSON carried at [response]`['data']`
  /// (same shape as [loginUser] / [verifyPhoneLoginWithOtp] success maps).
  static String? userEmailFromLoginResponse(Map<String, dynamic> response) {
    final root = response['data'];
    if (root is! Map<String, dynamic>) return null;
    final payload = root['data'];
    if (payload is! Map<String, dynamic>) return null;
    final user = payload['user'];
    if (user is! Map<String, dynamic>) return null;
    final e = user['email']?.toString().trim();
    if (e == null || e.isEmpty) return null;
    return e;
  }

  /// When login fails with HTTP error or JSON [success]: false, open verification
  /// if the payload indicates the account is not yet verified.
  static bool shouldNavigateToEmailVerification(
    Map<String, dynamic> response,
  ) {
    final chunks = <String>[];

    void add(String? s) {
      if (s == null) return;
      final t = s.trim();
      if (t.isNotEmpty) chunks.add(t.toLowerCase());
    }

    add(response['message']?.toString());

    final raw = response['data'];
    Map<String, dynamic>? api;
    if (raw is Map<String, dynamic>) {
      api = raw;
    } else if (raw is Map) {
      api = Map<String, dynamic>.from(raw);
    }
    if (api != null) {
      add(ErrorMessages.formatApiPayload(api));
      add(api['message']?.toString());
      final err = api['errors'];
      if (err is String) {
        add(err);
      } else {
        add(err?.toString());
      }
    }

    final text = chunks.join(' ');
    return text.contains('not verified') ||
        text.contains('verify your account') ||
        text.contains('verify your email') ||
        text.contains('account not verified');
  }

  /// Trim and strip common separators so the app matches Postman-style numbers.
  static String normalizePhone(String phone) {
    return phone.trim().replaceAll(RegExp(r'[\s\-()]'), '');
  }

  /// Email + password login (`login_method`: `email_password`).
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final body = <String, dynamic>{
      'login_method': 'email_password',
      'email': email,
      'password': password,
    };

    final result = await ApiClient.post('/guest/login', body: body);

    if (result.isSuccess && result.data != null) {
      final bodyJson = result.data!;
      final logicalFailure = bodyJson['success'] == false;

      final token = bodyJson['data']?['access_token'] ??
          bodyJson['access_token'] ??
          bodyJson['token'];

      if (!logicalFailure) {
        if (token != null) {
          await AuthService.saveToken(token.toString());
        }
        return {
          'success': true,
          'data': bodyJson,
          'token': token,
          'message': bodyJson['message'] ?? 'Login successful',
        };
      }

      final msg = ErrorMessages.formatApiPayload(bodyJson);
      return {
        'success': false,
        'message': msg.isNotEmpty
            ? msg
            : (bodyJson['message']?.toString() ?? 'Login failed'),
        'data': bodyJson,
        'token': token,
        'statusCode': result.statusCode,
      };
    }
    return {
      'success': false,
      'message': result.message,
      'statusCode': result.statusCode,
      'data': result.data,
    };
  }

  /// Step 1: request OTP to [phone] (no password). Same `/guest/login` endpoint.
  static Future<Map<String, dynamic>> requestPhoneLoginOtp(String phone) async {
    final normalized = normalizePhone(phone);
    final result = await ApiClient.post(
      '/guest/login',
      body: {
        'login_method': 'phone',
        'phone': normalized,
      },
    );

    if (result.isSuccess && result.data != null) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data!['message'] ?? 'OTP sent successfully',
      };
    }
    return {
      'success': false,
      'message': result.message,
      'statusCode': result.statusCode,
    };
  }

  /// Step 2: complete phone login with OTP [code]. Persists access token on success.
  static Future<Map<String, dynamic>> verifyPhoneLoginWithOtp({
    required String phone,
    required String code,
  }) async {
    final normalized = normalizePhone(phone);
    final trimmedCode = code.trim();
    final result = await ApiClient.post(
      '/guest/login',
      body: {
        'login_method': 'phone',
        'phone': normalized,
        'code': trimmedCode,
      },
    );

    if (result.isSuccess && result.data != null) {
      final bodyJson = result.data!;
      final logicalFailure = bodyJson['success'] == false;

      final token = bodyJson['data']?['access_token'] ??
          bodyJson['access_token'] ??
          bodyJson['token'];

      if (!logicalFailure) {
        if (token != null) {
          await AuthService.saveToken(token.toString());
        }
        return {
          'success': true,
          'data': bodyJson,
          'token': token,
          'message': bodyJson['message'] ?? 'Login successful',
        };
      }

      final msg = ErrorMessages.formatApiPayload(bodyJson);
      return {
        'success': false,
        'message': msg.isNotEmpty
            ? msg
            : (bodyJson['message']?.toString() ?? 'Login failed'),
        'data': bodyJson,
        'token': token,
        'statusCode': result.statusCode,
      };
    }
    return {
      'success': false,
      'message': result.message,
      'statusCode': result.statusCode,
      'data': result.data,
    };
  }

  static Future<Map<String, dynamic>> verifyEmail({
    required String code,
    String? bearerToken,
  }) async {
    final trimmed = bearerToken?.trim();
    final authHeaders = trimmed != null && trimmed.isNotEmpty
        ? <String, String>{'Authorization': 'Bearer $trimmed'}
        : null;
    final result = await ApiClient.post(
      '/guest/verify/email',
      body: {'code': code},
      headers: authHeaders,
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Verification successful',
      };
    }
    return {
      'success': false,
      'message': result.message,
      'statusCode': result.statusCode,
    };
  }

  static Future<Map<String, dynamic>> resendVerificationCode({
    required String email,
    String? bearerToken,
  }) async {
    final headers =
        bearerToken != null ? {'Authorization': 'Bearer $bearerToken'} : null;
    final result = await ApiClient.post(
      '/guest/resend-otp',
      body: {'email': email},
      headers: headers,
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Code resent successfully',
      };
    }
    return {
      'success': false,
      'message': result.message,
      'statusCode': result.statusCode,
    };
  }
}
