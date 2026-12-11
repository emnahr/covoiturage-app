import 'dart:developer' as developer;

abstract final class AppLogger {
  static const _name = 'wassalni';

  static void info(String message) {
    developer.log(message, name: _name, level: 800);
  }

  static void warning(String message) {
    developer.log(message, name: _name, level: 900);
  }

  static void error(String message, Object error, StackTrace stackTrace) {
    developer.log(
      message,
      name: _name,
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
