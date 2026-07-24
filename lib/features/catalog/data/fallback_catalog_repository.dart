import '../domain/catalog_item.dart';
import 'catalog_repository.dart';

/// Uses local editorial fixtures only when the live public catalog fails.
class FallbackCatalogRepository implements CatalogRepository {
  /// Creates a repository with a live primary and fixture fallback.
  FallbackCatalogRepository({
    required CatalogRepository liveRepository,
    required CatalogRepository fixtureRepository,
  }) : _primary = liveRepository,
       _fallback = fixtureRepository;

  final CatalogRepository _primary;
  final CatalogRepository _fallback;

  @override
  Future<List<CatalogItem>> fetchApprovedProducts() async {
    try {
      return await _primary.fetchApprovedProducts();
    } on Object {
      return _fallback.fetchApprovedProducts();
    }
  }

  @override
  Future<CatalogItem?> findBySlug(String slug) async {
    try {
      return await _primary.findBySlug(slug);
    } on Object {
      return _fallback.findBySlug(slug);
    }
  }
}
