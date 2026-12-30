/// Renders a composed Home: blocks flowing into a twelve-column grid.
///
/// Blocks *flow* rather than being absolutely positioned. That is not an
/// implementation shortcut — it is what makes the editor tractable, because
/// reordering a two-dimensional layout stays a one-dimensional list operation.
/// See decision 36.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/block_style.dart';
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
///
/// Rows are built as they come into view. A row of products sits on its own
/// ground, and neighbouring ones alternate, so each has a visible edge.
class SliverHomeGrid extends StatelessWidget {
  /// Creates the grid.
  const SliverHomeGrid({required this.sections, super.key});

  /// Blocks in the order they were authored.
  final List<DiscoverySection> sections;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final margin = Gap.margin(context);
      final available = constraints.crossAxisExtent - margin * 2;
      final breakpoint = HomeGridBreakpoint.of(available);
      final rows = _rows(sections, breakpoint);
      var products = 0;
      final toned = [
        for (final row in rows) _productsOnly(row.first) && (products++).isEven,
      ];
      return SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (context, index) => _HomeRow(
          sections: rows[index],
          available: available,
          breakpoint: breakpoint,
          margin: margin,
          toned: toned[index],
        ),
      );
    },
  );

  /// Fills each row in reading order until the next block no longer fits.
  static List<List<DiscoverySection>> _rows(
    List<DiscoverySection> sections,
    HomeGridBreakpoint breakpoint,
  ) {
    final rows = <List<DiscoverySection>>[];
    var used = breakpoint.columns;
    for (final section in sections) {
      if (_productsOnly(section) && section.products.isEmpty) continue;
      final span = _span(section, breakpoint);
      if (used + span > breakpoint.columns) {
        rows.add([]);
        used = 0;
      }
      rows.last.add(section);
      used += span;
    }
    return rows;
  }
}

int _span(DiscoverySection section, HomeGridBreakpoint breakpoint) =>
    collapsedSpan(
      section.columnSpan,
      breakpoint,
      fullWidth: section.presentation.isFullWidth,
    );

/// Whether a block is a named set of products rather than a picture.
bool _productsOnly(DiscoverySection section) => switch (section.presentation) {
  BlockPresentation.grid ||
  BlockPresentation.list ||
  BlockPresentation.rail ||
  BlockPresentation.carousel => true,
  _ => false,
};

class _HomeRow extends StatelessWidget {
  const _HomeRow({
    required this.sections,
    required this.available,
    required this.breakpoint,
    required this.margin,
    required this.toned,
  });

  final List<DiscoverySection> sections;
  final double available;
  final HomeGridBreakpoint breakpoint;
  final double margin;
  final bool toned;

  @override
  Widget build(BuildContext context) {
    final alone = sections.length == 1 && _productsOnly(sections.first);
    return ColoredBox(
      color: toned ? context.palette.band : context.palette.paper,
      child: Padding(
        padding: EdgeInsets.only(bottom: alone ? Gap.xl : _gap),
        child: alone
            ? HomeBlock(section: sections.first, margin: margin)
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (index, section) in sections.indexed) ...[
                      if (index > 0) const SizedBox(width: _gap),
                      SizedBox(
                        width: blockWidth(
                          available: available,
                          span: _span(section, breakpoint),
                          breakpoint: breakpoint,
                          gap: _gap,
                        ),
                        child: HomeBlock(section: section),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

/// One block, drawn the way its presentation says.
class HomeBlock extends StatelessWidget {
  /// Creates a block.
  const HomeBlock({required this.section, this.margin = 0, super.key});

  /// The block to draw.
  final DiscoverySection section;

  /// Space at both sides, for a titled block that owns its whole row.
  final double margin;

  @override
  Widget build(BuildContext context) => switch (section.presentation) {
    BlockPresentation.tile => _BlockArtwork(section: section),
    BlockPresentation.banner => _BlockArtwork(section: section, wide: true),
    // A spotlight is a banner of one product: the same artwork treatment, with
    // the editorial reason it was chosen rather than a section description.
    BlockPresentation.spotlight => _BlockArtwork(section: section, wide: true),
    BlockPresentation.marquee => _BlockMarquee(section: section),
    BlockPresentation.grid => _BlockProducts(
      section: section,
      layout: _ProductLayout.grid,
      margin: margin,
    ),
    BlockPresentation.list => _BlockProducts(
      section: section,
      layout: _ProductLayout.list,
      margin: margin,
    ),
    // A carousel advances itself; until that animation exists it is a rail,
    // which is the same content and the same gesture without the timer.
    BlockPresentation.rail || BlockPresentation.carousel => _BlockProducts(
      section: section,
      layout: _ProductLayout.rail,
      margin: margin,
    ),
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

/// A picture with its title on it: tile, banner and spotlight alike.
///
/// One widget rather than three, because the three differ only in how tall
/// they are and how much copy they carry. Everything else about them — the
/// artwork, the overlay, where the title sits, how large it is — is authored
/// in [BlockStyle], and three copies of that resolution would drift.
class _BlockArtwork extends StatelessWidget {
  const _BlockArtwork({required this.section, this.wide = false});

  final DiscoverySection section;

  /// Whether the block carries supporting copy under its title.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final style = section.style;
    final radius = style.corner.resolve(context);
    final tappable = _hasDestination(section);
    // A banner needs room for its copy; one row leaves none, and a banner
    // without copy is a tile.
    final rows = wide && section.rowSpan < 2 ? 2 : section.rowSpan;
    final title = _BlockTitle(section: section, wide: wide);

    final body = Stack(
      fit: StackFit.expand,
      children: [
        if (style.surface == BlockSurface.accentWash)
          DecoratedBox(
            decoration: BoxDecoration(
              color:
                  (style.accent.resolve(context) ??
                          Theme.of(context).colorScheme.primary)
                      .withValues(alpha: 0.14),
            ),
          ),
        if (section.imageUrl case final url?)
          LooktaImage.network(
            url,
            semanticLabel: '',
            fit: style.imageFit,
            alignment: style.focal.alignmentIn(context),
          ),
        // Never absent behind overlaid text: white type on a photograph
        // nobody chose for its contrast is the one failure the theme cannot
        // prevent, so `effectiveOverlay` refuses to turn it off there.
        if (style.textPlacement.isOverImage)
          if (style.effectiveOverlay.decoration() case final decoration?)
            DecoratedBox(decoration: decoration),
        if (style.textPlacement.isOverImage)
          Padding(
            padding: EdgeInsets.all(wide ? 24 : 16),
            child: Align(
              alignment: style.textPlacement.alignment,
              child: title,
            ),
          ),
      ],
    );

    return Semantics(
      button: tappable,
      label: section.title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: style.emphasis.resolve(context),
        ),
        child: Material(
          color: _surfaceColor(context, style),
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: tappable ? () => _open(context, section) : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The aspect wins over the row span when one was chosen: an
                // author asking for a square meant a square.
                if (style.aspect.ratio case final ratio?)
                  AspectRatio(aspectRatio: ratio, child: body)
                // The row span is the height of the *whole* block, not of its
                // artwork. A title below the image therefore takes its share
                // from the image rather than adding to the total — otherwise
                // the block overflows whatever bounded it, which is exactly
                // what the edit canvas does.
                else if (style.textPlacement.isOverImage)
                  SizedBox(height: rows * _rowUnit, child: body)
                else
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: rows * _rowUnit,
                        minHeight: _rowUnit * 0.6,
                      ),
                      child: body,
                    ),
                  ),
                if (!style.textPlacement.isOverImage)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: title,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _surfaceColor(BuildContext context, BlockStyle style) =>
    switch (style.surface) {
      BlockSurface.paper => Theme.of(context).colorScheme.surface,
      BlockSurface.card => Theme.of(context).colorScheme.surfaceContainerLow,
      BlockSurface.accentWash || BlockSurface.image => Colors.transparent,
      BlockSurface.sunk => Theme.of(context).colorScheme.surfaceContainer,
    };

/// A block's title, and its supporting copy where there is room for it.
class _BlockTitle extends StatelessWidget {
  const _BlockTitle({required this.section, required this.wide});

  final DiscoverySection section;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final style = section.style;
    final overImage = style.textPlacement.isOverImage;
    // White only where the overlay guarantees a dark ground beneath it.
    final ink = overImage
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final muted = overImage
        ? Colors.white.withValues(alpha: 0.86)
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          maxLines: wide ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: style.textScale
              .resolve(context)
              ?.copyWith(color: ink, fontWeight: FontWeight.w800),
        ),
        if (wide && section.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            section.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ],
      ],
    );
  }
}

/// A strip of running text, for an announcement rather than a product.
///
/// Static rather than scrolling: moving text is unreadable to some people and
/// unusable to others, and `prefers-reduced-motion` would turn it off for them
/// anyway — leaving a design that only works for part of the audience. It
/// wraps instead.
class _BlockMarquee extends StatelessWidget {
  const _BlockMarquee({required this.section});

  final DiscoverySection section;

  @override
  Widget build(BuildContext context) {
    final accent =
        section.style.accent.resolve(context) ??
        Theme.of(context).colorScheme.primary;
    final tappable = _hasDestination(section);
    return Semantics(
      button: tappable,
      child: Material(
        color: accent.withValues(alpha: 0.14),
        borderRadius: section.style.corner.resolve(context),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: tappable ? () => _open(context, section) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.campaign_outlined, size: 20, color: accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    section.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (tappable) const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled section of product cards, scrolling sideways or wrapped.
///
/// This is what every homepage section was before blocks existed, which is why
/// it keeps the heading, the supporting line and the "view all" action: a
/// layout that has not been re-composed yet still reads exactly as it did.
enum _ProductLayout { rail, grid, list }

class _BlockProducts extends ConsumerWidget {
  const _BlockProducts({
    required this.section,
    required this.layout,
    required this.margin,
  });

  final DiscoverySection section;
  final _ProductLayout layout;
  final double margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (section.products.isEmpty) return const SizedBox.shrink();
    final content = switch (layout) {
      _ProductLayout.grid => ProductGrid(
        products: section.products,
        placement: 'home_section',
      ),
      _ProductLayout.list => _ProductList(products: section.products),
      _ProductLayout.rail => ProductRail(products: section.products),
    };
    // "View all" is a style switch rather than an assumption, because a block
    // can be the whole of what it points at — a collection of four in a grid
    // of four has nothing more to show.
    final showAction = section.style.showViewAll && _hasDestination(section);
    return LooktaSection(
      title: section.title,
      spot: SpotInk.forSubject(section.id),
      margin: margin,
      body: section.description.isEmpty ? null : section.description,
      actionLabel: showAction ? context.l10n.viewAll : null,
      onAction: showAction ? () => _open(context, section) : null,
      child: content,
    );
  }
}

/// Compact rows: artwork, title, and one line of detail.
///
/// The presentation for a narrow block that still has to say what is in it.
/// A grid at four columns gives each card about eighty points of width, which
/// is a picture and no title; a list gives the title the width instead.
class _ProductList extends StatelessWidget {
  const _ProductList({required this.products});

  final List<CatalogItem> products;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final product in products)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: const BorderRadius.all(Corner.photo),
              onTap: () => context.push('/product/${product.slug}'),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: product.imageUrl == null
                        ? const LooktaSkeleton(width: 56, height: 56)
                        : LooktaImage.network(
                            product.imageUrl!,
                            semanticLabel: '',
                            borderRadius: const BorderRadius.all(Corner.photo),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      product.title(
                        Localizations.localeOf(context).languageCode,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Product cards in a horizontal scroller, or a grid once there is room.
///
/// Public because the following feed is the same shape of thing — a titled
/// row of cards — and two implementations of one rail would drift in exactly
/// the height arithmetic below.
class ProductRail extends ConsumerWidget {
  /// Creates a rail.
  const ProductRail({
    required this.products,
    this.placement = 'home_rail',
    this.gridPlacement = 'home_section',
    this.campaignId,
    super.key,
  });

  /// Cards in reading order.
  final List<CatalogItem> products;

  /// Surface a card is entered from while the rail is a rail.
  final String placement;

  /// Surface a card is entered from once the rail becomes a grid.
  final String gridPlacement;

  /// Campaign attribution this surface carries, when it has one.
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
        if (constraints.maxWidth >= LooktaBreakpoints.expanded) {
          return ProductGrid(
            products: products,
            placement: gridPlacement,
            campaignId: campaignId,
          );
        }
        // The rail's height is computed rather than fixed because a card's
        // height follows its own text at the reader's chosen scale; a constant
        // here clips the title for anyone who enlarged it.
        final itemWidth = (constraints.maxWidth * 0.62).clamp(200.0, 280.0);
        final itemHeight =
            itemWidth + productCopyExtent(context: context, badges: badges);
        return SizedBox(
          height: itemHeight,
          child: ListView.separated(
            key: const ValueKey('responsive-product-rail'),
            // Cards run off the edge of the screen, not of the page margin.
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) => SizedBox(
              width: itemWidth,
              child: ProductCard(
                product: products[index],
                placement: placement,
                campaignId: campaignId,
                market: badges[products[index].id],
              ),
            ),
          ),
        );
      },
    );
  }
}
