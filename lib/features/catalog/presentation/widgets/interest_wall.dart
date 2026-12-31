import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/catalog_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/discovery_models.dart';
import 'product_card.dart';

/// Categories as a wall of photographs, uneven on purpose.
class InterestWall extends ConsumerWidget {
  /// Creates the wall.
  const InterestWall({required this.categories, super.key});

  /// What to show, in reading order.
  final List<DiscoveryCategory> categories;

  /// Rows of a two, a three and a two, by the width each tile takes.
  static const _rows = [
    ([3, 2], 188.0),
    ([1, 1, 1], 148.0),
    ([2, 3], 188.0),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A category has no picture of its own, so it borrows its best product's.
    final photos = <String, CatalogItem>{};
    for (final find
        in ref.watch(approvedCatalogProvider).asData?.value ??
            const <CatalogItem>[]) {
      photos.putIfAbsent(find.categoryId, () => find);
    }
    _InterestTile tile(DiscoveryCategory category, double height) =>
        _InterestTile(category, photo: photos[category.id], height: height);
    final rows = <Widget>[];
    for (var at = 0; at < categories.length;) {
      final (widths, height) = context.largeText
          ? ([1], 148.0)
          : _rows[rows.length % _rows.length];
      final row = categories.skip(at).take(widths.length).toList();
      at += row.length;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.xs,
          children: [
            for (final (index, category) in row.indexed)
              Expanded(flex: widths[index], child: tile(category, height)),
          ],
        ),
      );
    }
    return Padding(
      key: const ValueKey('category-tiles'),
      padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
      child: Column(spacing: Gap.sm, children: rows),
    );
  }
}

class _InterestTile extends StatelessWidget {
  const _InterestTile(
    this.category, {
    required this.photo,
    required this.height,
  });

  final DiscoveryCategory category;
  final CatalogItem? photo;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ink = context.palette.spot(SpotInk.forSubject(category.id));
    return Pressable(
      onTap: () => context.push('/category/${category.slug}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Corner.photo),
            child: ExcludeSemantics(
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: photo == null
                    ? ColoredBox(
                        color: ink,
                        child: Center(
                          child: Text(
                            category.emoji ?? '',
                            style: context.type.cover,
                          ),
                        ),
                      )
                    : CatalogItemPhoto(photo!),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.xs),
            child: Text(category.name, style: context.type.label.tint(ink)),
          ),
        ],
      ),
    );
  }
}
