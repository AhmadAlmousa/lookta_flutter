import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/scrapbook/presentation/surprise_page.dart';
import 'package:material_ui/material_ui.dart';

import '../harness/app_harness.dart';

/// The reader's own corner: boards, notes, interests and Surprise Me.
void main() {
  final lamp = DemoCatalogRepository.fixtureProducts.first;

  testWidgets('a find is filed on a new board, noted, and still there later', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.openDeepLink('/product/${lamp.slug}');
    await app.tap(find.byTooltip(app.l10n.boardAdd).first);
    await app.tap(find.text(app.l10n.boardNew));
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('board-name')),
        matching: find.byType(EditableText),
      ),
      'ركن القراءة',
    );
    await app.settle();
    await app.tap(find.text(app.l10n.boardCreate));

    // Filing a find saves it as well.
    check(await app.database.readLikedProductIds()).deepEquals({lamp.id});

    await app.restart();
    await app.openDeepLink('/likes');
    await app.tap(find.text('ركن القراءة'));
    check(app.location).startsWith('/likes/board/');
    expect(find.text(lamp.title('ar')), findsOneWidget);

    await app.tap(find.text(app.l10n.noteAdd));
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('find-note')),
        matching: find.byType(EditableText),
      ),
      'جنب السرير',
    );
    await app.tap(find.text(app.l10n.doneAction));
    expect(find.text('جنب السرير'), findsOneWidget);
    await app.drainBackgroundWork();
  });

  testWidgets('a deleted board can be put back, and its finds stay saved', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.database.setLiked(lamp.id, liked: true);
    await app.restart();
    await app.openDeepLink('/likes');
    await app.tap(find.text(app.l10n.boardNew));
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('board-name')),
        matching: find.byType(EditableText),
      ),
      'مؤقتة',
    );
    await app.settle();
    await app.tap(find.text(app.l10n.boardCreate));
    await app.tap(find.text('مؤقتة'));
    await app.tap(find.bySemanticsLabel(app.l10n.boardDelete));

    check(app.location).equals('/likes');
    expect(find.text('مؤقتة'), findsNothing);
    check(await app.database.readLikedProductIds()).deepEquals({lamp.id});

    await app.tap(find.text(app.l10n.undoAction));
    expect(find.text('مؤقتة'), findsOneWidget);
    await app.drainBackgroundWork();
  });

  testWidgets('opened finds are remembered until the reader clears them', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.openDeepLink('/product/${lamp.slug}');
    await app.openDeepLink('/likes');
    await app.scrollTo(find.text(app.l10n.recentlyOpened));
    expect(find.text(app.l10n.recentlyOpened), findsOneWidget);

    await app.tap(find.text(app.l10n.clear));
    expect(find.text(app.l10n.recentlyOpened), findsNothing);
    check(await app.database.readOpened('')).isEmpty;
    await app.drainBackgroundWork();
  });

  testWidgets('choosing an interest brings a rail to Explore', (tester) async {
    final app = await AppHarness.start(tester);
    await app.openDeepLink('/browse');
    expect(find.text(app.l10n.exploreForYou), findsNothing);

    await app.openDeepLink('/profile');
    await app.tap(find.text(lamp.category('ar')).first);
    await app.openDeepLink('/browse');
    await app.scrollTo(find.text(app.l10n.exploreForYou));
    expect(find.text(app.l10n.exploreForYou), findsOneWidget);

    // Turned off, it leaves again, and the interest is kept.
    await app.openDeepLink('/profile');
    await app.scrollTo(find.text(app.l10n.youPersonal));
    await app.tap(find.text(app.l10n.youPersonal));
    await app.openDeepLink('/browse');
    await app.scrollTo(find.text(app.l10n.exploreForYou));
    expect(find.text(app.l10n.exploreForYou), findsNothing);
    await app.drainBackgroundWork();
  });

  testWidgets('Surprise Me keeps, passes and takes back', (tester) async {
    final app = await AppHarness.start(tester);
    await app.openDeepLink('/surprise');
    await tester.pump(const Duration(seconds: 1));
    await app.settle();

    await app.tap(find.text(app.l10n.surpriseKeep));
    check(await app.database.readLikedProductIds()).length.equals(1);

    await app.tap(find.bySemanticsLabel(app.l10n.surpriseUndo));
    check(await app.database.readLikedProductIds()).isEmpty;

    // The demo catalogue holds four, so the draw is four.
    await app.tap(find.text(app.l10n.surpriseKeep));
    for (var at = 0; at < 3; at++) {
      await app.tap(find.text(app.l10n.surprisePass));
    }
    expect(find.text(app.l10n.surpriseDoneFew), findsOneWidget);
    expect(find.text(app.l10n.surpriseKeptSome(1)), findsOneWidget);

    await app.tap(find.text(app.l10n.surpriseEnough));
    expect(find.byType(SurprisePage), findsNothing);
    await app.drainBackgroundWork();
  });

  testWidgets('a drag towards Keep keeps, and a short one does nothing', (
    tester,
  ) async {
    final app = await AppHarness.start(tester);
    await app.openDeepLink('/surprise');
    await tester.pump(const Duration(seconds: 1));
    await app.settle();

    await tester.dragFrom(const Offset(400, 250), const Offset(-60, 0));
    await app.settle();
    check(await app.database.readLikedProductIds()).isEmpty;

    // Arabic reads right to left, so Keep is on the left.
    await tester.dragFrom(const Offset(400, 250), const Offset(-380, 0));
    await app.settle();
    check(await app.database.readLikedProductIds()).length.equals(1);
    await app.drainBackgroundWork();
  });

  for (final (language, theme, text, size) in const [
    ('ar', 'light', 1.0, Size(390, 844)),
    ('ar', 'dark', 2.0, Size(360, 740)),
    ('en', 'light', 2.0, Size(360, 740)),
    ('en', 'dark', 1.0, Size(320, 640)),
    ('en', 'light', 1.0, Size(1180, 820)),
  ]) {
    // An overflow anywhere fails these on its own.
    testWidgets('every page reads to the end: $language $theme '
        '${(text * 100).round()}% ${size.width.round()}pt', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final app = await AppHarness.start(tester);
      await app.openDeepLink('/profile');
      final english = find.text('English');
      await app.scrollTo(english);
      if (language == 'en') await app.tap(english);
      final dark = find.text(app.l10n.darkTheme);
      await app.scrollTo(dark);
      if (theme == 'dark') await app.tap(dark);
      for (final find in DemoCatalogRepository.fixtureProducts) {
        await app.database.setLiked(find.id, liked: true);
      }
      await app.restart();
      for (final page in [
        '/browse',
        '/profile',
        '/search',
        '/product/${lamp.slug}',
        '/likes',
        '/likes/board/none',
      ]) {
        await app.openDeepLink(page);
        for (var turn = 0; turn < 12; turn++) {
          await tester.drag(
            find.byType(Scaffold).last,
            const Offset(0, -500),
            warnIfMissed: false,
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      await app.openDeepLink('/likes');
      await tester.drag(find.byType(Scaffold).last, const Offset(0, 5000));
      await app.settle();
      await app.scrollTo(find.text(app.l10n.savedList));
      await app.tap(find.text(app.l10n.savedList));
      await app.openDeepLink('/surprise');
      await tester.pump(const Duration(seconds: 1));
      await app.settle();
      for (var at = 0; at < 4; at++) {
        await app.tap(find.text(app.l10n.surprisePass));
      }
      expect(find.text(app.l10n.surpriseDoneFew), findsOneWidget);
      await app.drainBackgroundWork();
    });
  }
}
