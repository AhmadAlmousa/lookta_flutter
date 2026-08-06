import '../foundation/latin_digits.dart';

/// Money stored as integer minor units to avoid floating-point drift.
class Money {
  /// Creates a currency amount from minor units.
  const Money({required this.minorUnits, required this.currency});

  /// Amount in the currency's smallest displayed unit.
  final int minorUnits;

  /// ISO 4217 currency code.
  final String currency;

  /// Formats the amount for a locale without changing its value.
  String format(String locale) => LatinDigits.currency(
    locale,
    name: currency,
    amount: minorUnits / 100,
  ).trim();
}
