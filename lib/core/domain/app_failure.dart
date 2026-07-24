/// Stable application failure codes suitable for UI and telemetry.
enum AppFailureCode {
  network,
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,
  unavailable,
  unknown,
}

/// A user-safe failure produced by domain or data operations.
class AppFailure implements Exception {
  /// Creates a typed failure.
  const AppFailure({
    required this.code,
    required this.message,
    this.retryable = false,
    this.cause,
  });

  /// Stable machine-readable category.
  final AppFailureCode code;

  /// Safe message for logging or UI mapping.
  final String message;

  /// Whether retrying the operation may succeed.
  final bool retryable;

  /// Original failure, retained for structured diagnostics.
  final Object? cause;

  @override
  String toString() => 'AppFailure(${code.name}): $message';
}
