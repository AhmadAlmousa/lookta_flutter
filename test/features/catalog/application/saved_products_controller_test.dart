import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/data/saved_products_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';

void main() {
  test(
    'merges guest saves exactly once before reading account saves',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      const productId = '10000000-0000-4000-8000-000000000001';
      await database.setLiked(productId, liked: true);
      final repository = _SavedProductsRepositoryFake({productId});
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authControllerProvider.overrideWith(_SignedInAuthController.new),
          savedProductsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final first = await container.read(guestLikesProvider.future);
      container.invalidate(guestLikesProvider);
      final second = await container.read(guestLikesProvider.future);

      check(first).deepEquals({productId});
      check(second).deepEquals({productId});
      check(repository.mergeCalls).equals(1);
      check(repository.mergedIds).deepEquals({productId});
      check(await database.readLikedProductIds()).isEmpty;
    },
  );

  test('merges a long guest list in batches the server accepts', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    for (var at = 0; at < 201; at++) {
      await database.setLiked('find-$at', liked: true);
    }
    final repository = _SavedProductsRepositoryFake(<String>{});
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        authControllerProvider.overrideWith(_SignedInAuthController.new),
        savedProductsRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(guestLikesProvider.future);

    check(repository.mergeCalls).equals(2);
    check(await database.readLikedProductIds()).isEmpty;
  });

  test(
    'rolls an optimistic account save back when synchronization fails',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final repository = _SavedProductsRepositoryFake(
        <String>{},
        failMutation: true,
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authControllerProvider.overrideWith(_SignedInAuthController.new),
          savedProductsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      await container.read(guestLikesProvider.future);

      await expectLater(
        container
            .read(guestLikesProvider.notifier)
            .toggle('10000000-0000-4000-8000-000000000002'),
        throwsA(isA<StateError>()),
      );

      check(container.read(guestLikesProvider).requireValue).isEmpty;
    },
  );

  test(
    'loads complete signed-in save cards from the account backend',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final product = DemoCatalogRepository.fixtureProducts.first;
      final repository = _SavedProductsRepositoryFake(
        {product.id},
        products: <CatalogItem>[product],
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authControllerProvider.overrideWith(_SignedInAuthController.new),
          savedProductsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final products = await container.read(savedCatalogProvider.future);

      check(products).single.has('id', (item) => item.id).equals(product.id);
      check(repository.fetchProductCalls).equals(1);
    },
  );
}

class _SignedInAuthController extends AuthController {
  @override
  AppUser? build() => const AppUser(
    id: '20000000-0000-4000-8000-000000000001',
    email: 'shopper@lookta.test',
  );
}

class _SavedProductsRepositoryFake implements SavedProductsRepository {
  _SavedProductsRepositoryFake(
    this.ids, {
    this.products = const <CatalogItem>[],
    this.failMutation = false,
  });

  final Set<String> ids;
  final List<CatalogItem> products;
  final bool failMutation;
  var mergeCalls = 0;
  var fetchProductCalls = 0;
  Set<String> mergedIds = const <String>{};

  @override
  Future<Set<String>> fetchSavedProductIds() async => Set<String>.of(ids);

  @override
  Future<List<CatalogItem>> fetchSavedProducts() async {
    fetchProductCalls += 1;
    return products;
  }

  @override
  Future<void> mergeGuestSavedProducts(Set<String> productIds) async {
    mergeCalls += 1;
    mergedIds = Set<String>.of(productIds);
    ids.addAll(productIds);
  }

  @override
  Future<void> setSaved(String productId, {required bool saved}) async {
    if (failMutation) {
      throw StateError('offline');
    }
    saved ? ids.add(productId) : ids.remove(productId);
  }
}
