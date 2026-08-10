import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/domain/market_context.dart';
import 'package:lookta/features/catalog/domain/product_detail.dart';

const _productId = '10000000-0000-4000-8000-000000000001';
const _mediaOne = '11000000-0000-4000-8000-000000000001';
const _mediaTwo = '11000000-0000-4000-8000-000000000002';

Map<String, Object?> _payload({
  List<Object?>? media,
  List<Object?>? variants,
  Object? price = 189.0,
}) => <String, Object?>{
  'id': _productId,
  'slug': 'mushroom-table-lamp',
  'title': 'The quiet mushroom lamp',
  'description': 'Warm light for an uncluttered corner.',
  'editorial_reason': 'It reads as furniture, not gadgetry.',
  'price_amount': price,
  'price_currency': 'SAR',
  'positive_feedback_percent': 96,
  'orders_30d': 428,
  'curator_rating': 4.5,
  'shop_name': 'Quiet Home Store',
  'category': {
    'id': '12000000-0000-4000-8000-000000000001',
    'slug': 'lighting',
    'name': 'Lighting',
  },
  'curator': {
    'id': '13000000-0000-4000-8000-000000000001',
    'display_name': 'Sara',
    'avatar_url': null,
  },
  'media': media ?? const <Object?>[],
  'variants': variants ?? const <Object?>[],
  'specifications': const <Object?>[],
  'tags': const <Object?>[],
  'pros': const <Object?>['Warm colour temperature'],
  'cons': const <Object?>[],
  'use_cases': const <Object?>[],
};

void main() {
  _priceRangeTests();
  group('ProductDetail', () {
    test('parses the localized detail payload', () {
      final product = ProductDetail.fromJson(_payload());

      check(product.slug).equals('mushroom-table-lamp');
      check(product.price?.minorUnits).equals(18900);
      check(product.price?.currency).equals('SAR');
      check(product.curatorRating?.value).equals(4.5);
      check(product.shopName).equals('Quiet Home Store');
      check(product.cons).isEmpty();
    });

    test('rejects a payload missing a required field', () {
      final payload = _payload()..remove('category');

      check(() => ProductDetail.fromJson(payload)).throws<FormatException>();
    });

    test('keeps the product when its curator is not publicly readable', () {
      final payload = _payload()..['curator'] = null;

      final product = ProductDetail.fromJson(payload);

      check(product.curator).isNull();
      check(product.title).isNotEmpty();
    });

    test('rejects a curator rating outside the zero-to-five scale', () {
      final payload = _payload()..['curator_rating'] = 92;

      check(() => ProductDetail.fromJson(payload)).throws<FormatException>();
    });

    test('puts the explicit hero first without dropping the others', () {
      final product = ProductDetail.fromJson(
        _payload(
          media: [
            {
              'id': _mediaOne,
              'type': 'image',
              'url': 'https://example.test/second.jpg',
              'is_hero': false,
            },
            {
              'id': _mediaTwo,
              'type': 'image',
              'url': 'https://example.test/hero.jpg',
              'is_hero': true,
            },
          ],
        ),
      );

      check(
        product.gallery.map((item) => item.id),
      ).deepEquals([_mediaTwo, _mediaOne]);
    });

    test('omits media it cannot present rather than rendering a blank', () {
      final product = ProductDetail.fromJson(
        _payload(
          media: [
            {'id': _mediaOne, 'type': 'model3d', 'url': 'https://x.test/a'},
            {'id': _mediaTwo, 'type': 'image', 'url': null},
          ],
        ),
      );

      check(product.gallery).isEmpty();
      check(product.media).length.equals(2);
    });
  });

  group('LiveMarket', () {
    LiveMarket market({Object? price, Object? snapshot}) =>
        LiveMarket.fromJson(<String, Object?>{
          'country_code': 'SA',
          'currency_code': 'SAR',
          'is_available': true,
          'observed_at': '2026-07-26T10:00:00.000Z',
          'price_amount': price,
          'snapshot_price_amount': snapshot,
          'shipping_amount': 0,
        });

    test('treats a zero shipping quote as free shipping', () {
      check(market().hasFreeShipping).isTrue();
    });

    test('reports a price drop only past the five percent threshold', () {
      // A one percent movement is noise, not news.
      check(
        market(price: 99.0, snapshot: 100.0).hasMeaningfulPriceDrop,
      ).isFalse();
      check(
        market(price: 94.0, snapshot: 100.0).hasMeaningfulPriceDrop,
      ).isTrue();
    });

    test('claims no price drop when either side is unknown', () {
      check(market(price: 94.0).hasMeaningfulPriceDrop).isFalse();
      check(market(snapshot: 100.0).hasMeaningfulPriceDrop).isFalse();
    });

    test('badges a card only when there is something to promise', () {
      LiveMarket observation({
        Object? shipping,
        Object? deliveryMinDays,
        bool available = true,
      }) => LiveMarket.fromJson(<String, Object?>{
        'country_code': 'SA',
        'currency_code': 'SAR',
        'is_available': available,
        'observed_at': '2026-07-26T10:00:00.000Z',
        'shipping_amount': shipping,
        'delivery_min_days': deliveryMinDays,
      });

      check(observation(shipping: 0).hasMarketBadge).isTrue();
      check(observation(deliveryMinDays: 7).hasMarketBadge).isTrue();
      // Nothing observed but the observation itself.
      check(observation().hasMarketBadge).isFalse();
      // An item that does not ship here has no delivery to promise.
      check(
        observation(
          shipping: 0,
          deliveryMinDays: 7,
          available: false,
        ).hasMarketBadge,
      ).isFalse();
    });
  });

  group('PromotionResult', () {
    test('separates an unsupported country from having no offers', () {
      final unsupported = PromotionResult.fromJson(<String, Object?>{
        'offers': const <Object?>[],
        'is_supported_country': false,
      });
      final supported = PromotionResult.fromJson(<String, Object?>{
        'offers': const <Object?>[],
        'is_supported_country': true,
      });

      check(unsupported.isSupportedCountry).isFalse();
      check(supported.isSupportedCountry).isTrue();
    });
  });
}

/// A product with options priced apart does not have one price.
///
/// The bounds are published by the server rather than derived here so the app
/// and the web catalogue cannot disagree about what counts as a range — but
/// the client still refuses a degenerate pair, because a range is only worth
/// rendering where it represents a choice.
void _priceRangeTests() {
  group('price range', () {
    test('differing bounds become a range', () {
      final detail = ProductDetail.fromJson(<String, Object?>{
        ..._payload(),
        'price_low': 194.31,
        'price_high': 309.17,
      });

      check(detail.priceRange).isNotNull();
      check(detail.priceRange!.low.minorUnits).equals(19431);
      check(detail.priceRange!.high.minorUnits).equals(30917);
      // The headline stays the figure the server chose, not either bound.
      check(detail.price!.minorUnits).equals(18900);
    });

    test('equal bounds are not a range', () {
      // The server already withholds these, so this is the client refusing to
      // invent a choice if a future read model ever stops doing so.
      final detail = ProductDetail.fromJson(<String, Object?>{
        ..._payload(),
        'price_low': 75.94,
        'price_high': 75.94,
      });

      check(detail.priceRange).isNull();
    });

    test('an inverted pair is refused rather than rendered backwards', () {
      final detail = ProductDetail.fromJson(<String, Object?>{
        ..._payload(),
        'price_low': 309.17,
        'price_high': 194.31,
      });

      check(detail.priceRange).isNull();
    });

    test('a product without options has no range', () {
      check(ProductDetail.fromJson(_payload()).priceRange).isNull();
    });
  });
}
