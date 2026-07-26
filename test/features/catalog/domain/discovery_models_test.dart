import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';

void main() {
  group('CatalogFilters', () {
    test('round trips supported canonical deep-link values', () {
      final filters = CatalogFilters.fromQueryParameters(const {
        'category': 'home-ritual',
        'tag': 'quiet',
        'sort': 'curatorRating',
        'minPrice': '25.5',
        'maxPrice': '200',
        'rating': '4.5',
      });

      check(filters.categorySlug).equals('home-ritual');
      check(filters.tagSlug).equals('quiet');
      check(filters.sort).equals(CatalogSort.curatorRating);
      check(filters.minimumPrice).equals(25.5);
      check(filters.maximumPrice).equals(200);
      check(filters.minimumCuratorRating).equals(4.5);
      check(filters.activeCount).equals(6);
      check(filters.toQueryParameters()).deepEquals({
        'category': 'home-ritual',
        'tag': 'quiet',
        'sort': 'curatorRating',
        'minPrice': '25.5',
        'maxPrice': '200.0',
        'rating': '4.5',
      });
    });

    test('rejects malformed slugs, ranges, ratings, and sort values', () {
      final filters = CatalogFilters.fromQueryParameters(const {
        'category': '../admin',
        'tag': 'https://example.com',
        'sort': 'quality',
        'minPrice': '-2',
        'maxPrice': 'many',
        'rating': '100',
      });

      check(filters.isEmpty).isTrue();
      check(filters.sort).equals(CatalogSort.trending);
    });
  });
}
