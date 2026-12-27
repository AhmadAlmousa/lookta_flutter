import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import 'app_settings.dart';
import 'market_preferences.dart';

/// Persists non-sensitive device settings in the local database.
class AppSettingsRepository {
  /// Creates a repository backed by [database].
  const AppSettingsRepository(this._database);

  static const _languageKey = 'settings.language';
  static const _themeKey = 'settings.theme';
  static const _themeColorSourceKey = 'settings.theme_color_source';
  static const _currencyKey = 'settings.currency';
  static const _shippingCountryKey = 'settings.shipping_country';

  final AppDatabase _database;

  /// Loads settings, discarding malformed values in favour of safe defaults.
  ///
  /// On a first run there is nothing stored, so [deviceLocale] seeds the
  /// market preferences from the shopper's own region instead of showing a
  /// Saudi shopper prices in a currency they did not choose.
  Future<AppSettings> read({Locale? deviceLocale}) async {
    final values = await Future.wait([
      _database.readPreference(_languageKey),
      _database.readPreference(_themeKey),
      _database.readPreference(_themeColorSourceKey),
      _database.readPreference(_currencyKey),
      _database.readPreference(_shippingCountryKey),
    ]);
    return AppSettings(
      languageCode: _language(values[0]),
      themeMode: _theme(values[1]),
      themeColorSource: _themeColorSource(values[2]),
      displayCurrency:
          _currency(values[3]) ??
          MarketPreferences.currencyForLocale(deviceLocale),
      shippingCountry:
          _country(values[4]) ??
          MarketPreferences.countryForLocale(deviceLocale),
    );
  }

  /// Stores all settings together so a later startup observes one snapshot.
  Future<void> save(AppSettings settings) {
    return _database.transaction(() async {
      await _database.writePreference(
        _languageKey,
        _language(settings.languageCode),
      );
      await _database.writePreference(_themeKey, settings.themeMode.name);
      await _database.writePreference(
        _themeColorSourceKey,
        settings.themeColorSource.name,
      );
      await _database.writePreference(
        _currencyKey,
        _currency(settings.displayCurrency) ?? MarketPreferences.baseCurrency,
      );
      await _database.writePreference(
        _shippingCountryKey,
        _country(settings.shippingCountry) ?? 'SA',
      );
    });
  }

  /// Stores the selected supported language.
  Future<void> saveLanguage(String languageCode) {
    return _database.writePreference(_languageKey, _language(languageCode));
  }

  /// Stores the selected appearance mode.
  Future<void> saveTheme(ThemeMode themeMode) {
    return _database.writePreference(_themeKey, themeMode.name);
  }

  /// Stores the selected dynamic color source.
  Future<void> saveThemeColorSource(ThemeColorSource source) {
    return _database.writePreference(_themeColorSourceKey, source.name);
  }

  /// Stores a supported display currency.
  Future<void> saveCurrency(String currency) {
    final supported = _currency(currency);
    if (supported == null) {
      return Future<void>.value();
    }
    return _database.writePreference(_currencyKey, supported);
  }

  /// Stores a supported shipping-country code.
  Future<void> saveShippingCountry(String country) {
    final supported = _country(country);
    if (supported == null) {
      return Future<void>.value();
    }
    return _database.writePreference(_shippingCountryKey, supported);
  }

  String _language(String? value) => switch (value) {
    'ar' || 'en' => value!,
    _ => const AppSettings.defaults().languageCode,
  };

  ThemeMode _theme(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => const AppSettings.defaults().themeMode,
  };

  ThemeColorSource _themeColorSource(String? value) => switch (value) {
    'content' => ThemeColorSource.content,
    'wallpaper' => ThemeColorSource.wallpaper,
    _ => const AppSettings.defaults().themeColorSource,
  };

  /// Returns the value only when the app can actually honour it.
  ///
  /// An unsupported currency has no `fx_rates` row, so accepting one would
  /// leave prices silently unconverted.
  String? _currency(String? value) {
    final normalized = value?.toUpperCase();
    return normalized != null &&
            MarketPreferences.isSupportedCurrency(normalized)
        ? normalized
        : null;
  }

  String? _country(String? value) {
    final normalized = value?.toUpperCase();
    return normalized != null &&
            MarketPreferences.isSupportedCountry(normalized)
        ? normalized
        : null;
  }
}

/// Provides the app-scoped settings repository.
final appSettingsRepositoryProvider = Provider<AppSettingsRepository>(
  (ref) => AppSettingsRepository(ref.watch(appDatabaseProvider)),
);
