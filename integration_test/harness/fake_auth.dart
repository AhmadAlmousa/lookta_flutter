import 'dart:async';

import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/core/domain/result.dart';
import 'package:lookta/features/auth/data/auth_repository.dart';
import 'package:lookta/features/auth/domain/app_user.dart';

/// An [AuthRepository] whose session the journey controls.
///
/// It behaves like the server on the two things the guards depend on: a
/// session is only created by matching credentials, and every change is
/// announced on [authStateChanges] so the controller reacts exactly as it
/// would in production.
class FakeAuthRepository implements AuthRepository {
  final _sessions = StreamController<AppUser?>.broadcast();

  /// Registered accounts, mapping email to password.
  final Map<String, String> accounts = <String, String>{};

  AppUser? _user;
  bool _hasRecoverySession = false;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get authStateChanges => _sessions.stream;

  @override
  bool get hasRecoverySession => _hasRecoverySession;

  /// Registers an account the journey can later sign in to.
  AppUser addAccount(String email, String password) {
    accounts[email] = password;
    return userFor(email);
  }

  /// The password currently accepted for [email].
  String? passwordFor(String email) => accounts[email];

  /// The identity [email] signs in as.
  AppUser userFor(String email) =>
      AppUser(id: 'user-${email.split('@').first}', email: email);

  /// Restores a session the way an app relaunch would, with no form involved.
  void restoreSession(AppUser? user) => _user = user;

  /// Models the limited session a password-recovery link opens.
  void grantRecoverySession({required bool granted}) =>
      _hasRecoverySession = granted;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    if (accounts[email] != password) {
      return const Result.failure(
        AppFailure(
          code: AppFailureCode.unauthorized,
          message: 'Those details did not match an account.',
        ),
      );
    }
    final user = userFor(email);
    _user = user;
    _sessions.add(user);
    return Result.success(user);
  }

  @override
  Future<Result<AppUser?>> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    accounts[email] = password;
    final signedIn = await signIn(email: email, password: password);
    return switch (signedIn) {
      Success(:final value) => Result.success(value),
      Failure(:final failure) => Result.failure(failure),
    };
  }

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      const Result.success(null);

  @override
  Future<Result<void>> updatePassword(String password) async {
    // Either a recovery link or an ordinary signed-in session, matching
    // `updateUser`: the reset flow is not the only way a password changes now
    // that account settings can change one from inside the app.
    final user = _user;
    if (!_hasRecoverySession && user == null) {
      return const Result.failure(
        AppFailure(
          code: AppFailureCode.unauthorized,
          message: 'This recovery link is no longer valid.',
        ),
      );
    }
    if (user != null) accounts[user.email] = password;
    return const Result.success(null);
  }

  @override
  Future<Result<void>> signOut() async {
    _user = null;
    _sessions.add(null);
    return const Result.success(null);
  }

  /// Releases the session stream.
  Future<void> dispose() => _sessions.close();
}
