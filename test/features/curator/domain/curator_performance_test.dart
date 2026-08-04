import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

const _curatorId = '7c2a9e10-4d5b-4f8a-9b3c-1e6d0a4f2b57';
const _categoryId = 'a41b6f83-9c07-4e2d-8f15-3b7c9d2e6a04';

/// A payload carrying every key `curator_performance.schema.json` requires.
Map<String, Object?> _contractPerformance() => <String, Object?>{
  'window_days': 30,
  'since': '2026-07-05T09:00:00+00:00',
  'curator_id': _curatorId,
  'clicks': 40,
  'attributed_orders': 2,
  'conversion_rate': 0.05,
  'attributed_gmv': <Object?>[
    <String, Object?>{'currency_code': 'SAR', 'amount': '410.25'},
  ],
  'estimated_commission': <Object?>[
    <String, Object?>{'currency_code': 'SAR', 'amount': '20.50'},
  ],
  'settled_commission': <Object?>[],
  'top_categories': <Object?>[
    <String, Object?>{
      'category_id': _categoryId,
      'slug': 'audio',
      'name_ar': 'الصوتيات',
      'clicks': 12,
    },
  ],
};

/// A payload carrying every key `campaign_performance.schema.json` requires.
///
/// The window is named `days` here and `window_days` in the sibling contract,
/// which is the wire's own asymmetry rather than a modelling choice.
Map<String, Object?> _contractCampaign() => <String, Object?>{
  'days': 30,
  'clicks': 14,
  'attributed_orders': 0,
  'attributed_gmv': <Object?>[],
  'estimated_commission': <Object?>[],
  'settled_commission': <Object?>[],
  'conversion_rate': 0,
};

void main() {
  group('curator performance', () {
    test('a payload shaped exactly like the contract parses whole', () {
      // Mirrors curator_performance.schema.json: money as decimal text in
      // per-currency arrays, a rate as a number, and no scalar total.
      final performance = CuratorPerformance.fromJson(_contractPerformance());

      check(performance.windowDays).equals(30);
      check(performance.clicks).equals(40);
      check(performance.attributedOrders).equals(2);
      check(performance.conversionRate).equals(0.05);
      check(performance.attributedGmv.single.amount).equals('410.25');
      check(performance.estimatedCommission.single.currencyCode).equals('SAR');
      check(performance.settledCommission).isEmpty();
      check(performance.topCategories.single.categoryId).equals(_categoryId);
      check(performance.topCategories.single.clicks).equals(12);
    });

    test('an untouched window is empty, and says so rather than zeroing', () {
      final performance = CuratorPerformance.fromJson(<String, Object?>{
        'window_days': 30,
        'clicks': 0,
        'attributed_orders': 0,
        'conversion_rate': null,
        'attributed_gmv': <Object?>[],
        'estimated_commission': <Object?>[],
        'settled_commission': <Object?>[],
        'top_categories': <Object?>[],
      });

      check(performance.isEmpty).isTrue();
      check(performance.hasAttribution).isFalse();
      // A null rate is an absence of traffic, not a failure to convert it.
      check(performance.conversionRate).isNull();
    });

    test('a missing money field reads as no figures, never as zero', () {
      final performance = CuratorPerformance.fromJson(<String, Object?>{
        'clicks': 9,
        'attributed_orders': 0,
      });

      check(performance.clicks).equals(9);
      check(performance.attributedGmv).isEmpty();
      check(performance.estimatedCommission).isEmpty();
      check(performance.settledCommission).isEmpty();
      // Clicks are measured even when nothing has settled, so the window is
      // not empty and the panel has something honest to show.
      check(performance.isEmpty).isFalse();
    });

    test('two currencies stay two figures rather than one sum', () {
      final performance = CuratorPerformance.fromJson(<String, Object?>{
        'clicks': 40,
        'attributed_orders': 3,
        'attributed_gmv': <Object?>[
          <String, Object?>{'currency_code': 'AED', 'amount': '410.25'},
          <String, Object?>{'currency_code': 'SAR', 'amount': '120.50'},
        ],
      });

      check(performance.attributedGmv).length.equals(2);
      check(
        performance.attributedGmv.map((money) => money.currencyCode).toList(),
      ).deepEquals(<String>['AED', 'SAR']);
      check(performance.attributedGmv.first.amount).equals('410.25');
    });

    test('a money amount stays the text the server wrote', () {
      final performance = CuratorPerformance.fromJson(<String, Object?>{
        'settled_commission': <Object?>[
          <String, Object?>{'currency_code': 'SAR', 'amount': '19.90'},
        ],
      });

      // The trailing zero is the proof: a `double` round trip would render
      // this as 19.9 and quietly drop the precision the column stores.
      check(performance.settledCommission.single.amount).equals('19.90');
    });

    test('a number on the wire is refused, never rendered as exact', () {
      // The server casts every amount to text, so this should not happen. If
      // it ever does, the value has already been through a `double` and the
      // cent is gone: showing "19.9" would state a figure that is not the
      // one the column holds, so the read fails where it can be seen.
      check(
        () => CuratorPerformance.fromJson(<String, Object?>{
          'estimated_commission': <Object?>[
            <String, Object?>{'currency_code': 'SAR', 'amount': 19.9},
          ],
        }),
      ).throws<FormatException>();
    });

    test('a rate that is not a number is refused', () {
      check(
        () => CuratorPerformance.fromJson(<String, Object?>{
          'conversion_rate': '0.25',
        }),
      ).throws<FormatException>();
    });

    test('an unreadable response reads as an empty window', () {
      check(CuratorPerformance.fromJson(null).isEmpty).isTrue();
      check(CuratorPerformance.fromJson(<Object?>[]).clicks).equals(0);
      check(CuratorPerformance.fromJson(null).topCategories).isEmpty();
    });

    test('the strongest categories arrive ranked, with their clicks', () {
      final performance = CuratorPerformance.fromJson(<String, Object?>{
        'clicks': 6,
        'top_categories': <Object?>[
          <String, Object?>{
            'category_id': 'c1',
            'slug': 'audio',
            'name_ar': 'الصوتيات',
            'clicks': 4,
          },
        ],
      });

      check(performance.topCategories).length.equals(1);
      check(performance.topCategories.single.name).equals('الصوتيات');
      check(performance.topCategories.single.clicks).equals(4);
    });
  });

  group('campaign performance', () {
    test('a payload shaped exactly like the contract parses whole', () {
      // Mirrors campaign_performance.schema.json, including its `days` key.
      final performance = CampaignPerformance.fromJson(_contractCampaign());

      check(performance.days).equals(30);
      check(performance.clicks).equals(14);
      check(performance.attributedOrders).equals(0);
      check(performance.conversionRate).equals(0);
      check(performance.attributedGmv).isEmpty();
      check(performance.isEmpty).isFalse();
    });

    test('an untouched campaign is empty', () {
      final performance = CampaignPerformance.fromJson(<String, Object?>{
        'days': 30,
        'clicks': 0,
        'attributed_orders': 0,
        'attributed_gmv': <Object?>[],
        'estimated_commission': <Object?>[],
        'settled_commission': <Object?>[],
        'conversion_rate': null,
      });

      check(performance.isEmpty).isTrue();
      check(performance.days).equals(30);
    });

    test('clicks are real while attribution is still empty', () {
      // Today's true state: `affiliate-link` records every click, but
      // `affiliate_orders.attributed_click_id` is null on every row, so no
      // order can be credited back to one yet.
      final performance = CampaignPerformance.fromJson(<String, Object?>{
        'days': 30,
        'clicks': 14,
        'attributed_orders': 0,
        'conversion_rate': 0,
      });

      check(performance.isEmpty).isFalse();
      check(performance.clicks).equals(14);
      check(performance.attributedOrders).equals(0);
      check(performance.estimatedCommission).isEmpty();
    });

    test('two currencies of commission stay two figures', () {
      final performance = CampaignPerformance.fromJson(<String, Object?>{
        'clicks': 30,
        'attributed_orders': 2,
        'estimated_commission': <Object?>[
          <String, Object?>{'currency_code': 'SAR', 'amount': '8.00'},
          <String, Object?>{'currency_code': 'USD', 'amount': '2.13'},
        ],
      });

      check(performance.estimatedCommission).length.equals(2);
      check(performance.estimatedCommission.last.amount).equals('2.13');
    });

    test('an unreadable response reads as an empty window', () {
      check(CampaignPerformance.fromJson(null).isEmpty).isTrue();
      check(CampaignPerformance.fromJson('nonsense').days).equals(30);
    });
  });
}
