import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/operations/presentation/role_workspace_page.dart';
import 'package:material_ui/material_ui.dart';

import '../harness/app_harness.dart';

/// Back must always answer with somewhere to go, and only ever leave from the
/// one place a reader can recognise as the start.
///
/// Every assertion here is over the platform back channel rather than a
/// widget, because the defect these cover was that nothing handled it at all:
/// the button fell through to the default pop and closed the app from
/// wherever the reader happened to be.
void main() {
  const administrator = 'admin@lookta.test';

  Future<AppHarness> asAdministrator(WidgetTester tester) async {
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(administrator, 'correct horse battery')
      ..restoreSession(app.auth.userFor(administrator));
    app.account.roles[administrator] = AccountRole.administrator;
    await app.restart();
    return app;
  }

  testWidgets('back walks a console module out through its own index', (
    tester,
  ) async {
    final app = await asAdministrator(tester);
    await app.openDeepLink('/profile');
    await app.tap(find.text(app.l10n.adminConsole));
    check(app.location).equals('/admin');

    // The rail replaces its sibling rather than stacking, so this is the case
    // that used to leave nothing beneath the module to pop to.
    await app.tap(find.text('Tags'));
    check(app.location).equals('/admin/tags');

    await app.pressBack();
    check(app.location).equals('/admin');

    await app.pressBack();
    check(app.location).equals('/profile');
  });

  testWidgets('a pushed record returns to the module that opened it', (
    tester,
  ) async {
    final app = await asAdministrator(tester);
    await app.openDeepLink('/admin/review');

    await app.tap(find.byIcon(Icons.chevron_right).first);
    check(app.location).startsWith('/admin/review/');
    // A record page covers the shell instead of living inside it, which is
    // what gives it a stack of its own.
    expect(find.byType(RoleWorkspacePage), findsNothing);

    await app.pressBack();
    check(app.location).equals('/admin/review');
  });

  testWidgets('a curator opened from a product is not a dead end', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    final name = find.text(
      DemoCatalogRepository.fixtureProducts.first.title('ar'),
    );
    await app.scrollTo(name);
    await app.tap(name.first);
    final product = app.location;
    check(product).startsWith('/product/');

    await app.tap(find.text(app.l10n.viewCuratorProfile));
    check(app.location).startsWith('/creator/');

    await app.pressBack();
    check(app.location).equals(product);
  });

  testWidgets('back leaves only from Home, and only when asked', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.openDeepLink('/likes');

    // Any destination other than Home owes the reader Home before it owes
    // them the launcher.
    await app.pressBack();
    check(app.location).equals('/');

    await app.pressBack();
    expect(find.text(app.l10n.exitAppTitle), findsOneWidget);

    await app.tap(find.text(app.l10n.cancel));
    expect(find.text(app.l10n.exitAppTitle), findsNothing);
    check(app.location).equals('/');
  });
}
