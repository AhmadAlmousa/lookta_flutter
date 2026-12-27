import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../core/foundation/latin_digits.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_content_widgets.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../application/catalog_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/market_context.dart';

/// Gap between the price and the badge row.
const marketBadgeGap = 8.0;

/// Vertical padding inside one badge.
const marketBadgeVerticalPadding = 3.0;

/// Fixes a badge to one line of predictable height.
///
/// Forced, because a fallback font — Arabic glyphs on a Latin build — would
/// otherwise render a line taller than the row the grid already reserved.
StrutStyle marketBadgeStrut(TextStyle? style) => StrutStyle.fromTextStyle(
  style ?? const TextStyle(),
  forceStrutHeight: true,
);

/// Extra card height a badge row needs, or zero when no card will show one.
///
/// Card extents are fixed by the grid and the rail rather than measured, so a
/// row that appears only when market data exists has to be paid for only then.
/// The line is measured rather than guessed: the forced strut lets one glyph
/// stand for every label, at whatever size the shopper reads at.
double marketBadgeExtent({
  required BuildContext context,
  required Map<String, LiveMarket> badges,
}) {
  if (!badges.values.any((market) => market.hasMarketBadge)) {
    return 0;
  }
  final style = Theme.of(context).textTheme.labelSmall;
  final line = TextPainter(
    text: TextSpan(text: 'x', style: style),
    strutStyle: marketBadgeStrut(style),
    textScaler: MediaQuery.textScalerOf(context),
    textDirection: Directionality.of(context),
  )..layout();
  return marketBadgeGap + marketBadgeVerticalPadding * 2 + line.height;
}

/// Tactile editorial card for an approved product.
class ProductCard extends ConsumerStatefulWidget {
  /// Creates a product card.
  const ProductCard({
    required this.product,
    this.compact = false,
    this.placement,
    this.campaignId,
    this.market,
    super.key,
  });

  /// Product rendered by the card.
  final CatalogItem product;

  /// Whether the card should use its horizontal list layout.
  final bool compact;

  /// Surface the shopper is entering the product from.
  final String? placement;

  /// Campaign attribution carried by this surface, when it has one.
  final String? campaignId;

  /// Current market observation for this product, when one has been made.
  final LiveMarket? market;

  /// Canonical product route carrying this card's entry attribution.
  String get destination {
    final query = <String, String>{
      'placement': ?placement,
      'campaign': ?campaignId,
    };
    final path = '/product/${product.slug}';
    return query.isEmpty
        ? path
        : Uri(path: path, queryParameters: query).toString();
  }

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final likes = ref.watch(guestLikesProvider);
    final isLiked = likes.asData?.value.contains(widget.product.id) ?? false;
    final radius = BorderRadius.circular(
      _pressed ? context.shapes.small : context.shapes.medium,
    );
    final duration = context.motion.effective(context, context.motion.medium);

    return Semantics(
      container: true,
      button: true,
      label: widget.product.title(languageCode),
      explicitChildNodes: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: duration,
          curve: context.motion.spatial,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: radius,
            boxShadow: _hovered
                ? context.elevation.level2
                : context.elevation.level1,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radius,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              onTap: () => context.push(widget.destination),
              child: widget.compact
                  ? _HorizontalContent(
                      product: widget.product,
                      languageCode: languageCode,
                      isLiked: isLiked,
                      onLike: _toggleLike,
                      market: widget.market,
                    )
                  : _VerticalContent(
                      product: widget.product,
                      languageCode: languageCode,
                      isLiked: isLiked,
                      onLike: _toggleLike,
                      market: widget.market,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleLike() async {
    try {
      await ref.read(guestLikesProvider.notifier).toggle(widget.product.id);
    } on Object {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.likesSyncFailed)));
    }
  }
}

class _VerticalContent extends StatelessWidget {
  const _VerticalContent({
    required this.product,
    required this.languageCode,
    required this.isLiked,
    required this.onLike,
    required this.market,
  });

  final CatalogItem product;
  final String languageCode;
  final bool isLiked;
  final VoidCallback onLike;
  final LiveMarket? market;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: _ProductImage(
            product: product,
            languageCode: languageCode,
            isLiked: isLiked,
            onLike: onLike,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 17),
            child: _ProductCopy(
              product: product,
              languageCode: languageCode,
              isLiked: isLiked,
              market: market,
            ),
          ),
        ),
      ],
    );
  }
}

class _HorizontalContent extends StatelessWidget {
  const _HorizontalContent({
    required this.product,
    required this.languageCode,
    required this.isLiked,
    required this.onLike,
    required this.market,
  });

  final CatalogItem product;
  final String languageCode;
  final bool isLiked;
  final VoidCallback onLike;
  final LiveMarket? market;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final imageExtent = 126 + (scale - 1) * 34;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: imageExtent,
            child: _ProductImage(
              product: product,
              languageCode: languageCode,
              isLiked: isLiked,
              onLike: onLike,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: _ProductCopy(
                product: product,
                languageCode: languageCode,
                isLiked: isLiked,
                market: market,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({
    required this.product,
    required this.languageCode,
    required this.isLiked,
    required this.onLike,
  });

  final CatalogItem product;
  final String languageCode;
  final bool isLiked;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final alignment = switch (product.slug) {
      'mushroom-table-lamp' => Alignment.centerRight,
      'sand-studio-headphones' => const Alignment(0.75, 0.45),
      'amber-room-scent' => const Alignment(0.1, 0.2),
      _ => const Alignment(0.25, 0.85),
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        product.imageUrl == null
            ? LooktaImage.asset(
                'assets/images/lookta_folio_hero.png',
                semanticLabel: product.title(languageCode),
                fit: BoxFit.cover,
                alignment: alignment,
                borderRadius: BorderRadius.circular(context.shapes.medium - 1),
              )
            : LooktaImage.network(
                product.imageUrl!,
                semanticLabel: product.title(languageCode),
                fit: BoxFit.cover,
                crop: product.imageCrop,
                borderRadius: BorderRadius.circular(context.shapes.medium - 1),
              ),
        PositionedDirectional(
          top: 4,
          end: 4,
          child: LooktaSaveButton(
            isSaved: isLiked,
            onPressed: onLike,
            onImage: true,
          ),
        ),
        // The Curator rating reads in the corner of the picture rather than as
        // a bordered pill under the price: at card size the pill was mostly
        // chrome, and it competed with the two marketplace signals the
        // guardrail requires it to stay distinguishable from. The accessible
        // label is unchanged, so a screen reader still hears which of the
        // three this is.
        if (product.curatorRating case final rating?)
          PositionedDirectional(
            bottom: 8,
            start: 10,
            child: Semantics(
              label: context.l10n.curatorRating(rating.value.toString()),
              readOnly: true,
              child: ExcludeSemantics(
                child: Text(
                  '${rating.value} / 5',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    shadows: onImageShadows,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProductCopy extends StatelessWidget {
  const _ProductCopy({
    required this.product,
    required this.languageCode,
    required this.isLiked,
    required this.market,
  });

  final CatalogItem product;
  final String languageCode;
  final bool isLiked;
  final LiveMarket? market;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The Curator rating moved onto the image, so this row now carries only
    // the marketplace signal — which was always the fallback, and is now the
    // only thing a pill here can mean.
    final signal = product.thirtyDayOrders != null
        ? LooktaTrustSignal(
            kind: LooktaTrustSignalKind.orderVolume,
            label: l10n.ordersThirtyDays(product.thirtyDayOrders!),
            compact: true,
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                product.category(languageCode),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (isLiked)
              Icon(
                Icons.bookmark,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
                semanticLabel: l10n.saved,
              ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          product.title(languageCode),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.32,
          ),
        ),
        const SizedBox(height: 8),
        LooktaCurrencyText(
          money: product.price,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (market case final observation? when observation.hasMarketBadge) ...[
          const SizedBox(height: marketBadgeGap),
          _MarketBadges(market: observation),
        ],
        if (signal != null) ...[
          const SizedBox(height: 9),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: signal,
          ),
        ],
      ],
    );
  }
}

/// Shipping and delivery facts observed for the shopper's current market.
///
/// The observation time is never dropped: it rides the tooltip and the
/// accessible label, so a cached quote can never read as one taken now.
class _MarketBadges extends StatelessWidget {
  const _MarketBadges({required this.market});

  final LiveMarket market;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final shipping = market.hasFreeShipping
        ? l10n.deliveryFreeShipping
        : market.shipping == null
        ? null
        : l10n.shippingCostBadge(
            market.shipping!.format(locale.languageCode),
            market.shipping!.currency,
          );
    final labels = <String>[?shipping, ?_estimate(l10n)];
    final observed = l10n.observedAt(
      LatinDigits.dateTime(locale.toString(), market.observedAt.toLocal()),
    );
    return Tooltip(
      message: observed,
      child: Semantics(
        label: '${labels.join('. ')}. $observed',
        excludeSemantics: true,
        // A row rather than a wrap: the grid commits to a card's height before
        // a card renders, so a badge that could take a second line would take
        // it out of the copy below.
        child: Row(
          children: <Widget>[
            for (final (index, label) in labels.indexed) ...[
              if (index > 0) const SizedBox(width: 6),
              Flexible(
                child: _Badge(
                  label: label,
                  emphasized: market.hasFreeShipping && label == shipping,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _estimate(AppLocalizations l10n) {
    final minimum = market.deliveryMinDays;
    final maximum = market.deliveryMaxDays;
    if (minimum == null) {
      return null;
    }
    if (maximum == null || maximum == minimum) {
      return l10n.deliveryEstimateSingle(minimum);
    }
    return l10n.deliveryEstimate(minimum, maximum);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.emphasized});

  final String label;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final accent = emphasized
        ? context.semantics.success
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final style = Theme.of(context).textTheme.labelSmall;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: marketBadgeVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        strutStyle: marketBadgeStrut(style),
        style: style?.copyWith(color: accent, fontWeight: FontWeight.w600),
      ),
    );
  }
}
