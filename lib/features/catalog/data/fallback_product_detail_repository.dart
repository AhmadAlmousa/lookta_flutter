import '../domain/catalog_item.dart';
import '../domain/product_detail.dart';
import 'product_detail_repository.dart';

/// Uses local editorial fixtures only when the live product read fails.
///
/// A live read that succeeds and returns null is authoritative: the product is
/// genuinely unpublished, so the fixture must not resurrect it.
class FallbackProductDetailRepository implements ProductDetailRepository {
  /// Creates a repository with a live primary and fixture fallback.
  FallbackProductDetailRepository({
    required ProductDetailRepository liveRepository,
    required ProductDetailRepository fixtureRepository,
  }) : _primary = liveRepository,
       _fallback = fixtureRepository;

  final ProductDetailRepository _primary;
  final ProductDetailRepository _fallback;

  @override
  Future<ProductDetail?> findBySlug(String slug) async {
    try {
      return await _primary.findBySlug(slug);
    } on Object {
      return _fallback.findBySlug(slug);
    }
  }

  @override
  Future<List<CatalogItem>> fetchRelated(String productId) async {
    try {
      return await _primary.fetchRelated(productId);
    } on Object {
      return _fallback.fetchRelated(productId);
    }
  }
}
