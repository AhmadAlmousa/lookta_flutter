import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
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

/// The ink a product's prices and names are written in.
extension CatalogItemInk on CatalogItem {
  /// The ink of its category.
  SpotInk? get spot =>
      SpotInk.forSubject(categoryId.isEmpty ? categoryEn : categoryId);
}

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

/// Room a card needs beneath its square photograph.
///
/// A grid and a rail both fix a card's height before the card exists, so the
/// arithmetic lives here, beside the words it has to fit: a category, two
/// lines of title, a price and an order count.
double productCopyExtent({
  required BuildContext context,
  required Map<String, LiveMarket> badges,
}) {
  final type = context.type;
  final scaler = MediaQuery.textScalerOf(context);
  double lines(TextStyle style, int count) =>
      scaler.scale(style.fontSize!) * style.height! * count;
  return Gap.sm +
      lines(type.caption, 2) +
      lines(type.label, 3) +
      Gap.xs * 2 +
      marketBadgeExtent(context: context, badges: badges);
}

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
  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final title = product.title(Localizations.localeOf(context).languageCode);
    final likes = ref.watch(guestLikesProvider);
    final saved = likes.asData?.value.contains(product.id) ?? false;
    final photo = CatchFrame(
      caught: saved,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Corner.photo),
        child: _ProductImage(product: product, title: title),
      ),
    );
    final words = _ProductCopy(
      product: product,
      market: widget.market,
      save: LooktaSaveButton(
        isSaved: saved,
        title: title,
        onPressed: _toggleLike,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Pressable(
        onTap: () => context.push(widget.destination),
        child: widget.compact
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox.square(dimension: 112, child: photo),
                  const SizedBox(width: Gap.md),
                  Expanded(child: words),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(aspectRatio: 1, child: photo),
                  const SizedBox(height: Gap.sm),
                  words,
                ],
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

/// A product's photograph, framed as its curator framed it.
class CatalogItemPhoto extends StatelessWidget {
  /// Creates the photograph. An empty [label] marks it as decorative.
  const CatalogItemPhoto(this.product, {this.label = '', super.key});

  /// Whose photograph it is.
  final CatalogItem product;

  /// Spoken description.
  final String label;

  @override
  Widget build(BuildContext context) => product.imageUrl == null
      ? LooktaImage.asset(
          _demoPhoto,
          semanticLabel: label,
          alignment: product._demoCorner,
        )
      : LooktaImage.network(
          product.imageUrl!,
          semanticLabel: label,
          crop: product.imageCrop,
        );
}

const _demoPhoto = 'assets/images/lookta_folio_hero.png';

/// Products as the design system's photographs.
extension CatalogItemFindPhoto on CatalogItem {
  /// The demo products share one photograph and each looks at its own corner.
  Alignment get _demoCorner => switch (slug) {
    'mushroom-table-lamp' => Alignment.centerRight,
    'sand-studio-headphones' => const Alignment(0.75, 0.45),
    'amber-room-scent' => const Alignment(0.1, 0.2),
    _ => const Alignment(0.25, 0.85),
  };

  /// This product for a small mosaic, on [plate] until it loads.
  ///
  /// The source's pixel size is not published, so a common one stands in. It
  /// only bounds how large the photograph is decoded.
  FindPhoto photo(Color plate) => FindPhoto(
    image: imageUrl == null
        ? const AssetImage(_demoPhoto) as ImageProvider
        : CachedNetworkImageProvider(imageUrl!),
    plate: plate,
    size: const Size.square(800),
    focal: imageUrl == null
        ? _demoCorner
        : imageCrop?.alignment ?? Alignment.center,
  );
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.product, required this.title});

  final CatalogItem product;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CatalogItemPhoto(product, label: title),
        // The Curator rating reads on the picture, away from the marketplace's
        // own figures, which it must never be mistaken for.
        if (product.curatorRating case final rating?)
          PositionedDirectional(
            bottom: Gap.xs,
            start: Gap.sm,
            child: Semantics(
              label: context.l10n.curatorRating(rating.value.toString()),
              readOnly: true,
              child: ExcludeSemantics(
                child: Text(
                  '${rating.value} / 5',
                  textDirection: TextDirection.ltr,
                  style: context.type.label.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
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
    required this.market,
    required this.save,
  });

  final CatalogItem product;
  final LiveMarket? market;

  /// Sits beside the name; the lines under it keep the card's full width.
  final Widget save;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final languageCode = Localizations.localeOf(context).languageCode;
    final ink = context.palette.spot(product.spot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category(languageCode),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.caption.tint(ink),
                  ),
                  Text(
                    product.title(languageCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.label,
                  ),
                ],
              ),
            ),
            save,
          ],
        ),
        const SizedBox(height: Gap.xxs),
        // One line at any text size: a wrapped price outgrows the card.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: LooktaCurrencyText(
            money: product.price,
            style: type.label.copyWith(
              color: ink,
              fontWeight: const FontWeight(600),
            ),
          ),
        ),
        if (market case final observation? when observation.hasMarketBadge) ...[
          const SizedBox(height: marketBadgeGap),
          _MarketBadges(market: observation),
        ],
        if (product.thirtyDayOrders case final orders?)
          LooktaTrustSignal(
            kind: LooktaTrustSignalKind.orderVolume,
            label: context.l10n.ordersThirtyDays(orders),
            compact: true,
          ),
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
