import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

void main() {
  group('curator reach', () {
    test('an untouched window is empty, so the panel can hide itself', () {
      final reach = CuratorReach.fromJson(<String, Object?>{
        'window_days': 30,
        'views': 0,
        'saves': 0,
        'clicks': 0,
        'products': <Object?>[],
      });

      // Three zeros read as a measurement of failure rather than an absence
      // of data, so the dashboard needs to tell the two apart.
      check(reach.isEmpty).isTrue();
    });

    test('per-product rows carry the slug the dashboard links with', () {
      final reach = CuratorReach.fromJson(<String, Object?>{
        'window_days': 7,
        'views': 12,
        'saves': 3,
        'clicks': 2,
        'products': <Object?>[
          <String, Object?>{
            'product_id': 'p1',
            'slug': 'quiet-lamp',
            'title_ar': 'مصباح',
            'views': 12,
            'saves': 3,
            'clicks': 2,
          },
        ],
      });

      check(reach.isEmpty).isFalse();
      check(reach.windowDays).equals(7);
      check(reach.products).length.equals(1);
      check(reach.products.first.slug).equals('quiet-lamp');
      check(reach.products.first.clicks).equals(2);
    });

    test('an unreadable response reads as an empty window', () {
      check(CuratorReach.fromJson(null).isEmpty).isTrue();
      check(CuratorReach.fromJson(<Object?>[]).views).equals(0);
    });
  });
}
