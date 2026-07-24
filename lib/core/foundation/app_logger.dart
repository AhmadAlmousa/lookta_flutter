import 'dart:developer' as developer;

/// Emits structured, sanitized diagnostics without exposing UI to logging APIs.
class AppLogger {
  /// Records an operational failure with a stable subsystem [name].
  static void error({
    required String name,
    required String message,
    required Object error,
    required StackTrace stackTrace,
  }) {
    developer.log(message, name: name, error: error, stackTrace: stackTrace);
  }
}
