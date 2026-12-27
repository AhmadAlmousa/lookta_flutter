import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_expressive.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../account/application/account_providers.dart';
import '../../../admin/presentation/homepage_edit_entry.dart';
import '../../../engagement/presentation/notification_bell.dart';
import '../../application/discovery_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/discovery_models.dart';
import '../widgets/home_grid.dart';
import '../widgets/product_grid.dart';

/// Arabic-first editorial landing page.
///
/// The feed starts at its content: the way into Search, the account, and the
/// category band are one pinned group at the top rather than an app bar stacked
/// over a hero, which is what the expressive boards specify for this screen.
class HomePage extends ConsumerWidget {
  /// Creates the landing page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discovery = ref.watch(homeDiscoveryProvider);
    final profile = ref.watch(accountProfileProvider).asData?.value;
    final categories = discovery.asData?.value.categories ?? const [];
    final canCreate = profile != null && profile.isActive && profile.canCurate;
    // The shopper shell already paints the page ground and owns the bottom
    // navigation; this scaffold exists only to place the create menu.
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: canCreate ? const _HomeCreateMenu() : null,
      // The pinned group is the topmost thing on the screen, so the status-bar
      // inset is taken here rather than inside the scrolling content below it.
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async => ref.refresh(homeDiscoveryProvider.future),
          child: CustomScrollView(
            key: const PageStorageKey<String>('home-scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _HomeSearchHeaderDelegate(
                  categories: categories,
                  accountLabel: profile?.displayName ?? '',
                  textScaler: MediaQuery.textScalerOf(context),
                ),
              ),
              SliverToBoxAdapter(
                child: LooktaPage(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                  child: LooktaEntrance(
                    child: discovery.when(
                      data: (value) => _HomeDiscoveryContent(discovery: value),
                      error: (error, stackTrace) => LooktaInlineError(
                        message: context.l10n.catalogLoadFailed,
                        onRetry: () => ref.invalidate(homeDiscoveryProvider),
                      ),
                      loading: () => const _HomeSkeleton(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pinned group carrying the way into Search, the account, and the categories.
class _HomeSearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  _HomeSearchHeaderDelegate({
    required this.categories,
    required this.accountLabel,
    required this.textScaler,
  });

  final List<DiscoveryCategory> categories;
  final String accountLabel;
  final TextScaler textScaler;

  /// Search pill measure, grown for a reader who enlarged their type.
  double get _pillHeight => textScaler.scale(56).clamp(56.0, 88.0);

  /// Category band measure, or nothing at all when there are no categories.
  double get _chipHeight =>
      categories.isEmpty ? 0 : textScaler.scale(36).clamp(36.0, 68.0);

  @override
  double get minExtent => maxExtent;

  @override
  double get maxExtent =>
      4 + _pillHeight + (_chipHeight == 0 ? 0 : 12 + _chipHeight) + 12;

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
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              children: [
                SizedBox(
                  height: _pillHeight,
                  child: LooktaSearchPill(
                    key: const ValueKey('home-search-bar'),
                    hintText: context.l10n.searchHint,
                    onTap: () => context.push('/search'),
                    trailing: [
                      const NotificationBell(),
                      LooktaAccountAvatar(
                        label: accountLabel,
                        tooltip: context.l10n.profile,
                        onPressed: () => context.go('/profile'),
                      ),
                    ],
                  ),
                ),
                if (_chipHeight > 0) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: _chipHeight,
                    child: _CategoryChips(categories: categories),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HomeSearchHeaderDelegate oldDelegate) =>
      oldDelegate.accountLabel != accountLabel ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.categories.length != categories.length ||
      !oldDelegate.categories.indexed.every(
        (entry) => categories[entry.$1].slug == entry.$2.slug,
      );
}

/// Horizontal category band, All first because home is the unfiltered edit.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.categories});

  final List<DiscoveryCategory> categories;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const ValueKey('home-category-chips'),
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      itemCount: categories.length + 1,
      separatorBuilder: (context, index) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        if (index == 0) {
          return LooktaExpressiveChip(
            label: context.l10n.all,
            selected: true,
            onPressed: () => context.go('/browse'),
          );
        }
        final category = categories[index - 1];
        return LooktaExpressiveChip(
          label: category.name,
          selected: false,
          onPressed: () => context.push('/category/${category.slug}'),
        );
      },
    );
  }
}

/// The creation menu, shown only to an account the backend lets curate.
///
/// Role UI is never authorization: every destination behind this re-checks the
/// caller, so a stale profile can open a screen but cannot write anything.
class _HomeCreateMenu extends StatelessWidget {
  const _HomeCreateMenu();

  @override
  Widget build(BuildContext context) {
    return LooktaFabMenu(
      tooltip: context.l10n.newProduct,
      actions: [
        LooktaFabAction(
          label: context.l10n.newProduct,
          icon: Icons.link_rounded,
          onPressed: () => context.push('/curator/new'),
        ),
        LooktaFabAction(
          label: context.l10n.discoverProducts,
          icon: Icons.travel_explore_outlined,
          onPressed: () => context.go('/curator/discover'),
        ),
        LooktaFabAction(
          label: context.l10n.myProducts,
          icon: Icons.inventory_2_outlined,
          onPressed: () => context.go('/curator/products'),
        ),
      ],
    );
  }
}

class _HomeDiscoveryContent extends StatelessWidget {
  const _HomeDiscoveryContent({required this.discovery});

  final HomeDiscovery discovery;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LooktaSection(
          density: LooktaSectionDensity.rail,
          title: context.l10n.todayEdit,
          actionLabel: context.l10n.viewAll,
          onAction: () => context.go('/browse'),
          child: _TodayEditRail(
            companions: discovery.trending.take(4).toList(),
          ),
        ),
        // Admin-only, and rendered above the composition it edits so the
        // action sits beside the thing it acts on.
        const HomepageEditEntry(),
        if (discovery.sections.isNotEmpty) ...[
          const SizedBox(height: 32),
          // The whole composition, not one section per iteration: a block's
          // width is decided against its neighbours in the same row, so the
          // grid has to see them together.
          HomeGrid(sections: discovery.sections),
        ],
        const _FollowingRail(),
        const SizedBox(height: 32),
        _PromotionAccent(
          onPressed: () => context.push('/campaign/summer-calm'),
        ),
        const SizedBox(height: 32),
        LooktaSection(
          density: LooktaSectionDensity.rail,
          title: context.l10n.trendingNow,
          body: context.l10n.trendingExplanation,
          actionLabel: context.l10n.viewAll,
          onAction: () => context.go('/browse'),
          child: discovery.trending.isEmpty
              ? LooktaEmptyState(
                  icon: Icons.trending_up_rounded,
                  title: context.l10n.trendingEmptyTitle,
                  body: context.l10n.trendingEmptyBody,
                )
              : ProductGrid(
                  products: discovery.trending,
                  placement: 'home_trending',
                ),
        ),
      ],
    );
  }
}

/// Newest work from the curators this shopper follows.
///
/// Renders nothing for a guest and nothing for a shopper who follows nobody:
/// an empty personal rail is an invitation to a screen the shopper did not
/// ask for, and the follow action already lives on every curator page.
class _FollowingRail extends ConsumerWidget {
  const _FollowingRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(followingFeedProvider).asData?.value;
    if (products == null || products.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        LooktaSection(
          density: LooktaSectionDensity.rail,
          title: context.l10n.followingFeedTitle,
          child: ProductRail(products: products),
        ),
      ],
    );
  }
}

/// The edit's own card, snapping beside the pieces that follow it.
///
/// One band rather than a full-bleed hero: the expressive boards give the top
/// of home a single scroll-snapping row, so the first screenful carries the
/// edit *and* the beginning of the feed instead of only a picture.
class _TodayEditRail extends StatelessWidget {
  const _TodayEditRail({required this.companions});

  final List<CatalogItem> companions;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final height = 200 + (scale - 1) * 150;
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('today-edit-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: companions.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) => index == 0
            ? const _TodayEditCard()
            : _TodayEditCompanion(
                product: companions[index - 1],
                index: index - 1,
              ),
      ),
    );
  }
}

class _TodayEditCard extends StatelessWidget {
  const _TodayEditCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(context.shapes.extraLarge);
    return SizedBox(
      width: 300,
      child: Material(
        color: scheme.primaryContainer,
        elevation: 1,
        shadowColor: scheme.shadow,
        surfaceTintColor: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/browse'),
          child: Stack(
            fit: StackFit.expand,
            children: [
              LooktaImage.asset(
                'assets/images/lookta_folio_hero.png',
                semanticLabel: context.l10n.todayEditBody,
                fit: BoxFit.cover,
                alignment: const Alignment(0.4, 0.1),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.bottomStart,
                    end: AlignmentDirectional.topEnd,
                    colors: [Color(0xE6000000), Color(0x40000000)],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      context.l10n.heroTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFFFFFAF1),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.todayEditBody,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFEDE4D8),
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                top: 14,
                end: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.onPrimaryContainer,
                    borderRadius: BorderRadius.circular(context.shapes.small),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: Text(
                      context.l10n.heroEyebrow,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.primaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One narrow companion tile beside the edit's own card.
class _TodayEditCompanion extends StatelessWidget {
  const _TodayEditCompanion({required this.product, required this.index});

  final CatalogItem product;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final title = product.title(languageCode);
    final image = product.imageUrl;
    // The tile is a colour field when there is no picture, so the three
    // container roles rotate rather than repeating one flat grey down the rail.
    final (background, foreground) = switch (index % 3) {
      0 => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      1 => (scheme.surfaceContainerHigh, scheme.onSurface),
      _ => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    };
    return SizedBox(
      width: 132,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(context.shapes.extraLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/product/${product.slug}'),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                LooktaImage.network(
                  image,
                  semanticLabel: title,
                  crop: product.imageCrop,
                ),
              PositionedDirectional(
                start: 14,
                end: 14,
                bottom: 14,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: image == null ? foreground : const Color(0xFFFFFAF1),
                    shadows: image == null
                        ? null
                        : const [Shadow(blurRadius: 10)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromotionAccent extends StatelessWidget {
  const _PromotionAccent({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(context.shapes.extraLarge),
        boxShadow: context.elevation.level1,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 18,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.promotionEyebrow,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.promotionTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.promotionBody,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.tonal(
            onPressed: onPressed,
            child: Text(context.l10n.viewCampaign),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LooktaSkeleton(width: 180, height: 24),
        SizedBox(height: 12),
        LooktaSkeleton(expand: true, height: 200),
        SizedBox(height: 32),
        LooktaSkeleton(width: 220, height: 24),
        SizedBox(height: 12),
        ProductGridSkeleton(),
      ],
    );
  }
}
