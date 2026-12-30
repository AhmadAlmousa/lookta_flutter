import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_expressive.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../account/application/account_providers.dart';
import '../../../admin/presentation/homepage_edit_entry.dart';
import '../../../engagement/presentation/notification_bell.dart';
import '../../application/discovery_providers.dart';
import '../../domain/discovery_models.dart';
import '../widgets/home_grid.dart';
import '../widgets/product_grid.dart';

/// Arabic-first editorial landing page.
///
/// It opens on a cover and reads downwards in named sections, each built as it
/// comes into view. The masthead stays above on frosted paper.
class HomePage extends ConsumerWidget {
  /// Creates the landing page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discovery = ref.watch(homeDiscoveryProvider);
    final profile = ref.watch(accountProfileProvider).asData?.value;
    final canCreate = profile != null && profile.isActive && profile.canCurate;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      // The shell's bar floats over this page, so the button has to clear it.
      floatingActionButton: canCreate
          ? Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              child: const _HomeCreateMenu(),
            )
          : null,
      body: RefreshIndicator(
        edgeOffset: MediaQuery.paddingOf(context).top + 60,
        onRefresh: () async => ref.refresh(homeDiscoveryProvider.future),
        child: CustomScrollView(
          key: const PageStorageKey<String>('home-scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverVellumBar(child: _Masthead()),
            const SliverToBoxAdapter(child: _Cover()),
            ...discovery.when(
              data: (value) => _sections(context, value),
              error: (error, stackTrace) => [
                _Inset(
                  child: LooktaInlineError(
                    message: context.l10n.catalogLoadFailed,
                    onRetry: () => ref.invalidate(homeDiscoveryProvider),
                  ),
                ),
              ],
              loading: () => const [_Inset(child: ProductGridSkeleton())],
            ),
            const SliverBarGap(),
          ],
        ),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, HomeDiscovery discovery) => [
    if (discovery.categories.isNotEmpty)
      SliverSection(
        toned: true,
        head: SectionHead(
          context.l10n.categories,
          spot: SpotInk.teal,
          actionLabel: context.l10n.viewAll,
          onAction: () => context.go('/browse'),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: _CategoryWords(categories: discovery.categories),
          ),
        ],
      ),
    // Admin-only, and above the composition it edits so that the action sits
    // beside the thing it acts on.
    const _Inset(gap: 0, child: HomepageEditEntry()),
    SliverHomeGrid(sections: discovery.sections),
    const _FollowingSection(),
    SliverToBoxAdapter(
      child: _Promotion(onTap: () => context.push('/campaign/summer-calm')),
    ),
    SliverSection(
      head: SectionHead(
        context.l10n.trendingNow,
        note: context.l10n.trendingExplanation,
        spot: SpotInk.sun,
        actionLabel: context.l10n.viewAll,
        onAction: () => context.go('/browse'),
      ),
      slivers: [
        _Inset(
          gap: 0,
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
    ),
  ];
}

/// Holds one box inside the page margin.
class _Inset extends StatelessWidget {
  const _Inset({required this.child, this.gap = Gap.lg});

  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.symmetric(
      horizontal: Gap.margin(context),
      vertical: gap,
    ),
    sliver: SliverToBoxAdapter(child: child),
  );
}

/// The name, the way into Search, and the reader's notifications.
class _Masthead extends StatelessWidget {
  const _Masthead();

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: Gap.margin(context),
        end: Gap.margin(context) - Gap.sm,
      ),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            LooktaWordmark(name: context.l10n.appName),
            const Spacer(),
            const NotificationBell(),
            IconAction(
              key: const ValueKey('home-search-bar'),
              glyph: LooktaGlyph.explore,
              label: context.l10n.searchHint,
              onTap: () => context.push('/search'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The edit's photograph and headline.
class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final palette = context.palette;
    final margin = Gap.margin(context);
    final size = MediaQuery.sizeOf(context);
    return Pressable(
      onTap: () => context.go('/browse'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            height: math.min(size.width * 1.1, size.height * 0.5),
            child: const LooktaImage.asset(
              'assets/images/lookta_folio_hero.png',
              semanticLabel: '',
              alignment: Alignment(0.4, 0.1),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(margin, Gap.lg, margin, Gap.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.heroEyebrow,
                  style: type.label.tint(palette.quiet),
                ),
                Text(
                  context.l10n.heroTitle,
                  style: type.cover.tint(palette.spot(SpotInk.caramel)),
                ),
                const SizedBox(height: Gap.xs),
                Text(
                  context.l10n.todayEditBody,
                  style: type.body.tint(palette.quiet),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The categories as words, each in the ink its products are priced in.
class _CategoryWords extends StatelessWidget {
  const _CategoryWords({required this.categories});

  final List<DiscoveryCategory> categories;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final line = type.headline.fontSize! * type.headline.height!;
    return SizedBox(
      height: math.max(Gap.touch, MediaQuery.textScalerOf(context).scale(line)),
      child: ListView.separated(
        key: const ValueKey('home-category-chips'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: Gap.lg),
        itemBuilder: (context, index) {
          final category = categories[index];
          return Pressable(
            onTap: () => context.push('/category/${category.slug}'),
            child: Center(
              child: Text(
                category.name,
                style: type.headline.tint(
                  context.palette.spot(SpotInk.forSubject(category.id)),
                ),
              ),
            ),
          );
        },
      ),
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

/// Newest work from the curators this shopper follows.
///
/// Nothing for a guest or for a shopper who follows nobody: an empty personal
/// rail would invite them to a screen they did not ask for.
class _FollowingSection extends ConsumerWidget {
  const _FollowingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(followingFeedProvider).asData?.value;
    if (products == null || products.isEmpty) {
      return const SliverToBoxAdapter();
    }
    return SliverSection(
      head: SectionHead(context.l10n.followingFeedTitle, spot: SpotInk.violet),
      slivers: [_Inset(gap: 0, child: ProductRail(products: products))],
    );
  }
}

class _Promotion extends StatelessWidget {
  const _Promotion({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final palette = context.palette;
    final margin = Gap.margin(context);
    return ColoredBox(
      color: palette.band,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHead(context.l10n.promotionEyebrow, spot: SpotInk.rose),
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 0, margin, Gap.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.promotionTitle,
                  style: type.headline.tint(palette.spot(SpotInk.rose)),
                ),
                const SizedBox(height: Gap.xs),
                Text(
                  context.l10n.promotionBody,
                  style: type.body.tint(palette.quiet),
                ),
                const SizedBox(height: Gap.md),
                InkButton(label: context.l10n.viewCampaign, onTap: onTap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
