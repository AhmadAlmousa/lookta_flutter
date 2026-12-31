import 'dart:math' as math;

import '../../catalog/domain/catalog_item.dart';

/// Orders finds for one reader, on the phone.
///
/// The weights are the starting ones in `upgrade.md`, section 13: chosen
/// interests 40%, editorial score 25%, freshness 15%, likeness to saves 10%
/// and novelty 10%. The catalogue does not publish dates yet, so its own
/// discovery score stands in for freshness.
///
/// The same input always gives the same order. `contracts/ranking_vectors.json`
/// holds worked examples.
List<CatalogItem> rankForYou(
  List<CatalogItem> pool, {
  required Set<String> interests,
  Set<String> saved = const {},
  Set<String> opened = const {},
  Set<String> passed = const {},
}) {
  final liked = {
    for (final find in pool)
      if (saved.contains(find.id)) find.categoryId,
  };
  final best = pool.fold(
    0.0,
    (top, find) => math.max(top, find.discoveryScore),
  );
  double score(CatalogItem find) =>
      (interests.contains(find.categoryId) ? 0.40 : 0) +
      0.25 * (find.curatorRating?.value ?? 0) / 5 +
      (best == 0 ? 0 : 0.15 * find.discoveryScore / best) +
      (liked.contains(find.categoryId) ? 0.10 : 0) +
      (opened.contains(find.id) ? 0 : 0.10) -
      (passed.contains(find.id) ? 0.30 : 0);

  final left =
      [
        for (final find in pool)
          if (!saved.contains(find.id)) find,
      ]..sort((a, b) {
        final order = score(b).compareTo(score(a));
        return order != 0 ? order : a.id.compareTo(b.id);
      });

  // No more than two in a row from one category.
  final ordered = <CatalogItem>[];
  while (left.isNotEmpty) {
    final run =
        ordered.length > 1 &&
        ordered.last.categoryId == ordered[ordered.length - 2].categoryId;
    final next = run
        ? left.indexWhere((find) => find.categoryId != ordered.last.categoryId)
        : 0;
    ordered.add(left.removeAt(math.max(0, next)));
  }
  return ordered;
}

/// Five finds: one from a chosen interest, two from categories near it, one
/// the curators rate highly and one from the back of the shelf.
///
/// Categories are near each other when their finds share a tag. A short
/// catalogue gives fewer than five, and never the same find twice.
List<CatalogItem> drawFive(
  List<CatalogItem> catalog, {
  required Set<String> interests,
  required math.Random random,
  Set<String> avoid = const {},
}) {
  final pool = [...catalog]..shuffle(random);
  final drawn = <CatalogItem>[];
  void take(bool Function(CatalogItem find) wanted) {
    if (pool.isEmpty) return;
    final fresh = pool.where((find) => !avoid.contains(find.id));
    final pick =
        fresh.where(wanted).firstOrNull ?? fresh.firstOrNull ?? pool.first;
    pool.remove(pick);
    drawn.add(pick);
  }

  final tags = {
    for (final find in catalog)
      if (interests.contains(find.categoryId)) ...find.tags,
  };
  bool near(CatalogItem find) =>
      !interests.contains(find.categoryId) && find.tags.any(tags.contains);
  // The catalogue arrives best first.
  final back = {
    for (final find in catalog.skip(catalog.length * 2 ~/ 3)) find.id,
  };
  take((find) => interests.contains(find.categoryId));
  take(near);
  take(near);
  take((find) => (find.curatorRating?.value ?? 0) >= 4.6);
  take((find) => back.contains(find.id));
  return drawn;
}
