import 'package:flutter_test/flutter_test.dart';
import 'package:lookta_prototype/main.dart';
import 'package:lookta_prototype/src/app_state.dart';
import 'package:lookta_prototype/src/content/finds.dart';
import 'package:lookta_prototype/src/content/issue.dart';
import 'package:lookta_prototype/src/model.dart';
import 'package:lookta_prototype/src/screens/find_page.dart';
import 'package:lookta_prototype/src/screens/set_page.dart';
import 'package:lookta_prototype/src/screens/story_page.dart';
import 'package:lookta_prototype/src/screens/surprise.dart';
import 'package:lookta_prototype/src/shell.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the prototype on a phone-sized screen.
Future<AppState> open(
  WidgetTester tester, {
  String language = 'ar',
  ThemeMode theme = ThemeMode.light,
  double text = 1,
  Size size = const Size(390, 844),
  bool still = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  if (still) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  }
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final state = AppState(language: language, themeMode: theme);
  await tester.pumpWidget(PrototypeApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

/// Reads a page to its end, so every part of it is laid out once.
Future<void> read(WidgetTester tester) async {
  final pages = find.byWidgetPredicate(
    (widget) => widget is ScrollView && widget.scrollDirection == Axis.vertical,
  );
  if (pages.evaluate().isEmpty) return;
  for (var turn = 0; turn < 40; turn++) {
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(of: pages.last, matching: find.byType(Scrollable))
              .first,
        )
        .position;
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo((position.pixels + 500).clamp(0, position.maxScrollExtent));
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.pumpAndSettle();
}

Future<void> push(WidgetTester tester, Widget page) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.push(MaterialPageRoute<void>(builder: (_) => page)).ignore();
  await tester.pumpAndSettle();
}

/// Opens Surprise Me and lets its colours stop turning.
Future<void> draw(WidgetTester tester, [SurpriseScreen? page]) async {
  await push(tester, page ?? const SurpriseScreen());
  for (var turn = 0; turn < 8; turn++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

void main() {
  const looks = [
    ('ar', ThemeMode.light, 1.0, Size(390, 844)),
    ('ar', ThemeMode.dark, 2.0, Size(360, 740)),
    ('en', ThemeMode.light, 2.0, Size(360, 740)),
    ('en', ThemeMode.dark, 1.0, Size(320, 640)),
    ('en', ThemeMode.light, 1.0, Size(820, 1180)),
  ];

  for (final (language, theme, text, size) in looks) {
    final look =
        '$language ${theme.name} ${(text * 100).round()}% '
        '${size.width.round()}pt';
    // An overflow anywhere fails these on its own.
    testWidgets('every tab reads to the end: $look', (tester) async {
      await open(
        tester,
        language: language,
        theme: theme,
        text: text,
        size: size,
      );
      final shell = tester.state<ShellState>(find.byType(Shell));
      for (var tab = 0; tab < 4; tab++) {
        shell.go(tab);
        await tester.pumpAndSettle();
        await read(tester);
      }
    });

    testWidgets('every page reads to the end: $look', (tester) async {
      await open(
        tester,
        language: language,
        theme: theme,
        text: text,
        size: size,
      );
      for (final page in [
        FindPage(find: sampleFinds.first),
        FindPage(find: findsById['pegboard']!),
        StoryPage(story: SampleIssue.stories.first),
        SetPage.collection(SampleIssue.collections.first),
        const SetPage.interest(Interest.coffee),
        SetPage.board(AppState().boards.first),
      ]) {
        await push(tester, page);
        await read(tester);
      }
    });

    testWidgets('Surprise Me plays to its contact sheet: $look', (
      tester,
    ) async {
      final app = await open(
        tester,
        language: language,
        theme: theme,
        text: text,
        size: size,
      );
      final before = app.saved.length;
      await draw(tester);
      final (keep, pass, end) = language == 'ar'
          ? ('احفظها', 'عدّيها', 'هذي الخمس')
          : ('Keep', 'Pass', 'Those were your five');
      for (var turn = 0; turn < 5; turn++) {
        await tester.tap(find.text(turn.isEven ? keep : pass));
        await tester.pumpAndSettle();
      }
      expect(find.text(end), findsOneWidget);
      expect(app.saved.length, inInclusiveRange(before, before + 3));
      expect(app.skipped, hasLength(2));
    });
  }

  for (final age in [EditionAge.old, EditionAge.missing]) {
    testWidgets('Discover explains an issue that is ${age.name}', (
      tester,
    ) async {
      final app = await open(tester, language: 'en');
      app.update(() => app.edition = age);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          age == EditionAge.old ? '18 December' : 'didn’t arrive',
        ),
        findsOneWidget,
      );
      await read(tester);
    });
  }

  testWidgets('Surprise Me answers a swipe in the reader’s direction', (
    tester,
  ) async {
    // In Arabic the save button is on the left, so left means keep.
    for (final (language, dx) in [('ar', -260.0), ('en', 260.0)]) {
      final app = await open(tester, language: language);
      app.saved.clear();
      await draw(tester, SurpriseScreen(key: ValueKey(language)));
      await tester.dragFrom(const Offset(195, 400), Offset(dx, 10));
      await tester.pumpAndSettle();
      expect(app.saved, hasLength(1), reason: language);
      await tester.tap(
        find.bySemanticsLabel(
          language == 'ar' ? 'رجّع آخر وحدة' : 'Undo the last one',
        ),
      );
      await tester.pumpAndSettle();
      expect(app.saved, isEmpty, reason: language);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('undo never lets go of an older save', (tester) async {
    final app = await open(tester, language: 'en');
    app.saved
      ..clear()
      ..addAll(findsById.keys);
    await draw(tester);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Undo the last one'));
    await tester.pumpAndSettle();
    expect(app.saved, hasLength(findsById.length));
  });

  testWidgets('a small nudge returns the card', (tester) async {
    final app = await open(tester, language: 'en');
    final before = [...app.saved];
    await draw(tester);
    await tester.timedDragFrom(
      const Offset(195, 400),
      const Offset(50, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(app.saved, before);
    expect(app.skipped, isEmpty);
  });

  testWidgets('a find opens from the cover and can be pulled back down', (
    tester,
  ) async {
    await open(tester, language: 'en');
    await tester.tapAt(const Offset(195, 300));
    await tester.pumpAndSettle();
    expect(find.byType(FindPage), findsOneWidget);
    await tester.timedDragFrom(
      const Offset(195, 200),
      const Offset(0, 260),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FindPage), findsNothing);
  });

  testWidgets('saving from a find page reaches Saved', (tester) async {
    final app = await open(tester, language: 'en');
    await push(tester, FindPage(find: findsById['perch']!));
    await tester.tap(find.bySemanticsLabel('Save The hallway perch'));
    await tester.pumpAndSettle();
    expect(app.saved.first, 'perch');
  });

  testWidgets('every section of a find is named, and neighbours differ', (
    tester,
  ) async {
    await open(tester, size: const Size(390, 6000));
    await push(tester, FindPage(find: sampleFinds.first));
    final sections = tester
        .widgetList<SliverSection>(find.byType(SliverSection))
        .toList();
    expect(sections, hasLength(5));
    for (final (index, section) in sections.indexed) {
      expect(section.head, isNotNull);
      expect(section.toned, index.isEven);
    }
  });

  testWidgets('pages run under the bars and still end clear of them', (
    tester,
  ) async {
    await open(tester);
    final bar = tester.getRect(find.byType(FrameNavBar));
    await read(tester);
    expect(tester.getRect(find.byType(CustomScrollView)).bottom, bar.bottom);
    expect(
      tester.getRect(find.byType(LastPage)).bottom,
      lessThanOrEqualTo(bar.top),
    );

    await push(tester, FindPage(find: sampleFinds.first));
    await read(tester);
    final buy = tester.getRect(find.byType(InkButton).last);
    expect(
      tester.getRect(find.byType(FindCard).last).bottom,
      lessThan(buy.top),
    );
  });

  testWidgets('searching from halfway down keeps the reader’s place', (
    tester,
  ) async {
    await open(tester, language: 'en');
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    final page = tester
        .widget<CustomScrollView>(find.byType(CustomScrollView))
        .controller!;
    page.jumpTo(900);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SearchField));
    await tester.pumpAndSettle();
    expect(page.offset, 900);

    await tester.enterText(find.byType(SearchField), 'lamp');
    await tester.pumpAndSettle();
    expect(page.offset, 0);
  });

  testWidgets('the affiliate disclosure sits with the outbound button', (
    tester,
  ) async {
    await open(tester, language: 'en');
    await push(tester, FindPage(find: sampleFinds.first));
    final button = tester.getRect(find.text('See it on AliExpress'));
    final note = tester.getRect(find.byType(Disclosure));
    expect(note.top - button.bottom, inInclusiveRange(0, 40));
    expect(note.bottom, lessThanOrEqualTo(844));
  });

  testWidgets('everything works with movement turned off', (tester) async {
    final app = await open(tester, language: 'en', still: true);
    await tester.tapAt(const Offset(195, 300));
    await tester.pumpAndSettle();
    expect(find.byType(FindPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(FindPage))).pop();
    await tester.pumpAndSettle();
    await draw(tester);
    await tester.tap(find.text('Pass'));
    await tester.pumpAndSettle();
    expect(app.skipped, hasLength(1));
  });

  testWidgets('tap targets are big enough and named', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, language: 'en');
    final shell = tester.state<ShellState>(find.byType(Shell));
    for (var tab = 0; tab < 4; tab++) {
      shell.go(tab);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    }
    await push(tester, FindPage(find: sampleFinds.first));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
