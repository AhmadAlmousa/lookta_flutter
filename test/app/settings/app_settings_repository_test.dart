import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/settings/app_settings.dart';
import 'package:lookta/app/settings/app_settings_repository.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppSettingsRepository', () {
    late AppDatabase database;
    late AppSettingsRepository repository;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      repository = AppSettingsRepository(database);
    });

    tearDown(() => database.close());

    test('restores a complete safe device-settings snapshot', () async {
      await repository.save(
        const AppSettings(
          languageCode: 'en',
          themeMode: ThemeMode.dark,
          themeColorSource: ThemeColorSource.content,
          displayCurrency: 'usd',
          shippingCountry: 'us',
        ),
      );

      final settings = await repository.read();

      check(settings.languageCode).equals('en');
      check(settings.themeMode).equals(ThemeMode.dark);
      check(settings.themeColorSource).equals(ThemeColorSource.content);
      check(settings.displayCurrency).equals('USD');
      check(settings.shippingCountry).equals('US');
    });

    test('falls back safely when persisted values are malformed', () async {
      await database.writePreference('settings.language', 'fr');
      await database.writePreference('settings.theme', 'neon');
      await database.writePreference('settings.theme_color_source', 'paint');
      await database.writePreference('settings.currency', 'SAUDI');
      await database.writePreference('settings.shipping_country', 'SAU');

      final settings = await repository.read();

      check(settings.languageCode).equals('ar');
      check(settings.themeMode).equals(ThemeMode.system);
      check(settings.themeColorSource).equals(ThemeColorSource.wallpaper);
      check(settings.displayCurrency).equals('SAR');
      check(settings.shippingCountry).equals('SA');
    });
  });
}
