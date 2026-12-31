import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_breakpoints.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../../shared/widgets/paper_field.dart';
import '../../../engagement/presentation/save_search_dialog.dart';
import '../../application/discovery_providers.dart';
import '../../domain/catalog_item.dart';
import '../../domain/discovery_models.dart';
import '../widgets/product_grid.dart';

/// Localized name of one result ordering.
String _sortLabel(BuildContext context, CatalogSort sort) => switch (sort) {
  CatalogSort.trending => context.l10n.sortTrending,
  CatalogSort.newest => context.l10n.sortNewest,
  CatalogSort.priceLowToHigh => context.l10n.sortPriceLow,
  CatalogSort.priceHighToLow => context.l10n.sortPriceHigh,
  CatalogSort.curatorRating => context.l10n.sortCuratorRating,
};

/// Lowest and highest loaded result prices, in whole display-currency units.
///
/// Only loaded pages are considered, so the range widens as more results
/// arrive. Returns null when the results carry no spread to slide across,
/// which is what keeps the slider from offering a range it cannot represent.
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
    _controller = TextEditingController(text: widget.initialQuery)
      ..addListener(_handleWords);
    _scrollController = ScrollController()..addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery.isEmpty &&
          widget.initialFilters.isEmpty &&
          !widget.openFilters) {
        _searchFocus.requestFocus();
      }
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
    final margin = Gap.margin(context);
    final results = _results(context, state);
    return Scaffold(
      body: CustomScrollView(
        key: const ValueKey('catalog-search-scroll'),
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverVellumBar(
            child: _SearchBar(
              controller: _controller,
              focusNode: _searchFocus,
              filterCount: state.filters.activeCount,
              onFilters: compact ? () => unawaited(_openFilters(state)) : null,
            ),
          ),
          if (state.query.trim().isEmpty)
            SliverToBoxAdapter(
              child: _RecentSearches(onSelected: _selectRecent),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(margin, Gap.md, margin, Gap.md),
            sliver: SliverToBoxAdapter(
              child: _ResultHead(
                state: state,
                onSort: compact ? () => unawaited(_openSort(state)) : null,
                onSave: () => unawaited(_saveSearch(state)),
                onClear: () => _applyFilters(const CatalogFilters()),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: margin),
            sliver: compact
                ? SliverMainAxisGroup(slivers: results)
                : SliverCrossAxisGroup(
                    slivers: [
                      SliverConstrainedCrossAxis(
                        maxExtent: 304,
                        sliver: SliverPadding(
                          padding: const EdgeInsetsDirectional.only(end: 28),
                          sliver: SliverToBoxAdapter(
                            child: _FilterControls(
                              key: ValueKey(state.queryParameters.toString()),
                              filters: state.filters,
                              categories: categories,
                              priceBounds: _priceBounds(state.items),
                              onApply: _applyFilters,
                            ),
                          ),
                        ),
                      ),
                      SliverCrossAxisExpanded(
                        flex: 1,
                        sliver: SliverMainAxisGroup(slivers: results),
                      ),
                    ],
                  ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: Gap.section)),
          const SliverBarGap(),
        ],
      ),
    );
  }

  List<Widget> _results(BuildContext context, CatalogSearchState state) {
    Widget box(Widget child) => SliverToBoxAdapter(child: child);
    if (!state.initialized || (state.isLoadingInitial && state.items.isEmpty)) {
      return [box(const ProductGridSkeleton(itemCount: 6))];
    }
    final controller = ref.read(catalogSearchControllerProvider.notifier);
    if (state.error != null && state.items.isEmpty) {
      return [
        box(
          LooktaInlineError(
            message: context.l10n.catalogLoadFailed,
            onRetry: () => unawaited(controller.refresh()),
          ),
        ),
      ];
    }
    if (state.items.isEmpty) return [box(_NothingFound(state))];
    return [
      SliverProductGrid(products: state.items, placement: 'search_results'),
      if (state.isLoadingMore)
        box(
          const Padding(
            padding: EdgeInsets.only(top: Gap.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      if (state.error != null)
        box(
          Padding(
            padding: const EdgeInsets.only(top: Gap.lg),
            child: LooktaInlineError(
              message: context.l10n.moreResultsFailed,
              contentRemainsAvailable: true,
              onRetry: () => unawaited(controller.loadMore()),
            ),
          ),
        ),
    ];
  }

  void _restoreTextAndScroll(CatalogSearchState state) {
    if (state.initialized && _controller.text != state.query) {
      // After the frame, because the field is already listening.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final query = ref.read(catalogSearchControllerProvider).query;
        if (_controller.text != query) _setWords(query);
      });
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

  /// Searches for new words, and ignores a moved cursor or restored text.
  void _handleWords() {
    final state = ref.read(catalogSearchControllerProvider);
    if (!state.initialized || _controller.text == state.query) return;
    ref
        .read(catalogSearchControllerProvider.notifier)
        .updateQuery(_controller.text);
    _replaceLocation();
  }

  void _setWords(String words) => _controller.value = TextEditingValue(
    text: words,
    selection: TextSelection.collapsed(offset: words.length),
  );

  void _selectRecent(String query) => _setWords(query);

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
    final filters = await showPaperSheet<CatalogFilters>(
      context,
      title: context.l10n.filters,
      builder: (context) => _FilterControls(
        filters: state.filters,
        categories: categories,
        priceBounds: _priceBounds(state.items),
        onApply: (value) => Navigator.of(context).pop(value),
      ),
    );
    if (filters != null && mounted) {
      await _applyFilters(filters);
    }
  }

  /// Offers the sort orders as their own sheet.
  Future<void> _openSort(CatalogSearchState state) async {
    final chosen = await showPaperSheet<CatalogSort>(
      context,
      title: context.l10n.sort,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final value in CatalogSort.values) ...[
            const Hairline(),
            Pressable(
              selected: value == state.filters.sort,
              onTap: () => Navigator.of(context).pop(value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _sortLabel(context, value),
                        style: context.type.body,
                      ),
                    ),
                    if (value == state.filters.sort)
                      const LooktaIcon(LooktaGlyph.check, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ],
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

/// The way back, the words, and on a phone the filters.
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.filterCount,
    required this.onFilters,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int filterCount;
  final VoidCallback? onFilters;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xs, Gap.xs, Gap.xs, Gap.sm),
      child: Row(
        children: [
          IconAction(
            glyph: LooktaGlyph.back,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            onTap: () =>
                context.canPop() ? context.pop() : context.go('/browse'),
          ),
          Expanded(
            child: SearchField(
              key: const ValueKey('catalog-search-field'),
              controller: controller,
              focusNode: focusNode,
              hint: context.l10n.searchHint,
              clearLabel: context.l10n.clear,
            ),
          ),
          if (onFilters case final onFilters?)
            IconAction(
              key: const ValueKey('catalog-search-filters'),
              glyph: LooktaGlyph.filter,
              label: filterCount == 0
                  ? context.l10n.filters
                  : '${context.l10n.filters} · $filterCount',
              onTap: onFilters,
            )
          else
            const SizedBox(width: Gap.sm),
        ],
      ),
    ),
  );
}

/// What the search found, and what can be done with it.
class _ResultHead extends StatelessWidget {
  const _ResultHead({
    required this.state,
    required this.onSort,
    required this.onSave,
    required this.onClear,
  });

  final CatalogSearchState state;

  /// Nothing where the ordering is already in view.
  final VoidCallback? onSort;
  final VoidCallback onSave;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = state.filters.activeCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // No count before the first answer: a zero would read as a result.
        if (state.initialized && state.items.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Text(
              [
                l10n.resultCount(state.totalCount),
                if (filters > 0) l10n.filterContext(filters),
              ].join(' · '),
              style: context.type.label.tint(context.palette.quiet),
            ),
          ),
        Wrap(
          spacing: Gap.lg,
          children: [
            if (onSort case final onSort?)
              TextAction(
                label: _sortLabel(context, state.filters.sort),
                onTap: onSort,
              ),
            TextAction(label: l10n.saveThisSearch, onTap: onSave),
            // The wide layout's panel has its own.
            if (filters > 0 && onSort != null)
              TextAction(label: l10n.clearFilters, onTap: onClear),
          ],
        ),
      ],
    );
  }
}

class _RecentSearches extends ConsumerWidget {
  const _RecentSearches({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searches = ref.watch(recentSearchesProvider).asData?.value;
    if (searches == null || searches.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.recentSearches,
                  style: context.type.title,
                ),
              ),
              TextAction(
                label: context.l10n.clear,
                onTap: () => ref.read(recentSearchesProvider.notifier).clear(),
              ),
            ],
          ),
        ),
        ChoiceRow(
          options: searches,
          labelOf: (words) => words,
          isSelected: (_) => false,
          onTap: onSelected,
        ),
      ],
    );
  }
}

class _NothingFound extends StatelessWidget {
  const _NothingFound(this.state);

  final CatalogSearchState state;

  @override
  Widget build(BuildContext context) {
    final asked = [
      if (state.query.trim().isNotEmpty)
        context.l10n.queryContext(state.query.trim()),
      if (state.filters.activeCount > 0)
        context.l10n.filterContext(state.filters.activeCount),
    ].join(' · ');
    return LooktaEmptyState(
      icon: Icons.search_off_rounded,
      title: context.l10n.searchNoResultsTitle,
      body: asked.isEmpty
          ? context.l10n.searchEmpty
          : context.l10n.noResultsFor(asked),
    );
  }
}

class _FilterControls extends StatefulWidget {
  const _FilterControls({
    required this.filters,
    required this.categories,
    required this.priceBounds,
    required this.onApply,
    super.key,
  });

  final CatalogFilters filters;
  final List<DiscoveryCategory> categories;

  /// Slider range taken from the current results, absent when there is none.
  final ({double minimum, double maximum})? priceBounds;

  final ValueChanged<CatalogFilters> onApply;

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
    final l10n = context.l10n;
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xs),
      child: Text(text, style: context.type.title),
    );
    Widget choices<T>(
      List<T> options,
      T chosen,
      String Function(T) labelOf,
      ValueChanged<T> onTap,
    ) => Wrap(
      spacing: Gap.xs,
      runSpacing: Gap.xs,
      children: [
        for (final option in options)
          ChoiceTile(
            label: labelOf(option),
            selected: option == chosen,
            onTap: () => setState(() => onTap(option)),
          ),
      ],
    );
    Widget price(TextEditingController controller, String label) => Expanded(
      child: PaperField(
        controller: controller,
        label: label,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title(l10n.sort),
        choices(
          CatalogSort.values,
          _sort,
          (value) => _sortLabel(context, value),
          (value) => _sort = value,
        ),
        title(l10n.categories),
        choices<String?>(
          [null, for (final category in widget.categories) category.slug],
          _category,
          (slug) => slug == null
              ? l10n.all
              : widget.categories
                    .firstWhere((category) => category.slug == slug)
                    .name,
          (slug) => _category = slug,
        ),
        title(l10n.priceRange),
        Row(
          spacing: Gap.xs,
          children: [
            price(_minimumPrice, l10n.minimumPrice),
            price(_maximumPrice, l10n.maximumPrice),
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
        title(l10n.minimumCuratorRating),
        choices<double?>(
          const [null, 3, 4, 4.5],
          _rating,
          (value) => value == null ? l10n.any : '$value+',
          (value) => _rating = value,
        ),
        const SizedBox(height: Gap.lg),
        PaperField(
          controller: _tag,
          label: l10n.tag,
          textCapitalization: TextCapitalization.none,
        ),
        const SizedBox(height: Gap.lg),
        InkButton(
          label: l10n.applyFilters,
          onTap: () => widget.onApply(_selectedFilters),
        ),
        const SizedBox(height: Gap.xs),
        QuietButton(
          label: l10n.clearFilters,
          onTap: () => widget.onApply(const CatalogFilters()),
        ),
      ],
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
