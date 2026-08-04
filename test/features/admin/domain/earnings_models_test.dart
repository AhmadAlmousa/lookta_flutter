import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/earnings_models.dart';

Map<String, Object?> _amount(String code, String value) => <String, Object?>{
  'currency_code': code,
  'amount': value,
};

Map<String, Object?> _earnings() => <String, Object?>{
  'window_days': 365,
  'since': '2025-08-06T00:00:00Z',
  'totals': <String, Object?>{
    'orders': 4,
    'settled_orders': 1,
    'invalid_orders': 1,
    'paid_amount': <Object?>[
      _amount('USD', '120.00'),
      _amount('SAR', '300.50'),
    ],
    'estimated_commission': <Object?>[_amount('USD', '12.30')],
    'settled_commission': <Object?>[_amount('SAR', '30.00')],
  },
  'monthly': <Object?>[
    <String, Object?>{
      'month': '2026-08',
      'orders': 3,
      'commission': <Object?>[_amount('USD', '12.30')],
    },
  ],
  'top_products': <Object?>[
    <String, Object?>{
      'id': 'product-1',
      'name': 'مصباح نحاسي',
      'orders': 3,
      'commission': <Object?>[_amount('USD', '12.30')],
    },
  ],
  'top_curators': <Object?>[
    <String, Object?>{
      'id': 'curator-1',
      'name': 'Nadia',
      'orders': 3,
      'commission': <Object?>[_amount('USD', '12.30')],
    },
  ],
};

void main() {
  group('AffiliateEarnings', () {
    test('reads totals, months, and both ranked lists', () {
      final earnings = AffiliateEarnings.fromJson(_earnings());

      check(earnings.windowDays).equals(365);
      check(earnings.isEmpty).isFalse();
      check(earnings.totals.orders).equals(4);
      check(earnings.totals.settledOrders).equals(1);
      check(earnings.totals.invalidOrders).equals(1);
      check(earnings.monthly).length.equals(1);
      check(earnings.monthly.first.month).equals('2026-08');
      check(earnings.topProducts.first.name).equals('مصباح نحاسي');
      check(earnings.topCurators.first.orders).equals(3);
    });

    test('an empty response is empty rather than an exception', () {
      final earnings = AffiliateEarnings.fromJson(null);

      check(earnings.isEmpty).isTrue();
      check(earnings.windowDays).equals(365);
      check(earnings.totals.orders).equals(0);
      check(earnings.totals.paidAmount).isEmpty();
      check(earnings.monthly).isEmpty();
      check(earnings.topProducts).isEmpty();
      check(earnings.topCurators).isEmpty();
    });

    test('an unknown server key is ignored, not fatal', () {
      final earnings = AffiliateEarnings.fromJson(<String, Object?>{
        ..._earnings(),
        'refunded_orders': 7,
        'totals': <String, Object?>{
          'orders': 2,
          'chargebacks': <Object?>[_amount('USD', '1.00')],
        },
      });

      check(earnings.totals.orders).equals(2);
      check(earnings.totals.settledOrders).equals(0);
    });

    test('a missing money field reads as no amount, not as zero money', () {
      final earnings = AffiliateEarnings.fromJson(<String, Object?>{
        'totals': <String, Object?>{'orders': 2},
      });

      check(earnings.totals.paidAmount).isEmpty();
      check(earnings.totals.estimatedCommission).isEmpty();
      check(earnings.totals.settledCommission).isEmpty();
      check(earnings.isEmpty).isFalse();
    });

    test('a month with no commission keeps its order count', () {
      final earnings = AffiliateEarnings.fromJson(<String, Object?>{
        'totals': <String, Object?>{'orders': 1},
        'monthly': <Object?>[
          <String, Object?>{'month': '2026-08', 'orders': 1},
        ],
      });

      check(earnings.monthly.first.orders).equals(1);
      check(earnings.monthly.first.commission).isEmpty();
    });

    test('a ranked row with no name keeps its identifier', () {
      final earnings = AffiliateEarnings.fromJson(<String, Object?>{
        'totals': <String, Object?>{'orders': 1},
        'top_products': <Object?>[
          <String, Object?>{'id': 'product-9', 'orders': 1},
        ],
      });

      check(earnings.topProducts.first.id).equals('product-9');
      check(earnings.topProducts.first.name).isEmpty();
    });
  });

  group('CurrencyAmount', () {
    test('a money string is never converted to a double', () {
      final earnings = AffiliateEarnings.fromJson(<String, Object?>{
        'totals': <String, Object?>{
          'orders': 1,
          // Both of these change if anything parses them: a double renders
          // "12.30" as 12.3 and cannot hold the last digit of the second.
          'paid_amount': <Object?>[
            _amount('USD', '12.30'),
            _amount('SAR', '9007199254740993.99'),
          ],
        },
      });
      final amounts = earnings.totals.paidAmount;

      check(
        amounts.map((amount) => amount.amount),
      ).deepEquals(<Object?>['12.30', '9007199254740993.99']);
      check(amounts.first.amount).isA<String>();
    });

    test('each currency stays its own figure and is never summed', () {
      final earnings = AffiliateEarnings.fromJson(<String, Object?>{
        'totals': <String, Object?>{
          'orders': 2,
          'estimated_commission': <Object?>[
            _amount('USD', '10.00'),
            _amount('SAR', '40.00'),
          ],
        },
      });

      check(earnings.totals.estimatedCommission).deepEquals(<Object?>[
        const CurrencyAmount(currencyCode: 'USD', amount: '10.00'),
        const CurrencyAmount(currencyCode: 'SAR', amount: '40.00'),
      ]);
    });

    test('a row with no currency code keeps its amount', () {
      final amount = CurrencyAmount.fromRow(<String, Object?>{
        'amount': '5.00',
      });

      check(amount.currencyCode).isEmpty();
      check(amount.amount).equals('5.00');
    });
  });

  group('AffiliateFunnel', () {
    test('reads every stage of the funnel', () {
      final funnel = AffiliateFunnel.fromJson(<String, Object?>{
        'window_days': 90,
        'impressions': 40,
        'affiliate_clicks': 8,
        'click_through_rate': 0.2,
        'orders': 3,
        'attributed_orders': 2,
        'attribution_available': true,
        'attributed_commission': <Object?>[_amount('USD', '4.00')],
        'settled_orders': 1,
        'invalid_orders': 1,
        'estimated_paid_commission': <Object?>[_amount('USD', '12.30')],
        'estimated_finished_commission': <Object?>[_amount('SAR', '30.00')],
      });

      check(funnel.windowDays).equals(90);
      check(funnel.impressions).equals(40);
      check(funnel.affiliateClicks).equals(8);
      check(funnel.clickThroughRate).equals(0.2);
      check(funnel.attributionAvailable).isTrue();
      check(funnel.attributedCommission.first.amount).equals('4.00');
      check(
        funnel.estimatedFinishedCommission.first.currencyCode,
      ).equals('SAR');
      check(funnel.isEmpty).isFalse();
    });

    test('attribution is unavailable unless the server says otherwise', () {
      final funnel = AffiliateFunnel.fromJson(<String, Object?>{
        'impressions': 40,
        'attributed_orders': 0,
      });

      check(funnel.attributionAvailable).isFalse();
      check(funnel.attributedOrders).equals(0);
      check(funnel.attributedCommission).isEmpty();
    });

    test('no impressions leaves the rate unmeasured rather than zero', () {
      final funnel = AffiliateFunnel.fromJson(const <String, Object?>{});

      check(funnel.clickThroughRate).isNull();
      check(funnel.isEmpty).isTrue();
    });
  });
}
