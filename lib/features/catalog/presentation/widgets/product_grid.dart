import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/market_context.dart';
import 'product_card.dart';

/// The market-badge family key for one surface of cards.
///
/// Joining the identifiers is what makes a screenful one read instead of one
/// per card, and re-keys the read whenever the surface's products change.
String marketBadgeKey(List<CatalogItem> products) =>
    products.map((product) => product.id).join(',');

/// Responsive two, three, or four-column approved-product grid.
class ProductGrid extends ConsumerWidget {
  /// Creates a product grid.
  const ProductGrid({
    required this.products,
    this.placement,
    this.campaignId,
    super.key,
  });

  /// Products rendered in reading order.
  final List<CatalogItem> products;

  /// Surface the shopper is entering the product from.
  final String? placement;

  /// Campaign attribution carried by this surface, when it has one.
  final String? campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badges =
        ref
            .watch(marketBadgesProvider(marketBadgeKey(products)))
            .asData
            ?.value ??
        const <String, LiveMarket>{};
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler = MediaQuery.textScalerOf(context);
        final columns = LooktaBreakpoints.editorialColumns(
          availableWidth: constraints.maxWidth,
          textScaler: textScaler,
        );
        final spacing = constraints.maxWidth < 500 ? 12.0 : 20.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final copyHeight = productCopyExtent(context: context, badges: badges);
        return GridView.builder(
          key: const ValueKey('product-grid'),
          shrinkWrap: true,
          // Without this a grid adds the system bars' insets to its own.
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: Gap.lg,
            crossAxisSpacing: spacing,
            mainAxisExtent: itemWidth + copyHeight,
          ),
          itemBuilder: (context, index) => ProductCard(
            product: products[index],
            placement: placement,
            campaignId: campaignId,
            market: badges[products[index].id],
          ),
        );
      },
    );
  }
}

/// [ProductGrid] for a scrolling page: cards are built as they come into view.
class SliverProductGrid extends ConsumerWidget {
  /// Creates the grid as a sliver.
  const SliverProductGrid({required this.products, this.placement, super.key});

  /// Products rendered in reading order.
  final List<CatalogItem> products;

  /// Surface the shopper is entering the product from.
  final String? placement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badges =
        ref
            .watch(marketBadgesProvider(marketBadgeKey(products)))
            .asData
            ?.value ??
        const <String, LiveMarket>{};
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = LooktaBreakpoints.editorialColumns(
          availableWidth: width,
          textScaler: MediaQuery.textScalerOf(context),
        );
        final spacing = width < 500 ? 12.0 : 20.0;
        return SliverGrid.builder(
          key: const ValueKey('product-grid'),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: Gap.lg,
            crossAxisSpacing: spacing,
            mainAxisExtent:
                (width - spacing * (columns - 1)) / columns +
                productCopyExtent(context: context, badges: badges),
          ),
          itemBuilder: (context, index) => ProductCard(
            product: products[index],
            placement: placement,
            market: badges[products[index].id],
          ),
        );
      },
    );
  }
}

/// Responsive skeleton that matches [ProductGrid].
class ProductGridSkeleton extends StatelessWidget {
  /// Creates a loading grid.
  const ProductGridSkeleton({this.itemCount = 4, super.key});

  /// Number of placeholders.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler = MediaQuery.textScalerOf(context);
        final columns = LooktaBreakpoints.editorialColumns(
          availableWidth: constraints.maxWidth,
          textScaler: textScaler,
        );
        final spacing = constraints.maxWidth < 500 ? 12.0 : 20.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return GridView.builder(
          key: const ValueKey('product-grid-skeleton'),
          shrinkWrap: true,
          // Without this a grid adds the system bars' insets to its own.
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: Gap.lg,
            crossAxisSpacing: spacing,
            mainAxisExtent:
                itemWidth +
                productCopyExtent(context: context, badges: const {}),
          ),
          itemBuilder: (context, index) => const LooktaProductCardSkeleton(),
        );
      },
    );
  }
}
