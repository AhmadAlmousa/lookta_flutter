import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import 'app_settings.dart';

/// Persists non-sensitive device settings in the local database.
class AppSettingsRepository {
  /// Creates a repository backed by [database].
  const AppSettingsRepository(this._database);

  static const _languageKey = 'settings.language';
  static const _themeKey = 'settings.theme';
  static const _currencyKey = 'settings.currency';
  static const _shippingCountryKey = 'settings.shipping_country';

  final AppDatabase _database;

  /// Loads settings, discarding malformed values in favour of safe defaults.
  Future<AppSettings> read() async {
    final values = await Future.wait([
      _database.readPreference(_languageKey),
      _database.readPreference(_themeKey),
      _database.readPreference(_currencyKey),
      _database.readPreference(_shippingCountryKey),
    ]);
    return AppSettings(
      languageCode: _language(values[0]),
      themeMode: _theme(values[1]),
      displayCurrency: _currency(values[2]),
      shippingCountry: _country(values[3]),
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
        _currencyKey,
        _currency(settings.displayCurrency),
      );
      await _database.writePreference(
        _shippingCountryKey,
        _country(settings.shippingCountry),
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

  /// Stores a normalized display currency.
  Future<void> saveCurrency(String currency) {
    return _database.writePreference(_currencyKey, _currency(currency));
  }

  /// Stores a normalized shipping-country code.
  Future<void> saveShippingCountry(String country) {
    return _database.writePreference(_shippingCountryKey, _country(country));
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

  String _currency(String? value) {
    final normalized = value?.toUpperCase();
    if (normalized != null && RegExp(r'^[A-Z]{3}$').hasMatch(normalized)) {
      return normalized;
    }
    return const AppSettings.defaults().displayCurrency;
  }

  String _country(String? value) {
    final normalized = value?.toUpperCase();
    if (normalized != null && RegExp(r'^[A-Z]{2}$').hasMatch(normalized)) {
      return normalized;
    }
    return const AppSettings.defaults().shippingCountry;
  }
}

/// Provides the app-scoped settings repository.
final appSettingsRepositoryProvider = Provider<AppSettingsRepository>(
  (ref) => AppSettingsRepository(ref.watch(appDatabaseProvider)),
);
