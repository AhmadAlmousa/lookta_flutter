import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/engagement/domain/engagement_models.dart';

import '../harness/app_harness.dart';

/// Phase 6 exit check: a delivered notification opens an internal validated
/// route, and saved-search and watchlist state survives restart and an
/// authentication refresh.
void main() {
  const shopper = 'shopper@lookta.test';

  Future<AppHarness> signedIn(WidgetTester tester) async {
    final app = await AppHarness.start(tester);
    app.auth
      ..addAccount(shopper, 'correct horse battery')
      ..restoreSession(app.auth.userFor(shopper));
    await app.restart();
    return app;
  }

  testWidgets('a delivered notification opens its internal route', (
    tester,
  ) async {
    final app = await signedIn(tester);
    app.engagement.deliverNotification(
      title: 'A watched product dropped',
      internalPath: '/product/approved-kettle',
    );

    await app.openDeepLink('/notifications');
    expect(find.text('A watched product dropped'), findsOneWidget);
    await tester.tap(find.text('A watched product dropped'));
    await app.settle();

    check(app.location).equals('/product/approved-kettle');
  });

  testWidgets('an external destination is refused, not followed', (
    tester,
  ) async {
    final app = await signedIn(tester);
    app.engagement.deliverNotification(
      title: 'Smuggled destination',
      internalPath: 'https://evil.example/product/kettle',
    );

    await app.openDeepLink('/notifications');
    await tester.tap(find.text('Smuggled destination'));
    await app.settle();

    // The row is still tappable, so the only proof that the destination was
    // dropped is that the app stayed where it was and said so.
    check(app.location).equals('/notifications');
    expect(find.text(app.l10n.notificationDestinationGone), findsOneWidget);
  });

  testWidgets('opening the inbox marks its messages read', (tester) async {
    final app = await signedIn(tester);
    app.engagement.deliverNotification(title: 'First');
    app.engagement.deliverNotification(title: 'Second');
    check(await app.engagement.fetchUnreadCount()).equals(2);

    await app.openDeepLink('/notifications');
    await app.settle();

    check(await app.engagement.fetchUnreadCount()).equals(0);
  });

  testWidgets('a tapped device notification navigates, and a hostile one '
      'does not', (tester) async {
    final app = await signedIn(tester);

    app.push.deliver('/watchlists');
    await app.settle();
    check(app.location).equals('/watchlists');

    app.push.deliver('https://evil.example/admin');
    await app.settle();
    check(app.location).equals('/watchlists');
  });

  testWidgets('a saved search survives a restart and an auth refresh', (
    tester,
  ) async {
    final app = await signedIn(tester);
    await app.engagement.createSavedSearch(
      name: 'Desk lamps under 200',
      query: 'lamp',
      filters: const <String, String>{'max': '200'},
      countryCode: 'SA',
      currencyCode: 'SAR',
      delivery: DeliveryMode.inApp,
    );

    await app.openDeepLink('/saved-searches');
    expect(find.text('Desk lamps under 200'), findsOneWidget);

    await app.restart();
    await app.openDeepLink('/saved-searches');
    expect(find.text('Desk lamps under 200'), findsOneWidget);

    await app.resume();
    await app.openDeepLink('/saved-searches');
    expect(find.text('Desk lamps under 200'), findsOneWidget);
  });

  testWidgets('a watchlist survives a restart and an auth refresh', (
    tester,
  ) async {
    final app = await signedIn(tester);
    final watchlist = await app.engagement.createWatchlist('Kitchen');
    await app.engagement.addWatchlistItem(
      watchlistId: watchlist.id,
      productId: 'approved-kettle',
    );

    await app.openDeepLink('/watchlists');
    expect(find.text('Kitchen'), findsOneWidget);

    await app.restart();
    await app.openDeepLink('/watchlists');
    expect(find.text('Kitchen'), findsOneWidget);

    await app.resume();
    await app.openDeepLink('/watchlists');
    expect(find.text('Kitchen'), findsOneWidget);
    check(app.engagement.watchlistItems).length.equals(1);
  });

  testWidgets('monitoring asks a guest to sign in rather than failing', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);

    await app.openDeepLink('/saved-searches');

    expect(find.text(app.l10n.savedSearchesLoadFailed), findsNothing);
  });
}
