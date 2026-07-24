import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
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
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(authRepositoryProvider)
        .register(displayName: displayName, email: email, password: password);
    state = switch (result) {
      Success(:final value) => AsyncData(value),
      Failure(:final failure) => AsyncError(failure, StackTrace.current),
    };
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
