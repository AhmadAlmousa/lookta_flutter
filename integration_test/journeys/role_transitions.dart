import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:material_ui/material_ui.dart';

import '../harness/app_harness.dart';

/// Phase 5 exit check: role transitions, a shared link, the reset callback,
/// and forbidden routes, driven through the shipped router and guards.
///
/// Assertions read the rendered localization bundle rather than English
/// literals, because the product's default language is Arabic and a journey
/// that only passes in English is not testing the shipped default.
void main() {
  const shopper = 'shopper@lookta.test';
  const password = 'correct horse battery';

  Future<AppHarness> signedIn(
    WidgetTester tester, {
    AccountRole role = AccountRole.shopper,
  }) async {
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(shopper, password)
      ..restoreSession(app.auth.userFor(shopper));
    app.account.roles[shopper] = role;
    await app.restart();
    return app;
  }

  testWidgets(
    'a signed-out visitor is asked to sign in, never shown the page',
    (tester) async {
      final app = await AppHarness.start(tester);

      await app.openDeepLink('/curator');

      expect(find.text(app.l10n.accessSignInRequiredTitle), findsOneWidget);
      expect(find.text(app.l10n.myProducts), findsNothing);
    },
  );

  testWidgets('a shopper who reaches a curator route is refused', (
    tester,
  ) async {
    final app = await signedIn(tester);

    await app.openDeepLink('/curator');

    expect(find.text(app.l10n.accessForbiddenTitle), findsOneWidget);
  });

  testWidgets('the server granting a curator role opens the workspace', (
    tester,
  ) async {
    final app = await signedIn(tester);
    await app.openDeepLink('/curator');
    expect(find.text(app.l10n.accessForbiddenTitle), findsOneWidget);

    // The role belongs to the server, so the journey changes it there and
    // relaunches rather than mutating anything on the client.
    app.account.roles[shopper] = AccountRole.curator;
    await app.restart();
    await app.openDeepLink('/curator');

    expect(find.text(app.l10n.accessForbiddenTitle), findsNothing);
    check(app.account.reads).isGreaterThan(1);
  });

  testWidgets('a curator is still refused the administrator console', (
    tester,
  ) async {
    final app = await signedIn(tester, role: AccountRole.curator);

    await app.openDeepLink('/admin');

    expect(find.text(app.l10n.accessForbiddenTitle), findsOneWidget);
  });

  testWidgets('an account the backend disables loses its workspace', (
    tester,
  ) async {
    final app = await signedIn(tester, role: AccountRole.curator);
    await app.openDeepLink('/curator');
    expect(find.text(app.l10n.accessDisabledTitle), findsNothing);

    app.account.disabled.add(shopper);
    await app.restart();
    await app.openDeepLink('/curator');

    expect(find.text(app.l10n.accessDisabledTitle), findsOneWidget);
  });

  testWidgets('signing out revokes the workspace immediately', (tester) async {
    final app = await signedIn(tester, role: AccountRole.curator);
    await app.openDeepLink('/curator');
    expect(find.text(app.l10n.accessSignInRequiredTitle), findsNothing);

    await app.auth.signOut();
    await app.settle();

    expect(find.text(app.l10n.accessSignInRequiredTitle), findsOneWidget);
  });

  testWidgets('a shared curator link survives the sign-in round trip', (
    tester,
  ) async {
    const shared =
        '/curator/new?url=https%3A%2F%2Fwww.aliexpress.com%2Fitem'
        '%2F1005001.html';
    final app = await AppHarness.start(tester);
    app.auth.addAccount(shopper, password);
    app.account.roles[shopper] = AccountRole.curator;

    await app.openDeepLink(shared);
    expect(find.text(app.l10n.accessSignInRequiredTitle), findsOneWidget);

    await app.auth.signIn(email: shopper, password: password);
    await app.settle();

    expect(find.text(app.l10n.accessSignInRequiredTitle), findsNothing);
    check(app.location).contains('1005001');
  });

  testWidgets('the password form appears only with a recovery session', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);

    await app.openDeepLink('/reset-password');
    final withoutSession = find.byType(TextField).evaluate().length;

    app.auth.grantRecoverySession(granted: true);
    await app.restart();
    await app.openDeepLink('/reset-password');

    check(
      find.byType(TextField).evaluate().length,
    ).isGreaterThan(withoutSession);
  });
}
