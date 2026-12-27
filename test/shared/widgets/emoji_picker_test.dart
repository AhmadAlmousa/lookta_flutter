import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_emoji_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unicode_emojis/unicode_emojis.dart';

void main() {
  group('EmojiField', () {
    testWidgets('an empty field says so rather than showing nothing', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness(value: null));
      await tester.pumpAndSettle();

      expect(find.text('None chosen'), findsOneWidget);
    });

    testWidgets('choosing an emoji reports it and closes the sheet', (
      tester,
    ) async {
      String? chosen;
      await tester.pumpWidget(
        _Harness(value: null, onChanged: (value) => chosen = value),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();
      expect(find.text('Choose an emoji'), findsOneWidget);

      await tester.tap(find.text('🛍️').first);
      await tester.pumpAndSettle();

      expect(chosen, '🛍️');
      expect(find.text('Choose an emoji'), findsNothing);
    });

    testWidgets('the search narrows by keyword, not by the character', (
      tester,
    ) async {
      // An emoji carries no searchable text of its own, which is why the
      // keywords live beside it. "delivery" has to find the truck.
      await tester.pumpWidget(const _Harness(value: null));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Search emoji'),
        'delivery',
      );
      await tester.pumpAndSettle();

      expect(find.text('🚚'), findsWidgets);
      expect(find.text('🛍️'), findsNothing);
    });

    testWidgets('an emoji outside the shortlist is still offered', (
      tester,
    ) async {
      // The shortlist is a head start, not the catalogue of what exists: a
      // symbol nobody thought to curate has to be reachable anyway.
      await tester.pumpWidget(const _Harness(value: null));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Search emoji'),
        'unicorn',
      );
      await tester.pumpAndSettle();

      expect(find.text('🦄'), findsOneWidget);
    });

    testWidgets('the sheet fits in what the keyboard leaves behind', (
      tester,
    ) async {
      // The reported failure: the grid was sized at half the screen, the
      // keyboard took a third of it, and the search field this picker
      // autofocuses pushed the column past the bottom of the sheet.
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const _Harness(value: null, keyboardHeight: 320));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();

      expect(find.text('Choose an emoji'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a search matching nothing says so', (tester) async {
      await tester.pumpWidget(const _Harness(value: null));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Search emoji'),
        'zzzznothing',
      );
      await tester.pumpAndSettle();

      expect(find.text('No emoji matches that search.'), findsOneWidget);
    });

    testWidgets('dismissing keeps the choice; Remove clears it', (
      tester,
    ) async {
      // The two are different intentions, and a nullable string alone cannot
      // carry both: a stray tap outside the sheet must not wipe the field.
      var changes = 0;
      String? chosen = '🛍️';
      await tester.pumpWidget(
        _Harness(
          value: '🛍️',
          onChanged: (value) {
            changes += 1;
            chosen = value;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(changes, 0);
      expect(chosen, '🛍️');

      await tester.tap(find.byType(EmojiField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(changes, 1);
      expect(chosen, isNull);
    });
  });

  group('emojiGroups', () {
    test('every option is one grapheme with searchable keywords', () {
      final seen = <String>{};
      for (final group in emojiGroups) {
        expect(group.options, isNotEmpty, reason: group.name);
        for (final option in group.options) {
          expect(option.emoji.trim(), option.emoji);
          expect(option.emoji, isNotEmpty);
          expect(option.keywords.trim(), option.keywords);
          expect(
            option.keywords,
            option.keywords.toLowerCase(),
            reason: 'keywords are matched against a lowercased query',
          );
          expect(
            seen.add(option.emoji),
            isTrue,
            reason: '${option.emoji} is offered twice',
          );
        }
      }
    });

    test('an empty query keeps everything', () {
      for (final group in emojiGroups) {
        for (final option in group.options) {
          expect(option.matches(''), isTrue);
        }
      }
    });
  });

  group('offeredEmojiGroups', () {
    test('the shortlist leads, and the whole Unicode set follows', () {
      final groups = offeredEmojiGroups('Suggested');

      expect(groups.first.name, 'Suggested');
      expect(
        groups.first.options.length,
        emojiGroups.fold<int>(
          0,
          (total, group) => total + group.options.length,
        ),
      );
      // Every Unicode category, not a selection of them.
      expect(groups.length, Category.values.length + 1);
      expect(
        groups
            .skip(1)
            .fold<int>(0, (total, group) => total + group.options.length),
        greaterThan(1500),
      );
    });

    test('generated keywords stay in the shape the search expects', () {
      for (final group in offeredEmojiGroups('Suggested').skip(1)) {
        expect(group.options, isNotEmpty, reason: group.name);
        for (final option in group.options) {
          expect(option.emoji, isNotEmpty);
          expect(option.keywords, option.keywords.toLowerCase());
          expect(option.keywords.trim(), option.keywords);
        }
      }
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.value,
    this.onChanged,
    this.keyboardHeight = 0,
  });

  final String? value;
  final ValueChanged<String?>? onChanged;

  /// Height of a simulated on-screen keyboard, as `viewInsets.bottom`.
  final double keyboardHeight;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: LooktaTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboardHeight)),
        child: child!,
      ),
      home: Scaffold(
        body: EmojiField(
          value: value,
          label: 'Emoji',
          onChanged: onChanged ?? (_) {},
        ),
      ),
    );
  }
}
