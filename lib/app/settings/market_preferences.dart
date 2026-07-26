import 'dart:ui';

/// Display currencies and shipping countries Lookta supports.
///
/// Country and currency are independent settings: the country decides
/// availability, delivery and the generated affiliate destination, while the
/// currency only decides how amounts are shown.
abstract final class MarketPreferences {
  /// Currency every price is stored and converted from.
  static const baseCurrency = 'SAR';

  /// Currencies `fx_rates` can quote, so prices convert exactly.
  ///
  /// KWD is absent on purpose. Kuwait pegs the dinar to an undisclosed
  /// currency basket rather than to the dollar, so unlike its GCC neighbours
  /// its rate cannot be derived from a published constant, and shipping a
  /// stale rate on a price is worse than not offering the currency.
  /// ponytail: add KWD once a basket-rate feed exists.
  static const currencies = <String>[
    'SAR',
    'AED',
    'QAR',
    'OMR',
    'BHD',
    'USD',
    'EUR',
    'GBP',
  ];

  /// Shipping destinations offered in preferences.
  ///
  /// Kuwait is a supported destination even though KWD is not a supported
  /// display currency — a shopper there can ship to KW and read prices in SAR.
  static const countries = <String>[
    'SA',
    'AE',
    'QA',
    'OM',
    'BH',
    'KW',
    'US',
    'GB',
  ];

  static const _currencyByRegion = <String, String>{
    'SA': 'SAR',
    'AE': 'AED',
    'QA': 'QAR',
    'OM': 'OMR',
    'BH': 'BHD',
    'US': 'USD',
    'GB': 'GBP',
    'IE': 'EUR',
    'DE': 'EUR',
    'FR': 'EUR',
    'ES': 'EUR',
    'IT': 'EUR',
    'NL': 'EUR',
  };

  /// Whether [value] is a currency the app can convert into.
  static bool isSupportedCurrency(String value) => currencies.contains(value);

  /// Whether [value] is an offered shipping destination.
  static bool isSupportedCountry(String value) => countries.contains(value);

  /// Chooses an initial display currency from the device [locale].
  ///
  /// Regions without a supported currency fall back to the base currency
  /// rather than to the dollar, because Lookta's catalogue is priced in it.
  static String currencyForLocale(Locale? locale) {
    final region = locale?.countryCode?.toUpperCase();
    final currency = region == null ? null : _currencyByRegion[region];
    return currency ?? baseCurrency;
  }

  /// Chooses an initial shipping country from the device [locale].
  static String countryForLocale(Locale? locale) {
    final region = locale?.countryCode?.toUpperCase();
    return region != null && isSupportedCountry(region) ? region : 'SA';
  }
}
