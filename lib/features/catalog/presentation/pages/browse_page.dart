import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../../shared/widgets/side_rail.dart';
import '../../../scrapbook/application/for_you_provider.dart';
import '../../../scrapbook/presentation/surprise_door.dart';
import '../../application/catalog_providers.dart';
import '../../application/discovery_providers.dart';
import '../../application/shelf_provider.dart';
import '../../domain/discovery_models.dart';
import '../widgets/interest_wall.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid.dart';

/// Everything published, by interest, by collection and on one long shelf.
class BrowsePage extends ConsumerStatefulWidget {
  /// Creates Explore, optionally constrained by an incoming tag deep link.
  const BrowsePage({this.initialTag, super.key});

  /// Canonical tag from a migrated product-chip destination.
  final String? initialTag;

  @override
  ConsumerState<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends ConsumerState<BrowsePage> {
  CatalogSort _sort = CatalogSort.trending;

  ShelfQuery get _query => (sort: _sort, tag: widget.initialTag);

  Future<void> _refresh() async {
    ref
      ..invalidate(homeDiscoveryProvider)
      ..invalidate(approvedCatalogProvider)
      ..invalidate(shelfProvider);
    await ref.read(shelfProvider(_query).future);
  }

  /// Asks for more of the shelf a screen before it runs out.
  bool _onScroll(ScrollNotification scroll) {
    if (scroll.metrics.axis == Axis.vertical &&
        scroll.metrics.extentAfter < 800) {
      final shelf = ref.read(shelfProvider(_query)).asData?.value;
      if (shelf != null && !shelf.failed) {
        unawaited(ref.read(shelfProvider(_query).notifier).more());
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    edgeOffset: MediaQuery.paddingOf(context).top + 72,
    onRefresh: _refresh,
    child: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        key: const PageStorageKey<String>('browse-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverVellumBar(child: _SearchDoor()),
          if (widget.initialTag case final tag?)
            SliverToBoxAdapter(child: _Tag(tag))
          else
            ..._wander(context),
          _ShelfSection(
            query: _query,
            onSort: (sort) => setState(() => _sort = sort),
          ),
          const SliverBarGap(),
        ],
      ),
    ),
  );

  List<Widget> _wander(BuildContext context) {
    final discovery = ref.watch(homeDiscoveryProvider);
    if (discovery.hasError && !discovery.hasValue) {
      return [
        SliverPadding(
          padding: EdgeInsets.all(Gap.margin(context)),
          sliver: SliverToBoxAdapter(
            child: LooktaInlineError(
              message: context.l10n.catalogLoadFailed,
              onRetry: () => ref.invalidate(homeDiscoveryProvider),
            ),
          ),
        ),
      ];
    }
    final value = discovery.asData?.value;
    final collections = [
      for (final section in value?.sections ?? const <DiscoverySection>[])
        if ((section.destination ?? '').startsWith('/collection/') &&
            section.products.isNotEmpty)
          section,
    ];
    return [
      if (value == null || value.categories.isNotEmpty)
        SliverSection(
          head: SectionHead(context.l10n.exploreByInterest, spot: SpotInk.teal),
          slivers: [
            SliverToBoxAdapter(
              child: value == null
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Gap.margin(context),
                      ),
                      child: const LoadingPlate(aspectRatio: 1),
                    )
                  : InterestWall(categories: value.categories),
            ),
          ],
        ),
      const _ForYou(),
      const SliverToBoxAdapter(child: SurpriseDoor()),
      if (collections.isNotEmpty)
        SliverSection(
          head: SectionHead(
            context.l10n.exploreCollections,
            spot: SpotInk.rose,
          ),
          slivers: [
            SliverToBoxAdapter(
              child: SideRail(
                children: [
                  for (final section in collections) _Collection(section),
                ],
              ),
            ),
          ],
        ),
    ];
  }
}

/// Looks like the search box and leads to it, with the filters beside it.
class _SearchDoor extends StatelessWidget {
  const _SearchDoor();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          Gap.margin(context),
          Gap.xs,
          Gap.margin(context) - Gap.sm,
          Gap.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Pressable(
                key: const ValueKey('explore-search'),
                onTap: () => context.push('/search'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: Gap.touch),
                  padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
                  decoration: BoxDecoration(
                    color: palette.raised,
                    border: Border.all(color: palette.edge),
                    borderRadius: const BorderRadius.all(Corner.control),
                  ),
                  child: Row(
                    children: [
                      LooktaIcon(
                        LooktaGlyph.explore,
                        size: 22,
                        color: palette.ink,
                      ),
                      const SizedBox(width: Gap.sm),
                      Expanded(
                        child: Text(
                          context.l10n.searchHint,
                          style: context.type.body.tint(palette.quiet),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: Gap.xxs),
            IconAction(
              glyph: LooktaGlyph.filter,
              label: context.l10n.filters,
              onTap: () => context.push('/search?filters=open'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The tag the shelf is narrowed to, and the way back to all of it.
class _Tag extends StatelessWidget {
  const _Tag(this.tag);

  final String tag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(Gap.margin(context)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.tagFilter(tag),
            style: context.type.headline,
          ),
        ),
        TextAction(
          label: context.l10n.clearFilters,
          onTap: () => context.go('/browse'),
        ),
      ],
    ),
  );
}

/// Finds from the reader's interests. Nothing until they have chosen some.
class _ForYou extends ConsumerWidget {
  const _ForYou();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finds = ref.watch(forYouProvider).asData?.value ?? const [];
    if (finds.isEmpty) return const SliverToBoxAdapter();
    return SliverSection(
      toned: true,
      head: SectionHead(
        context.l10n.exploreForYou,
        note: context.l10n.exploreForYouNote,
        actionLabel: context.l10n.exploreForYouChange,
        onAction: () => context.go('/profile'),
        spot: SpotInk.violet,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SideRail(
            itemWidth: 168,
            children: [
              for (final find in finds)
                ProductCard(product: find, placement: 'explore_for_you'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Collection extends StatelessWidget {
  const _Collection(this.section);

  final DiscoverySection section;

  @override
  Widget build(BuildContext context) {
    final spot = SpotInk.forSubject(section.id);
    return CollectionTile(
      title: section.title,
      count: context.l10n.findCount(section.products.length),
      spot: spot,
      photos: [
        for (final find in section.products.take(3))
          find.photo(context.palette.band),
      ],
      onTap: () => context.push(section.destination!),
    );
  }
}

/// Everything, in the order the reader picks, for as long as it lasts.
class _ShelfSection extends ConsumerWidget {
  const _ShelfSection({required this.query, required this.onSort});

  final ShelfQuery query;
  final ValueChanged<CatalogSort> onSort;

  static const _sorts = [
    CatalogSort.trending,
    CatalogSort.newest,
    CatalogSort.priceLowToHigh,
    CatalogSort.curatorRating,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final margin = Gap.margin(context);
    final shelf = ref.watch(shelfProvider(query));
    final value = shelf.asData?.value;
    Widget inset(Widget child) => SliverPadding(
      padding: EdgeInsets.fromLTRB(margin, 0, margin, Gap.lg),
      sliver: SliverToBoxAdapter(child: child),
    );
    return SliverSection(
      head: SectionHead(
        l10n.exploreShelf,
        note: switch (query.sort) {
          CatalogSort.trending => l10n.trendingExplanation,
          _ => l10n.exploreShelfNote,
        },
        spot: SpotInk.sky,
      ),
      slivers: [
        inset(
          TabChoice(
            options: _sorts,
            value: query.sort,
            labelOf: (sort) => switch (sort) {
              CatalogSort.newest => l10n.shelfNewest,
              CatalogSort.priceLowToHigh => l10n.shelfCheapest,
              CatalogSort.curatorRating => l10n.shelfTopRated,
              _ => l10n.shelfTrending,
            },
            onChanged: onSort,
          ),
        ),
        if (value != null && value.items.isEmpty)
          inset(
            LooktaEmptyState(
              icon: Icons.sell_outlined,
              title: l10n.searchNoResultsTitle,
              body: l10n.filterNoResultsBody,
            ),
          )
        else if (value != null)
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: margin),
            sliver: SliverProductGrid(
              products: value.items,
              placement: query.tag == null ? 'browse_shelf' : 'browse_results',
            ),
          )
        else if (shelf.hasError)
          inset(
            LooktaInlineError(
              message: l10n.catalogLoadFailed,
              onRetry: () => ref.invalidate(shelfProvider(query)),
            ),
          )
        else
          inset(const ProductGridSkeleton()),
        if (value != null && value.failed)
          inset(
            Padding(
              padding: const EdgeInsets.only(top: Gap.lg),
              child: LooktaInlineError(
                message: l10n.moreResultsFailed,
                contentRemainsAvailable: true,
                onRetry: () =>
                    unawaited(ref.read(shelfProvider(query).notifier).more()),
              ),
            ),
          ),
      ],
    );
  }
}
