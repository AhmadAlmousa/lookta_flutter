import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_expressive.dart';
import '../../../../shared/widgets/lookta_page.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../engagement/presentation/save_search_dialog.dart';
import '../../application/discovery_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/discovery_models.dart';
import '../widgets/product_grid.dart';

/// Lowest and highest loaded result prices, in whole display-currency units.
///
/// Only loaded pages are considered, so the range widens as more results
/// arrive. Returns null when the results carry no spread to slide across,
/// which is what keeps the slider from offering a range it cannot represent.
/// Localized name of one result ordering.
String _sortLabel(BuildContext context, CatalogSort sort) => switch (sort) {
  CatalogSort.trending => context.l10n.sortTrending,
  CatalogSort.newest => context.l10n.sortNewest,
  CatalogSort.priceLowToHigh => context.l10n.sortPriceLow,
  CatalogSort.priceHighToLow => context.l10n.sortPriceHigh,
  CatalogSort.curatorRating => context.l10n.sortCuratorRating,
};

({double minimum, double maximum})? _priceBounds(List<CatalogItem> items) {
  final prices = items.map((item) => item.priceMinorUnits).nonNulls;
  if (prices.isEmpty) {
    return null;
  }
  final minimum = (prices.reduce(math.min) / 100).floorToDouble();
  final maximum = (prices.reduce(math.max) / 100).ceilToDouble();
  return maximum > minimum ? (minimum: minimum, maximum: maximum) : null;
}

/// Dedicated paged, filterable, and state-restoring catalog search route.
class SearchPage extends ConsumerStatefulWidget {
  /// Creates Search from canonical URL state.
  const SearchPage({
    this.initialQuery = '',
    this.initialFilters = const CatalogFilters(),
    this.openFilters = false,
    super.key,
  });

  /// Query supplied by a deep link.
  final String initialQuery;

  /// Filters supplied by a deep link.
  final CatalogFilters initialFilters;

  /// Whether a compact entry point requested the filter sheet immediately.
  final bool openFilters;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;
  final _searchFocus = FocusNode();
  var _openedInitialFilters = false;
  var _restoredScroll = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _scrollController = ScrollController()..addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref
            .read(catalogSearchControllerProvider.notifier)
            .initialize(
              query: widget.initialQuery,
              filters: widget.initialFilters,
            ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final controller = ref.read(catalogSearchControllerProvider.notifier);
    controller.recordScrollOffset(_scrollController.offset);
    if (_scrollController.position.extentAfter < 520) {
      unawaited(controller.loadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(catalogSearchControllerProvider);
    final categories =
        ref.watch(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    _restoreTextAndScroll(state);
    final compact =
        MediaQuery.sizeOf(context).width < LooktaBreakpoints.expanded ||
        MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    if (widget.openFilters && compact && !_openedInitialFilters) {
      _openedInitialFilters = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFilters(state));
    }
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/browse'),
        title: Text(context.l10n.search),
        // On a phone the three controls that act on the result list live in
        // the floating toolbar below, where the boards put them: within reach
        // of the thumb and of the list they change.
        actions: compact
            ? null
            : [
                IconButton(
                  tooltip: context.l10n.saveThisSearch,
                  onPressed: () => unawaited(_saveSearch(state)),
                  icon: const Icon(Icons.bookmark_add_outlined),
                ),
              ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: compact && state.items.isNotEmpty
          ? LooktaFloatingToolbar(
              key: const ValueKey('catalog-search-toolbar'),
              actions: [
                LooktaToolbarAction(
                  label: context.l10n.sort,
                  tooltip: context.l10n.sort,
                  onPressed: () => unawaited(_openSort(state)),
                ),
                LooktaToolbarAction(
                  label: state.filters.activeCount > 0
                      ? '${context.l10n.filters} · ${state.filters.activeCount}'
                      : context.l10n.filters,
                  tooltip: context.l10n.filters,
                  onPressed: () => unawaited(_openFilters(state)),
                ),
                LooktaToolbarAction(
                  icon: Icons.bookmark_add_outlined,
                  tooltip: context.l10n.saveThisSearch,
                  onPressed: () => unawaited(_saveSearch(state)),
                ),
              ],
            )
          : null,
      body: LooktaEntrance(
        child: SingleChildScrollView(
          key: const ValueKey('catalog-search-scroll'),
          controller: _scrollController,
          child: LooktaPage(
            maxWidth: 1180,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The count above the query, as the boards state it: what the
                // page found comes before what was asked for, because the
                // field below repeats the question anyway.
                _ResultHeadline(state: state),
                _SearchField(
                  controller: _controller,
                  focusNode: _searchFocus,
                  query: state.query,
                  filterCount: state.filters.activeCount,
                  onChanged: _updateQuery,
                  onSubmitted: (_) => unawaited(
                    ref
                        .read(catalogSearchControllerProvider.notifier)
                        .refresh(saveRecent: state.query.trim().isNotEmpty),
                  ),
                  onClear: _clearQuery,
                  onClearFilters: () => _applyFilters(const CatalogFilters()),
                ),
                const SizedBox(height: 18),
                _RecentSearches(
                  visible: state.query.trim().isEmpty,
                  onSelected: _selectRecent,
                ),
                // The active-filter strip that used to sit here is gone: it
                // restated a count the toolbar already carries beside Filters,
                // and its two actions are now that button and the icon beside
                // the field.
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (compact) {
                      return _SearchResults(state: state);
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 276,
                          child: _FilterControls(
                            filters: state.filters,
                            categories: categories,
                            priceBounds: _priceBounds(state.items),
                            onApply: _applyFilters,
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(child: _SearchResults(state: state)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _restoreTextAndScroll(CatalogSearchState state) {
    if (state.initialized &&
        !_searchFocus.hasFocus &&
        _controller.text != state.query) {
      _controller.value = TextEditingValue(
        text: state.query,
        selection: TextSelection.collapsed(offset: state.query.length),
      );
    }
    if (state.initialized && !_restoredScroll && state.scrollOffset > 0) {
      _restoredScroll = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(
            state.scrollOffset.clamp(
              0,
              _scrollController.position.maxScrollExtent,
            ),
          );
        }
      });
    }
  }

  void _updateQuery(String value) {
    ref.read(catalogSearchControllerProvider.notifier).updateQuery(value);
    _replaceLocation();
  }

  void _clearQuery() {
    _controller.clear();
    _updateQuery('');
  }

  void _selectRecent(String query) {
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _updateQuery(query);
  }

  Future<void> _applyFilters(CatalogFilters filters) async {
    await ref
        .read(catalogSearchControllerProvider.notifier)
        .applyFilters(filters);
    _replaceLocation();
  }

  Future<void> _openFilters(CatalogSearchState state) async {
    final categories =
        ref.read(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    final filters = await showModalBottomSheet<CatalogFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          top: 16,
          right: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: _FilterControls(
            filters: state.filters,
            categories: categories,
            priceBounds: _priceBounds(state.items),
            showHeading: true,
            onApply: (value) => Navigator.of(context).pop(value),
          ),
        ),
      ),
    );
    if (filters != null && mounted) {
      await _applyFilters(filters);
    }
  }

  /// Offers the sort orders as their own sheet, the toolbar's first action.
  Future<void> _openSort(CatalogSearchState state) async {
    final chosen = await showModalBottomSheet<CatalogSort>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                context.l10n.sort,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            RadioGroup<CatalogSort>(
              groupValue: state.filters.sort,
              onChanged: (chosen) => Navigator.of(context).pop(chosen),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final value in CatalogSort.values)
                    RadioListTile<CatalogSort>(
                      value: value,
                      title: Text(_sortLabel(context, value)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (chosen != null && mounted && chosen != state.filters.sort) {
      await _applyFilters(state.filters.copyWith(sort: chosen));
    }
  }

  Future<void> _saveSearch(CatalogSearchState state) async {
    final parameters = Map<String, String>.from(state.queryParameters)
      ..remove('q');
    await saveCurrentSearch(
      context,
      ref,
      query: state.query,
      filterParameters: parameters,
      returnTo: Uri(
        path: '/search',
        queryParameters: state.queryParameters,
      ).toString(),
    );
  }

  void _replaceLocation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final parameters = ref
          .read(catalogSearchControllerProvider)
          .queryParameters;
      context.replace(
        Uri(path: '/search', queryParameters: parameters).toString(),
      );
    });
  }
}

/// What the page found, above what was asked for.
class _ResultHeadline extends StatelessWidget {
  const _ResultHeadline({required this.state});

  final CatalogSearchState state;

  @override
  Widget build(BuildContext context) {
    // Nothing at all before the first answer: a count of zero above an empty
    // field would read as a result rather than as a page waiting to be used.
    if (!state.initialized || state.items.isEmpty) {
      return const SizedBox.shrink();
    }
    final query = state.query.trim();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.resultCount(state.totalCount),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          if (query.isNotEmpty) ...[
            const SizedBox(height: 4),
            Semantics(
              header: true,
              child: Text(query, style: theme.textTheme.headlineLarge),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.filterCount,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.onClearFilters,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final int filterCount;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return SearchBar(
      key: const ValueKey('catalog-search-field'),
      controller: controller,
      focusNode: focusNode,
      autoFocus: query.isEmpty,
      hintText: context.l10n.searchHint,
      leading: const Icon(Icons.search_rounded),
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.none,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      trailing: [
        if (query.isNotEmpty)
          IconButton(
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded),
          ),
        if (filterCount > 0)
          IconButton(
            tooltip: context.l10n.clearFilters,
            onPressed: onClearFilters,
            icon: const Icon(Icons.filter_alt_off_rounded),
          ),
      ],
    );
  }
}

class _RecentSearches extends ConsumerWidget {
  const _RecentSearches({required this.visible, required this.onSelected});

  final bool visible;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!visible) {
      return const SizedBox.shrink();
    }
    final searches = ref.watch(recentSearchesProvider);
    return searches.when(
      data: (values) {
        if (values.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.recentSearches,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(recentSearchesProvider.notifier).clear(),
                    child: Text(context.l10n.clear),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final value in values)
                    ActionChip(
                      avatar: const Icon(Icons.history_rounded, size: 18),
                      label: Text(value),
                      onPressed: () => onSelected(value),
                    ),
                ],
              ),
            ],
          ),
        );
      },
      error: (error, stackTrace) => const SizedBox.shrink(),
      loading: () => const SizedBox(height: 42),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.state});

  final CatalogSearchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!state.initialized || (state.isLoadingInitial && state.items.isEmpty)) {
      return const ProductGridSkeleton(itemCount: 6);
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
      final contextDescription = [
        if (state.query.trim().isNotEmpty)
          context.l10n.queryContext(state.query.trim()),
        if (state.filters.activeCount > 0)
          context.l10n.filterContext(state.filters.activeCount),
      ].join(' · ');
      return LooktaEmptyState(
        icon: Icons.search_off_rounded,
        title: context.l10n.searchNoResultsTitle,
        body: contextDescription.isEmpty
            ? context.l10n.searchEmpty
            : context.l10n.noResultsFor(contextDescription),
      );
    }
    // The count is stated once, at the top of the page beside the query it
    // answers, rather than a second time immediately above the grid.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductGrid(products: state.items, placement: 'search_results'),
        if (state.isLoadingMore) ...[
          const SizedBox(height: 20),
          const Center(child: CircularProgressIndicator()),
        ],
        if (state.error != null && state.items.isNotEmpty) ...[
          const SizedBox(height: 18),
          LooktaInlineError(
            message: context.l10n.moreResultsFailed,
            contentRemainsAvailable: true,
            onRetry: () => unawaited(
              ref.read(catalogSearchControllerProvider.notifier).loadMore(),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterControls extends StatefulWidget {
  const _FilterControls({
    required this.filters,
    required this.categories,
    required this.priceBounds,
    required this.onApply,
    this.showHeading = false,
  });

  final CatalogFilters filters;
  final List<DiscoveryCategory> categories;

  /// Slider range taken from the current results, absent when there is none.
  final ({double minimum, double maximum})? priceBounds;

  final ValueChanged<CatalogFilters> onApply;
  final bool showHeading;

  @override
  State<_FilterControls> createState() => _FilterControlsState();
}

class _FilterControlsState extends State<_FilterControls> {
  late CatalogSort _sort;
  String? _category;
  double? _rating;
  late final TextEditingController _minimumPrice;
  late final TextEditingController _maximumPrice;
  late final TextEditingController _tag;

  @override
  void initState() {
    super.initState();
    _sort = widget.filters.sort;
    _category = widget.filters.categorySlug;
    _rating = widget.filters.minimumCuratorRating;
    _minimumPrice = TextEditingController(
      text: widget.filters.minimumPrice?.toString() ?? '',
    );
    _maximumPrice = TextEditingController(
      text: widget.filters.maximumPrice?.toString() ?? '',
    );
    _tag = TextEditingController(text: widget.filters.tagSlug ?? '');
  }

  @override
  void dispose() {
    _minimumPrice.dispose();
    _maximumPrice.dispose();
    _tag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bounds = widget.priceBounds;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      elevation: 1,
      shadowColor: Theme.of(context).colorScheme.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.shapes.extraLarge),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showHeading) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.filters,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Text(
              context.l10n.sort,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<CatalogSort>(
              isExpanded: true,
              initialValue: _sort,
              items: [
                for (final value in CatalogSort.values)
                  DropdownMenuItem(
                    value: value,
                    child: Text(_sortLabel(context, value)),
                  ),
              ],
              onChanged: (value) => setState(() => _sort = value ?? _sort),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.categories,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: _category,
              items: <DropdownMenuItem<String?>>[
                DropdownMenuItem(value: null, child: Text(context.l10n.all)),
                for (final category in widget.categories)
                  DropdownMenuItem(
                    value: category.slug,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.priceRange,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minimumPrice,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: context.l10n.minimumPrice,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maximumPrice,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: context.l10n.maximumPrice,
                    ),
                  ),
                ),
              ],
            ),
            if (bounds != null)
              RangeSlider(
                min: bounds.minimum,
                max: bounds.maximum,
                divisions: math.max(
                  1,
                  math.min(100, (bounds.maximum - bounds.minimum).round()),
                ),
                values: _priceRange(bounds),
                labels: RangeLabels(
                  '${_priceRange(bounds).start.round()}',
                  '${_priceRange(bounds).end.round()}',
                ),
                onChanged: (values) => setState(() {
                  _minimumPrice.text = '${values.start.round()}';
                  _maximumPrice.text = '${values.end.round()}';
                }),
              ),
            const SizedBox(height: 18),
            Text(
              context.l10n.minimumCuratorRating,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final value in <double?>[null, 3, 4, 4.5])
                  ChoiceChip(
                    selected: _rating == value,
                    label: Text(value == null ? context.l10n.any : '$value+'),
                    onSelected: (_) => setState(() => _rating = value),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _tag,
              textCapitalization: TextCapitalization.none,
              decoration: InputDecoration(
                labelText: context.l10n.tag,
                prefixIcon: const Icon(Icons.sell_outlined),
              ),
            ),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final clearButton = OutlinedButton(
                  onPressed: () => widget.onApply(const CatalogFilters()),
                  child: Text(context.l10n.clearFilters),
                );
                final applyButton = FilledButton(
                  onPressed: () => widget.onApply(_selectedFilters),
                  child: Text(context.l10n.applyFilters),
                );
                if (constraints.maxWidth < 340) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      applyButton,
                      const SizedBox(height: 10),
                      clearButton,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: clearButton),
                    const SizedBox(width: 10),
                    Expanded(child: applyButton),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String? _emptyToNull(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized.isEmpty ? null : normalized;
  }

  double? _price(String value) {
    final parsed = double.tryParse(value.trim());
    return parsed != null && parsed >= 0 ? parsed : null;
  }

  /// Slider position derived from the typed fields, so both stay in step.
  ///
  /// A field left empty or out of range reads as the corresponding bound
  /// rather than as a filter the shopper never asked for.
  RangeValues _priceRange(({double minimum, double maximum}) bounds) {
    final start = (_price(_minimumPrice.text) ?? bounds.minimum)
        .clamp(bounds.minimum, bounds.maximum)
        .toDouble();
    final end = (_price(_maximumPrice.text) ?? bounds.maximum)
        .clamp(start, bounds.maximum)
        .toDouble();
    return RangeValues(start, end);
  }

  CatalogFilters get _selectedFilters => CatalogFilters(
    categorySlug: _category,
    tagSlug: _emptyToNull(_tag.text),
    sort: _sort,
    minimumPrice: _price(_minimumPrice.text),
    maximumPrice: _price(_maximumPrice.text),
    minimumCuratorRating: _rating,
  );
}
