import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/app_settings.dart';
import '../settings/app_settings_repository.dart';
import 'lookta_theme.dart';

/// Controls the active application locale.
final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

/// Controls the active light, dark, or system theme.
final themeModeControllerProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

/// Controls whether colors come from the wallpaper or editorial content.
final themeColorSourceControllerProvider =
    NotifierProvider<ThemeColorSourceController, ThemeColorSource>(
      ThemeColorSourceController.new,
    );

/// Reports whether the platform supplied wallpaper or accent colors.
final wallpaperColorAvailabilityProvider =
    NotifierProvider<WallpaperColorAvailabilityController, bool>(
      WallpaperColorAvailabilityController.new,
    );

/// Provides the paired editorial-content schemes for the lifetime of the app.
final editorialContentSchemesProvider = Provider<LooktaColorSchemes>(
  (ref) => LooktaTheme.editorialContentSchemes(),
);

/// Controls the device display currency independently from live market data.
final displayCurrencyControllerProvider =
    NotifierProvider<DisplayCurrencyController, String>(
      DisplayCurrencyController.new,
    );

/// Controls the device shipping destination independently from display currency.
final shippingCountryControllerProvider =
    NotifierProvider<ShippingCountryController, String>(
      ShippingCountryController.new,
    );

/// Keeps the selected locale independent from widget lifecycle.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => const Locale('ar');

  /// Changes the application locale.
  void select(Locale locale) {
    state = locale;
    _save();
  }

  /// Applies restored state without writing it back to local storage.
  void restore(Locale locale) {
    state = locale;
  }

  void _save() {
    unawaited(
      ref.read(appSettingsRepositoryProvider).saveLanguage(state.languageCode),
    );
  }
}

/// Keeps the selected appearance independent from widget lifecycle.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Changes the active theme mode.
  void select(ThemeMode mode) {
    state = mode;
    _save();
  }

  /// Applies restored state without writing it back to local storage.
  void restore(ThemeMode mode) {
    state = mode;
  }

  void _save() {
    final repository = ref.read(appSettingsRepositoryProvider);
    unawaited(repository.saveTheme(state));
  }
}

/// Keeps the selected dynamic color source independent from widget lifecycle.
class ThemeColorSourceController extends Notifier<ThemeColorSource> {
  @override
  ThemeColorSource build() => const AppSettings.defaults().themeColorSource;

  /// Changes the preferred dynamic color source.
  void select(ThemeColorSource source) {
    state = source;
    unawaited(
      ref.read(appSettingsRepositoryProvider).saveThemeColorSource(source),
    );
  }

  /// Applies restored state without writing it back to local storage.
  void restore(ThemeColorSource source) {
    state = source;
  }
}

/// Tracks platform dynamic-color availability for preference controls.
class WallpaperColorAvailabilityController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Updates availability after the platform palette has been resolved.
  void setAvailable(bool available) {
    state = available;
  }
}

/// Keeps display currency restoration independent from individual screens.
class DisplayCurrencyController extends Notifier<String> {
  @override
  String build() => const AppSettings.defaults().displayCurrency;

  /// Changes the ISO 4217 display currency code.
  void select(String currency) {
    state = currency.toUpperCase();
    unawaited(ref.read(appSettingsRepositoryProvider).saveCurrency(state));
  }

  /// Applies restored state without writing it back to local storage.
  void restore(String currency) {
    state = currency;
  }
}

/// Keeps shipping destination restoration independent from individual screens.
class ShippingCountryController extends Notifier<String> {
  @override
  String build() => const AppSettings.defaults().shippingCountry;

  /// Changes the ISO 3166-1 alpha-2 shipping country code.
  void select(String country) {
    state = country.toUpperCase();
    unawaited(
      ref.read(appSettingsRepositoryProvider).saveShippingCountry(state),
    );
  }

  /// Applies restored state without writing it back to local storage.
  void restore(String country) {
    state = country;
  }
}
