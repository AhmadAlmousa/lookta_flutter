import 'package:intl/intl.dart';

/// Formatters that always render Latin digits, whatever the locale.
///
/// Lookta is Arabic-first, and Arabic has two numbering systems: Latin digits
/// (`1234`) and Arabic-Indic digits (`١٢٣٤`). The product decision is **Latin
/// digits everywhere**, so a price on the web catalogue and the same price in
/// the app read identically.
///
/// Today both surfaces satisfy that rule by accident rather than by design, and
/// they would break it in opposite directions from the same input. Dart's
/// `intl` renders `ar` and `ar_SA` with Latin digits but `ar_EG` with
/// Arabic-Indic; JavaScript's `Intl` renders `ar` with Latin digits but
/// `ar-SA` with Arabic-Indic. A country subtag reaching a formatter — from a
/// device locale, a future `supportedLocales` entry, or a market picker that
/// learns to compose language with shipping country — is therefore enough to
/// split the two catalogues, and neither side would fail a test.
///
/// Every `NumberFormat` and `DateFormat` in this application goes through the
/// helpers below so the rule holds by construction. `web/lib/format.ts` is the
/// other half, pinning the same rule with the `-u-nu-latn` locale extension.
class LatinDigits {
  const LatinDigits._();

  /// The Arabic-Indic digit block, `٠` through `٩`.
  static const _arabicIndicZero = 0x0660;
  static const _arabicIndicNine = 0x0669;

  /// The extended Arabic-Indic digit block, `۰` through `۹`.
  static const _extendedArabicIndicZero = 0x06F0;
  static const _extendedArabicIndicNine = 0x06F9;

  static const _asciiZero = 0x30;
  static const _asciiFullStop = 0x2E;
  static const _asciiComma = 0x2C;

  /// Arabic decimal separator, `٫`.
  static const _arabicDecimalSeparator = 0x066B;

  /// Arabic thousands separator, `٬`.
  static const _arabicGroupSeparator = 0x066C;

  /// Rewrites any Arabic-Indic digits in [text] as Latin digits.
  ///
  /// The separators travel with the digits: a Latin `1٬234٫50` would be worse
  /// than either consistent form, so `٫` and `٬` become `.` and `,`.
  ///
  /// Non-digit characters are untouched, so Arabic month names, the currency
  /// code, and the bidirectional marks `intl` emits all survive unchanged.
  static String apply(String text) {
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      buffer.writeCharCode(switch (rune) {
        >= _arabicIndicZero && <= _arabicIndicNine =>
          rune - _arabicIndicZero + _asciiZero,
        >= _extendedArabicIndicZero && <= _extendedArabicIndicNine =>
          rune - _extendedArabicIndicZero + _asciiZero,
        _arabicDecimalSeparator => _asciiFullStop,
        _arabicGroupSeparator => _asciiComma,
        _ => rune,
      });
    }
    return buffer.toString();
  }

  /// Formats [amount] as a grouped decimal for [locale].
  static String decimal(String locale, num amount) =>
      apply(NumberFormat.decimalPattern(locale).format(amount));

  /// Formats [amount] as a currency for [locale] without a symbol.
  ///
  /// The symbol is omitted because Lookta names the currency in words or by
  /// code beside the amount; see `Money.format`.
  static String currency(
    String locale, {
    required String name,
    required num amount,
    int decimalDigits = 2,
  }) => apply(
    NumberFormat.currency(
      locale: locale,
      name: name,
      symbol: '',
      decimalDigits: decimalDigits,
    ).format(amount),
  );

  /// Formats [fraction] as a percentage for [locale].
  static String percent(String locale, num fraction, {int decimalDigits = 0}) =>
      apply(
        NumberFormat.decimalPercentPattern(
          locale: locale,
          decimalDigits: decimalDigits,
        ).format(fraction),
      );

  /// Formats [moment] as an abbreviated date for [locale].
  static String date(String locale, DateTime moment) =>
      apply(DateFormat.yMMMd(locale).format(moment));

  /// Formats [moment] as an abbreviated date and time for [locale].
  static String dateTime(String locale, DateTime moment) =>
      apply(DateFormat.yMMMd(locale).add_jm().format(moment));

  /// Formats [moment] as an abbreviated date with a 24-hour time.
  ///
  /// Operational timestamps a curator or administrator compares against a
  /// server log read better without a meridiem, which is the one place this
  /// differs from [dateTime].
  static String dateTime24(String locale, DateTime moment) =>
      apply(DateFormat.yMMMd(locale).add_Hm().format(moment));

  /// Formats the weekday name of [moment] for [locale].
  ///
  /// A weekday carries no digits today, but it goes through the same helper so
  /// a locale whose pattern gains one cannot quietly opt out of the rule.
  static String weekday(String locale, DateTime moment) =>
      apply(DateFormat.EEEE(locale).format(moment));
}
