import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/domain/result.dart';
import 'package:lookta/features/account/presentation/profile_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/data/auth_repository.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the authenticated account and supports sign out', (
    tester,
  ) async {
    final repository = _SignedInAuthRepository();
    await tester.binding.setSurfaceSize(const Size(500, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: LooktaTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          home: const Scaffold(body: ProfilePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The account group opens with who this is: the name, the address and the
    // role beneath them.
    expect(find.text('progware'), findsOneWidget);
    expect(find.text('progware@gmail.com'), findsOneWidget);
    expect(find.text('Shopper'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Keep Lookta light'), findsOneWidget);
    expect(repository.didSignOut, isTrue);
  });
}

class _SignedInAuthRepository implements AuthRepository {
  @override
  bool get hasRecoverySession => false;

  @override
  Future<Result<void>> updatePassword(String password) async =>
      const Result.success(null);

  AppUser? _currentUser = const AppUser(
    id: 'a19d4655-e560-4dcd-bb09-1b7d8a777e7e',
    email: 'progware@gmail.com',
  );

  bool didSignOut = false;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => Stream<AppUser?>.value(_currentUser);

  @override
  Future<Result<AppUser?>> register({
    required String displayName,
    required String email,
    required String password,
  }) async => Result.success(_currentUser);

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      const Result.success(null);

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async => Result.success(_currentUser!);

  @override
  Future<Result<void>> signOut() async {
    didSignOut = true;
    _currentUser = null;
    return const Result.success(null);
  }
}
