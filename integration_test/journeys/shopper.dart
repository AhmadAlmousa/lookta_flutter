import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/shared/widgets/lookta_content_widgets.dart';

import '../harness/app_harness.dart';

/// Phase 12's guest and shopper journeys: browsing without an account, a
/// search round trip, a shortlist that outlives the app, and the once-only
/// migration of that shortlist into a new account.
void main() {
  const shopper = 'shopper@lookta.test';
  const password = 'correct horse battery';
  final lamp = DemoCatalogRepository.fixtureProducts.first;

  String titleOf(String productId) => DemoCatalogRepository.fixtureProducts
      .firstWhere((product) => product.id == productId)
      .title('ar');

  testWidgets('a guest reaches a product from Home without an account', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);

    await app.scrollTo(find.text(lamp.title('ar')));
    await app.tap(find.text(lamp.title('ar')).first);

    check(app.location).contains(lamp.slug);
    expect(find.text(app.l10n.accessSignInRequiredTitle), findsNothing);
  });

  testWidgets('a search round trip keeps its query and returns results', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);

    await app.openDeepLink('/search?q=${lamp.slug.split('-').last}');

    check(app.location).contains('q=');
    expect(find.text(lamp.title('ar')), findsWidgets);
  });

  testWidgets('a guest shortlist survives a restart', (tester) async {
    final app = await AppHarness.start(tester);

    await app.scrollTo(find.byType(LooktaSaveButton));
    await app.tap(find.byType(LooktaSaveButton).first);
    final saved = await app.database.readLikedProductIds();
    check(saved).isNotEmpty;

    await app.restart();
    await app.openDeepLink('/likes');

    // Saves are a sheet of photographs first, so the name is spoken.
    expect(find.bySemanticsLabel(titleOf(saved.first)), findsWidgets);
  });

  testWidgets('a guest shortlist migrates into a new account exactly once', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.scrollTo(find.byType(LooktaSaveButton));
    await app.tap(find.byType(LooktaSaveButton).first);
    final guestSaves = await app.database.readLikedProductIds();
    check(guestSaves).isNotEmpty;

    app.auth
      ..addAccount(shopper, password)
      ..restoreSession(app.auth.userFor(shopper));
    await app.restart();
    await app.openDeepLink('/likes');

    check(app.savedProducts.merges).equals(1);
    check(app.savedProducts.saved).deepEquals(guestSaves);
    // Clearing the local copy in the same step is what makes it once-only:
    // the next launch finds nothing left to migrate.
    check(await app.database.readLikedProductIds()).isEmpty;

    await app.restart();
    await app.openDeepLink('/likes');
    check(app.savedProducts.merges).equals(1);
  });

  testWidgets('an unknown route offers a way back rather than a blank page', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);

    await app.openDeepLink('/does-not-exist');

    expect(find.text(app.l10n.unavailableTitle), findsOneWidget);
    await app.tap(find.text(app.l10n.backHome));
    check(app.location).equals('/');
  });
}
