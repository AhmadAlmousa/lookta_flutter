import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/database/app_database.dart';
import '../data/catalog_repository.dart';
import '../data/demo_catalog_repository.dart';
import '../data/fallback_catalog_repository.dart';
import '../data/supabase_catalog_repository.dart';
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

/// Loads an approved catalog item by canonical slug.
final productBySlugProvider = FutureProvider.family<CatalogItem?, String>(
  (ref, slug) => ref.watch(catalogRepositoryProvider).findBySlug(slug),
);

/// Provides guest likes stored in Drift.
final guestLikesProvider =
    AsyncNotifierProvider<GuestLikesController, Set<String>>(
      GuestLikesController.new,
    );

/// Coordinates guest likes with structured local persistence.
class GuestLikesController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() =>
      ref.watch(appDatabaseProvider).watchLikedProductIds().first;

  /// Toggles a product in the guest shortlist.
  Future<void> toggle(String productId) async {
    final current = state.value ?? const <String>{};
    final liked = !current.contains(productId);
    final next = {...current};
    if (liked) {
      next.add(productId);
    } else {
      next.remove(productId);
    }
    state = AsyncData(next);
    await ref.read(appDatabaseProvider).setLiked(productId, liked: liked);
  }
}
