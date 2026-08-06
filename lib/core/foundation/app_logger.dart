import 'dart:developer' as developer;

import '../observability/diagnostic_redaction.dart';
import '../observability/error_reporter.dart';

/// Emits structured, sanitized diagnostics without exposing UI to logging APIs.
///
/// Every call site in the application already reports here, so this is the one
/// place a failure has to pass through to reach a crash service — which is why
/// redaction lives here rather than at each caller. A build that installs no
/// reporter still logs locally; nothing leaves the device.
class AppLogger {
  static ErrorReporter _reporter = const NoopErrorReporter();

  /// Sends every subsequent failure to [reporter] as well as the local log.
  static void install(ErrorReporter reporter) => _reporter = reporter;

  /// Restores the inert reporter. Tests call this in a `tearDown`.
  static void reset() => _reporter = const NoopErrorReporter();

  /// Records an operational failure with a stable subsystem [name].
  ///
  /// Set [fatal] only for a failure that ended the frame or the isolate; a
  /// caught, recovered failure is not fatal even when it is serious.
  static void error({
    required String name,
    required String message,
    required Object error,
    required StackTrace stackTrace,
    bool fatal = false,
  }) {
    final redactedMessage = redactDiagnostic(message);
    final redactedError = RedactedError(error);
    developer.log(
      redactedMessage,
      name: name,
      error: redactedError,
      stackTrace: stackTrace,
    );
    _reporter.recordError(
      name: name,
      error: redactedError,
      message: redactedMessage,
      stackTrace: stackTrace,
      fatal: fatal,
    );
  }
}
