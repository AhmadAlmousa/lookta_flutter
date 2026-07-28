import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/catalog/application/discovery_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/data/discovery_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';

void main() {
  test('new search generation discards a slower stale response', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = _DelayedDiscoveryRepository();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        discoveryRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    final controller = container.read(catalogSearchControllerProvider.notifier);

    await controller.initialize(query: '', filters: const CatalogFilters());
    controller.updateQuery('old');
    final old = controller.refresh();
    controller.updateQuery('new');
    await controller.refresh();
    await old;

    final state = container.read(catalogSearchControllerProvider);
    check(state.query).equals('new');
    check(
      state.items,
    ).single.has((item) => item.slug, 'slug').equals('coral-woven-pouch');
    check(state.error).isNull();
  });

  test('restores canonical query, filters, and scroll from Drift', () async {
    final database = AppDatabase(NativeDatabase.memory());
    await database.writePreference(
      'catalog.search_state',
      '{"query":"lamp","filters":{"category":"lighting"},'
          '"scroll_offset":240.0}',
    );
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        discoveryRepositoryProvider.overrideWithValue(
          _DelayedDiscoveryRepository(),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container
        .read(catalogSearchControllerProvider.notifier)
        .initialize(query: '', filters: const CatalogFilters());

    final state = container.read(catalogSearchControllerProvider);
    check(state.query).equals('lamp');
    check(state.filters.categorySlug).equals('lighting');
    check(state.scrollOffset).equals(240);
    check(state.initialized).isTrue();
  });
}

class _DelayedDiscoveryRepository implements DiscoveryRepository {
  final _products = DemoCatalogRepository.fixtureProducts;

  @override
  Future<HomeDiscovery> fetchHome() async =>
      const HomeDiscovery(categories: [], sections: [], trending: []);

  @override
  Future<List<CatalogItem>> fetchFollowingFeed({int limit = 12}) async =>
      const <CatalogItem>[];

  @override
  Future<EditorialDestination?> fetchEditorial(
    EditorialKey key, {
    int offset = 0,
    int limit = 12,
  }) async => null;

  @override
  Future<CatalogPage> search(CatalogSearchRequest request) async {
    if (request.query == 'old') {
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    final product = request.query == 'new' ? _products.last : _products.first;
    return CatalogPage(items: [product], totalCount: 1);
  }

  @override
  Future<void> setCuratorFollowed(
    String curatorId, {
    required bool followed,
  }) async {}
}
