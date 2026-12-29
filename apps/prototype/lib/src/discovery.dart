import 'dart:math' as math;

import 'content/finds.dart';
import 'model.dart';

/// Order of a list of finds.
enum SortBy {
  newest((ar: 'الأحدث', en: 'Newest')),
  popular((ar: 'الأكثر طلبًا', en: 'Most ordered')),
  cheapest((ar: 'الأقل سعرًا', en: 'Lowest price'));

  const SortBy(this.words);

  final Bi words;
}

/// What the reader has narrowed the shelf to.
class Filters {
  const Filters({
    this.interests = const {},
    this.minPrice = 0,
    this.maxPrice = priceCeiling,
    this.sort = SortBy.newest,
  });

  /// The far end of the price scale, in riyals.
  static const priceCeiling = 300.0;

  final Set<Interest> interests;
  final double minPrice;
  final double maxPrice;
  final SortBy sort;

  bool get hasPrice => minPrice > 0 || maxPrice < priceCeiling;

  /// How many things are narrowed.
  int get count => interests.length + (hasPrice ? 1 : 0);

  Filters copyWith({
    Set<Interest>? interests,
    double? minPrice,
    double? maxPrice,
    SortBy? sort,
  }) => Filters(
    interests: interests ?? this.interests,
    minPrice: minPrice ?? this.minPrice,
    maxPrice: maxPrice ?? this.maxPrice,
    sort: sort ?? this.sort,
  );
}

/// Folds the spellings Arabic readers use interchangeably.
String foldForSearch(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll('’', "'")
    .trim();

final _index = {
  for (final find in sampleFinds)
    find.id: foldForSearch(
      [
        find.title,
        find.line,
        for (final interest in find.interests) interest.words,
      ].map((words) => '${words.ar} ${words.en}').join(' '),
    ),
};

/// Finds whose words contain every word of [query], narrowed and ordered.
List<Find> searchFinds(String query, [Filters filters = const Filters()]) {
  final words = foldForSearch(query).split(RegExp(r'\s+'));
  final results = [
    for (final find in sampleFinds)
      if (words.every(_index[find.id]!.contains) &&
          (filters.interests.isEmpty ||
              find.interests.any(filters.interests.contains)) &&
          find.price >= filters.minPrice &&
          (filters.maxPrice >= Filters.priceCeiling ||
              find.price <= filters.maxPrice))
        find,
  ];
  return results..sort(
    (a, b) => switch (filters.sort) {
      SortBy.newest => a.age.compareTo(b.age),
      SortBy.popular => b.orders.compareTo(a.orders),
      SortBy.cheapest => a.price.compareTo(b.price),
    },
  );
}

/// Orders finds for one reader, on the phone.
///
/// Weights are the starting ones in `upgrade.md`, section 13: chosen interests
/// 40%, editorial score 25%, freshness 15%, likeness to saves 10%, novelty 10%.
List<Find> rankForYou({
  required Set<Interest> interests,
  required List<String> saved,
  required List<String> recent,
  Set<String> skipped = const {},
}) {
  final savedInterests = {for (final id in saved) ...?findsById[id]?.interests};
  double score(Find find) {
    double share(Set<Interest> set) =>
        find.interests.where(set.contains).length / find.interests.length;
    return 0.40 * share(interests) +
        0.25 * find.curator / 5 +
        0.15 * math.max(0, 1 - find.age / 45) +
        0.10 * share(savedInterests) +
        (recent.contains(find.id) ? 0 : 0.10) -
        (skipped.contains(find.id) ? 0.30 : 0);
  }

  final pool =
      [
        for (final find in sampleFinds)
          if (!saved.contains(find.id)) find,
      ]..sort((a, b) {
        final order = score(b).compareTo(score(a));
        return order != 0 ? order : a.id.compareTo(b.id);
      });

  // No more than two in a row from one interest.
  final ordered = <Find>[];
  while (pool.isNotEmpty) {
    final last = ordered.length < 2
        ? null
        : ordered.last.interests.first ==
              ordered[ordered.length - 2].interests.first
        ? ordered.last.interests.first
        : null;
    final next = pool.indexWhere((find) => find.interests.first != last);
    ordered.add(pool.removeAt(next < 0 ? 0 : next));
  }
  return ordered;
}

/// Five finds: one from a known interest, two from neighbouring ones, one the
/// curators love and one older gem.
List<Find> drawFive({
  required Set<Interest> interests,
  required math.Random random,
  Set<String> avoid = const {},
}) {
  final pool = [...sampleFinds]..shuffle(random);
  final drawn = <Find>[];
  void take(bool Function(Find find) wanted) {
    final fresh = pool.where((find) => !avoid.contains(find.id));
    final pick =
        fresh.where(wanted).firstOrNull ?? fresh.firstOrNull ?? pool.first;
    pool.remove(pick);
    drawn.add(pick);
  }

  final near = {for (final interest in interests) ...interest.neighbours}
    ..removeAll(interests);
  take((find) => find.interests.any(interests.contains));
  take((find) => find.interests.any(near.contains));
  take((find) => find.interests.any(near.contains));
  take((find) => find.curator >= 4.6);
  take((find) => find.age >= 14);
  return drawn;
}
