import '../domain/catalog_item.dart';

/// Reads approved catalog data without exposing transport details.
abstract interface class CatalogRepository {
  /// Returns the current editorial product selection.
  ///
  /// Single-product reads belong to `ProductDetailRepository`: resolving a
  /// slug by scanning this bounded listing silently loses every product
  /// outside the current window.
  Future<List<CatalogItem>> fetchApprovedProducts();
}
