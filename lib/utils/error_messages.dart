/// Converts technical errors into user-friendly messages.
class ErrorMessages {
  ErrorMessages._();

  /// User-friendly messages for common actions.
  static const loadData = 'Unable to load data. Please try again.';
  static const networkError =
      'No internet connection. Please check your network.';
  static const tryAgain = 'Something went wrong. Please try again.';
  static const signInRequired = 'Please sign in to continue.';

  /// Builds user-visible text from a typical JSON body (e.g. Laravel validation).
  ///
  /// Combines `message` / `error` with flattened `errors` map values.
  static String formatApiPayload(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return '';

    final primary = _coerceMessage(json['message']) ??
        _coerceMessage(json['error']);

    final lines = <String>[];
    final errors = json['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        _flattenErrorValue(value, lines);
      }
    } else if (errors is List) {
      _flattenErrorValue(errors, lines);
    }

    if (primary != null && primary.isNotEmpty) {
      if (lines.isEmpty) return primary;
      if (lines.length == 1 && lines.first == primary) return primary;
      return '$primary\n${lines.join('\n')}';
    }
    if (lines.isNotEmpty) return lines.join('\n');
    return '';
  }

  static String? _coerceMessage(dynamic v) {
    if (v == null) return null;
    if (v is String) {
      final t = v.trim();
      return t.isEmpty ? null : t;
    }
    final t = v.toString().trim();
    return t.isEmpty ? null : t;
  }

  static void _flattenErrorValue(dynamic value, List<String> out) {
    if (value == null) return;
    if (value is String) {
      final s = value.trim();
      if (s.isNotEmpty) out.add(s);
      return;
    }
    if (value is List) {
      for (final item in value) {
        _flattenErrorValue(item, out);
      }
      return;
    }
    if (value is Map) {
      for (final v in value.values) {
        _flattenErrorValue(v, out);
      }
      return;
    }
    final s = value.toString().trim();
    if (s.isNotEmpty) out.add(s);
  }

  /// Prefer full API payload (message + validation errors); falls back to [fallback].
  static String snackbarFromApiMap(Map<String, dynamic>? map,
      {String fallback = tryAgain}) {
    if (map == null || map.isEmpty) return fallback;
    final formatted = formatApiPayload(map);
    return formatted.isNotEmpty ? formatted : fallback;
  }

  /// Same as [snackbarFromApiMap] for loosely typed JSON maps.
  static String snackbarFromLooseMap(dynamic response,
      {String fallback = tryAgain}) {
    if (response is Map<String, dynamic>) {
      return snackbarFromApiMap(response, fallback: fallback);
    }
    if (response is Map) {
      return snackbarFromApiMap(
        Map<String, dynamic>.from(response),
        fallback: fallback,
      );
    }
    return fallback;
  }

  /// Use when showing API or provider errors in snackbars.
  ///
  /// Passes through normal API strings unchanged; still simplifies thrown
  /// `Exception` / socket / timeout noise via [toUserFriendly].
  static String forSnackBar(String? text) {
    if (text == null || text.trim().isEmpty) return tryAgain;
    var t = text.trim();
    const outer = 'Exception: ';
    if (t.startsWith(outer)) {
      t = t.substring(outer.length).trim();
    }
    if (_looksLikeTechnicalThrowable(t)) {
      return toUserFriendly(text.trim());
    }
    return t;
  }

  static bool _looksLikeTechnicalThrowable(String t) {
    final lower = t.toLowerCase();
    if (lower.startsWith('exception:') ||
        lower.startsWith('error:') ||
        t.contains('SocketException') ||
        t.contains('TimeoutException') ||
        t.contains('FormatException') ||
        t.contains('ClientException') ||
        t.contains('HandshakeException')) {
      return true;
    }
    return t.contains(':#0') || (t.contains(' at ') && t.contains('<fn>'));
  }

  /// Returns a friendly message for display to users.
  static String toUserFriendly(String? message) {
    if (message == null || message.trim().isEmpty) {
      return 'Something went wrong. Please try again.';
    }

    final lower = message.toLowerCase();

    // Network & connectivity
    if (lower.contains('socket') ||
        lower.contains('connection') ||
        lower.contains('network') ||
        lower.contains('failed host lookup') ||
        lower.contains('handshake')) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (lower.contains('timeout') || lower.contains('timed out')) {
      return 'Request timed out. Please try again.';
    }

    // Auth
    if (lower.contains('unauthorized') ||
        lower.contains('401') ||
        lower.contains('please login') ||
        lower.contains('sign in')) {
      return 'Please sign in to continue.';
    }

    // Server / format
    if (lower.contains('format') || lower.contains('invalid response')) {
      return 'Unable to load data. Please try again.';
    }
    if (lower.contains('500') || lower.contains('internal server')) {
      return 'Server is temporarily unavailable. Please try again later.';
    }
    if (lower.contains('404')) {
      return 'The requested item could not be found.';
    }

    // Strip common prefixes that confuse users
    String cleaned = message;
    const prefixes = [
      'Exception: ',
      'Error: ',
      'SocketException: ',
      'TimeoutException: ',
      'FormatException: ',
    ];
    for (final prefix in prefixes) {
      if (cleaned.startsWith(prefix)) {
        cleaned = cleaned.substring(prefix.length).trim();
        break;
      }
    }

    // If the cleaned message is short and readable, use it
    if (cleaned.length < 80 &&
        !cleaned.contains('at ') &&
        !cleaned.contains('#')) {
      return cleaned;
    }

    // Default for long/technical messages
    return 'Something went wrong. Please try again.';
  }

}
