import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/database/app_database.dart';
import '../../auth/application/auth_controller.dart';
import '../data/catalog_repository.dart';
import '../data/demo_catalog_repository.dart';
import '../data/fallback_catalog_repository.dart';
import '../data/saved_products_repository.dart';
import '../data/supabase_catalog_repository.dart';
import '../data/supabase_saved_products_repository.dart';
import '../domain/catalog_item.dart';

/// Provides the currently configured catalog repository.
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  final fallback = DemoCatalogRepository();
  if (!config.hasSupabase) {
    return fallback;
  }

  try {
    return FallbackCatalogRepository(
      liveRepository: SupabaseCatalogRepository(
        Supabase.instance.client,
        languageCode: ref.watch(localeControllerProvider).languageCode,
      ),
      fixtureRepository: fallback,
    );
  } on StateError {
    return fallback;
  }
});

/// Loads the approved catalog for shopper surfaces.
final approvedCatalogProvider = FutureProvider<List<CatalogItem>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchApprovedProducts(),
);

/// Provides authenticated save synchronization when remote services are ready.
final savedProductsRepositoryProvider = Provider<SavedProductsRepository?>((
  ref,
) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  try {
    return SupabaseSavedProductsRepository(
      Supabase.instance.client,
      languageCode: ref.watch(localeControllerProvider).languageCode,
      displayCurrency: ref.watch(displayCurrencyControllerProvider),
    );
  } on StateError {
    return null;
  }
});

/// Provides local guest saves or synchronized account saves.
final guestLikesProvider =
    AsyncNotifierProvider<GuestLikesController, Set<String>>(
      GuestLikesController.new,
    );

/// Resolves saved product cards from local fixtures or the account backend.
final savedCatalogProvider = FutureProvider<List<CatalogItem>>((ref) async {
  final likedIds = await ref.watch(guestLikesProvider.future);
  if (likedIds.isEmpty) {
    return const <CatalogItem>[];
  }
  final user = ref.watch(authControllerProvider).asData?.value;
  final remote = ref.watch(savedProductsRepositoryProvider);
  if (user != null && remote != null) {
    final products = await remote.fetchSavedProducts();
    return products
        .where((product) => likedIds.contains(product.id))
        .toList(growable: false);
  }
  final products = await ref.watch(approvedCatalogProvider.future);
  return products
      .where((product) => likedIds.contains(product.id))
      .toList(growable: false);
});

/// Coordinates guest likes with structured local persistence.
class GuestLikesController extends AsyncNotifier<Set<String>> {
  /// The most saves the server accepts in one merge.
  static const mergeBatch = 200;

  @override
  Future<Set<String>> build() async {
    final database = ref.watch(appDatabaseProvider);
    final user = ref.watch(authControllerProvider).asData?.value;
    final remote = ref.watch(savedProductsRepositoryProvider);
    if (user == null || remote == null) {
      return database.watchLikedProductIds().first;
    }

    // Each batch leaves the phone only once the server has confirmed it, so an
    // app killed halfway carries on where it stopped, and a second build finds
    // nothing left to merge.
    final localIds = [...await database.readLikedProductIds()];
    for (var start = 0; start < localIds.length; start += mergeBatch) {
      final batch = localIds.skip(start).take(mergeBatch).toSet();
      await remote.mergeGuestSavedProducts(batch);
      await database.removeLikedProductIds(batch);
    }
    return remote.fetchSavedProductIds();
  }

  /// Toggles a product in the guest shortlist.
  Future<void> toggle(String productId) async {
    final current = state.value ?? const <String>{};
    final liked = !current.contains(productId);
    final next = {if (liked) productId, ...current};
    if (!liked) next.remove(productId);
    state = AsyncData(next);
    final user = ref.read(authControllerProvider).asData?.value;
    final remote = ref.read(savedProductsRepositoryProvider);
    try {
      if (user != null && remote != null) {
        await remote.setSaved(productId, saved: liked);
      } else {
        await ref.read(appDatabaseProvider).setLiked(productId, liked: liked);
      }
    } on Object {
      state = AsyncData(current);
      rethrow;
    }
  }
}
