import 'package:flutter/material.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../domain/catalog_item.dart';
import 'product_card.dart';

/// Responsive two, three, or four-column approved-product grid.
class ProductGrid extends StatelessWidget {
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
        final scale = textScaler.scale(1).clamp(1.0, 2.4);
        final copyHeight = 190 + (scale - 1) * 120;
        return GridView.builder(
          key: const ValueKey('product-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: itemWidth + copyHeight,
          ),
          itemBuilder: (context, index) => ProductCard(
            product: products[index],
            placement: placement,
            campaignId: campaignId,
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
        final scale = textScaler.scale(1).clamp(1.0, 2.4);
        return GridView.builder(
          key: const ValueKey('product-grid-skeleton'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: itemWidth + 190 + (scale - 1) * 120,
          ),
          itemBuilder: (context, index) => const LooktaProductCardSkeleton(),
        );
      },
    );
  }
}
