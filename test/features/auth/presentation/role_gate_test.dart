import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/account/application/account_providers.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/auth/presentation/role_gate.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _protected = Text('Curator workspace');
const _user = AppUser(id: 'user-1', email: 'curator@lookta.test');

AccountProfile _profile({required AccountRole role, bool isActive = true}) =>
    AccountProfile(
      id: _user.id,
      email: _user.email,
      displayName: 'Curator',
      role: role,
      isActive: isActive,
    );

void main() {
  testWidgets('a signed-out visitor is asked to sign in, not shown the page', (
    tester,
  ) async {
    await tester.pumpWidget(const _GateHarness());
    await tester.pumpAndSettle();

    expect(find.text('Curator workspace'), findsNothing);
    expect(find.text('Sign in to continue'), findsOneWidget);
  });

  testWidgets('protected content never renders while the role is loading', (
    tester,
  ) async {
    final completer = Completer<AccountProfile?>();
    await tester.pumpWidget(
      _GateHarness(user: _user, profileFuture: completer.future),
    );
    await tester.pump();

    expect(find.text('Curator workspace'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(_profile(role: AccountRole.curator));
    await tester.pumpAndSettle();
    expect(find.text('Curator workspace'), findsOneWidget);
  });

  testWidgets('a shopper reaching a curator route sees a forbidden state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _GateHarness(
        user: _user,
        profileFuture: Future.value(_profile(role: AccountRole.shopper)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Curator workspace'), findsNothing);
    expect(find.text('You do not have access'), findsOneWidget);
  });

  testWidgets('a curator cannot reach an administrator route', (tester) async {
    await tester.pumpWidget(
      _GateHarness(
        requirement: RoleRequirement.administrator,
        user: _user,
        profileFuture: Future.value(_profile(role: AccountRole.curator)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Curator workspace'), findsNothing);
    expect(find.text('You do not have access'), findsOneWidget);
  });

  testWidgets('a disabled account is blocked even with a curator role', (
    tester,
  ) async {
    await tester.pumpWidget(
      _GateHarness(
        user: _user,
        profileFuture: Future.value(
          _profile(role: AccountRole.curator, isActive: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Curator workspace'), findsNothing);
    expect(find.text('Account disabled'), findsOneWidget);
  });
}

class _GateHarness extends StatelessWidget {
  const _GateHarness({
    this.requirement = RoleRequirement.curator,
    this.user,
    this.profileFuture,
  });

  final RoleRequirement requirement;
  final AppUser? user;
  final Future<AccountProfile?>? profileFuture;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuthController(user)),
        accountProfileProvider.overrideWith(
          (ref) => profileFuture ?? Future.value(),
        ),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RoleGate(
          requirement: requirement,
          returnTo: '/curator',
          child: _protected,
        ),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this.user);

  final AppUser? user;

  @override
  AppUser? build() => user;
}
