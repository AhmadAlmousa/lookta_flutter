import '../domain/catalog_item.dart';
import '../domain/product_detail.dart';

/// Reads the full approved product record behind the product page.
abstract interface class ProductDetailRepository {
  /// Returns one approved product by canonical slug, or null when it is not
  /// published.
  ///
  /// Unlike a catalog listing this must resolve any approved slug, including
  /// products that fall outside the current trending or search window.
  Future<ProductDetail?> findBySlug(String slug);

  /// Returns approved Lookta products related to [productId].
  ///
  /// Related products are always internal catalogue entries so every card in
  /// the rail opens a Lookta product page rather than leaving the app.
  Future<List<CatalogItem>> fetchRelated(String productId);
}
