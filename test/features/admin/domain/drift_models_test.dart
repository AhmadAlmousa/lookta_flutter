import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/drift_models.dart';

Map<String, Object?> _row({
  Object? diff,
  Object? media,
  String currency = 'SAR',
}) => <String, Object?>{
  'id': 'product-1',
  'slug': 'drifted-lamp',
  'title_ar': 'مصباح',
  'price_currency': currency,
  'ali_change_diff': diff,
  'product_media': media,
};

void main() {
  group('DriftedProduct.fromRow', () {
    test('reads every frozen column the sync recorded', () {
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
            'positive_feedback_percent': <String, Object?>{
              'from': 96.5,
              'to': 94,
            },
            'orders_30d': <String, Object?>{'from': 320, 'to': 410},
            'syncedAt': '2026-08-03T09:00:00Z',
          },
        ),
      );

      check(product.changes).length.equals(3);
      check(
        product.changes.map((change) => change.field),
      ).deepEquals(DriftField.values);
      check(product.syncedAt).isNotNull();
      check(product.priceCurrency).equals('SAR');
    });

    test('keeps a null "from" rather than dropping the field', () {
      // A snapshot column that was never populated still drifted the moment
      // the live listing reported a value, so the row has to survive parsing.
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'orders_30d': <String, Object?>{'from': null, 'to': 410},
          },
        ),
      );

      check(product.changes).length.equals(1);
      check(product.changes.single.from).isNull();
      check(product.changes.single.to).equals(410);
    });

    test('ignores a diff key that names no frozen column', () {
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
            'ali_sale_price': <String, Object?>{'from': 1, 'to': 2},
            'shipping_days': 'not even a diff',
          },
        ),
      );

      check(product.changes).length.equals(1);
      check(product.changes.single.field).equals(DriftField.priceAmount);
    });

    test('parses a diff with no syncedAt', () {
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
          },
        ),
      );

      check(product.syncedAt).isNull();
      check(product.changes).length.equals(1);
    });

    test('tolerates a missing diff entirely', () {
      final product = DriftedProduct.fromRow(_row());

      check(product.changes).isEmpty();
      check(product.syncedAt).isNull();
      check(product.heroUrl).isNull();
    });

    test('reads numeric strings, as PostgREST sends numeric', () {
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'price_amount': <String, Object?>{'from': '129.00', 'to': '99.00'},
          },
        ),
      );

      check(product.changes.single.from).equals(129.0);
      check(product.changes.single.to).equals(99.0);
    });

    test('prefers the hero image over a lower sort order', () {
      final product = DriftedProduct.fromRow(
        _row(
          media: <Object?>[
            <String, Object?>{
              'source_url': 'https://images.test/first.jpg',
              'is_hero': false,
              'sort_order': 0,
            },
            <String, Object?>{
              'source_url': 'https://images.test/hero.jpg',
              'is_hero': true,
              'sort_order': 3,
            },
          ],
        ),
      );

      check(product.heroUrl).equals('https://images.test/hero.jpg');
    });

    test('falls back to the first image when nothing is flagged hero', () {
      final product = DriftedProduct.fromRow(
        _row(
          media: <Object?>[
            <String, Object?>{
              'source_url': 'https://images.test/second.jpg',
              'is_hero': false,
              'sort_order': 2,
            },
            <String, Object?>{
              'source_url': 'https://images.test/first.jpg',
              'is_hero': false,
              'sort_order': 1,
            },
          ],
        ),
      );

      check(product.heroUrl).equals('https://images.test/first.jpg');
    });
  });

  group('DriftChange.isPriceDrop', () {
    DriftChange change(DriftField field, num? from, num? to) =>
        DriftChange(field: field, from: from, to: to);

    test('only a fallen price counts', () {
      check(change(DriftField.priceAmount, 129, 99).isPriceDrop).isTrue();
      check(change(DriftField.priceAmount, 99, 129).isPriceDrop).isFalse();
      check(change(DriftField.priceAmount, 99, 99).isPriceDrop).isFalse();
      check(change(DriftField.priceAmount, null, 99).isPriceDrop).isFalse();
      check(change(DriftField.orders30d, 410, 320).isPriceDrop).isFalse();
    });
  });

  group('the accept patch', () {
    test('writes each live value and clears the flag, and nothing else', () {
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
            'positive_feedback_percent': <String, Object?>{
              'from': 96.5,
              'to': 94,
            },
            'orders_30d': <String, Object?>{'from': 320, 'to': 410},
            'syncedAt': '2026-08-03T09:00:00Z',
          },
        ),
      );

      check(product.acceptPatch).deepEquals(<String, Object?>{
        'price_amount': 99.0,
        'positive_feedback_percent': 94,
        'orders_30d': 410,
        'snapshot_has_drift': false,
        'ali_change_diff': null,
      });
    });

    test('never carries editor_revision', () {
      // The curator's edit-conflict token covers columns the curator writes.
      // None of these are, so moving it here would refuse their next save for
      // a change they did not make.
      final product = DriftedProduct.fromRow(
        _row(
          diff: <String, Object?>{
            'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
          },
        ),
      );

      check(product.acceptPatch.keys).not((keys) {
        keys.contains('editor_revision');
      });
      check(DriftedProduct.dismissPatch.keys).not((keys) {
        keys.contains('editor_revision');
      });
    });

    test('a dismiss clears without copying any value', () {
      check(DriftedProduct.dismissPatch).deepEquals(<String, Object?>{
        'snapshot_has_drift': false,
        'ali_change_diff': null,
      });
    });
  });

  group('AffiliateAlert.fromRow', () {
    Map<String, Object?> alertRow({
      String type = 'price',
      Object? before,
      Object? after,
      bool withProduct = true,
    }) => <String, Object?>{
      'id': 'alert-1',
      'product_id': 'product-1',
      'alert_type': type,
      'before_value': before,
      'after_value': after,
      'observed_at': '2026-08-03T09:00:00Z',
      'acknowledged_at': null,
      'products': withProduct
          ? <String, Object?>{'title_ar': 'مصباح', 'slug': 'drifted-lamp'}
          : null,
    };

    test('resolves each of the four constrained types', () {
      const wire = <String, AffiliateAlertType>{
        'price': AffiliateAlertType.price,
        'commission': AffiliateAlertType.commission,
        'promotion_expiry': AffiliateAlertType.promotionExpiry,
        'availability': AffiliateAlertType.availability,
      };
      for (final entry in wire.entries) {
        check(
          AffiliateAlert.fromRow(alertRow(type: entry.key)).type,
        ).equals(entry.value);
      }
    });

    test('an unrecognized type renders rather than disappearing', () {
      final alert = AffiliateAlert.fromRow(alertRow(type: 'stock_warning'));

      check(alert.type).equals(AffiliateAlertType.unknown);
      check(alert.productTitle).equals('مصباح');
    });

    test('a null payload is reported as unrecorded, not as empty text', () {
      final alert = AffiliateAlert.fromRow(alertRow());

      check(alert.before).isNull();
      check(alert.after).isNull();
    });

    test('a payload is rendered as the sync recorded it', () {
      final alert = AffiliateAlert.fromRow(
        alertRow(
          before: <String, Object?>{'price_amount': 129.0},
          after: <String, Object?>{'price_amount': 99.0},
        ),
      );

      check(alert.before).equals('price_amount: 129.0');
      check(alert.after).equals('price_amount: 99.0');
    });

    test('a deleted product leaves an empty slug rather than a bad path', () {
      final alert = AffiliateAlert.fromRow(alertRow(withProduct: false));

      check(alert.productSlug).isEmpty();
    });
  });
}
