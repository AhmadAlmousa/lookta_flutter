import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/app_config.dart';
import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../app/theme/theme_controller.dart';
import '../../../../core/transport/contract_validation.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_content_widgets.dart';
import '../../../../shared/widgets/lookta_expressive.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../engagement/presentation/product_watch_button.dart';
import '../../../scrapbook/application/scrapbook_providers.dart';
import '../../../scrapbook/domain/scrapbook.dart';
import '../../../scrapbook/presentation/board_sheet.dart';
import '../../application/catalog_providers.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/product_detail.dart';
import '../../domain/product_event.dart';
import '../widgets/home_grid.dart';
import '../widgets/product_content_blocks.dart';
import '../widgets/product_gallery.dart';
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

  /// Fractional gallery page, written by `ProductGallery` during a swipe.
  final _galleryPosition = ValueNotifier<double>(0);

  /// Anchors the tabs move between, and read back to say which one is showing.
  ///
  /// Measured rather than assumed: the sections carry live market modules whose
  /// height depends on what the provider answered, so a table of scroll offsets
  /// would point at the wrong block the moment shipping had more to say.
  final _sectionAnchors = {
    for (final section in _ProductSection.values) section: GlobalKey(),
  };
  bool _showCompactTitle = false;
  _ProductSection _activeSection = _ProductSection.overview;

  /// Offset the anchors were last measured at, so they are not walked per frame.
  double _lastSectionScan = double.negativeInfinity;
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
    // The banner is fully collapsed once its expanded height less the toolbar
    // has scrolled past, which is where the title has to take over from it.
    final shouldShow = offset >= _bannerHeight(context) - kToolbarHeight;
    if (shouldShow != _showCompactTitle) {
      setState(() => _showCompactTitle = shouldShow);
    }
    // The last anchor that has reached the tabs is the section being read.
    // Reading an anchor walks the render tree to the viewport, so this runs
    // every few pixels rather than every frame; the tabs are a coarse position
    // report and cannot tell the difference.
    if ((offset - _lastSectionScan).abs() < 24) return;
    _lastSectionScan = offset;
    var section = _ProductSection.overview;
    for (final entry in _sectionAnchors.entries) {
      final reveal = _revealOffset(entry.value);
      if (reveal != null && offset >= reveal - 1) section = entry.key;
    }
    if (section != _activeSection) {
      setState(() => _activeSection = section);
    }
  }

  /// Scroll offset that puts [key] directly under the pinned tabs.
  ///
  /// Null while the section is still below the built part of the page, which
  /// is the honest answer: an anchor that has not been laid out has no offset.
  double? _revealOffset(GlobalKey key) {
    final target = key.currentContext?.findRenderObject();
    if (target == null || !_scrollController.hasClients) return null;
    final viewport = RenderAbstractViewport.maybeOf(target);
    if (viewport == null) return null;
    final reveal = viewport.getOffsetToReveal(target, 0).offset;
    return (reveal - kToolbarHeight - _tabsExtent(context)).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _galleryPosition.dispose();
    super.dispose();
  }

  /// Records the view once the product resolves, without blocking the build.
  void _logView(ProductDetail product) {
    if (_loggedProductId == product.id) {
      return;
    }
    _loggedProductId = product.id;
    // History is a convenience: failing to write it must not trouble the page.
    ref.read(scrapbookProvider.notifier).opened(product.asFind).ignore();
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
    final actions = [
      if (value != null)
        ProductWatchButton(
          productId: value.id,
          returnTo: '/product/${widget.slug}',
        ),
      if (value != null)
        IconButton(
          tooltip: context.l10n.boardAdd,
          onPressed: () => unawaited(openBoardSheet(context, value.asFind)),
          icon: const LooktaIcon(LooktaGlyph.board),
        ),
      IconButton(
        tooltip: MaterialLocalizations.of(context).shareButtonLabel,
        onPressed: value == null ? null : () => unawaited(_share(value)),
        icon: const Icon(Icons.ios_share_rounded),
      ),
    ];
    final title = value == null
        ? null
        : AnimatedOpacity(
            opacity: _showCompactTitle ? 1 : 0,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: _CompactProductTitle(product: value),
          );

    // The picture leads on a phone and stands beside the identity column on a
    // desktop, so the top bar has to be decided before the body is built: only
    // the phone layout has a banner for it to float over. Measured from the
    // page's own constraints rather than from `MediaQuery`, which under the
    // test binding still reports the unresized surface.
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= LooktaBreakpoints.expanded &&
            MediaQuery.textScalerOf(context).scale(1) < 1.8;
        return Scaffold(
          extendBody: value != null,
          appBar: wide || value == null
              ? AppBar(title: title, actions: actions)
              : null,
          body: product.when(
            data: (item) => item == null
                ? _Unavailable(onBack: () => Navigator.of(context).maybePop())
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: _ProductBody(
                      product: item,
                      wide: wide,
                      placement: _placement,
                      campaignId: _campaignId,
                      scrollController: _scrollController,
                      galleryPosition: _galleryPosition,
                      activeSection: _activeSection,
                      onSectionSelected: _selectSection,
                      sectionAnchors: _sectionAnchors,
                      bannerTitle: title,
                      bannerOpaque: _showCompactTitle,
                      bannerActions: actions,
                    ),
                  ),
            error: (error, stackTrace) => _ProductFailure(
              onRetry: () => ref.invalidate(productDetailProvider(widget.slug)),
            ),
            loading: () => const _ProductLoading(),
          ),
          bottomNavigationBar: value == null
              ? null
              : _StickyProductAction(
                  product: value,
                  placement: _placement,
                  campaignId: _campaignId,
                ),
        );
      },
    );
  }

  void _selectSection(_ProductSection section) {
    setState(() => _activeSection = section);
    if (!_scrollController.hasClients) return;
    // A section still below the built part of the page has no offset yet, so
    // the page walks to the end and re-aims once the anchor exists.
    final target =
        _revealOffset(_sectionAnchors[section]!) ??
        _scrollController.position.maxScrollExtent;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollController.jumpTo(target);
      return;
    }
    unawaited(
      _scrollController.animateTo(
        target,
        duration: context.motion.medium,
        curve: context.motion.spatial,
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

/// How tall the phone layout's collapsing picture is before it scrolls away.
double _bannerHeight(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return math.min(size.width * 1.1, size.height * 0.52);
}

/// How much room the pinned tab strip takes from the top of the viewport.
double _tabsExtent(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(48).clamp(48.0, 84.0) + 20;

class _ProductBody extends ConsumerWidget {
  const _ProductBody({
    required this.product,
    required this.wide,
    required this.placement,
    required this.campaignId,
    required this.scrollController,
    required this.galleryPosition,
    required this.activeSection,
    required this.onSectionSelected,
    required this.sectionAnchors,
    required this.bannerTitle,
    required this.bannerOpaque,
    required this.bannerActions,
  });

  final ProductDetail product;
  final bool wide;
  final String placement;
  final String? campaignId;
  final ScrollController scrollController;
  final ValueNotifier<double> galleryPosition;
  final _ProductSection activeSection;
  final ValueChanged<_ProductSection> onSectionSelected;
  final Map<_ProductSection, GlobalKey> sectionAnchors;
  final Widget? bannerTitle;
  final bool bannerOpaque;
  final List<Widget> bannerActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spot = SpotInk.forSubject(product.category.id);
    final identity = _ProductIdentity(product: product, wide: wide, spot: spot);
    final sections = _ProductSections(
      product: product,
      placement: placement,
      campaignId: campaignId,
      anchors: sectionAnchors,
      spot: spot,
      margin: wide ? 0 : Gap.margin(context),
    );
    // The action bar floats over the page, so its end has to clear it.
    final clearance = MediaQuery.paddingOf(context).bottom + Gap.lg;
    final tabs = _SectionTabs(
      active: activeSection,
      onSelected: onSectionSelected,
    );

    if (wide) {
      return SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          maxWidth: 1120,
          padding: EdgeInsets.fromLTRB(20, 8, 20, clearance),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductBreadcrumb(product: product),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: ProductGallery(
                      items: product.gallery,
                      semanticLabel: product.title,
                      heroTag: 'product-${product.id}',
                      pagePosition: galleryPosition,
                    ),
                  ),
                  const SizedBox(width: 42),
                  Expanded(
                    flex: 9,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [identity, const SizedBox(height: 16), tabs],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              sections,
            ],
          ),
        ),
      );
    }

    // The phone layout opens on the picture and keeps the section tabs against
    // the top bar as the page moves, so both are slivers rather than rows in a
    // single scrolling column.
    return CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        _ProductBanner(
          product: product,
          galleryPosition: galleryPosition,
          title: bannerTitle,
          opaque: bannerOpaque,
          actions: bannerActions,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              Gap.margin(context),
              Gap.lg,
              Gap.margin(context),
              Gap.sm,
            ),
            child: identity,
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SectionTabsHeaderDelegate(
            tabs: tabs,
            textScaler: MediaQuery.textScalerOf(context),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: Gap.xs, bottom: clearance),
            child: sections,
          ),
        ),
      ],
    );
  }
}

/// The collapsing picture and the controls that float over it.
class _ProductBanner extends StatelessWidget {
  const _ProductBanner({
    required this.product,
    required this.galleryPosition,
    required this.title,
    required this.opaque,
    required this.actions,
  });

  final ProductDetail product;
  final ValueNotifier<double> galleryPosition;
  final Widget? title;
  final bool opaque;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SliverAppBar(
      pinned: true,
      expandedHeight: _bannerHeight(context),
      // Transparent over the picture and solid once the picture is gone: a bar
      // that were opaque from the start would put a band of surface across the
      // top of the photograph it is meant to float on.
      backgroundColor: opaque ? scheme.surface : Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: title,
      leading: opaque ? const BackButton() : const _BannerBackButton(),
      actions: [
        for (final action in actions)
          opaque ? action : _BannerScrim(child: action),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: ProductGallery(
          items: product.gallery,
          semanticLabel: product.title,
          heroTag: 'product-${product.id}',
          pagePosition: galleryPosition,
          shape: ProductGalleryShape.banner,
        ),
      ),
    );
  }
}

class _BannerBackButton extends StatelessWidget {
  const _BannerBackButton();

  @override
  Widget build(BuildContext context) => const _BannerScrim(child: BackButton());
}

/// Frosted disc keeping a control legible over any photograph beneath it.
class _BannerScrim extends StatelessWidget {
  const _BannerScrim({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1.12,
      child: Vellum(
        radius: const Radius.circular(Gap.lg),
        child: SizedBox.square(dimension: Gap.touch, child: child),
      ),
    );
  }
}

/// Keeps the section tabs against the top bar as the page moves under them.
class _SectionTabsHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SectionTabsHeaderDelegate({required this.tabs, required this.textScaler});

  final Widget tabs;
  final TextScaler textScaler;

  @override
  double get minExtent => maxExtent;

  @override
  double get maxExtent => textScaler.scale(48).clamp(48.0, 84.0) + 20;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: tabs,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SectionTabsHeaderDelegate oldDelegate) => true;
}

class _SectionTabs extends StatelessWidget {
  const _SectionTabs({required this.active, required this.onSelected});

  final _ProductSection active;
  final ValueChanged<_ProductSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LooktaExpressiveTabs<_ProductSection>(
      selected: active,
      onSelected: onSelected,
      tabs: [
        LooktaTab(
          value: _ProductSection.overview,
          label: l10n.productOverviewTab,
        ),
        LooktaTab(
          value: _ProductSection.shipping,
          label: l10n.productShippingTab,
        ),
        LooktaTab(value: _ProductSection.trust, label: l10n.productTrustTab),
      ],
    );
  }
}

/// Who the product is, said once, before anything explains it.
///
/// The expressive boards put the curator directly under the title rather than
/// at the foot of the page: whose judgement this is belongs with the claim,
/// not after the evidence.
class _ProductIdentity extends ConsumerWidget {
  const _ProductIdentity({
    required this.product,
    required this.wide,
    required this.spot,
  });

  final ProductDetail product;

  /// Whether a two-column layout is carrying this block beside the picture.
  final bool wide;

  /// The ink of the product's subject.
  final SpotInk? spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ink = context.palette.spot(spot);
    final price = theme.textTheme.headlineMedium?.tint(ink);
    return Column(
      key: const ValueKey('product-details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.category.name, style: context.type.label.tint(ink)),
        const SizedBox(height: Gap.xxs),
        Text(
          product.title,
          style: wide
              ? theme.textTheme.headlineLarge
              : theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: Gap.sm),
        // A product that sells options at different prices does not have one
        // price, so the range replaces the figure rather than sitting beside
        // it. The bar at the top repeats the price once this has scrolled off.
        if (product.priceRange case final range?)
          LooktaPriceRangeText(range: range, style: price)
        else
          LooktaCurrencyText(money: product.price, style: price),
        if (product.shopName case final shop?) ...[
          const SizedBox(height: 8),
          Text(
            l10n.soldBy(shop),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 14),
        ProductPriceMovement(productId: product.id),
        if (product.curator case final curator?) ...[
          const SizedBox(height: 16),
          ProductCuratorCard(curator: curator, spot: spot),
        ],
      ],
    );
  }
}

/// One named part of the page.
typedef _Part = ({String title, _ProductSection? anchor, Widget child});

/// Everything below the product's name, each part under its own heading.
///
/// Neighbouring parts sit on different paper, so it shows where one ends.
class _ProductSections extends ConsumerWidget {
  const _ProductSections({
    required this.product,
    required this.placement,
    required this.campaignId,
    required this.anchors,
    required this.spot,
    required this.margin,
  });

  final ProductDetail product;
  final String placement;
  final String? campaignId;
  final Map<_ProductSection, GlobalKey> anchors;
  final SpotInk? spot;
  final double margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    key: const ValueKey('product-sections'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, part) in _parts(context, ref).indexed)
        ColoredBox(
          color: index.isEven ? context.palette.band : context.palette.paper,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(key: anchors[part.anchor]),
              LooktaSection(
                title: part.title,
                spot: spot,
                margin: margin == 0 ? Gap.lg : margin,
                child: part.child,
              ),
              const SizedBox(height: Gap.xl),
            ],
          ),
        ),
    ],
  );

  List<_Part> _parts(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final country = ref.watch(shippingCountryControllerProvider);
    final highlights = product.useCases.isNotEmpty
        ? product.useCases
        : product.pros;
    return [
      (
        title: l10n.editorNote,
        anchor: _ProductSection.overview,
        child: Text(
          product.editorialReason ?? product.description,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      if (product.tags.isNotEmpty)
        (
          title: l10n.whyItMadeTheEdit,
          anchor: null,
          child: ProductTagChips(tags: product.tags),
        ),
      (
        title: l10n.productShippingTab,
        anchor: _ProductSection.shipping,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProductDeliveryModule(productId: product.id, countryCode: country),
            const SizedBox(height: Gap.sm),
            ProductOffersModule(productId: product.id, countryCode: country),
          ],
        ),
      ),
      (
        title: l10n.productTrustTab,
        anchor: _ProductSection.trust,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductTrustSignals(
              key: const ValueKey('product-trust-signals'),
              product: product,
            ),
            const SizedBox(height: Gap.md),
            ProductRoleActions(product: product),
          ],
        ),
      ),
      if (highlights.isNotEmpty)
        (
          title: l10n.highlights,
          anchor: null,
          child: ProductPoints(
            points: highlights.take(3).toList(growable: false),
            icon: Icons.check_rounded,
          ),
        ),
      if (product.pros.isNotEmpty)
        (
          title: l10n.prosTitle,
          anchor: null,
          child: ProductPoints(points: product.pros, icon: Icons.add_rounded),
        ),
      if (product.pros.isNotEmpty || product.cons.isNotEmpty)
        (
          title: l10n.consTitle,
          anchor: null,
          // An empty list is stated plainly. Rewording it as "no downsides"
          // would turn missing curator input into a product claim.
          child: product.cons.isEmpty
              ? Text(l10n.consAbsent)
              : ProductPoints(points: product.cons, icon: Icons.remove_rounded),
        ),
      if (product.variants.isNotEmpty)
        (
          title: l10n.optionsTitle,
          anchor: null,
          child: ProductVariants(variants: product.variants),
        ),
      if (product.specifications.isNotEmpty)
        (
          title: l10n.specificationsTitle,
          anchor: null,
          child: ProductSpecifications(specifications: product.specifications),
        ),
      (
        title: l10n.relatedTitle,
        anchor: null,
        child: _Related(productId: product.id, campaignId: campaignId),
      ),
    ];
  }
}

/// Where to look next.
class _Related extends ConsumerWidget {
  const _Related({required this.productId, required this.campaignId});

  final String productId;
  final String? campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(relatedProductsProvider(productId))
      .when(
        // The skeleton expands to fill its box, so it needs a height here.
        loading: () =>
            const SizedBox(height: 280, child: LooktaProductCardSkeleton()),
        error: (error, stackTrace) => LooktaInlineError(
          message: context.l10n.productLoadFailed,
          onRetry: () => ref.invalidate(relatedProductsProvider(productId)),
        ),
        // A card reached from here keeps the campaign that brought the shopper
        // to this product, and records its own placement.
        data: (items) => items.isEmpty
            ? Text(context.l10n.relatedEmpty)
            : ProductRail(
                products: items,
                placement: 'related',
                gridPlacement: 'related',
                campaignId: campaignId,
              ),
      );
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

    final l10n = context.l10n;
    final resolving = outbound.isLoading;
    return Vellum(
      key: const ValueKey('product-sticky-action'),
      thick: true,
      border: Border(top: BorderSide(color: context.palette.hairline)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            Gap.margin(context) - Gap.sm,
            Gap.sm,
            Gap.margin(context),
            Gap.xs,
          ),
          // Scaffold lays a bottom bar out against the full screen height, so
          // an unfactored Center would stretch this bar over the whole page.
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      LooktaSaveButton(
                        isSaved: isLiked,
                        title: product.title,
                        onPressed: () => unawaited(_toggleSave(context, ref)),
                      ),
                      const SizedBox(width: Gap.xs),
                      Expanded(
                        // No tap while resolving, so that a second one can't
                        // register a second attributable click.
                        child: InkButton.action(
                          label: resolving
                              ? l10n.outboundOpening
                              : l10n.buyOnAliExpress,
                          glyph: LooktaGlyph.outbound,
                          onTap: resolving
                              ? null
                              : () => unawaited(_openDeal(context, ref)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.xs),
                  Text(
                    l10n.affiliateDisclosure,
                    textAlign: TextAlign.center,
                    style: context.type.caption.tint(context.palette.quiet),
                  ),
                ],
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

enum _ProductSection { overview, shipping, trust }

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
