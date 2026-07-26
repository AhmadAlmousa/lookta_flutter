import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/data/demo_discovery_repository.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';

void main() {
  group('DemoDiscoveryRepository', () {
    test('provides a complete localized Home composition', () async {
      final repository = DemoDiscoveryRepository(languageCode: 'ar');

      final home = await repository.fetchHome();

      check(home.categories).length.equals(4);
      check(home.categories.first.name).equals('إضاءة');
      check(home.sections).length.equals(3);
      check(home.sections.first.products).isNotEmpty();
      check(home.trending).length.equals(4);
    });

    test('filters, sorts, and paginates bounded search results', () async {
      final repository = DemoDiscoveryRepository();

      final first = await repository.search(
        const CatalogSearchRequest(
          languageCode: 'en',
          displayCurrency: 'SAR',
          filters: CatalogFilters(sort: CatalogSort.curatorRating),
          limit: 2,
        ),
      );
      final second = await repository.search(
        CatalogSearchRequest(
          languageCode: 'en',
          displayCurrency: 'SAR',
          filters: const CatalogFilters(sort: CatalogSort.curatorRating),
          offset: first.nextOffset!,
          limit: 2,
        ),
      );
      final filtered = await repository.search(
        const CatalogSearchRequest(
          languageCode: 'en',
          displayCurrency: 'SAR',
          query: 'lamp',
          filters: CatalogFilters(
            categorySlug: 'lighting',
            minimumCuratorRating: 4.5,
          ),
        ),
      );

      check(first.items).length.equals(2);
      check(first.totalCount).equals(4);
      check(first.nextOffset).equals(2);
      check(second.items).length.equals(2);
      check(second.nextOffset).isNull();
      check(
        filtered.items,
      ).single.has((item) => item.slug, 'slug').equals('mushroom-table-lamp');
    });

    test('keeps hidden or unknown editorial identifiers unavailable', () async {
      final repository = DemoDiscoveryRepository();

      final category = await repository.fetchEditorial(
        const EditorialKey(
          kind: EditorialKind.category,
          identifier: 'lighting',
        ),
      );
      final missing = await repository.fetchEditorial(
        const EditorialKey(
          kind: EditorialKind.collection,
          identifier: 'hidden',
        ),
      );

      check(
        category,
      ).isNotNull().has((value) => value.totalCount, 'count').equals(1);
      check(missing).isNull();
    });
  });
}
