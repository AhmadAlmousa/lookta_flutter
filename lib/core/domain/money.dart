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

/// The cheapest and dearest an item can be bought for.
///
/// Exists only where the two genuinely differ — a single price is a [Money],
/// not a range whose ends happen to match — so any instance of this is a real
/// choice the shopper has to make.
class PriceRange {
  /// Creates a spread between [low] and [high].
  const PriceRange({required this.low, required this.high});

  /// Cheapest option.
  final Money low;

  /// Dearest option.
  final Money high;
}
