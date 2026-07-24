import 'dart:async';

import 'package:checks/checks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/result.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/data/auth_repository.dart';
import 'package:lookta/features/auth/domain/app_user.dart';

void main() {
  test('updates identity from reactive session events', () async {
    final repository = _AuthRepositoryFake();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);

    check(await container.read(authControllerProvider.future)).isNull();

    repository.emit(const AppUser(id: 'user-1', email: 'shopper@example.com'));
    await Future<void>.delayed(Duration.zero);
    check(
      container.read(authControllerProvider).value?.email,
    ).equals('shopper@example.com');

    repository.emit(null);
    await Future<void>.delayed(Duration.zero);
    check(container.read(authControllerProvider).value).isNull();
  });
}

class _AuthRepositoryFake implements AuthRepository {
  final _events = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> get authStateChanges => _events.stream;

  void emit(AppUser? user) => _events.add(user);

  Future<void> dispose() => _events.close();

  @override
  Future<Result<AppUser?>> register({
    required String displayName,
    required String email,
    required String password,
  }) async => const Result.success(null);

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      const Result.success(null);

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async =>
      const Result.success(AppUser(id: 'user-1', email: 'shopper@example.com'));

  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}
