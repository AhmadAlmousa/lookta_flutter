import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/product_analytics.dart';

Map<String, Object?> _summary({
  bool growthAvailable = false,
  String? growthReason = 'no_observations',
  bool attributionAvailable = false,
}) => <String, Object?>{
  'tracked_products': 12,
  'orders_30d': 340,
  'products_with_orders': 9,
  'attributed_orders': 0,
  'attributed_units': 0,
  'attribution_available': attributionAvailable,
  'attributed_gmv': const <Object?>[],
  'estimated_value': const <Object?>[
    {'currency_code': 'USD', 'amount': '1234.50'},
  ],
  'latest_observed_at': null,
  'observation_count': 0,
  'growth_available': growthAvailable,
  'growth_unavailable_reason': growthReason,
};

Map<String, Object?> _row({
  String id = '00000000-0000-4000-8000-000000000001',
  Object? growthPercent,
  String? growthReason,
  List<Object?> price = const [],
}) => <String, Object?>{
  'id': id,
  'slug': 'wireless-headset',
  'title': 'Wireless headset',
  'status': 'approved',
  'category_id': null,
  'category_name': 'Audio',
  'parent_category_id': null,
  'parent_category_name': 'Electronics',
  'hero_image_url': null,
  'source_shop_name': 'Sound Store',
  'orders_30d': 42,
  'growth_percent': growthPercent,
  'growth_reason': growthReason,
  'observations': 0,
  'last_observed_at': null,
  'price': price,
  'estimated_value': const <Object?>[],
  'top_ship_to_country': null,
};

void main() {
  group('AnalyticsGap', () {
    test('every reason code the deployed functions emit is understood', () {
      // Read off the live project after wave 7 was deployed, not invented
      // here. A code that falls through to `unknown` renders the generic
      // "Not measured" instead of the sentence that names the absence, which
      // is the whole value of the reason travelling with the null.
      const emitted = <String>[
        // admin_analytics_products.growth_reason
        'no_observations',
        'insufficient_history',
        'single_observation',
        'no_baseline',
        'no_order_readings',
        'zero_baseline',
        // opportunity_leaderboard component reasons
        'needs_two_observations',
        'no_commission_source',
        'no_order_reading',
        'no_demand_ceiling',
        'no_clicks',
        'no_market_snapshot',
        // shop_analytics
        'not_stored',
      ];

      for (final code in emitted) {
        check(
            because: '$code must map to a named gap, not unknown',
            AnalyticsGap.fromCode(code),
          )
          ..isNotNull()
          ..not((gap) => gap.equals(AnalyticsGap.unknown));
      }
    });

    test('a measured figure has no reason, and an unseen code is unknown', () {
      check(AnalyticsGap.fromCode(null)).isNull();
      check(
        AnalyticsGap.fromCode('a_code_from_a_later_server'),
      ).equals(AnalyticsGap.unknown);
    });
  });

  group('ProductAnalytics', () {
    test('keeps an unmeasured growth null and keeps its reason beside it', () {
      final analytics = ProductAnalytics.fromJson(<String, Object?>{
        'window_days': 30,
        'since': '2026-07-06T00:00:00Z',
        'growth_period': 'month',
        'sort': 'orders_30d',
        'total': 1,
        'summary': _summary(),
        'items': [_row(growthReason: 'no_observations')],
      });

      final row = analytics.items.single;
      // The distinction the whole screen rests on: a null with a reason is
      // "nobody measured", and a zero would claim somebody did.
      check(row.growthPercent).isNull();
      check(row.hasGrowth).isFalse();
      check(row.growthGap).equals(AnalyticsGap.noObservations);
      check(analytics.summary.growthAvailable).isFalse();
      check(analytics.summary.growthGap).equals(AnalyticsGap.noObservations);
    });

    test('reads a measured growth as a number with no reason', () {
      final analytics = ProductAnalytics.fromJson(<String, Object?>{
        'window_days': 30,
        'since': '2026-07-06T00:00:00Z',
        'growth_period': 'week',
        'sort': 'growth',
        'total': 1,
        'summary': _summary(growthAvailable: true, growthReason: null),
        'items': [_row(growthPercent: 12.5)],
      });

      check(analytics.items.single.growthPercent).equals(12.5);
      check(analytics.items.single.growthGap).isNull();
      check(analytics.growthPeriod).equals(GrowthPeriod.week);
      check(analytics.sort).equals(ProductAnalyticsSort.growth);
    });

    test('keeps money as the string the server sent', () {
      final analytics = ProductAnalytics.fromJson(<String, Object?>{
        'window_days': 30,
        'since': '2026-07-06T00:00:00Z',
        'growth_period': 'month',
        'sort': 'orders_30d',
        'total': 1,
        'summary': _summary(),
        'items': [
          _row(
            price: const [
              {'currency_code': 'USD', 'amount': '19.90'},
            ],
          ),
        ],
      });

      // A trailing zero survives only as text; parsing to a double would
      // render this as 19.9 and lose the cent the column stores.
      check(analytics.items.single.price.single.amount).equals('19.90');
      check(analytics.summary.estimatedValue.single.amount).equals('1234.50');
    });

    test('falls back to the server defaults for an unknown sort or period', () {
      final analytics = ProductAnalytics.fromJson(<String, Object?>{
        'window_days': 30,
        'since': '2026-07-06T00:00:00Z',
        'growth_period': 'fortnight',
        'sort': 'whatever',
        'total': 0,
        'summary': _summary(),
        'items': const <Object?>[],
      });

      check(analytics.growthPeriod).equals(GrowthPeriod.month);
      check(analytics.sort).equals(ProductAnalyticsSort.orders30d);
      check(analytics.isEmpty).isTrue();
    });
  });

  group('OpportunityLeaderboard', () {
    test('keeps every component, measured or not, in a fixed order', () {
      final leaderboard = OpportunityLeaderboard.fromJson(<String, Object?>{
        'country_code': 'SA',
        'currency_code': 'SAR',
        'total_components': 6,
        'items': [
          <String, Object?>{
            'id': '00000000-0000-4000-8000-000000000001',
            'slug': 'wireless-headset',
            'title': 'Wireless headset',
            'status': 'approved',
            'hero_image_url': null,
            'score': 40.0,
            'measured_components': 2,
            'orders_30d': 42,
            'clicks': null,
            'orders': null,
            'observations': 0,
            'last_observed_at': null,
            'market_observed_at': null,
            'is_available': true,
            'delivery_min_days': null,
            'delivery_max_days': null,
            'commission_percent': null,
            'price': const <Object?>[],
            'shipping': const <Object?>[],
            'components': const <Object?>[
              {'name': 'demand', 'value': 80.0, 'reason': null},
              {'name': 'momentum', 'value': null, 'reason': 'no_observations'},
              {
                'name': 'monetization',
                'value': null,
                'reason': 'no_commission_source',
              },
              {'name': 'conversion', 'value': null, 'reason': 'no_clicks'},
              {'name': 'market_fit', 'value': 100.0, 'reason': null},
              {'name': 'stability', 'value': null, 'reason': 'no_observations'},
            ],
          },
        ],
      });

      final row = leaderboard.items.single;
      check(row.components.map((c) => c.name).toList()).deepEquals([
        ScoreComponentName.demand,
        ScoreComponentName.momentum,
        ScoreComponentName.monetization,
        ScoreComponentName.conversion,
        ScoreComponentName.marketFit,
        ScoreComponentName.stability,
      ]);
      // Two of six: the score is real, but it is not a score out of six, and
      // the screen has to be able to say so.
      check(row.measuredComponents).equals(2);
      check(row.isFullyMeasured).isFalse();
      // Commission has no source in this database at all, which is a
      // different absence from one a job will eventually fill.
      check(row.commissionPercent).isNull();
      check(row.components[2].gap).equals(AnalyticsGap.noCommissionSource);
      check(row.components[1].gap).equals(AnalyticsGap.noObservations);
    });
  });

  group('ProductConfidence', () {
    test('an unwatched product is none and stale rather than a low score', () {
      final confidence = ProductConfidence.fromJson(<String, Object?>{
        'product_id': '00000000-0000-4000-8000-000000000001',
        'snapshot_count': 0,
        'history_days': 0,
        'first_observed_at': null,
        'last_observed_at': null,
        'score': 0,
        'level': 'none',
        'stale': true,
      });

      check(confidence.level).equals(ConfidenceLevel.none);
      check(confidence.isStale).isTrue();
      check(confidence.snapshotCount).equals(0);
    });
  });

  group('ProductHistory', () {
    test('an empty history keeps its product and reports no points', () {
      final history = ProductHistory.fromJson(<String, Object?>{
        'window_days': 30,
        'product': <String, Object?>{
          'id': '00000000-0000-4000-8000-000000000001',
          'slug': 'wireless-headset',
          'title': 'Wireless headset',
          'status': 'approved',
          'category_name': 'Audio',
          'parent_category_name': 'Electronics',
          'source_shop_name': 'Sound Store',
          'hero_image_url': null,
          'orders_30d': 42,
          'price': const <Object?>[
            {'currency_code': 'USD', 'amount': '19.90'},
          ],
          'lowest_price': const <Object?>[],
          'highest_price': const <Object?>[],
          'latest_observed_orders_30d': null,
        },
        'points': const <Object?>[],
      });

      check(history.isEmpty).isTrue();
      check(history.product.title).equals('Wireless headset');
      // Absent rather than equal to the current price: a low that is really
      // today's price would read as a fact about the price history.
      check(history.product.lowestPrice).isEmpty();
      check(history.product.highestPrice).isEmpty();
    });
  });
}
