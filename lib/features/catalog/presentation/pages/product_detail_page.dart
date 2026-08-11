import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/app_config.dart';
import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../app/theme/theme_controller.dart';
import '../../../../core/transport/contract_validation.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_content_widgets.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../engagement/presentation/product_watch_button.dart';
import '../../application/catalog_providers.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/product_detail.dart';
import '../../domain/product_event.dart';
import '../widgets/product_content_blocks.dart';
import '../widgets/product_gallery.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_market_modules.dart';
import '../widgets/product_role_actions.dart';

/// Approved-product detail route with a navigation-free editorial shell.
class ProductDetailPage extends ConsumerStatefulWidget {
  /// Creates a product detail page for [slug].
  const ProductDetailPage({
    required this.slug,
    this.placement,
    this.campaignId,
    super.key,
  });

  /// Canonical approved product slug.
  final String slug;

  /// Where the shopper entered the product from, retained for attribution.
  final String? placement;

  /// Campaign the shopper entered from, retained for attribution.
  final String? campaignId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  final _scrollController = ScrollController();

  /// Fractional gallery page, written by `ProductGallery` on every frame of a
  /// swipe and read only by the backdrop.
  final _galleryPosition = ValueNotifier<double>(0);

  /// How far the page has scrolled, read only by the backdrop.
  ///
  /// A notifier rather than state: this changes on every scroll frame, and the
  /// backdrop is the only thing that cares. Rebuilding the product page for it
  /// would rebuild the gallery, the market modules and the related grid to move
  /// a tint.
  final _scrollOffset = ValueNotifier<double>(0);
  bool _showCompactTitle = false;
  String? _loggedProductId;

  String get _placement => widget.placement ?? 'product_detail';

  /// Campaign attribution, kept only when the deep link carried a real one.
  ///
  /// The value arrives from a public URL, and both the event RPC and
  /// `affiliate-link` reject anything that is not an identifier, so an
  /// invented one would break the outbound action rather than mislabel it.
  String? get _campaignId {
    final value = widget.campaignId;
    return value != null && ContractValidation.isUuid(value) ? value : null;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    // Clamped at zero so an overscroll bounce cannot drag the backdrop band
    // down over the page it is supposed to be leaving.
    _scrollOffset.value = offset < 0 ? 0 : offset;
    final shouldShow = offset >= 320;
    if (shouldShow != _showCompactTitle) {
      setState(() => _showCompactTitle = shouldShow);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _galleryPosition.dispose();
    _scrollOffset.dispose();
    super.dispose();
  }

  /// Records the view once the product resolves, without blocking the build.
  void _logView(ProductDetail product) {
    if (_loggedProductId == product.id) {
      return;
    }
    _loggedProductId = product.id;
    unawaited(
      ref
          .read(productEventRecorderProvider)
          .record(
            product.id,
            ProductEventType.view,
            placement: _placement,
            campaignId: _campaignId,
          ),
    );
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(productDetailProvider(widget.slug))
      ..invalidate(liveMarketProvider(_loggedProductId ?? ''))
      ..invalidate(productPromotionsProvider(_loggedProductId ?? ''));
    await ref.read(productDetailProvider(widget.slug).future);
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productDetailProvider(widget.slug));
    final value = product.asData?.value;
    if (value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _logView(value));
    }
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      extendBody: value != null,
      appBar: AppBar(
        title: value == null
            ? null
            : AnimatedOpacity(
                opacity: _showCompactTitle ? 1 : 0,
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                child: _CompactProductTitle(product: value),
              ),
        actions: [
          if (value != null)
            ProductWatchButton(
              productId: value.id,
              returnTo: '/product/${widget.slug}',
            ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).shareButtonLabel,
            onPressed: value == null ? null : () => unawaited(_share(value)),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          if (value != null)
            _AmbientBackdrop(
              imageUrls: [
                for (final item in value.gallery)
                  if (item.kind == ProductMediaKind.image && item.url != null)
                    item.url!,
              ],
              position: _galleryPosition,
              scrollOffset: _scrollOffset,
            ),
          product.when(
            data: (item) => item == null
                ? _Unavailable(onBack: () => Navigator.of(context).maybePop())
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: _ProductBody(
                      product: item,
                      placement: _placement,
                      campaignId: _campaignId,
                      scrollController: _scrollController,
                      galleryPosition: _galleryPosition,
                    ),
                  ),
            error: (error, stackTrace) => _ProductFailure(
              onRetry: () => ref.invalidate(productDetailProvider(widget.slug)),
            ),
            loading: () => const _ProductLoading(),
          ),
        ],
      ),
      bottomNavigationBar: value == null
          ? null
          : _StickyProductAction(
              product: value,
              placement: _placement,
              campaignId: _campaignId,
            ),
    );
  }

  /// Shares the product image, name, price, and Lookta deep link.
  ///
  /// Only values already on the editorial record are shared. Discount or
  /// shipping claims are deliberately omitted because they come from live
  /// market data that may have changed by the time the message is read.
  Future<void> _share(ProductDetail product) async {
    final config = ref.read(appConfigProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final link = '${config.siteUrl}/$languageCode/product/${widget.slug}';
    // The ISO code rather than the symbol, deliberately: this text leaves the
    // app for a messaging client that does not have our bundled font, where
    // the Riyal glyph would arrive as a literal `#`.
    final price = product.price?.format(languageCode);
    final text = [
      product.title,
      if (price != null)
        context.l10n.currencyPrice(price, product.price!.currency),
      link,
    ].join('\n');

    unawaited(
      ref
          .read(productEventRecorderProvider)
          .record(
            product.id,
            ProductEventType.share,
            placement: _placement,
            campaignId: _campaignId,
          ),
    );

    final image = product.gallery
        .where((item) => item.kind == ProductMediaKind.image)
        .firstOrNull
        ?.url;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          previewThumbnail: image == null ? null : XFile(image),
        ),
      );
    } on Object {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.shareProductFailed)));
    }
  }
}

/// Blurred tint behind the top of the page, following the gallery.
///
/// This used to be one image swapped on `onPageChanged` through the page's own
/// `setState`. Two things were wrong with that: the change was a hard cut that
/// arrived only once a swipe had settled, and rebuilding the whole product
/// detail per swipe was a lot of work for a tint. Now the two adjacent images
/// are stacked and cross-faded by the fractional page, with a small
/// counter-slide so the backdrop reads as behind the gallery rather than
/// glued to it — and nothing above this widget rebuilds.
///
/// It is a band at the top rather than a full-screen wash. Filling the viewport
/// put a tinted photograph behind the specification table, the review counts
/// and the related products, which is a long way from the image it is meant to
/// be the halo of; the band ends where the gallery does, fades out over its
/// last stretch, and scrolls up and away with the page so everything below the
/// fold is read against the plain surface.
class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop({
    required this.imageUrls,
    required this.position,
    required this.scrollOffset,
  });

  final List<String> imageUrls;
  final ValueListenable<double> position;

  /// Pixels the page has scrolled, which the band travels up by.
  final ValueListenable<double> scrollOffset;

  @override
  Widget build(BuildContext context) {
    if (imageUrls.isEmpty) return const SizedBox.shrink();
    // Reduced motion gets the settled image and no movement at all: this is
    // decorative, so the honest response to that preference is to stop.
    final still = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    // Tall enough to sit behind the gallery — which is a 0.92 aspect ratio of
    // the content width — and no taller, so the band ends with the thing it
    // is a halo of.
    final bandHeight = (size.width * 0.92 + 160).clamp(
      240.0,
      size.height * 0.85,
    );
    final tint = ExcludeSemantics(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: ValueListenableBuilder<double>(
          valueListenable: position,
          builder: (context, page, _) {
            final clamped = page.clamp(0, imageUrls.length - 1).toDouble();
            final lower = clamped.floor();
            final upper = clamped.ceil();
            final blend = clamped - lower;
            if (still || lower == upper) {
              return _AmbientLayer(
                url: imageUrls[clamped.round()],
                opacity: _ambientOpacity,
                shift: 0,
              );
            }
            return Stack(
              fit: StackFit.expand,
              children: [
                _AmbientLayer(
                  url: imageUrls[lower],
                  opacity: _ambientOpacity * (1 - blend),
                  shift: -blend * _ambientParallax,
                ),
                _AmbientLayer(
                  url: imageUrls[upper],
                  opacity: _ambientOpacity * blend,
                  shift: (1 - blend) * _ambientParallax,
                ),
              ],
            );
          },
        ),
      ),
    );

    return ValueListenableBuilder<double>(
      valueListenable: scrollOffset,
      builder: (context, offset, child) => Positioned(
        // The band is pinned to the content, not the viewport, so scrolling
        // carries it off the top instead of dragging it down the page.
        top: -offset,
        left: 0,
        right: 0,
        height: bandHeight,
        child: child!,
      ),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Opaque through the gallery, gone by the bottom edge: a hard cut
          // across a blurred photograph reads as a rendering fault.
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0, 0.55, 1],
        ).createShader(bounds),
        child: tint,
      ),
    );
  }
}

/// How much of the page the tint is allowed to be.
const _ambientOpacity = 0.22;

/// Logical pixels the backdrop slides against a full page of swipe.
///
/// Deliberately small. The backdrop is behind text; anything that reads as
/// motion in its own right competes with what the page is for.
const _ambientParallax = 28.0;

class _AmbientLayer extends StatelessWidget {
  const _AmbientLayer({
    required this.url,
    required this.opacity,
    required this.shift,
  });

  final String url;
  final double opacity;
  final double shift;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(shift, 0),
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.topCenter,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _CompactProductTitle extends StatelessWidget {
  const _CompactProductTitle({required this.product});

  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        LooktaCurrencyText(
          money: product.price,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _ProductBody extends ConsumerWidget {
  const _ProductBody({
    required this.product,
    required this.placement,
    required this.campaignId,
    required this.scrollController,
    required this.galleryPosition,
  });

  final ProductDetail product;
  final String placement;
  final String? campaignId;
  final ScrollController scrollController;
  final ValueNotifier<double> galleryPosition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      child: LooktaPage(
        maxWidth: 1120,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 210),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= LooktaBreakpoints.expanded &&
                MediaQuery.textScalerOf(context).scale(1) < 1.8;
            final gallery = ProductGallery(
              items: product.gallery,
              semanticLabel: product.title,
              heroTag: 'product-${product.id}',
              pagePosition: galleryPosition,
            );
            final details = _ProductDetails(product: product);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductBreadcrumb(product: product),
                const SizedBox(height: 18),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: gallery),
                      const SizedBox(width: 42),
                      Expanded(flex: 9, child: details),
                    ],
                  )
                else ...[
                  gallery,
                  const SizedBox(height: 28),
                  details,
                ],
                const SizedBox(height: 30),
                _ProductSupplementary(
                  product: product,
                  placement: placement,
                  campaignId: campaignId,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Identity, trust signals, editorial story, and live market modules.
class _ProductDetails extends ConsumerWidget {
  const _ProductDetails({required this.product});

  final ProductDetail product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final country = ref.watch(shippingCountryControllerProvider);
    return Column(
      key: const ValueKey('product-details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.category.name,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: context.lookta.coral),
        ),
        const SizedBox(height: 12),
        Text(product.title, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 14),
        // A product that sells options at different prices does not have one
        // price, and printing the lowest unqualified would read as what every
        // option costs. The range replaces the figure rather than sitting
        // beside it, because two prices in the same block is the ambiguity
        // this is meant to remove.
        if (product.priceRange case final range?)
          LooktaPriceRangeText(
            range: range,
            style: Theme.of(context).textTheme.headlineSmall,
          )
        else
          LooktaCurrencyText(
            money: product.price,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        if (product.shopName case final shop?) ...[
          const SizedBox(height: 6),
          Text(
            l10n.soldBy(shop),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
          ),
        ],
        const SizedBox(height: 14),
        ProductPriceMovement(productId: product.id),
        const SizedBox(height: 16),
        ProductTrustSignals(product: product),
        const SizedBox(height: 28),
        _EditorialNote(product: product),
        if (product.tags.isNotEmpty) ...[
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              l10n.whyItMadeTheEdit,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 10),
          ProductTagChips(tags: product.tags),
        ],
        const SizedBox(height: 24),
        ProductDeliveryModule(productId: product.id, countryCode: country),
        const SizedBox(height: 12),
        ProductOffersModule(productId: product.id, countryCode: country),
      ],
    );
  }
}

/// Full-width blocks that follow the identity column on every breakpoint.
class _ProductSupplementary extends ConsumerWidget {
  const _ProductSupplementary({
    required this.product,
    required this.placement,
    required this.campaignId,
  });

  final ProductDetail product;
  final String placement;
  final String? campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedProductsProvider(product.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductRoleActions(product: product),
        ProductHighlights(product: product),
        const SizedBox(height: 26),
        ProductProsAndCons(product: product),
        const SizedBox(height: 26),
        ProductVariants(variants: product.variants),
        const SizedBox(height: 26),
        ProductSpecifications(specifications: product.specifications),
        const SizedBox(height: 26),
        if (product.curator case final curator?) ...[
          ProductCuratorCard(curator: curator),
          const SizedBox(height: 30),
        ],
        LooktaSection(
          title: context.l10n.relatedTitle,
          child: related.when(
            // The card skeleton expands to fill its grid cell, so inside this
            // shrink-wrapping column it needs an explicit height.
            loading: () =>
                const SizedBox(height: 280, child: LooktaProductCardSkeleton()),
            error: (error, stackTrace) => LooktaInlineError(
              message: context.l10n.productLoadFailed,
              onRetry: () =>
                  ref.invalidate(relatedProductsProvider(product.id)),
            ),
            data: (items) => items.isEmpty
                ? Text(context.l10n.relatedEmpty)
                // A product reached from this rail keeps the campaign that
                // brought the shopper here, and records its own placement.
                : ProductGrid(
                    products: items,
                    placement: 'related',
                    campaignId: campaignId,
                  ),
          ),
        ),
      ],
    );
  }
}

class _EditorialNote extends StatelessWidget {
  const _EditorialNote({required this.product});

  final ProductDetail product;

  @override
  Widget build(BuildContext context) {
    final story = product.editorialReason ?? product.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.editorNote,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          story,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    );
  }
}

class _StickyProductAction extends ConsumerWidget {
  const _StickyProductAction({
    required this.product,
    required this.placement,
    required this.campaignId,
  });

  final ProductDetail product;
  final String placement;
  final String? campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likes = ref.watch(guestLikesProvider);
    final isLiked = likes.asData?.value.contains(product.id) ?? false;
    final outbound = ref.watch(outboundActionProvider(product.id));

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          key: const ValueKey('product-sticky-action'),
          color: context.lookta.surface.withValues(alpha: 0.92),
          elevation: 0,
          child: SafeArea(
            top: false,
            // Scaffold lays a bottom bar out against the full screen height, so
            // an unfactored Center would stretch this bar over the whole page.
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final scale = MediaQuery.textScalerOf(context).scale(1);
                      final stack = constraints.maxWidth < 600 || scale >= 1.35;
                      final save = LooktaSaveButton(
                        isSaved: isLiked,
                        compact: !stack,
                        onPressed: () => unawaited(_toggleSave(context, ref)),
                      );
                      final deal = _DealButton(
                        isResolving: outbound.isLoading,
                        onPressed: () => unawaited(_openDeal(context, ref)),
                      );
                      final disclosure = Text(
                        context.l10n.affiliateDisclosure,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.lookta.mutedInk,
                        ),
                      );
                      if (stack) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(child: save),
                                const SizedBox(width: 10),
                                Expanded(child: deal),
                              ],
                            ),
                            const SizedBox(height: 8),
                            disclosure,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          save,
                          const SizedBox(width: 12),
                          SizedBox(width: 250, child: deal),
                          const SizedBox(width: 16),
                          Expanded(child: disclosure),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDeal(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final failureMessage = context.l10n.outboundFailed;
    final opened = await ref
        .read(outboundActionProvider(product.id).notifier)
        .open(slug: product.slug, placement: placement, campaignId: campaignId);
    if (!opened && ref.read(outboundActionProvider(product.id)).hasError) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }

  Future<void> _toggleSave(BuildContext context, WidgetRef ref) async {
    final wasLiked =
        ref.read(guestLikesProvider).asData?.value.contains(product.id) ??
        false;
    try {
      await ref.read(guestLikesProvider.notifier).toggle(product.id);
      unawaited(
        ref
            .read(productEventRecorderProvider)
            .record(
              product.id,
              wasLiked ? ProductEventType.unsave : ProductEventType.save,
              placement: placement,
              campaignId: campaignId,
            ),
      );
    } on Object {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.likesSyncFailed)));
    }
  }
}

class _DealButton extends StatelessWidget {
  const _DealButton({required this.isResolving, required this.onPressed});

  final bool isResolving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilledButton.icon(
      // A null callback while resolving is what prevents a second tap from
      // registering a second attributable click.
      onPressed: isResolving ? null : onPressed,
      icon: isResolving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.open_in_new_rounded),
      label: Text(isResolving ? l10n.outboundOpening : l10n.buyOnAliExpress),
    );
  }
}

class _ProductLoading extends StatelessWidget {
  const _ProductLoading();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: LooktaPage(
        maxWidth: 1120,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
        child: const LooktaProductDetailSkeleton(),
      ),
    );
  }
}

class _ProductFailure extends StatelessWidget {
  const _ProductFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LooktaInlineError(
          message: context.l10n.productLoadFailed,
          onRetry: onRetry,
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LooktaEmptyState(
          icon: Icons.inventory_2_outlined,
          title: context.l10n.unavailableTitle,
          body: context.l10n.unavailableBody,
          actionLabel: context.l10n.backHome,
          onAction: onBack,
        ),
      ),
    );
  }
}
