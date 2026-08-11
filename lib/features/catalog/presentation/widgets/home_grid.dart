/// Renders a composed Home: blocks flowing into a twelve-column grid.
///
/// Blocks *flow* rather than being absolutely positioned. That is not an
/// implementation shortcut — it is what makes the editor tractable, because
/// reordering a two-dimensional layout stays a one-dimensional list operation.
/// See decision 36.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/discovery_models.dart';
import '../../domain/homepage_grid.dart';
import '../../domain/market_context.dart';
import 'product_card.dart';
import 'product_grid.dart';

/// Space between two columns, and between two rows.
const _gap = 14.0;

/// Height of one row unit, before the block's `rowSpan` multiplies it.
///
/// Only the presentations that declare a height use it. A rail and a grid are
/// as tall as their contents, because a product card's height is decided by
/// its own text at the reader's chosen scale, not by a layout.
const _rowUnit = 104.0;

/// One composed Home, laid out by span.
class HomeGrid extends StatelessWidget {
  /// Creates the grid.
  const HomeGrid({required this.sections, super.key});

  /// Blocks in the order they were authored.
  final List<DiscoverySection> sections;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final breakpoint = HomeGridBreakpoint.of(constraints.maxWidth);
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final section in sections)
              SizedBox(
                width: blockWidth(
                  available: constraints.maxWidth,
                  span: collapsedSpan(
                    section.columnSpan,
                    breakpoint,
                    fullWidth: section.presentation.isFullWidth,
                  ),
                  breakpoint: breakpoint,
                  gap: _gap,
                ),
                child: HomeBlock(section: section),
              ),
          ],
        );
      },
    );
  }
}

/// One block, drawn the way its presentation says.
class HomeBlock extends StatelessWidget {
  /// Creates a block.
  const HomeBlock({required this.section, super.key});

  /// The block to draw.
  final DiscoverySection section;

  @override
  Widget build(BuildContext context) => switch (section.presentation) {
    BlockPresentation.tile => _BlockTile(section: section),
    BlockPresentation.banner => _BlockBanner(section: section),
    BlockPresentation.grid => _BlockProducts(section: section, asGrid: true),
    BlockPresentation.rail => _BlockProducts(section: section, asGrid: false),
  };
}

/// Opens a block's destination, when it has one.
///
/// A block with nothing to open is not a link and does not pretend to be: it
/// gets no tap target, no pointer cursor, and no button semantics.
void _open(BuildContext context, DiscoverySection section) {
  final destination = section.media?.destination ?? section.destination;
  if (destination == null || destination.isEmpty) return;
  context.push(destination);
}

bool _hasDestination(DiscoverySection section) {
  final destination = section.media?.destination ?? section.destination;
  return destination != null && destination.isNotEmpty;
}

/// A picture with its title over it, sized by its span.
class _BlockTile extends StatelessWidget {
  const _BlockTile({required this.section});

  final DiscoverySection section;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.lookta.cardRadius);
    final tappable = _hasDestination(section);
    return Semantics(
      button: tappable,
      label: section.title,
      child: SizedBox(
        height: section.rowSpan * _rowUnit,
        child: Material(
          color: context.lookta.mutedSurface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: tappable ? () => _open(context, section) : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (section.imageUrl case final url?)
                  LooktaImage.network(url, semanticLabel: ''),
                // The scrim is not decoration. Title text sits over a
                // photograph nobody chose for its contrast, and it is the one
                // failure the theme cannot prevent on its own.
                const _TitleScrim(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: _OverlayTitle(section: section),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A wide picture with its title and supporting copy over it.
class _BlockBanner extends StatelessWidget {
  const _BlockBanner({required this.section});

  final DiscoverySection section;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.lookta.cardRadius);
    final tappable = _hasDestination(section);
    return Semantics(
      button: tappable,
      label: section.title,
      child: SizedBox(
        // A banner is at least two rows tall whatever it was authored as:
        // one row leaves no room for the copy that distinguishes it from a
        // tile, and a banner without copy is a tile.
        height: (section.rowSpan < 2 ? 2 : section.rowSpan) * _rowUnit,
        child: Material(
          color: context.lookta.mutedSurface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: tappable ? () => _open(context, section) : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (section.imageUrl case final url?)
                  LooktaImage.network(url, semanticLabel: ''),
                const _TitleScrim(),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OverlayTitle(section: section, large: true),
                        if (section.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            section.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.white),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The gradient that keeps overlaid text legible on an unknown photograph.
class _TitleScrim extends StatelessWidget {
  const _TitleScrim();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        // Directional so it mirrors in Arabic along with the text it protects.
        gradient: LinearGradient(
          begin: AlignmentDirectional.bottomStart,
          end: AlignmentDirectional.topEnd,
          colors: [
            Colors.black.withValues(alpha: 0.72),
            Colors.black.withValues(alpha: 0.12),
          ],
        ),
      ),
    );
  }
}

class _OverlayTitle extends StatelessWidget {
  const _OverlayTitle({required this.section, this.large = false});

  final DiscoverySection section;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      section.title,
      maxLines: large ? 2 : 3,
      overflow: TextOverflow.ellipsis,
      style:
          (large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
    );
  }
}

/// A titled section of product cards, scrolling sideways or wrapped.
///
/// This is what every homepage section was before blocks existed, which is why
/// it keeps the heading, the supporting line and the "view all" action: a
/// layout that has not been re-composed yet still reads exactly as it did.
class _BlockProducts extends ConsumerWidget {
  const _BlockProducts({required this.section, required this.asGrid});

  final DiscoverySection section;
  final bool asGrid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (section.products.isEmpty) return const SizedBox.shrink();
    final content = asGrid
        ? ProductGrid(products: section.products, placement: 'home_section')
        : ProductRail(products: section.products);
    return LooktaSection(
      title: section.title,
      body: section.description.isEmpty ? null : section.description,
      actionLabel: _hasDestination(section) ? context.l10n.viewAll : null,
      onAction: _hasDestination(section) ? () => _open(context, section) : null,
      child: content,
    );
  }
}

/// Product cards in a horizontal scroller, or a grid once there is room.
/// Product cards in a horizontal scroller, or a grid once there is room.
///
/// Public because the following feed is the same shape of thing — a titled
/// row of cards — and two implementations of one rail would drift in exactly
/// the height arithmetic below.
class ProductRail extends ConsumerWidget {
  /// Creates a rail.
  const ProductRail({required this.products, super.key});

  /// Cards in reading order.
  final List<CatalogItem> products;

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
        if (constraints.maxWidth >= LooktaBreakpoints.expanded) {
          return ProductGrid(products: products, placement: 'home_section');
        }
        // The rail's height is computed rather than fixed because a card's
        // height follows its own text at the reader's chosen scale; a constant
        // here clips the title for anyone who enlarged it.
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 2.4);
        final itemWidth = (constraints.maxWidth * 0.76).clamp(224.0, 310.0);
        final itemHeight =
            itemWidth +
            190 +
            (textScale - 1) * 120 +
            marketBadgeExtent(context: context, badges: badges);
        return SizedBox(
          height: itemHeight,
          child: ListView.separated(
            key: const ValueKey('responsive-product-rail'),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) => SizedBox(
              width: itemWidth,
              child: ProductCard(
                product: products[index],
                placement: 'home_rail',
                market: badges[products[index].id],
              ),
            ),
          ),
        );
      },
    );
  }
}
