import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../auth/application/auth_controller.dart';
import '../data/curator_repository.dart';
import '../domain/curator_models.dart';

/// Provides editorial workflow access for the signed-in curator.
///
/// Returns `null` for a guest or an unconfigured build. `RoleGate` already
/// keeps a shopper out of these routes; this only decides whether there is a
/// backend to talk to.
final curatorRepositoryProvider = Provider<CuratorRepository?>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  final user = ref.watch(authControllerProvider).asData?.value;
  if (user == null) {
    return null;
  }
  try {
    return CuratorRepository(Supabase.instance.client, ownerId: user.id);
  } on StateError {
    return null;
  }
});

/// Every product the curator owns, most recently changed first.
final ownedProductsProvider = FutureProvider<List<CuratorProduct>>((ref) async {
  final repository = ref.watch(curatorRepositoryProvider);
  return repository == null
      ? const <CuratorProduct>[]
      : repository.fetchOwnedProducts();
});

/// Workload counts derived from the already-loaded product list.
final curatorWorkloadProvider = FutureProvider<CuratorWorkload>((ref) async {
  return CuratorWorkload.of(await ref.watch(ownedProductsProvider.future));
});

/// One owned product, reloaded whenever the editor asks for fresh state.
final ownedProductProvider = FutureProvider.family<CuratorProduct, String>((
  ref,
  productId,
) async {
  final repository = ref.watch(curatorRepositoryProvider);
  if (repository == null) {
    throw StateError('Curator Studio requires a configured session.');
  }
  return repository.fetchProduct(productId);
});

/// Source evidence and curated images for one owned product.
final ownedProductMediaProvider =
    FutureProvider.family<List<CuratorMedia>, String>((ref, productId) async {
      final repository = ref.watch(curatorRepositoryProvider);
      return repository == null
          ? const <CuratorMedia>[]
          : repository.fetchMedia(productId);
    });
