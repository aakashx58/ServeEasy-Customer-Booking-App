/// Sanitizes log strings by redacting JWT tokens, Bearer headers, and PII.
class LogSanitizer {
  const LogSanitizer._();

  static final RegExp _bearerRegex = RegExp(
    r'Bearer\s+[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+',
    caseSensitive: false,
  );
  static final RegExp _jwtRegex = RegExp(
    r'eyJ[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+',
  );
  static final RegExp _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
  );

  static String redact(Object? input) {
    var text = input?.toString() ?? '';
    text = text.replaceAll(_bearerRegex, 'Bearer [REDACTED]');
    text = text.replaceAll(_jwtRegex, '[REDACTED_JWT]');
    text = text.replaceAll(_emailRegex, '[REDACTED_EMAIL]');
    return text;
  }
}
