import '../../../core/domain/app_failure.dart';
import '../../../core/domain/result.dart';
import '../domain/app_user.dart';
import 'auth_repository.dart';

/// Predictable unavailable implementation used without remote configuration.
class DemoAuthRepository implements AuthRepository {
  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> get authStateChanges => const Stream<AppUser?>.empty();

  @override
  Future<Result<AppUser?>> register({
    required String displayName,
    required String email,
    required String password,
  }) async => const Result.failure(
    AppFailure(
      code: AppFailureCode.unavailable,
      message: 'Authentication is not configured for this build.',
    ),
  );

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      const Result.failure(
        AppFailure(
          code: AppFailureCode.unavailable,
          message: 'Authentication is not configured for this build.',
        ),
      );

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async => const Result.failure(
    AppFailure(
      code: AppFailureCode.unavailable,
      message: 'Authentication is not configured for this build.',
    ),
  );

  @override
  bool get hasRecoverySession => false;

  @override
  Future<Result<void>> updatePassword(String password) async =>
      const Result.failure(
        AppFailure(
          code: AppFailureCode.unavailable,
          message: 'Authentication is not configured for this build.',
        ),
      );

  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}
