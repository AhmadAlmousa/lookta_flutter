import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:lookta/core/domain/money.dart';
import 'package:lookta/core/foundation/latin_digits.dart';

/// Locales that render Arabic-Indic digits under Dart's `intl` today.
///
/// `ar` and `ar_SA` do not, which is exactly why they are poor tests: the rule
/// they satisfy is the default, not the one this file is holding. `ar_EG` is
/// the shortest input that proves the conversion actually runs, and `fa` proves
/// the extended block is covered too.
const _arabicIndicLocales = ['ar_EG', 'fa'];

/// Every locale the rule must hold for, including the ones already compliant.
const _allLocales = ['ar', 'ar_SA', 'ar_EG', 'fa', 'en'];

/// Any digit that is not `0`–`9`.
final _nonLatinDigit = RegExp(r'[٠-٩۰-۹]');

/// The Arabic decimal and thousands separators.
final _arabicSeparator = RegExp(r'[٫٬]');

void main() {
  setUpAll(() async {
    for (final locale in _allLocales) {
      await initializeDateFormatting(locale);
    }
  });

  final moment = DateTime(2026, 8, 6, 14, 30);

  group('every formatter renders Latin digits', () {
    for (final locale in _allLocales) {
      test(locale, () {
        final rendered = <String>[
          LatinDigits.decimal(locale, 1234567),
          LatinDigits.currency(locale, name: 'SAR', amount: 1234.5),
          LatinDigits.percent(locale, 0.423, decimalDigits: 1),
          LatinDigits.date(locale, moment),
          LatinDigits.dateTime(locale, moment),
          LatinDigits.dateTime24(locale, moment),
          LatinDigits.weekday(locale, moment),
          const Money(minorUnits: 123450, currency: 'SAR').format(locale),
        ];
        for (final value in rendered) {
          check(
            because: 'a non-Latin digit reached the interface: $value',
            _nonLatinDigit.hasMatch(value),
          ).isFalse();
          check(
            because: 'an Arabic separator reached the interface: $value',
            _arabicSeparator.hasMatch(value),
          ).isFalse();
        }
      });
    }
  });

  group('the conversion is doing real work', () {
    // Without these the suite above would pass on a build where `apply` did
    // nothing at all, because `ar` is Latin by default. These are the only
    // place `intl` is called directly: the claim being made is about what the
    // library would have produced on its own.
    for (final locale in _arabicIndicLocales) {
      test('$locale renders Arabic-Indic digits before conversion', () {
        final raw = NumberFormat.decimalPattern(locale).format(1234567);
        check(
          because: '$locale no longer needs converting; pick another guard',
          _nonLatinDigit.hasMatch(raw),
        ).isTrue();
        check(LatinDigits.decimal(locale, 1234567)).equals('1,234,567');
      });
    }
  });

  test('non-digit characters survive the conversion', () {
    // The Arabic month name and the meridiem are copy, not numerals, and a
    // conversion that damaged them would be worse than the problem it solves.
    final rendered = LatinDigits.dateTime('ar_EG', moment);
    check(rendered).contains('أغسطس');
    check(rendered).contains('2026');
  });

  test('a currency amount keeps its code and its value', () {
    check(
      const Money(minorUnits: 123450, currency: 'SAR').format('ar_EG'),
    ).contains('1,234.50');
  });

  test('no interface code formats a number or date outside this helper', () {
    // The rule is only as good as its coverage: a new `NumberFormat` anywhere
    // in `lib/` is a surface that silently opts out of Latin digits, and it
    // would pass every other test in this suite.
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('latin_digits.dart')) continue;
      final source = entity.readAsStringSync();
      if (source.contains('NumberFormat') || source.contains('DateFormat')) {
        offenders.add(entity.path);
      }
    }
    check(
      because:
          'these format outside LatinDigits, so their digits follow the '
          'locale instead of the product decision',
      offenders,
    ).isEmpty();
  });
}
