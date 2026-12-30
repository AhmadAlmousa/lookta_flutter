import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_expressive.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../application/discovery_providers.dart';
import '../../domain/discovery_models.dart';
import '../widgets/product_grid.dart';

/// Broad categories and honestly described outbound-interest trends.
class BrowsePage extends ConsumerStatefulWidget {
  /// Creates Explore, optionally constrained by an incoming tag deep link.
  const BrowsePage({this.initialTag, super.key});

  /// Canonical tag from a migrated product-chip destination.
  final String? initialTag;

  @override
  ConsumerState<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends ConsumerState<BrowsePage> {
  var _tagInitialized = false;

  @override
  Widget build(BuildContext context) {
    final discovery = ref.watch(homeDiscoveryProvider);
    final search = ref.watch(catalogSearchControllerProvider);
    if (!_tagInitialized && widget.initialTag != null) {
      _tagInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          ref
              .read(catalogSearchControllerProvider.notifier)
              .initialize(
                query: '',
                filters: CatalogFilters(tagSlug: widget.initialTag),
              ),
        );
      });
    }
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(homeDiscoveryProvider);
        if (widget.initialTag != null) {
          await ref.read(catalogSearchControllerProvider.notifier).refresh();
        }
      },
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('browse-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                context.l10n.browseTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.browseBody,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: MediaQuery.textScalerOf(
                  context,
                ).scale(56).clamp(56.0, 88.0),
                child: LooktaSearchPill(
                  hintText: context.l10n.searchHint,
                  onTap: () => context.push('/search'),
                  trailing: [
                    IconButton(
                      tooltip: context.l10n.filters,
                      onPressed: () => context.push('/search?filters=open'),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              if (widget.initialTag case final tag?) ...[
                InputChip(
                  avatar: const Icon(Icons.sell_outlined, size: 18),
                  label: Text(context.l10n.tagFilter(tag)),
                  onDeleted: () => context.go('/browse'),
                ),
                const SizedBox(height: 24),
                _TaggedResults(state: search),
              ] else
                discovery.when(
                  data: (value) => _ExploreContent(discovery: value),
                  error: (error, stackTrace) => LooktaInlineError(
                    message: context.l10n.catalogLoadFailed,
                    onRetry: () => ref.invalidate(homeDiscoveryProvider),
                  ),
                  loading: () => const ProductGridSkeleton(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreContent extends StatelessWidget {
  const _ExploreContent({required this.discovery});

  final HomeDiscovery discovery;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LooktaSection(
          title: context.l10n.categories,
          spot: SpotInk.teal,
          child: _CategoryTiles(categories: discovery.categories),
        ),
        const SizedBox(height: 32),
        LooktaSection(
          title: context.l10n.trendingNow,
          spot: SpotInk.sun,
          body: context.l10n.trendingExplanation,
          child: discovery.trending.isEmpty
              ? LooktaEmptyState(
                  icon: Icons.trending_up_rounded,
                  title: context.l10n.trendingEmptyTitle,
                  body: context.l10n.trendingEmptyBody,
                )
              : ProductGrid(
                  products: discovery.trending,
                  placement: 'browse_trending',
                ),
        ),
      ],
    );
  }
}

class _CategoryTiles extends StatelessWidget {
  const _CategoryTiles({required this.categories});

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        return GridView.builder(
          key: const ValueKey('category-tiles'),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            mainAxisExtent: 132,
          ),
          itemBuilder: (context, index) {
            final category = categories[index];
            return Semantics(
              button: true,
              label: category.name,
              child: InkWell(
                borderRadius: BorderRadius.circular(context.shapes.medium),
                onTap: () => context.push('/category/${category.slug}'),
                child: Ink(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(context.shapes.medium),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        category.emoji ?? '◌',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              category.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.tint(
                                    context.palette.spot(
                                      SpotInk.forSubject(category.id),
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.productCount(category.productCount),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TaggedResults extends ConsumerWidget {
  const _TaggedResults({required this.state});

  final CatalogSearchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!state.initialized || state.isLoadingInitial) {
      return const ProductGridSkeleton();
    }
    if (state.error != null && state.items.isEmpty) {
      return LooktaInlineError(
        message: context.l10n.catalogLoadFailed,
        onRetry: () => unawaited(
          ref.read(catalogSearchControllerProvider.notifier).refresh(),
        ),
      );
    }
    if (state.items.isEmpty) {
      return LooktaEmptyState(
        icon: Icons.sell_outlined,
        title: context.l10n.searchNoResultsTitle,
        body: context.l10n.filterNoResultsBody,
        actionLabel: context.l10n.clearFilters,
        onAction: () => context.go('/browse'),
      );
    }
    return ProductGrid(products: state.items, placement: 'browse_results');
  }
}
