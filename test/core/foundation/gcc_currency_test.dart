import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/money.dart';
import 'package:lookta/core/foundation/gcc_currency.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_content_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GccCurrency', () {
    test('a glyph currency never yields its character without a family', () {
      // The Riyal's glyph is a plain `#` outside its font, so a caller that
      // took the text and dropped the family would print a hash at a shopper.
      for (final code in ['SAR', 'AED', 'OMR']) {
        final symbol = GccCurrency.symbolFor(code);
        expect(symbol.needsFont, isTrue, reason: code);
        expect(symbol.fontFamily, isNotEmpty, reason: code);
      }
    });

    test('a currency written in words is written in words', () {
      // Qatar, Bahrain and Kuwait have no official symbol. Their abbreviation
      // is the written form, not a placeholder for a font that is coming.
      for (final code in ['QAR', 'BHD', 'KWD']) {
        expect(GccCurrency.symbolFor(code).needsFont, isFalse, reason: code);
      }
      expect(GccCurrency.symbolFor('BHD').text, 'د.ب');
    });

    test('an unknown code prints as itself rather than as a guess', () {
      // A market read can quote whatever the server converted to.
      expect(GccCurrency.symbolFor('JPY').text, 'JPY');
      expect(GccCurrency.symbolFor('  sar  ').fontFamily, 'SaudiRiyalSymbol');
    });
  });

  group('LooktaCurrencyText', () {
    testWidgets('the glyph carries its own font family', (tester) async {
      await tester.pumpWidget(
        const _Harness(money: Money(minorUnits: 12900, currency: 'SAR')),
      );
      await tester.pumpAndSettle();

      final rich = tester.widget<Text>(find.byType(Text));
      final spans = (rich.textSpan! as TextSpan).children!.cast<TextSpan>();
      // The Saudi Central Bank sets the sign to the left of the figure.
      expect(spans.first.text, '#');
      expect(spans.first.style?.fontFamily, 'SaudiRiyalSymbol');
      expect(spans.last.text!.trim(), '129.00');
    });

    testWidgets('a word-written currency takes the app type', (tester) async {
      await tester.pumpWidget(
        const _Harness(money: Money(minorUnits: 5000, currency: 'BHD')),
      );
      await tester.pumpAndSettle();

      final rich = tester.widget<Text>(find.byType(Text));
      final spans = (rich.textSpan! as TextSpan).children!.cast<TextSpan>();
      expect(spans.last.text, 'د.ب');
      expect(spans.last.style?.fontFamily, isNull);
    });

    testWidgets('the spoken price is the code, never the glyph', (
      tester,
    ) async {
      // A screen reader cannot pronounce a symbol with no assigned name, and
      // would read the Riyal's placeholder as "number sign".
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        const _Harness(money: Money(minorUnits: 12900, currency: 'SAR')),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('129.00 SAR')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('no price says so rather than showing a zero', (tester) async {
      await tester.pumpWidget(const _Harness(money: null));
      await tester.pumpAndSettle();

      expect(find.text('—'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.money});

  final Money? money;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(child: LooktaCurrencyText(money: money)),
      ),
    );
  }
}
