import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/domain/result.dart';
import '../data/auth_repository.dart';
import '../data/demo_auth_repository.dart';
import '../data/supabase_auth_repository.dart';
import '../domain/app_user.dart';

/// Provides the configured authentication repository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasSupabase) {
    return DemoAuthRepository();
  }
  return SupabaseAuthRepository(Supabase.instance.client, config);
});

/// What happened when an account was created.
enum RegistrationOutcome {
  /// The backend created a usable session immediately.
  signedIn,

  /// The account exists but the email address must be confirmed first.
  confirmationRequired,

  /// Registration was rejected; the controller carries the failure.
  failed,
}

/// Exposes immutable authentication state and commands.
final authControllerProvider = AsyncNotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);

/// Coordinates authentication commands for the UI.
class AuthController extends AsyncNotifier<AppUser?> {
  @override
  AppUser? build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.authStateChanges.listen(
      (user) => state = AsyncData(user),
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    ref.onDispose(subscription.cancel);
    return repository.currentUser;
  }

  /// Rechecks the locally restored session after the app resumes.
  void refresh() {
    state = AsyncData(ref.read(authRepositoryProvider).currentUser);
  }

  /// Authenticates an existing account.
  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
    state = switch (result) {
      Success(:final value) => AsyncData(value),
      Failure(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  /// Creates a new shopper account.
  ///
  /// When the project requires email confirmation the backend returns no
  /// session. That is a success, not a signed-out state, so it is reported as
  /// [RegistrationOutcome.confirmationRequired] and the previous auth state is
  /// restored — otherwise the screen would silently do nothing.
  Future<RegistrationOutcome> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final previous = state;
    state = const AsyncLoading();
    final result = await ref
        .read(authRepositoryProvider)
        .register(displayName: displayName, email: email, password: password);
    switch (result) {
      case Success(:final value) when value != null:
        state = AsyncData(value);
        return RegistrationOutcome.signedIn;
      case Success():
        state = previous;
        return RegistrationOutcome.confirmationRequired;
      case Failure(:final failure):
        state = AsyncError(failure, StackTrace.current);
        return RegistrationOutcome.failed;
    }
  }

  /// Sets a new password for a restored recovery session.
  Future<Result<void>> updatePassword(String password) {
    return ref.read(authRepositoryProvider).updatePassword(password);
  }

  /// Changes the password of an account that is already signed in.
  ///
  /// Supabase has no reauthenticate primitive, so the current password is
  /// proved by signing in with it against the session's own email before the
  /// change is attempted. That matters because a session can outlive the
  /// person: without it, an unlocked phone left on a table is enough to lock
  /// its owner out of their own account.
  ///
  /// The auth state is deliberately not routed through [state]. A failed proof
  /// is a wrong password on a form, not a lost session, and putting the
  /// controller into `AsyncError` would sign the reader out of the screen they
  /// are standing on.
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = state.asData?.value?.email;
    if (email == null) {
      return const Failure(
        AppFailure(
          code: AppFailureCode.unauthorized,
          message: 'Sign in to change your password.',
        ),
      );
    }
    final repository = ref.read(authRepositoryProvider);
    final proof = await repository.signIn(
      email: email,
      password: currentPassword,
    );
    if (proof case Failure()) {
      return const Failure(
        AppFailure(
          code: AppFailureCode.unauthorized,
          message: 'The current password is not correct.',
        ),
      );
    }
    return repository.updatePassword(newPassword);
  }

  /// Requests a password reset without disclosing account existence.
  Future<bool> sendPasswordReset(String email) async {
    final result = await ref
        .read(authRepositoryProvider)
        .sendPasswordReset(email);
    return result is Success<void>;
  }

  /// Ends the active session and returns the app to guest state.
  Future<void> signOut() async {
    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).signOut();
    state = switch (result) {
      Success<void>() => const AsyncData(null),
      Failure<void>(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }
}
