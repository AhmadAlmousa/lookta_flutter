import 'package:material_ui/material_ui.dart';

/// Safe, device-local presentation and market preferences.
class AppSettings {
  /// Creates validated device settings.
  const AppSettings({
    required this.languageCode,
    required this.themeMode,
    required this.displayCurrency,
    required this.shippingCountry,
  });

  /// Arabic-first settings used when no saved settings are available.
  const AppSettings.defaults()
    : languageCode = 'ar',
      themeMode = ThemeMode.system,
      displayCurrency = 'SAR',
      shippingCountry = 'SA';

  /// Supported application language code.
  final String languageCode;

  /// Device appearance preference.
  final ThemeMode themeMode;

  /// ISO 4217 display currency code.
  final String displayCurrency;

  /// ISO 3166-1 alpha-2 shipping destination.
  final String shippingCountry;

  /// Produces a changed settings value without mutating the current instance.
  AppSettings copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    String? displayCurrency,
    String? shippingCountry,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      shippingCountry: shippingCountry ?? this.shippingCountry,
    );
  }
}
