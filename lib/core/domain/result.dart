import 'app_failure.dart';

/// A typed operation result that makes failure handling exhaustive.
sealed class Result<T> {
  const Result();

  /// Creates a successful result.
  const factory Result.success(T value) = Success<T>;

  /// Creates a failed result.
  const factory Result.failure(AppFailure failure) = Failure<T>;
}

/// Contains a successful operation value.
final class Success<T> extends Result<T> {
  /// Creates a successful result.
  const Success(this.value);

  /// Returned operation value.
  final T value;
}

/// Contains a typed operation failure.
final class Failure<T> extends Result<T> {
  /// Creates a failed result.
  const Failure(this.failure);

  /// Returned application failure.
  final AppFailure failure;
}
