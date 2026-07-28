import '../domain/catalog_item.dart';
import '../domain/discovery_models.dart';
import 'discovery_repository.dart';

/// Uses demo editorial content only when a live public read fails.
class FallbackDiscoveryRepository implements DiscoveryRepository {
  /// Creates a live-first discovery repository.
  const FallbackDiscoveryRepository({
    required DiscoveryRepository liveRepository,
    required DiscoveryRepository fixtureRepository,
  }) : _live = liveRepository,
       _fixture = fixtureRepository;

  final DiscoveryRepository _live;
  final DiscoveryRepository _fixture;

  @override
  Future<HomeDiscovery> fetchHome() async {
    try {
      return await _live.fetchHome();
    } on Object {
      return _fixture.fetchHome();
    }
  }

  @override
  Future<CatalogPage> search(CatalogSearchRequest request) async {
    try {
      return await _live.search(request);
    } on Object {
      return _fixture.search(request);
    }
  }

  @override
  Future<EditorialDestination?> fetchEditorial(
    EditorialKey key, {
    int offset = 0,
    int limit = 12,
  }) async {
    try {
      return await _live.fetchEditorial(key, offset: offset, limit: limit);
    } on Object {
      return _fixture.fetchEditorial(key, offset: offset, limit: limit);
    }
  }

  /// The feed is personal, so an outage shows no rail rather than fixtures
  /// attributed to curators the shopper never followed.
  @override
  Future<List<CatalogItem>> fetchFollowingFeed({int limit = 12}) async {
    try {
      return await _live.fetchFollowingFeed(limit: limit);
    } on Object {
      return const <CatalogItem>[];
    }
  }

  @override
  Future<void> setCuratorFollowed(String curatorId, {required bool followed}) {
    return _live.setCuratorFollowed(curatorId, followed: followed);
  }
}
