import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/product_analytics.dart';
import 'package:lookta/features/admin/domain/shop_analytics.dart';

Map<String, Object?> _commission() => <String, Object?>{
  'available': false,
  'reason': 'not_stored',
  'rates': const <Object?>[
    {'name': 'commission_rate', 'value': null, 'reason': 'not_stored'},
    {
      'name': 'relevant_market_commission_rate',
      'value': null,
      'reason': 'not_stored',
    },
    {
      'name': 'hot_product_commission_rate',
      'value': null,
      'reason': 'not_stored',
    },
  ],
};

Map<String, Object?> _shop({
  String name = 'Luxus Store',
  Object? orders30d,
  String? demandReason,
  Object? feedback,
  String? feedbackReason,
}) => <String, Object?>{
  'shop_name': name,
  'product_count': 3,
  'approved_count': 2,
  'added_in_window': 1,
  'drift_count': 0,
  'orders_30d': orders30d,
  'products_with_orders': orders30d == null ? 0 : 3,
  'demand_reason': demandReason,
  'feedback_percent': feedback,
  'feedback_reason': feedbackReason,
  'lowest_price': const <Object?>[
    {'currency_code': 'USD', 'amount': '6.92'},
  ],
  'highest_price': const <Object?>[
    {'currency_code': 'USD', 'amount': '35.83'},
  ],
  'catalogue_value': const <Object?>[
    {'currency_code': 'USD', 'amount': '62.05'},
  ],
};

ShopAnalytics _analytics({
  List<Map<String, Object?>> shops = const [],
  int withoutShop = 0,
}) => ShopAnalytics.fromJson(<String, Object?>{
  'window_days': 30,
  'since': '2026-07-06T00:00:00Z',
  'shop_count': shops.length,
  'truncated': false,
  'products_without_shop': withoutShop,
  'commission': _commission(),
  'shops': shops,
});

void main() {
  group('ShopCommission', () {
    test('carries all three rates as named absences, never as zero', () {
      final analytics = _analytics(shops: [_shop()]);

      check(analytics.commission.available).isFalse();
      check(analytics.commission.gap).equals(AnalyticsGap.notStored);
      check(analytics.commission.rates.map((r) => r.name).toList()).deepEquals([
        CommissionRateName.standard,
        CommissionRateName.relevantMarket,
        CommissionRateName.hotProduct,
      ]);
      // The whole point of the screen: three rates that are null with a
      // reason. A zero would tell an operator the shop pays nothing.
      for (final rate in analytics.commission.rates) {
        check(rate.value).isNull();
        check(rate.gap).equals(AnalyticsGap.notStored);
      }
    });

    test('an unknown rate name is kept rather than dropped', () {
      final analytics = ShopAnalytics.fromJson(<String, Object?>{
        'window_days': 30,
        'since': '2026-07-06T00:00:00Z',
        'shop_count': 0,
        'truncated': false,
        'products_without_shop': 0,
        'commission': <String, Object?>{
          'available': false,
          'reason': 'not_stored',
          'rates': const <Object?>[
            {'name': 'a_fourth_rate', 'value': null, 'reason': 'not_stored'},
          ],
        },
        'shops': const <Object?>[],
      });

      // A widened server contract must not silently lose a row here.
      check(
        analytics.commission.rates.single.name,
      ).equals(CommissionRateName.unknown);
    });
  });

  group('ShopRow', () {
    test('a shop measured at zero orders differs from one never measured', () {
      final measured = _analytics(shops: [_shop(orders30d: 0)]).shops.single;
      final unmeasured = _analytics(
        shops: [_shop(orders30d: null, demandReason: 'no_order_readings')],
      ).shops.single;

      // Zero is a measurement and reads as one; null is the absence of one,
      // and the reason code says which absence it is.
      check(measured.orders30d).equals(0);
      check(measured.hasDemand).isTrue();
      check(measured.demandGap).isNull();

      check(unmeasured.orders30d).isNull();
      check(unmeasured.hasDemand).isFalse();
      check(unmeasured.demandGap).equals(AnalyticsGap.noOrderReadings);
    });

    test('keeps money as the string the server sent, per currency', () {
      final shop = _analytics(shops: [_shop(orders30d: 42)]).shops.single;

      check(shop.lowestPrice.single.amount).equals('6.92');
      check(shop.highestPrice.single.amount).equals('35.83');
      check(shop.catalogueValue.single.amount).equals('62.05');
      check(shop.catalogueValue.single.currencyCode).equals('USD');
    });

    test('an absent feedback average keeps its reason', () {
      final shop = _analytics(
        shops: [_shop(feedback: null, feedbackReason: 'no_observations')],
      ).shops.single;

      check(shop.feedbackPercent).isNull();
      check(shop.feedbackGap).equals(AnalyticsGap.noObservations);
    });
  });

  group('ShopAnalytics', () {
    test('counts the products no shop was ever named for', () {
      final analytics = _analytics(shops: [_shop()], withoutShop: 4);

      // Counted, not grouped: they cannot join a shop's figures without
      // inventing a shop, and hiding them would disagree with the catalogue.
      check(analytics.productsWithoutShop).equals(4);
      check(analytics.shops.length).equals(1);
    });

    test('an empty catalogue reports no shops', () {
      check(_analytics().isEmpty).isTrue();
    });
  });
}
