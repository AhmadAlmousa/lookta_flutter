import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/app_config.dart';
import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_content_widgets.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/catalog_providers.dart';
import '../../domain/catalog_item.dart';

/// Approved-product detail route with a navigation-free editorial shell.
class ProductDetailPage extends ConsumerStatefulWidget {
  /// Creates a product detail page for [slug].
  const ProductDetailPage({required this.slug, super.key});

  /// Canonical approved product slug.
  final String slug;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  final _scrollController = ScrollController();
  bool _showCompactTitle = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateCompactTitle);
  }

  void _updateCompactTitle() {
    final shouldShow = _scrollController.offset >= 320;
    if (shouldShow != _showCompactTitle) {
      setState(() => _showCompactTitle = shouldShow);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateCompactTitle)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productBySlugProvider(widget.slug));
    final value = product.asData?.value;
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
          IconButton(
            tooltip: MaterialLocalizations.of(context).shareButtonLabel,
            onPressed: value == null ? null : () => _share(context, value),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: product.when(
        data: (item) => item == null
            ? _Unavailable(onBack: () => Navigator.of(context).maybePop())
            : _ProductBody(product: item, scrollController: _scrollController),
        error: (error, stackTrace) => _ProductFailure(
          onRetry: () => ref.invalidate(productBySlugProvider(widget.slug)),
        ),
        loading: () => const _ProductLoading(),
      ),
      bottomNavigationBar: value == null
          ? null
          : _StickyProductAction(product: value),
    );
  }

  Future<void> _share(BuildContext context, CatalogItem product) async {
    final config = ref.read(appConfigProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final link = '${config.siteUrl}/$languageCode/product/${widget.slug}';
    final price = product.price?.format(languageCode);
    final text = [
      product.title(languageCode),
      if (price != null) context.l10n.currencyPrice(price, product.currency),
      link,
    ].join('\n');
    await SharePlus.instance.share(ShareParams(text: text));
  }
}

class _CompactProductTitle extends StatelessWidget {
  const _CompactProductTitle({required this.product});

  final CatalogItem product;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          product.title(languageCode),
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

class _ProductBody extends StatelessWidget {
  const _ProductBody({required this.product, required this.scrollController});

  final CatalogItem product;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return SingleChildScrollView(
      controller: scrollController,
      child: LooktaPage(
        maxWidth: 1120,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 210),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= LooktaBreakpoints.expanded &&
                MediaQuery.textScalerOf(context).scale(1) < 1.8;
            final gallery = _ProductGallery(
              product: product,
              languageCode: languageCode,
            );
            final details = _ProductDetails(
              product: product,
              languageCode: languageCode,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: gallery),
                  const SizedBox(width: 42),
                  Expanded(flex: 9, child: details),
                ],
              );
            }
            return Column(
              children: [gallery, const SizedBox(height: 28), details],
            );
          },
        ),
      ),
    );
  }
}

class _ProductGallery extends StatelessWidget {
  const _ProductGallery({required this.product, required this.languageCode});

  final CatalogItem product;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'product-${product.id}',
      child: AspectRatio(
        key: const ValueKey('product-gallery'),
        aspectRatio: 0.92,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            boxShadow: context.lookta.deepShadow,
          ),
          child: LooktaImage.asset(
            'assets/images/lookta_folio_hero.png',
            semanticLabel: product.title(languageCode),
            fit: BoxFit.cover,
            alignment: switch (product.id) {
              '1' => Alignment.centerRight,
              '2' => const Alignment(0.75, 0.45),
              '3' => const Alignment(0.1, 0.2),
              _ => const Alignment(0.25, 0.85),
            },
            borderRadius: BorderRadius.circular(36),
          ),
        ),
      ),
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({required this.product, required this.languageCode});

  final CatalogItem product;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('product-details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.category(languageCode),
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: context.lookta.coral),
        ),
        const SizedBox(height: 12),
        Text(
          product.title(languageCode),
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 14),
        LooktaCurrencyText(
          money: product.price,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (product.positiveFeedback case final feedback?)
              LooktaTrustSignal(
                kind: LooktaTrustSignalKind.positiveFeedback,
                label: l10n.positiveFeedback(feedback),
              ),
            if (product.thirtyDayOrders case final orders?)
              LooktaTrustSignal(
                kind: LooktaTrustSignalKind.orderVolume,
                label: l10n.ordersThirtyDays(orders),
              ),
            if (product.curatorRating case final rating?)
              LooktaTrustSignal(
                kind: LooktaTrustSignalKind.curatorRating,
                label: l10n.curatorRating(rating.value.toString()),
              ),
          ],
        ),
        const SizedBox(height: 28),
        _EditorialNote(product: product, languageCode: languageCode),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              context.lookta.warning.withValues(alpha: 0.12),
              context.lookta.surface,
            ),
            border: Border.all(
              color: context.lookta.warning.withValues(alpha: 0.38),
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.local_shipping_outlined,
                color: context.lookta.warning,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.shippingCalculated)),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditorialNote extends StatelessWidget {
  const _EditorialNote({required this.product, required this.languageCode});

  final CatalogItem product;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.editorNote,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 9),
        Text(
          product.note(languageCode),
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    );
  }
}

class _StickyProductAction extends ConsumerWidget {
  const _StickyProductAction({required this.product});

  final CatalogItem product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likes = ref.watch(guestLikesProvider);
    final isLiked = likes.asData?.value.contains(product.id) ?? false;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          key: const ValueKey('product-sticky-action'),
          color: context.lookta.surface.withValues(alpha: 0.92),
          elevation: 0,
          child: SafeArea(
            top: false,
            child: Center(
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
                        onPressed: () => ref
                            .read(guestLikesProvider.notifier)
                            .toggle(product.id),
                      );
                      const deal = _DisabledDealButton();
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
                                const Expanded(child: deal),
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
                          const SizedBox(width: 250, child: deal),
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
}

class _DisabledDealButton extends StatelessWidget {
  const _DisabledDealButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      enabled: false,
      label: context.l10n.dealActionUnavailable,
      child: Tooltip(
        message: context.l10n.dealActionUnavailable,
        child: FilledButton.icon(
          onPressed: null,
          icon: const Icon(Icons.open_in_new_rounded),
          label: Text(context.l10n.buyOnAliExpress),
        ),
      ),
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
