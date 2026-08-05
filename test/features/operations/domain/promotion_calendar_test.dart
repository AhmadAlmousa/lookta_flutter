import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/operations/domain/promotion_calendar.dart';

const _couponId = '3f1c8a92-6d40-4b7e-9a15-0c2e7b4d8f36';
const _campaignId = 'b47e2d05-91af-4c63-8e70-52d1a6f39c48';
const _productId = 'd90a5f31-27bc-4e18-9f64-8a3b0c7e5d29';

/// The instant every band in this file is measured against.
final _now = DateTime.utc(2026, 8, 5, 12);

/// A payload carrying every key `promotion_expiry_calendar.schema.json`
/// requires, with one entry of each kind.
Map<String, Object?> _contractCalendar() => <String, Object?>{
  'generated_at': '2026-08-05T12:00:00+00:00',
  'scope': 'administrator',
  'entry_limit': 500,
  'truncated': false,
  'coupon_total': 1,
  'campaign_total': 1,
  'entries': <Object?>[
    <String, Object?>{
      'id': _campaignId,
      'kind': 'campaign',
      'product_id': null,
      'slug': 'ramadan-lanterns',
      'product_title': null,
      'title': 'Ramadan lanterns',
      'code': null,
      'starts_at': '2026-08-01T09:00:00+00:00',
      'ends_at': '2026-08-09T09:00:00+00:00',
      'country_code': null,
      'currency_code': null,
    },
    <String, Object?>{
      'id': _couponId,
      'kind': 'coupon',
      'product_id': _productId,
      'slug': 'wireless-headset',
      'product_title': 'سماعة لاسلكية',
      'title': 'A 10% coupon',
      'code': 'SAVE10',
      'starts_at': '2026-08-01T09:00:00+00:00',
      'ends_at': '2026-08-20T09:00:00+00:00',
      'country_code': 'SA',
      'currency_code': 'USD',
    },
  ],
};

PromotionEntry _entry({String kind = 'campaign', DateTime? endsAt}) {
  return PromotionEntry.fromRow(<String, Object?>{
    'id': _campaignId,
    'kind': kind,
    'title': 'Anything',
    'ends_at': endsAt?.toIso8601String(),
  });
}

void main() {
  group('promotion calendar parsing', () {
    test('a payload shaped exactly like the contract parses whole', () {
      final calendar = PromotionCalendar.fromJson(_contractCalendar());

      check(calendar.scope).equals(CalendarScope.administrator);
      check(calendar.couponTotal).equals(1);
      check(calendar.campaignTotal).equals(1);
      check(calendar.entryLimit).equals(500);
      check(calendar.truncated).isFalse();
      check(calendar.entries).length.equals(2);
    });

    test('a coupon keeps its code, market, and currency', () {
      final calendar = PromotionCalendar.fromJson(_contractCalendar());
      final coupon = calendar.entries.last;

      check(coupon.kind).equals(PromotionKind.coupon);
      check(coupon.code).equals('SAVE10');
      check(coupon.countryCode).equals('SA');
      check(coupon.currencyCode).equals('USD');
      check(coupon.productId).equals(_productId);
    });

    test('a campaign carries no market, currency, code, or product', () {
      final calendar = PromotionCalendar.fromJson(_contractCalendar());
      final campaign = calendar.entries.first;

      // Absent because `product_campaigns` records none of them, which is a
      // different thing from a zero and must not be rendered as one.
      check(campaign.countryCode).isNull();
      check(campaign.currencyCode).isNull();
      check(campaign.code).isNull();
      check(campaign.productId).isNull();
    });

    test('a coupon falls back to its slug when the product title is gone', () {
      final coupon = PromotionEntry.fromRow(<String, Object?>{
        'id': _couponId,
        'kind': 'coupon',
        'title': 'A 10% coupon',
        'slug': 'wireless-headset',
        'product_title': null,
      });

      check(coupon.subtitle).equals('wireless-headset');
    });

    test('a campaign shows its slug beneath the title', () {
      final calendar = PromotionCalendar.fromJson(_contractCalendar());

      check(calendar.entries.first.subtitle).equals('ramadan-lanterns');
    });

    test('an unrecognized kind is kept rather than dropped', () {
      // A third source added server-side still describes a real expiry, so
      // the row renders plainly instead of vanishing from the timeline.
      final entry = _entry(kind: 'flash_sale');

      check(entry.kind).equals(PromotionKind.unknown);
    });

    test('an unusable payload yields an empty calendar, not an exception', () {
      check(PromotionCalendar.fromJson(null).isEmpty).isTrue();
      check(PromotionCalendar.fromJson('nonsense').entries).isEmpty();
      check(
        PromotionCalendar.fromJson(<String, Object?>{
          'entries': 'not a list',
        }).entries,
      ).isEmpty();
    });

    test('an empty calendar reports that no coupon has ever been cached', () {
      final calendar = PromotionCalendar.fromJson(<String, Object?>{
        'scope': 'own',
        'coupon_total': 0,
        'campaign_total': 0,
        'entries': <Object?>[],
      });

      check(calendar.hasNoCoupons).isTrue();
      check(calendar.isEmpty).isTrue();
    });

    test('a campaign-only calendar still reports the coupon absence', () {
      final calendar = PromotionCalendar.fromJson(<String, Object?>{
        'scope': 'own',
        'coupon_total': 0,
        'campaign_total': 1,
        'entries': <Object?>[
          <String, Object?>{
            'id': _campaignId,
            'kind': 'campaign',
            'title': 'A',
          },
        ],
      });

      // The screen is not empty, so the reason coupons are missing has to be
      // stated beside the campaigns rather than only on an empty state.
      check(calendar.isEmpty).isFalse();
      check(calendar.hasNoCoupons).isTrue();
    });
  });

  group('countdown banding', () {
    test('a window that already closed is expired', () {
      final entry = _entry(endsAt: _now.subtract(const Duration(minutes: 1)));

      check(entry.band(_now)).equals(ExpiryBand.expired);
    });

    test('a window closing exactly now is expired, not urgent', () {
      final entry = _entry(endsAt: _now);

      check(entry.band(_now)).equals(ExpiryBand.expired);
    });

    test('seven days remaining is still urgent', () {
      final entry = _entry(endsAt: _now.add(const Duration(days: 7)));

      check(entry.daysRemaining(_now)).equals(7);
      check(entry.band(_now)).equals(ExpiryBand.soon);
    });

    test('just over seven days is no longer urgent', () {
      final entry = _entry(
        endsAt: _now.add(const Duration(days: 7, minutes: 1)),
      );

      check(entry.daysRemaining(_now)).equals(8);
      check(entry.band(_now)).equals(ExpiryBand.later);
    });

    test('a part day rounds up so an open window never reads zero', () {
      // Eleven hours left is one day, not none: a countdown that reached
      // zero while the offer was still live would be read as expired.
      final entry = _entry(endsAt: _now.add(const Duration(hours: 11)));

      check(entry.daysRemaining(_now)).equals(1);
      check(entry.band(_now)).equals(ExpiryBand.soon);
    });

    test('an entry with no end date has no countdown at all', () {
      final entry = _entry();

      check(entry.endsAt).isNull();
      check(entry.daysRemaining(_now)).isNull();
      check(entry.band(_now)).equals(ExpiryBand.undated);
    });
  });

  group('filtering', () {
    PromotionCalendar calendarWith(List<PromotionEntry> entries) {
      return PromotionCalendar(
        generatedAt: _now,
        scope: CalendarScope.administrator,
        couponTotal: 0,
        campaignTotal: entries.length,
        entryLimit: 500,
        truncated: false,
        entries: entries,
      );
    }

    final expired = _entry(endsAt: _now.subtract(const Duration(days: 2)));
    final soon = _entry(endsAt: _now.add(const Duration(days: 3)));
    final later = _entry(endsAt: _now.add(const Duration(days: 30)));
    final undated = _entry();

    test('upcoming keeps everything that has not closed', () {
      final calendar = calendarWith([expired, soon, later, undated]);

      final visible = calendar.visible(PromotionFilter.upcoming, _now);

      check(visible).length.equals(3);
      check(visible.contains(expired)).isFalse();
    });

    test('upcoming keeps an undated entry, which never expires', () {
      final calendar = calendarWith([undated]);

      // Hiding an open-ended window from the default view would be the
      // surprising behaviour, not the safe one.
      check(calendar.visible(PromotionFilter.upcoming, _now)).length.equals(1);
    });

    test('expired keeps only closed windows', () {
      final calendar = calendarWith([expired, soon, later, undated]);

      final visible = calendar.visible(PromotionFilter.expired, _now);

      check(visible).length.equals(1);
      check(visible.single).equals(expired);
    });

    test('all keeps every entry in the order the server sent them', () {
      final calendar = calendarWith([expired, soon, later, undated]);

      check(
        calendar.visible(PromotionFilter.all, _now),
      ).deepEquals([expired, soon, later, undated]);
    });

    test('the three filters partition the calendar exactly', () {
      final calendar = calendarWith([expired, soon, later, undated]);

      final upcoming = calendar.visible(PromotionFilter.upcoming, _now).length;
      final closed = calendar.visible(PromotionFilter.expired, _now).length;

      check(
        upcoming + closed,
      ).equals(calendar.visible(PromotionFilter.all, _now).length);
    });
  });
}
