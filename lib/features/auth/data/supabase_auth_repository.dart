import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/domain/result.dart';
import '../domain/app_user.dart';
import 'auth_repository.dart';

/// Supabase-backed authentication implementation.
class SupabaseAuthRepository implements AuthRepository {
  /// Creates the repository from initialized public services.
  const SupabaseAuthRepository(this._client, this._config);

  final SupabaseClient _client;
  final AppConfig _config;

  @override
  AppUser? get currentUser {
    final user = _client.auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Stream<AppUser?> get authStateChanges => _client.auth.onAuthStateChange.map(
    (event) =>
        event.session?.user == null ? null : _mapUser(event.session!.user),
  );

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return const Result.failure(
          AppFailure(
            code: AppFailureCode.unauthorized,
            message: 'Authentication did not return a session.',
          ),
        );
      }
      return Result.success(_mapUser(user));
    } on AuthException catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.unauthorized,
          message: error.message,
          cause: error,
        ),
      );
    } on Object catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.network,
          message: 'Unable to reach authentication services.',
          retryable: true,
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<AppUser?>> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
        emailRedirectTo: '${_config.siteUrl}/auth/callback',
      );
      return Result.success(
        response.user == null ? null : _mapUser(response.user!),
      );
    } on AuthException catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.validation,
          message: error.message,
          cause: error,
        ),
      );
    } on Object catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.network,
          message: 'Unable to create the account.',
          retryable: true,
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: '${_config.siteUrl}/auth/callback?next=/reset-password',
      );
      return const Result.success(null);
    } on Object catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.network,
          message: 'Unable to send a recovery email.',
          retryable: true,
          cause: error,
        ),
      );
    }
  }

  @override
  bool get hasRecoverySession => _client.auth.currentSession != null;

  @override
  Future<Result<void>> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
      return const Result.success(null);
    } on AuthException catch (error) {
      // A rejected update is either an expired recovery session or a policy
      // failure; both are actionable by the person, not retryable by us.
      return Result.failure(
        AppFailure(
          code: AppFailureCode.validation,
          message: error.message,
          cause: error,
        ),
      );
    } on Object catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.network,
          message: 'Unable to update the password.',
          retryable: true,
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _client.auth.signOut();
      return const Result.success(null);
    } on Object catch (error) {
      return Result.failure(
        AppFailure(
          code: AppFailureCode.network,
          message: 'Unable to sign out.',
          retryable: true,
          cause: error,
        ),
      );
    }
  }

  AppUser _mapUser(User user) => AppUser(id: user.id, email: user.email ?? '');
}
