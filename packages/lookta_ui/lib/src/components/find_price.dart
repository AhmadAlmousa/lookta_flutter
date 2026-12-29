import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../theme.dart';
import '../tokens/type.dart';

/// An amount to show, already in the reader's currency.
@immutable
class LooktaPrice {
  /// Creates a price.
  const LooktaPrice(this.amount, this.currency);

  /// The amount in whole units.
  final double amount;

  /// ISO 4217 code.
  final String currency;

  /// Latin digits in both languages, with decimals only when there are any.
  String get digits => NumberFormat(
    amount == amount.roundToDouble() ? '#,##0' : '#,##0.00',
    'en',
  ).format(amount);

  /// How a screen reader should say it. A glyph has no name, so use the code.
  String get spoken => '$digits $currency';
}

/// Writes a price the way its country does.
///
/// The Saudi, Emirati and Omani symbols sit to the left of the number in both
/// languages. Currencies without a symbol use their usual abbreviation.
class FindPrice extends StatelessWidget {
  /// Creates a price. A null [price] shows [missing] instead of a guess.
  const FindPrice(this.price, {this.missing = '—', this.style, super.key});

  /// The amount.
  final LooktaPrice? price;

  /// Shown when there is no price to stand behind.
  final String missing;

  /// Text style. Defaults to the label style.
  final TextStyle? style;

  static const _glyphs = {
    'SAR': ('#', 'SaudiRiyalSymbol'),
    'AED': ('\u20C3', 'UaeDirhamSymbol'),
    'OMR': ('\u20C4', 'OmaniRialSymbol'),
  };

  static const _arabic = {'QAR': 'ر.ق', 'BHD': 'د.ب', 'KWD': 'د.ك'};

  @override
  Widget build(BuildContext context) {
    final price = this.price;
    final style = (this.style ?? context.type.label).tabular;
    if (price == null) {
      return Text(missing, style: style.tint(context.palette.quiet));
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final glyph = _glyphs[price.currency];
    final word = switch (price.currency) {
      'USD' => r'$',
      final code => rtl ? _arabic[code] ?? code : code,
    };
    return Text.rich(
      TextSpan(
        children: [
          if (glyph case (final symbol, final family))
            TextSpan(
              text: symbol,
              style: TextStyle(
                fontFamily: 'packages/lookta_ui/$family',
                fontSize: (style.fontSize ?? 14) * 0.86,
              ),
            ),
          if (glyph != null) const TextSpan(text: '\u2009'),
          if (glyph == null && (!rtl || word == r'$'))
            TextSpan(text: word == r'$' ? word : '$word '),
          TextSpan(text: price.digits),
          if (glyph == null && rtl && word != r'$') TextSpan(text: ' $word'),
        ],
      ),
      textDirection: glyph == null && rtl && word != r'$'
          ? TextDirection.rtl
          : TextDirection.ltr,
      semanticsLabel: price.spoken,
      style: style,
    );
  }
}
