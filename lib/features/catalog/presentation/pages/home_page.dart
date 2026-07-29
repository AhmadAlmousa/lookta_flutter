import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../../shared/widgets/lookta_wordmark.dart';
import '../../../engagement/presentation/notification_bell.dart';
import '../../application/discovery_providers.dart';
import '../../application/product_detail_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/discovery_models.dart';
import '../../domain/market_context.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid.dart';

/// Arabic-first editorial landing page.
class HomePage extends ConsumerWidget {
  /// Creates the landing page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discovery = ref.watch(homeDiscoveryProvider);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final content = LooktaPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HomeHeader(),
          const SizedBox(height: 24),
          const _SearchUtility(),
          const SizedBox(height: 20),
          const _EditorialHero(),
          const SizedBox(height: 42),
          discovery.when(
            data: (value) => _HomeDiscoveryContent(discovery: value),
            error: (error, stackTrace) => LooktaInlineError(
              message: context.l10n.catalogLoadFailed,
              onRetry: () => ref.invalidate(homeDiscoveryProvider),
            ),
            loading: () => const _HomeSkeleton(),
          ),
        ],
      ),
    );
    final animated = disableAnimations
        ? content
        : content
              .animate()
              .fadeIn(duration: 420.ms)
              .slideY(begin: 0.02, end: 0, curve: Curves.easeOutCubic);
    return RefreshIndicator(
      onRefresh: () async => ref.refresh(homeDiscoveryProvider.future),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('home-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: animated,
      ),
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
          title: context.l10n.browseByMood,
          body: context.l10n.browseByMoodBody,
          child: _CategoryRail(categories: discovery.categories),
        ),
        for (final section in discovery.sections) ...[
          const SizedBox(height: 42),
          _EditorialSection(
            section: section,
            child: _ResponsiveProductRail(products: section.products),
          ),
        ],
        const _FollowingRail(),
        const SizedBox(height: 42),
        _PromotionAccent(
          onPressed: () => context.push('/campaign/summer-calm'),
        ),
        const SizedBox(height: 42),
        LooktaSection(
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
        const SizedBox(height: 42),
        LooktaSection(
          title: context.l10n.followingFeedTitle,
          child: _ResponsiveProductRail(products: products),
        ),
      ],
    );
  }
}

class _EditorialSection extends StatelessWidget {
  const _EditorialSection({required this.section, required this.child});

  final DiscoverySection section;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sectionContent = LooktaSection(
      title: section.title,
      body: section.description.isEmpty ? null : section.description,
      actionLabel: section.destination == null ? null : context.l10n.viewAll,
      onAction: section.destination == null
          ? null
          : () => context.push(section.destination!),
      child: child,
    );
    if (section.kind != 'curator') {
      return sectionContent;
    }
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: context.lookta.lime.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: context.lookta.border),
      ),
      child: sectionContent,
    );
  }
}

class _ResponsiveProductRail extends ConsumerWidget {
  const _ResponsiveProductRail({required this.products});

  final List<CatalogItem> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= LooktaBreakpoints.wideNavigation &&
        MediaQuery.textScalerOf(context).scale(1) < 1.8;
    if (isWide) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        const Expanded(child: LooktaWordmark()),
        IconButton(
          tooltip: context.l10n.search,
          onPressed: () => context.push('/search'),
          icon: const Icon(Icons.search_rounded),
        ),
        const NotificationBell(),
        IconButton(
          tooltip: context.l10n.profile,
          onPressed: () => context.go('/profile'),
          icon: const Icon(Icons.person_outline_rounded),
        ),
      ],
    );
  }
}

class _SearchUtility extends StatelessWidget {
  const _SearchUtility();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final search = Semantics(
          button: true,
          label: context.l10n.search,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => context.push('/search'),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: context.lookta.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.lookta.border),
                boxShadow: context.lookta.softShadow,
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: context.lookta.coral),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.searchHint,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.lookta.mutedInk,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, size: 19),
                ],
              ),
            ),
          ),
        );
        final filters = IconButton.filledTonal(
          tooltip: context.l10n.filters,
          onPressed: () => context.push('/search?filters=open'),
          icon: const Icon(Icons.tune_rounded),
        );
        if (constraints.maxWidth < 520) {
          return Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 10),
              filters,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: search),
            const SizedBox(width: 12),
            FilledButton.tonalIcon(
              onPressed: () => context.push('/search?filters=open'),
              icon: const Icon(Icons.tune_rounded),
              label: Text(context.l10n.filters),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({required this.categories});

  final List<DiscoveryCategory> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return LooktaEmptyState(
        icon: Icons.category_outlined,
        title: context.l10n.categoriesEmptyTitle,
        body: context.l10n.categoriesEmptyBody,
      );
    }
    return SizedBox(
      height: 126,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = index == 0 ? null : categories[index - 1];
          final label = category?.name ?? context.l10n.all;
          return Semantics(
            button: true,
            label: label,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => category == null
                  ? context.go('/browse')
                  : context.push('/category/${category.slug}'),
              child: SizedBox(
                width: 104,
                child: Column(
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == 0
                            ? context.lookta.coral
                            : context.lookta.mutedSurface,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.lookta.border),
                      ),
                      child: Text(
                        category?.emoji ?? '∞',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: index == 0 ? Colors.white : null),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EditorialHero extends StatelessWidget {
  const _EditorialHero();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final extraHeight = ((textScale - 1).clamp(0, 2) * 150).toDouble();
        final useFullTextWidth = textScale >= 1.35;
        return Container(
          height: (wide ? 510.0 : 520.0) + extraHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            boxShadow: context.lookta.deepShadow,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              LooktaImage.asset(
                'assets/images/lookta_folio_hero.png',
                semanticLabel: context.l10n.todayEditBody,
                fit: BoxFit.cover,
                alignment: wide ? Alignment.center : const Alignment(0.57, 0.1),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      Color(0xD91B1813),
                      Color(0x521B1813),
                      Color(0x001B1813),
                    ],
                    stops: [0, 0.58, 1],
                  ),
                ),
              ),
              PositionedDirectional(
                start: wide ? 44 : 24,
                top: wide ? 46 : 28,
                end: wide && !useFullTextWidth
                    ? constraints.maxWidth * 0.43
                    : 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.heroEyebrow,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.lookta.lime,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.l10n.heroTitle,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: const Color(0xFFFFFAF1),
                        fontSize: wide ? 60 : 43,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.heroBody,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFFEDE4D8),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => context.go('/browse'),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: Text(context.l10n.exploreEdit),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PromotionAccent extends StatelessWidget {
  const _PromotionAccent({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.lookta.coral,
            Color.alphaBlend(
              context.lookta.lime.withValues(alpha: 0.32),
              context.lookta.coral,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(context.lookta.cardRadius),
        boxShadow: context.lookta.deepShadow,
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
                    color: const Color(0xFFFFFAF1),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.promotionTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFFFFFAF1),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.promotionBody,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFFFF1E8),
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
        LooktaSkeleton(width: 220, height: 32),
        SizedBox(height: 18),
        LooktaSkeleton(expand: true, height: 126),
        SizedBox(height: 42),
        LooktaSkeleton(width: 250, height: 32),
        SizedBox(height: 18),
        ProductGridSkeleton(),
      ],
    );
  }
}
