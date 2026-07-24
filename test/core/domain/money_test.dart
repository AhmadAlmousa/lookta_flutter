import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/money.dart';

void main() {
  group('Money', () {
    test('formats integer minor units without binary rounding drift', () {
      const money = Money(minorUnits: 18905, currency: 'SAR');

      check(money.format('en')).contains('189.05');
      check(money.format('ar')).isNotEmpty();
    });
  });
}
