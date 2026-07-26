import '../domain/discovery_models.dart';

/// Reads stable public discovery models without exposing transport details.
abstract interface class DiscoveryRepository {
  /// Loads the configured Home and Explore composition.
  Future<HomeDiscovery> fetchHome();

  /// Executes one bounded server-side product search.
  Future<CatalogPage> search(CatalogSearchRequest request);

  /// Loads a public editorial destination and its first or next product page.
  Future<EditorialDestination?> fetchEditorial(
    EditorialKey key, {
    int offset = 0,
    int limit = 12,
  });

  /// Updates the authenticated user's relationship to a public curator.
  Future<void> setCuratorFollowed(String curatorId, {required bool followed});
}
