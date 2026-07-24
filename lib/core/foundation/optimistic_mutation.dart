import '../domain/app_failure.dart';
import '../domain/result.dart';

/// Applies an optimistic value and restores the previous value on failure.
class OptimisticMutation {
  /// Runs a mutation while keeping its rollback behaviour consistent.
  static Future<Result<T>> run<T>({
    required T optimisticValue,
    required T rollbackValue,
    required void Function(T value) update,
    required Future<Result<T>> Function() commit,
  }) async {
    update(optimisticValue);
    try {
      final result = await commit();
      switch (result) {
        case Success(:final value):
          update(value);
        case Failure():
          update(rollbackValue);
      }
      return result;
    } on Object catch (error) {
      update(rollbackValue);
      return Result.failure(
        error is AppFailure
            ? error
            : AppFailure(
                code: AppFailureCode.unknown,
                message: 'The change could not be completed.',
                cause: error,
              ),
      );
    }
  }
}
