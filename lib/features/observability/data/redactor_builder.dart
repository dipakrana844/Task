class RedactorBuilder {
  static const Set<String> _allowlist = {
    'region',
    'adherence',
    'wellbeing',
    'wellbeing_level',
    'status_class',
    'route_name',
    'success',
    'error_code',
    'safe_error_code',
    'duration_ms',
    'correlation_id',
    'event_name',
    'span_name',
    'timestamp',
    'retry_count',
    'level',
  };

  static String redactString(String input) {
    final emailRegex =
        RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}');
    if (emailRegex.hasMatch(input)) {
      return '[REDACTED_EMAIL]';
    }

    if (input.contains('fake_') || input.length > 30) {
      return '[REDACTED_TOKEN_OR_SENSITIVE]';
    }
    return input;
  }

  static Map<String, dynamic> redactMap(Map<String, dynamic> original) {
    final Map<String, dynamic> redacted = {};
    original.forEach((key, value) {
      if (_allowlist.contains(key)) {
        if (value is String) {
          redacted[key] = redactString(value);
        } else if (value is Map<String, dynamic>) {
          redacted[key] = redactMap(value);
        } else {
          redacted[key] = value;
        }
      } else {
        redacted[key] = '[REDACTED]';
      }
    });
    return redacted;
  }
}
