import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/engagement/domain/engagement_models.dart';

void main() {
  group('AppNotification', () {
    test('keeps a safe internal destination', () {
      final notification = AppNotification.fromRow(<String, Object?>{
        'id': 'n1',
        'kind': 'price_drop',
        'title': 'Price drop',
        'body': 'A watched product changed price.',
        'internal_path': '/product/quiet-lamp',
        'read_at': null,
        'created_at': '2026-07-27T09:00:00Z',
      });

      expect(notification.internalPath, '/product/quiet-lamp');
      expect(notification.isUnread, isTrue);
    });

    test('drops an external destination rather than offering to open it', () {
      for (final hostile in <String>[
        'https://example.com/steal',
        '//example.com',
        'mailto:someone@example.com',
      ]) {
        final notification = AppNotification.fromRow(<String, Object?>{
          'id': 'n2',
          'kind': 'general',
          'title': 'Message',
          'body': 'Body',
          'internal_path': hostile,
          'created_at': '2026-07-27T09:00:00Z',
        });
        expect(notification.internalPath, isNull, reason: hostile);
      }
    });

    test('a row with a read timestamp is not unread', () {
      final notification = AppNotification.fromRow(<String, Object?>{
        'id': 'n3',
        'kind': 'general',
        'title': 'Message',
        'body': 'Body',
        'read_at': '2026-07-27T10:00:00Z',
        'created_at': '2026-07-27T09:00:00Z',
      });

      expect(notification.isUnread, isFalse);
    });
  });

  group('SavedSearch', () {
    test('rebuilds the canonical search route from query and filters', () {
      final search = SavedSearch.fromRow(<String, Object?>{
        'id': 's1',
        'name': 'Warm lamps',
        'query': 'lamp',
        'filters': <String, Object?>{'category': 'lighting', 'sort': 'newest'},
        'country_code': 'SA',
        'currency_code': 'SAR',
        'digest_interval_hours': 12,
        'delivery': 'both',
        'is_active': true,
        'created_at': '2026-07-27T09:00:00Z',
      });

      final uri = Uri.parse(search.route);
      expect(uri.path, '/search');
      expect(uri.queryParameters, {
        'q': 'lamp',
        'category': 'lighting',
        'sort': 'newest',
      });
      expect(search.delivery.sendsToDevice, isTrue);
    });

    test('an empty query becomes an all-products monitor', () {
      final search = SavedSearch.fromRow(<String, Object?>{
        'id': 's2',
        'name': 'Everything',
        'query': '   ',
        'filters': <String, Object?>{},
        'country_code': 'AE',
        'currency_code': 'AED',
        'digest_interval_hours': 24,
        'delivery': 'in_app',
        'is_active': false,
        'created_at': '2026-07-27T09:00:00Z',
      });

      expect(search.query, isNull);
      expect(Uri.parse(search.route).queryParameters, isEmpty);
      expect(search.delivery.sendsToDevice, isFalse);
      expect(search.isActive, isFalse);
    });

    test('an unknown delivery mode falls back to the inbox', () {
      expect(DeliveryMode.fromWire('carrier_pigeon'), DeliveryMode.inApp);
      expect(DeliveryMode.fromWire(null), DeliveryMode.inApp);
    });
  });

  group('Watchlist', () {
    test('reports that the evaluator has not run yet', () {
      final watchlist = Watchlist.fromRow(<String, Object?>{
        'id': 'w1',
        'name': 'Desk',
        'is_active': true,
        'created_at': '2026-07-27T09:00:00Z',
        'last_checked_at': null,
      });

      expect(watchlist.lastCheckedAt, isNull);
    });

    test('an item watches exactly one of a product or a category', () {
      final product = WatchlistItem.fromRow(<String, Object?>{
        'id': 'i1',
        'watchlist_id': 'w1',
        'product_id': 'p1',
        'category_id': null,
      });
      final category = WatchlistItem.fromRow(<String, Object?>{
        'id': 'i2',
        'watchlist_id': 'w1',
        'product_id': null,
        'category_id': 'c1',
      });

      expect(product.productId, 'p1');
      expect(product.categoryId, isNull);
      expect(category.categoryId, 'c1');
      expect(category.productId, isNull);
    });
  });
}
