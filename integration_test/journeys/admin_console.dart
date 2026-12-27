import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/account/domain/account_profile.dart';
import 'package:lookta/features/operations/domain/promotion_calendar.dart';
import 'package:lookta/features/operations/presentation/role_workspace_page.dart';
import 'package:lookta/shared/widgets/lookta_state_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../harness/app_harness.dart';

/// Phase 8 exit check: the console driven end to end by a signed-in
/// administrator, including a partial bulk run and a destructive safeguard.
void main() {
  const administrator = 'admin@lookta.test';

  /// Every console destination, as the workspace navigation lists them.
  const sections = <String>[
    '/admin',
    '/admin/review',
    '/admin/products',
    '/admin/categories',
    '/admin/templates',
    '/admin/tags',
    '/admin/collections',
    '/admin/homepage',
    '/admin/source-categories',
    '/admin/media-health',
    '/admin/curator-metrics',
    '/admin/engagement',
    '/admin/translations',
    '/admin/users',
    '/admin/broadcasts',
    '/admin/jobs',
    '/admin/health',
    '/admin/audit',
    '/admin/earnings',
    '/admin/settings',
    '/admin/ai',
    '/admin/snapshots',
    '/admin/affiliate-alerts',
    '/admin/promotion-calendar',
    '/admin/analytics',
    '/admin/shop-analytics',
    '/admin/reports',
  ];

  test('the walk covers every destination the console navigation lists', () {
    // The list above is written by hand, so nothing but this stops a new
    // destination from shipping unwalked while the walk still passes. The
    // dashboard is the one destination whose route is not its own name: it is
    // the console's index, so it answers at `/admin`.
    expect(
      adminDestinationNames
          .map((path) => path == 'dashboard' ? '/admin' : '/admin/$path')
          .toSet(),
      everyElement(isIn(sections)),
    );
  });

  Future<AppHarness> asAdministrator(WidgetTester tester) async {
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(administrator, 'correct horse battery')
      ..restoreSession(app.auth.userFor(administrator));
    app.account.roles[administrator] = AccountRole.administrator;
    await app.restart();
    return app;
  }

  testWidgets('every console destination loads for an administrator', (
    tester,
  ) async {
    final app = await asAdministrator(tester);

    for (final section in sections) {
      await app.openDeepLink(section);

      expect(
        find.byType(LooktaInlineError),
        findsNothing,
        reason: '$section rendered an error state',
      );
      // The console shell is built once and only its module swaps, so every
      // destination has to answer with the rail still beside it.
      expect(
        find.byType(RoleWorkspacePage),
        findsOneWidget,
        reason: '$section rendered outside the console shell',
      );
      expect(
        find.text(app.l10n.accessForbiddenTitle),
        findsNothing,
        reason: '$section refused an administrator',
      );
    }

    // Long enough a walk that the image cache's housekeeping sweep is still
    // pending when the last destination is asserted.
    await app.drainBackgroundWork();
  });

  testWidgets('a bulk run reports each product on its own', (tester) async {
    final app = await asAdministrator(tester);
    final refused = app.admin.products.first['id']! as String;
    app.admin.refuse.add(refused);

    await app.openDeepLink('/admin/products');
    await app.tap(find.byType(Checkbox).first);
    await app.tap(find.byType(Checkbox).at(1));

    await app.tap(find.text(app.l10n.reviewApprove).last);
    await app.tap(find.text(app.l10n.reviewApprove).last);

    // One product was refused and one succeeded, so the report has to say so
    // rather than reporting the batch as a single outcome.
    expect(find.text(app.l10n.bulkTotals(1, 1)), findsOneWidget);
    check(app.admin.mutations).length.equals(1);
  });

  testWidgets('a destructive bulk action does nothing until it is confirmed', (
    tester,
  ) async {
    final app = await asAdministrator(tester);
    final before = app.admin.products.length;

    await app.openDeepLink('/admin/products');
    await app.tap(find.byType(Checkbox).first);
    await app.tap(find.text(app.l10n.reviewDelete).last);

    expect(find.text(app.l10n.cancel), findsOneWidget);
    await app.tap(find.text(app.l10n.cancel));

    check(app.admin.products).length.equals(before);
    check(app.admin.mutations).isEmpty;
  });

  testWidgets('an approval from the review queue leaves an audit entry', (
    tester,
  ) async {
    final app = await asAdministrator(tester);
    final pending = app.admin.products.first['id']! as String;

    await app.openDeepLink('/admin/review/$pending');
    await app.tap(find.text(app.l10n.reviewApprove).last);
    // The approval is confirmed in a dialog, which repeats the same label.
    await app.tap(find.text(app.l10n.reviewApprove).last);

    check(app.admin.mutations).contains('review:$pending');
    await app.openDeepLink('/admin/audit');
    expect(find.textContaining('review'), findsWidgets);
  });

  testWidgets('an administrator cannot change their own authorization', (
    tester,
  ) async {
    final app = await asAdministrator(tester);

    await check(
      app.admin.administerUser(
        userId: app.admin.actorId,
        action: 'set_role',
        values: const <String, Object?>{'role': 'shopper'},
      ),
    ).throws<Object>();
    check(app.admin.mutations).isEmpty;
  });

  testWidgets('the promotion calendar names its scope for an administrator', (
    tester,
  ) async {
    final app = await asAdministrator(tester);

    await app.openDeepLink('/admin/promotion-calendar');

    expect(find.text(app.l10n.promotionScopeAdministrator), findsOneWidget);
    expect(find.text('Ramadan lanterns'), findsOneWidget);
    // The load-bearing sentence: the calendar holds campaigns and no coupon,
    // and it has to say that this is a provider limitation rather than an
    // absence of offers.
    expect(find.text(app.l10n.promotionCalendarNoCoupons), findsOneWidget);
  });

  testWidgets('the same calendar serves the curator route', (tester) async {
    const curator = 'curator@lookta.test';
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(curator, 'correct horse battery')
      ..restoreSession(app.auth.userFor(curator));
    app.account.roles[curator] = AccountRole.curator;
    // The only difference between the two roles on this screen is which
    // branch of the RPC answered, so the fake reports the narrow one.
    app.admin.calendarScope = CalendarScope.own;
    await app.restart();

    await app.openDeepLink('/curator/promotion-calendar');

    // The curator workspace serves this screen from its own shell, scoped to
    // the caller rather than to the whole catalogue.
    expect(find.byType(RoleWorkspacePage), findsOneWidget);
    expect(find.byType(LooktaInlineError), findsNothing);
    expect(find.text(app.l10n.accessForbiddenTitle), findsNothing);
    expect(find.text(app.l10n.promotionScopeOwn), findsOneWidget);
    expect(find.text(app.l10n.promotionScopeAdministrator), findsNothing);
  });
}
