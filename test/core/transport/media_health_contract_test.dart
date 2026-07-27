import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/transport/media_health_contract.dart';

const _mediaId = '2a5bc17b-1f0e-4c6a-9c3a-3a8b1f7c2d11';
const _productId = '245e7a4a-a55c-4e8b-9f9e-2e14000bc1a8';

Map<String, Object?> _item({
  String health = 'healthy',
  Object? httpStatus = 200,
}) => <String, Object?>{
  'media_id': _mediaId,
  'product_id': _productId,
  'product_slug': 'warm-lamp',
  'product_title': 'مصباح',
  'source_url': 'https://ae01.alicdn.com/kf/a.jpg',
  'storage_path': null,
  'host': 'ae01.alicdn.com',
  'is_hero': true,
  'health': health,
  'http_status': httpStatus,
  'reason': 'ok',
};

Map<String, Object?> _scan({List<Object?>? items}) => <String, Object?>{
  'page': <String, Object?>{'offset': 0, 'limit': 20, 'has_more': true},
  'summary': <String, Object?>{
    'checked': 1,
    'healthy': 1,
    'missing': 0,
    'needs_review': 0,
  },
  'items': items ?? <Object?>[_item()],
};

void main() {
  group('MediaHealth', () {
    test('an unknown server state can never become removable', () {
      // Defaulting to needsReview rather than missing is the safety property:
      // only `missing` is offered for cleanup.
      check(
        MediaHealth.fromWire('quarantined'),
      ).equals(MediaHealth.needsReview);
      check(MediaHealth.fromWire(null)).equals(MediaHealth.needsReview);
      check(MediaHealth.fromWire('missing')).equals(MediaHealth.missing);
      check(MediaHealth.fromWire('healthy')).equals(MediaHealth.healthy);
    });
  });

  group('MediaHealthScan', () {
    test('parses a scan page', () {
      final scan = MediaHealthScan.fromJson(_scan());

      check(scan.hasMore).isTrue();
      check(scan.limit).equals(20);
      check(scan.checked).equals(1);
      check(scan.items).length.equals(1);
      check(scan.items.single.host).equals('ae01.alicdn.com');
      check(scan.items.single.health).equals(MediaHealth.healthy);
    });

    test('a null http status is allowed, since a probe may never connect', () {
      final scan = MediaHealthScan.fromJson(
        _scan(
          items: <Object?>[_item(health: 'needs_review', httpStatus: null)],
        ),
      );

      check(scan.items.single.httpStatus).isNull();
    });

    test('rejects an unexpected property', () {
      final json = _scan()..['unexpected'] = true;

      check(() => MediaHealthScan.fromJson(json)).throws<FormatException>();
    });

    test('rejects a missing section', () {
      final json = _scan()..remove('summary');

      check(() => MediaHealthScan.fromJson(json)).throws<FormatException>();
    });

    test('rejects an unbounded item array', () {
      final json = _scan(items: List<Object?>.filled(41, _item()));

      check(() => MediaHealthScan.fromJson(json)).throws<FormatException>();
    });

    test('rejects an item whose identifier is not one', () {
      final broken = _item()..['media_id'] = 'not-a-uuid';

      check(
        () => MediaHealthScan.fromJson(_scan(items: <Object?>[broken])),
      ).throws<FormatException>();
    });
  });

  group('MediaHealthCleanup', () {
    test('parses a cleanup result', () {
      final cleanup = MediaHealthCleanup.fromJson(<String, Object?>{
        'requested': 5,
        'recovered': 1,
        'removed': 4,
        'product_ids': <Object?>[_productId],
        'unpublished_product_ids': <Object?>[_productId],
      });

      check(cleanup.requested).equals(5);
      check(cleanup.recovered).equals(1);
      check(cleanup.removed).equals(4);
      check(cleanup.unpublishedProductIds).deepEquals([_productId]);
    });

    test('rejects an identifier list holding anything else', () {
      check(
        () => MediaHealthCleanup.fromJson(<String, Object?>{
          'requested': 1,
          'recovered': 0,
          'removed': 1,
          'product_ids': <Object?>['tampered'],
          'unpublished_product_ids': <Object?>[],
        }),
      ).throws<FormatException>();
    });
  });
}
