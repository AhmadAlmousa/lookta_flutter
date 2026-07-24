import '../domain/app_failure.dart';

/// Runs only transient operations again with bounded exponential backoff.
class RetryPolicy {
  /// Creates a retry policy with deterministic delays for predictable testing.
  const RetryPolicy({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(seconds: 2),
    this.wait = _defaultWait,
  }) : assert(maxAttempts > 0);

  /// Total attempts, including the initial operation.
  final int maxAttempts;

  /// Delay before the first retry.
  final Duration initialDelay;

  /// Maximum delay between attempts.
  final Duration maxDelay;

  /// Injectable clock-free wait implementation used by tests.
  final Future<void> Function(Duration duration) wait;

  /// Executes [operation], retrying only failures accepted by [shouldRetry].
  Future<T> execute<T>(
    Future<T> Function() operation, {
    required bool Function(Object error) shouldRetry,
  }) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await operation();
      } on Object catch (error) {
        if (attempt == maxAttempts || !shouldRetry(error)) {
          rethrow;
        }
        await wait(_delayFor(attempt));
      }
    }
    throw StateError('Retry policy completed without returning or throwing.');
  }

  Duration _delayFor(int retryNumber) {
    final milliseconds = initialDelay.inMilliseconds * (1 << (retryNumber - 1));
    return Duration(
      milliseconds: milliseconds.clamp(0, maxDelay.inMilliseconds).toInt(),
    );
  }

  static Future<void> _defaultWait(Duration duration) =>
      Future<void>.delayed(duration);
}

/// Recognizes failures that have been explicitly marked safe to retry.
bool isRetryableFailure(Object error) => error is AppFailure && error.retryable;
