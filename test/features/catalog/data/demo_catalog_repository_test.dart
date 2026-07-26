import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/data/demo_product_detail_repository.dart';

void main() {
  group('DemoCatalogRepository', () {
    final repository = DemoCatalogRepository();

    test(
      'returns approved editorial fixtures with explicit trust signals',
      () async {
        final products = await repository.fetchApprovedProducts();

        check(products).length.equals(4);
        check(products.first.positiveFeedback).equals(96);
        check(products.first.thirtyDayOrders).equals(428);
      },
    );
  });

  group('DemoProductDetailRepository', () {
    final repository = DemoProductDetailRepository(languageCode: 'en');

    test('resolves only canonical slugs', () async {
      final product = await repository.findBySlug('mushroom-table-lamp');
      final missing = await repository.findBySlug('unknown');

      check(product)
          .isNotNull()
          .has((value) => value.slug, 'slug')
          .equals('mushroom-table-lamp');
      check(missing).isNull();
    });

    test('excludes the current product from its related rail', () async {
      final product = await repository.findBySlug('mushroom-table-lamp');
      final related = await repository.fetchRelated(product!.id);

      check(
        related.map((item) => item.id),
      ).not((it) => it.contains(product.id));
    });
  });
}
