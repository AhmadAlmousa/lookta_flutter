import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/account/data/account_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../harness/app_harness.dart';

/// An account holder can correct their name, change their password, and leave.
///
/// Profile was read-only before this: the name chosen at registration was
/// permanent, a signed-in reader could only change their password by asking
/// for a reset email, and there was no way to close an account at all.
void main() {
  const shopper = 'shopper@lookta.test';
  const password = 'correct horse battery';

  Future<AppHarness> signedIn(WidgetTester tester) async {
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(shopper, password)
      ..restoreSession(app.auth.userFor(shopper));
    await app.restart();
    return app;
  }

  testWidgets('a name can be corrected after registration', (tester) async {
    final app = await signedIn(tester);
    await app.openDeepLink('/account');

    await tester.enterText(
      find.widgetWithText(TextField, app.l10n.fieldName),
      'Noor',
    );
    await app.tap(find.widgetWithText(FilledButton, app.l10n.save));

    check(app.account.renames).deepEquals(['Noor']);
  });

  testWidgets('changing a password proves the current one first', (
    tester,
  ) async {
    // Without this an unlocked phone left on a table is enough to lock its
    // owner out of their own account.
    final app = await signedIn(tester);
    await app.openDeepLink('/account');

    await tester.enterText(
      find.widgetWithText(TextField, app.l10n.currentPasswordLabel),
      'not the password',
    );
    await tester.enterText(
      find.widgetWithText(TextField, app.l10n.newPasswordLabel),
      'a longer new password',
    );
    await app.tap(
      find.widgetWithText(FilledButton, app.l10n.changePasswordAction),
    );

    check(app.auth.passwordFor(shopper)).equals(password);

    await tester.enterText(
      find.widgetWithText(TextField, app.l10n.currentPasswordLabel),
      password,
    );
    await app.tap(
      find.widgetWithText(FilledButton, app.l10n.changePasswordAction),
    );

    check(app.auth.passwordFor(shopper)).equals('a longer new password');
  });

  testWidgets('closing an account signs out and says what happened', (
    tester,
  ) async {
    final app = await signedIn(tester);
    await app.openDeepLink('/account');

    await app.tap(
      find.widgetWithText(OutlinedButton, app.l10n.closeAccountAction),
    );
    await app.tap(
      find.widgetWithText(FilledButton, app.l10n.closeAccountAction),
    );

    check(app.account.closed).isTrue;
    check(app.location).equals('/');
    expect(find.text(app.l10n.closeAccountDeleted), findsOneWidget);
  });

  testWidgets('a curator is deactivated rather than deleted', (tester) async {
    // Their products are the catalogue, and `products.owner_id` is
    // `on delete restrict` precisely so leaving cannot withdraw them.
    final app = await signedIn(tester);
    app.account.closureOutcome = AccountClosure.deactivated;
    await app.openDeepLink('/account');

    await app.tap(
      find.widgetWithText(OutlinedButton, app.l10n.closeAccountAction),
    );
    await app.tap(
      find.widgetWithText(FilledButton, app.l10n.closeAccountAction),
    );

    expect(find.text(app.l10n.closeAccountDeactivated), findsOneWidget);
  });
}
