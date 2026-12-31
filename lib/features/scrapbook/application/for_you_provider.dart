import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_item.dart';
import '../domain/find_ranking.dart';
import 'scrapbook_providers.dart';
import 'taste_provider.dart';

/// Finds ordered for this reader, or none until they choose an interest.
///
/// Saves and history are read once rather than watched. Otherwise saving a
/// find would pull it out from under the finger that saved it.
final forYouProvider = FutureProvider.autoDispose<List<CatalogItem>>((
  ref,
) async {
  final taste = await ref.watch(tasteProvider.future);
  if (!taste.personal || taste.interests.isEmpty) return const [];
  final pool = await ref.watch(approvedCatalogProvider.future);
  return rankForYou(
    pool,
    interests: taste.interests,
    passed: taste.passed.toSet(),
    saved: ref.read(guestLikesProvider).asData?.value ?? const {},
    opened: {...?ref.read(scrapbookProvider).asData?.value.opened},
  ).take(8).toList(growable: false);
});
