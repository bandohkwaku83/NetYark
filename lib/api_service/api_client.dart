import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:netyark/utils/error_messages.dart';
import 'base_url.dart';

class ApiResult {
  final bool isSuccess;
  final Map<String, dynamic>? data;
  final String message;
  final int? statusCode;

  const ApiResult._({
    required this.isSuccess,
    this.data,
    required this.message,
    this.statusCode,
  });

  factory ApiResult.success({
    Map<String, dynamic>? data,
    int? statusCode,
  }) =>
      ApiResult._(
        isSuccess: true,
        data: data ?? <String, dynamic>{},
        message: '',
        statusCode: statusCode,
      );

  factory ApiResult.failure({
    required String message,
    int? statusCode,
    Map<String, dynamic>? data,
  }) =>
      ApiResult._(
        isSuccess: false,
        data: data,
        message: message,
        statusCode: statusCode,
      );
}

/// Centralized API client with error handling, timeouts, and network detection.
class ApiClient {
  static const _defaultTimeout = Duration(seconds: 30);

  static String _handleError(Object e) {
    if (e is TimeoutException) {
      return 'Request timed out. Please try again.';
    }
    if (e is FormatException) {
      return 'Invalid response from server.';
    }
    final msg = e.toString().toLowerCase();
    if (msg.contains('socket') ||
        msg.contains('connection') ||
        msg.contains('network') ||
        msg.contains('failed host lookup') ||
        msg.contains('handshake')) {
      return 'No internet connection. Please check your network.';
    }
    return 'Something went wrong. Please try again.';
  }

  /// GET request with optional JSON body.
  static Future<ApiResult> get(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    return _request('GET', path, body: body, headers: headers);
  }

  /// POST request.
  static Future<ApiResult> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration? timeout,
  }) async {
    return _request(
      'POST',
      path,
      body: body,
      headers: headers,
      timeout: timeout,
    );
  }

  static Future<ApiResult> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration? timeout,
  }) async {
    if (apiKey.isEmpty) {
      return ApiResult.failure(
        message:
            'Missing API_KEY. Stop the app, set API_KEY in dart_define.json, '
            'then run with: flutter run --dart-define-from-file=dart_define.json',
        statusCode: null,
      );
    }

    final uri = Uri.parse('$baseUrl$path');
    final request = http.Request(method, uri);

    final h = <String, String>{
      'Content-Type': 'application/json',
      'X-API-KEY': apiKey,
      ...?headers,
    };
    request.headers.addAll(h);

    if (body != null && body.isNotEmpty) {
      request.body = json.encode(body);
    } else if (method == 'POST' && body != null) {
      request.body = json.encode(body);
    }

    try {
      final requestTimeout = timeout ?? _defaultTimeout;
      final streamed = await request.send().timeout(requestTimeout);
      final responseBody = await streamed.stream
          .bytesToString()
          .timeout(requestTimeout);

      Map<String, dynamic>? data;
      try {
        data = json.decode(responseBody) as Map<String, dynamic>?;
      } catch (_) {
        data = <String, dynamic>{'raw': responseBody};
      }

      if (streamed.statusCode >= 200 && streamed.statusCode < 300) {
        return ApiResult.success(data: data, statusCode: streamed.statusCode);
      }

      final formatted = ErrorMessages.formatApiPayload(data);
      final rawFallback = data?['message'] ??
          data?['error'] ??
          streamed.reasonPhrase ??
          'Request failed';
      final fallbackMsg =
          rawFallback is String ? rawFallback : rawFallback.toString();
      return ApiResult.failure(
        message: formatted.isNotEmpty ? formatted : fallbackMsg,
        statusCode: streamed.statusCode,
        data: data,
      );
    } catch (e) {
      return ApiResult.failure(message: _handleError(e));
    }
  }
}
