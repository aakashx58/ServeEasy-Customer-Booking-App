import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'log_sanitizer.dart';

enum LogLevel { debug, info, warning, error }

/// Custom in-app logger using `dart:developer` with debug-only output.
class AppLogger {
  const AppLogger._();

  static const String _tag = 'ServeEasy';

  static void _log(
    LogLevel level,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (kReleaseMode) return;

    final levelLabel = level.name.toUpperCase();
    final safeMessage = LogSanitizer.redact(message);
    final safeError = error != null ? LogSanitizer.redact(error) : null;

    developer.log(
      '[$levelLabel] $safeMessage',
      name: _tag,
      level: _levelValue(level),
      error: safeError,
      stackTrace: stackTrace,
    );
  }

  static int _levelValue(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }

  static void d(String message) => _log(LogLevel.debug, message);

  static void i(String message) => _log(LogLevel.info, message);

  static void w(String message, [Object? error]) =>
      _log(LogLevel.warning, message, error);

  static void e(String message, [Object? error, StackTrace? stackTrace]) =>
      _log(LogLevel.error, message, error, stackTrace);
}
