import 'diagnostic_redaction.dart';

/// Destination for failures that outlive the session that produced them.
///
/// The application never talks to a crash service directly. It reports here,
/// and a build with no diagnostics configuration keeps [NoopErrorReporter],
/// so the credential-free demo build sends nothing anywhere.
abstract interface class ErrorReporter {
  /// Records a failure with a stable subsystem [name].
  ///
  /// [error] and [message] have already been redacted by the caller.
  void recordError({
    required String name,
    required RedactedError error,
    required String message,
    required StackTrace stackTrace,
    required bool fatal,
  });
}

/// Reports nothing, for tests and for builds without a crash service.
class NoopErrorReporter implements ErrorReporter {
  /// Creates the inert reporter.
  const NoopErrorReporter();

  @override
  void recordError({
    required String name,
    required RedactedError error,
    required String message,
    required StackTrace stackTrace,
    required bool fatal,
  }) {}
}
