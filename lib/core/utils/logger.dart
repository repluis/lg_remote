// lib/core/utils/logger.dart
import 'dart:developer' as developer;

/// Simple logger wrapper using dart:developer for structured logging.
class AppLogger {
  const AppLogger._();

  static void log(
    String message, {
    String name = 'LGRemote',
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(message, name: name, error: error, stackTrace: stackTrace);
  }

  static void info(String message, {String name = 'LGRemote'}) {
    developer.log(message, name: name, level: 800);
  }

  static void warning(
    String message, {
    String name = 'LGRemote',
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: name,
      level: 900,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    String name = 'LGRemote',
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
