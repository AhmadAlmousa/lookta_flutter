import 'dart:io';
import 'dart:ui';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/settings/market_preferences.dart';

void main() {
  group('MarketPreferences', () {
    test('seeds the display currency from the device region', () {
      check(
        MarketPreferences.currencyForLocale(const Locale('ar', 'SA')),
      ).equals('SAR');
      check(
        MarketPreferences.currencyForLocale(const Locale('ar', 'AE')),
      ).equals('AED');
      check(
        MarketPreferences.currencyForLocale(const Locale('en', 'GB')),
      ).equals('GBP');
      check(
        MarketPreferences.currencyForLocale(const Locale('de', 'DE')),
      ).equals('EUR');
    });

    test('falls back to the base currency, not the dollar', () {
      // The catalogue is priced in riyal, so an unknown region reads prices in
      // the currency the editorial data was authored in.
      check(
        MarketPreferences.currencyForLocale(const Locale('ja', 'JP')),
      ).equals('SAR');
      check(MarketPreferences.currencyForLocale(null)).equals('SAR');
      check(
        MarketPreferences.currencyForLocale(const Locale('en')),
      ).equals('SAR');
    });

    test('offers exactly the markets the public functions accept', () {
      // The functions refuse any other market, so a country added here and
      // not there would leave its shoppers with no price and no buying link.
      final source = File(
        'supabase/functions/_shared/validation.ts',
      ).readAsStringSync();
      List<String> listNamed(String name) {
        final body = RegExp(
          'const $name = \\[([^\\]]*)\\]',
        ).firstMatch(source)!.group(1)!;
        return RegExp(
          '"([A-Z]+)"',
        ).allMatches(body).map((match) => match.group(1)!).toList();
      }

      check(
        listNamed('shopperCountries'),
      ).deepEquals(MarketPreferences.countries);
      check(
        listNamed('shopperCurrencies'),
      ).deepEquals(MarketPreferences.currencies);
    });

    test('offers Kuwait as a destination but not as a currency', () {
      // KWD tracks an undisclosed basket, so no constant can convert it, but a
      // Kuwaiti shopper can still ship there and read prices in riyal.
      check(MarketPreferences.isSupportedCountry('KW')).isTrue;
      check(MarketPreferences.isSupportedCurrency('KWD')).isFalse;
      check(
        MarketPreferences.currencyForLocale(const Locale('ar', 'KW')),
      ).equals('SAR');
      check(
        MarketPreferences.countryForLocale(const Locale('ar', 'KW')),
      ).equals('KW');
    });

    test('rejects currencies fx_rates cannot quote', () {
      for (final currency in MarketPreferences.currencies) {
        check(MarketPreferences.isSupportedCurrency(currency)).isTrue;
      }
      check(MarketPreferences.isSupportedCurrency('JPY')).isFalse;
      check(MarketPreferences.isSupportedCurrency('sar')).isFalse;
    });

    test('defaults the shipping country to the primary market', () {
      check(
        MarketPreferences.countryForLocale(const Locale('ja', 'JP')),
      ).equals('SA');
      check(MarketPreferences.countryForLocale(null)).equals('SA');
    });
  });
}
