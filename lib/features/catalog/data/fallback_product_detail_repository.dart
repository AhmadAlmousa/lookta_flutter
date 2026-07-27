import '../domain/catalog_item.dart';
import '../domain/product_detail.dart';
import 'product_detail_repository.dart';

/// Uses local editorial fixtures only when the live product read fails.
///
/// A live read that succeeds and returns null is authoritative: the product is
/// genuinely unpublished, so the fixture must not resurrect it.
class FallbackProductDetailRepository implements ProductDetailRepository {
  /// Creates a repository with a live primary and fixture fallback.
  ///
  /// [onUnpublished] is invoked only for an authoritative withdrawal, so a
  /// provider outage never discards locally cached content.
  FallbackProductDetailRepository({
    required ProductDetailRepository liveRepository,
    required ProductDetailRepository fixtureRepository,
    this.onUnpublished,
  }) : _primary = liveRepository,
       _fallback = fixtureRepository;

  final ProductDetailRepository _primary;
  final ProductDetailRepository _fallback;

  /// Called with the slug of a product the server no longer publishes.
  final Future<void> Function(String slug)? onUnpublished;

  @override
  Future<ProductDetail?> findBySlug(String slug) async {
    final ProductDetail? product;
    try {
      product = await _primary.findBySlug(slug);
    } on Object {
      return _fallback.findBySlug(slug);
    }
    if (product == null) {
      await onUnpublished?.call(slug);
    }
    return product;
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
