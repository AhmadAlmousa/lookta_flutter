import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/core/domain/curator_rating.dart';
import 'package:lookta/features/catalog/data/catalog_repository.dart';
import 'package:lookta/features/catalog/data/fallback_catalog_repository.dart';
import 'package:lookta/features/catalog/data/supabase_catalog_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';

void main() {
  group('SupabaseCatalogItemMapper', () {
    test('maps the localized RPC payload without combining trust signals', () {
      final products = SupabaseCatalogItemMapper.listFromResponse(<Object?>[
        <Object?, Object?>{
          'id': '1d7df0ed-ec9d-4bd1-8cb0-58f8f7ed08df',
          'slug': 'quiet-lamp',
          'title': 'مصباح هادئ',
          'description': 'ضوء دافئ',
          'category_name': 'إضاءة',
          'price_amount': 126.5,
          'price_currency': 'SAR',
          'positive_feedback_percent': 96.8,
          'orders_30d': 842,
          'curator_rating': 4.5,
        },
      ]);

      final product = products.single;
      check(product.priceMinorUnits).equals(12650);
      check(product.positiveFeedback).equals(97);
      check(product.thirtyDayOrders).equals(842);
      check(product.curatorRating).equals(CuratorRating(4.5));
    });

    test('preserves absent optional market signals', () {
      final products = SupabaseCatalogItemMapper.listFromResponse(<Object?>[
        <Object?, Object?>{
          'id': '1d7df0ed-ec9d-4bd1-8cb0-58f8f7ed08df',
          'slug': 'quiet-lamp',
          'title': 'مصباح هادئ',
          'description': 'ضوء دافئ',
          'category_name': 'إضاءة',
          'price_amount': null,
          'price_currency': null,
          'positive_feedback_percent': null,
          'orders_30d': null,
          'curator_rating': null,
        },
      ]);

      final product = products.single;
      check(product.price).isNull();
      check(product.positiveFeedback).isNull();
      check(product.thirtyDayOrders).isNull();
      check(product.curatorRating).isNull();
    });
  });

  group('FallbackCatalogRepository', () {
    test('uses fixtures when the live repository fails', () async {
      final fallback = _CatalogRepositoryStub(
        products: <CatalogItem>[_catalogItem],
      );
      final repository = FallbackCatalogRepository(
        liveRepository: _CatalogRepositoryStub(
          error: const AppFailure(
            code: AppFailureCode.unavailable,
            message: 'Network unavailable.',
          ),
        ),
        fixtureRepository: fallback,
      );

      final products = await repository.fetchApprovedProducts();

      check(products).single.equals(_catalogItem);
    });

    test('keeps a valid empty live catalog empty', () async {
      final repository = FallbackCatalogRepository(
        liveRepository: _CatalogRepositoryStub(products: const <CatalogItem>[]),
        fixtureRepository: _CatalogRepositoryStub(
          products: <CatalogItem>[_catalogItem],
        ),
      );

      final products = await repository.fetchApprovedProducts();

      check(products).isEmpty();
    });
  });
}

final _catalogItem = CatalogItem(
  id: 'product-id',
  slug: 'quiet-lamp',
  titleAr: 'مصباح هادئ',
  titleEn: 'Quiet lamp',
  noteAr: 'ضوء دافئ',
  noteEn: 'Warm light',
  categoryAr: 'إضاءة',
  categoryEn: 'Lighting',
  priceMinorUnits: 12650,
  positiveFeedback: 97,
  thirtyDayOrders: 842,
  curatorRating: CuratorRating(4.5),
);

class _CatalogRepositoryStub implements CatalogRepository {
  const _CatalogRepositoryStub({this.products, this.error});

  final List<CatalogItem>? products;
  final Object? error;

  @override
  Future<List<CatalogItem>> fetchApprovedProducts() async {
    if (error case final error?) {
      throw error;
    }
    return products ?? const <CatalogItem>[];
  }

  @override
  Future<CatalogItem?> findBySlug(String slug) async {
    final products = await fetchApprovedProducts();
    for (final product in products) {
      if (product.slug == slug) {
        return product;
      }
    }
    return null;
  }
}
