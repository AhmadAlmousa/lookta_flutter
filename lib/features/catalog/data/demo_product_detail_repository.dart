import '../domain/catalog_item.dart';
import '../domain/product_detail.dart';
import 'demo_catalog_repository.dart';
import 'product_detail_repository.dart';

/// Builds product detail from the shared editorial fixtures.
///
/// The fixtures carry no media, variants, or specifications, so the demo build
/// exercises the product page's partial-data states rather than pretending a
/// no-credentials build has complete source evidence.
class DemoProductDetailRepository implements ProductDetailRepository {
  /// Creates a fixture-backed detail repository for one language.
  DemoProductDetailRepository({required this.languageCode});

  /// Language used to select the fixture's localized fields.
  final String languageCode;

  @override
  Future<ProductDetail?> findBySlug(String slug) async {
    for (final product in DemoCatalogRepository.fixtureProducts) {
      if (product.slug == slug) {
        return _detailFrom(product);
      }
    }
    return null;
  }

  @override
  Future<List<CatalogItem>> fetchRelated(String productId) async {
    final source = DemoCatalogRepository.fixtureProducts
        .where((product) => product.id != productId)
        .toList(growable: false);
    return List.unmodifiable(source.take(4));
  }

  ProductDetail _detailFrom(CatalogItem product) {
    return ProductDetail(
      id: product.id,
      slug: product.slug,
      title: product.title(languageCode),
      description: product.note(languageCode),
      editorialReason: product.note(languageCode),
      price: product.price,
      positiveFeedback: product.positiveFeedback?.toDouble(),
      thirtyDayOrders: product.thirtyDayOrders,
      // Invented like every other value in this repository, but derived so the
      // demo build shows a marketplace rating that disagrees with the Curator
      // rating beside it — which is the case the separated treatment exists
      // for, and the one a fixture of matching numbers would never exercise.
      marketplaceRating: product.positiveFeedback == null
          ? null
          : ((product.positiveFeedback! / 20) * 10).roundToDouble() / 10,
      marketplaceReviewCount: product.thirtyDayOrders == null
          ? null
          : product.thirtyDayOrders! * 3,
      curatorRating: product.curatorRating,
      category: ProductCategoryRef(
        id: product.categoryId,
        slug: product.categoryId,
        name: product.category(languageCode),
      ),
      curator: const CuratorSummary(
        id: '20000000-0000-4000-8000-000000000001',
        displayName: 'Lookta',
      ),
      media: const [],
      variants: const [],
      specifications: const [],
      tags: product.tags
          .map((slug) => ProductTag(slug: slug, name: slug))
          .toList(growable: false),
      pros: const [],
      cons: const [],
      useCases: const [],
    );
  }
}
