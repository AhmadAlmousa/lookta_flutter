/// Stable application failure codes suitable for UI and telemetry.
enum AppFailureCode {
  network,
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,

  /// A name or address is already taken by another row.
  ///
  /// Separate from [validation] because the two need opposite advice: a
  /// validation failure means the values are wrong, a duplicate means they are
  /// fine but belong to something else already.
  duplicate,

  /// The row cannot be removed while other rows still reference it.
  ///
  /// The database enforces this with `on delete restrict`, which arrives as a
  /// foreign-key violation and used to fall through to [unavailable] — telling
  /// an administrator only that it did not work, never that something depends
  /// on it or what to clear first.
  inUse,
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
