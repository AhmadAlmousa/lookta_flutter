import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_emoji_picker.dart';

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

      expect(find.text('🚚'), findsOneWidget);
      expect(find.text('🛍️'), findsNothing);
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
}

class _Harness extends StatelessWidget {
  const _Harness({required this.value, this.onChanged});

  final String? value;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: LooktaTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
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
