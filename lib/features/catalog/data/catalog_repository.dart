import '../domain/catalog_item.dart';

/// Reads approved catalog data without exposing transport details.
abstract interface class CatalogRepository {
  /// Returns the current editorial product selection.
  Future<List<CatalogItem>> fetchApprovedProducts();

  /// Returns one approved product by canonical slug.
  Future<CatalogItem?> findBySlug(String slug);
}
