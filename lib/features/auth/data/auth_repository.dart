import '../../../core/domain/result.dart';
import '../domain/app_user.dart';

/// Encapsulates authentication without exposing Supabase to presentation code.
abstract interface class AuthRepository {
  /// Returns a locally restored identity, if any.
  AppUser? get currentUser;

  /// Emits session changes, including sign-out and session-expiry events.
  Stream<AppUser?> get authStateChanges;

  /// Authenticates an existing account.
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  /// Creates a shopper account.
  Future<Result<AppUser?>> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Sends a neutral password recovery email.
  Future<Result<void>> sendPasswordReset(String email);

  /// Whether a password-recovery session is currently restored.
  ///
  /// The recovery link signs the user in with a limited session, so the
  /// set-password screen must confirm one exists before offering the form.
  bool get hasRecoverySession;

  /// Sets a new password for the restored session.
  Future<Result<void>> updatePassword(String password);

  /// Ends the current session.
  Future<Result<void>> signOut();
}
