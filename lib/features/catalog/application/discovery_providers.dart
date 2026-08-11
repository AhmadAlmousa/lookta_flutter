import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/app_failure.dart';
import '../../auth/application/auth_controller.dart';
import '../data/demo_discovery_repository.dart';
import '../data/discovery_repository.dart';
import '../data/fallback_discovery_repository.dart';
import '../data/supabase_discovery_repository.dart';
import '../domain/catalog_item.dart' as catalog_item;
import '../domain/discovery_models.dart';

/// Provides complete public discovery reads for the active presentation context.
final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  final languageCode = ref.watch(localeControllerProvider).languageCode;
  final displayCurrency = ref.watch(displayCurrencyControllerProvider);
  // Home is composed per market, so changing where a shopper ships to
  // recomposes the page rather than only its prices.
  final countryCode = ref.watch(shippingCountryControllerProvider);
  final fixtures = DemoDiscoveryRepository(languageCode: languageCode);
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return fixtures;
  }
  try {
    return FallbackDiscoveryRepository(
      liveRepository: SupabaseDiscoveryRepository(
        Supabase.instance.client,
        languageCode: languageCode,
        displayCurrency: displayCurrency,
        countryCode: countryCode,
      ),
      fixtureRepository: fixtures,
    );
  } on StateError {
    return fixtures;
  }
});

/// Loads the active homepage and Explore composition.
final homeDiscoveryProvider = FutureProvider<HomeDiscovery>(
  (ref) => ref.watch(discoveryRepositoryProvider).fetchHome(),
);

/// Approved products by the curators the signed-in shopper follows.
///
/// Empty for a guest without asking the server: the read is granted only to
/// `authenticated`, and a rail nobody can fill is not worth a round trip.
final followingFeedProvider = FutureProvider<List<catalog_item.CatalogItem>>((
  ref,
) async {
  if (ref.watch(authControllerProvider).asData?.value == null) {
    return const <catalog_item.CatalogItem>[];
  }
  return ref.watch(discoveryRepositoryProvider).fetchFollowingFeed();
});

/// Keeps device recent searches synchronized with Drift.
final recentSearchesProvider =
    AsyncNotifierProvider<RecentSearchesController, List<String>>(
      RecentSearchesController.new,
    );

/// Controls the retained, paginated Search destination.
final catalogSearchControllerProvider =
    NotifierProvider<CatalogSearchController, CatalogSearchState>(
      CatalogSearchController.new,
    );

/// Coordinates all loaded public editorial routes.
final editorialDestinationsProvider =
    NotifierProvider<
      EditorialDestinationsController,
      Map<EditorialKey, AsyncValue<EditorialDestination?>>
    >(EditorialDestinationsController.new);

/// Immutable retained state for the public Search route.
class CatalogSearchState {
  /// Creates a search state.
  const CatalogSearchState({
    this.query = '',
    this.filters = const CatalogFilters(),
    this.items = const [],
    this.totalCount = 0,
    this.nextOffset,
    this.scrollOffset = 0,
    this.initialized = false,
    this.isLoadingInitial = false,
    this.isLoadingMore = false,
    this.error,
  });

  /// Current free-text query.
  final String query;

  /// Current server-side filters.
  final CatalogFilters filters;

  /// Loaded product pages.
  final List<catalog_item.CatalogItem> items;

  /// Total matching server results.
  final int totalCount;

  /// Offset for the next page.
  final int? nextOffset;

  /// Retained scroll position for a product-detail round trip.
  final double scrollOffset;

  /// Whether local/deep-link restoration has completed.
  final bool initialized;

  /// Whether the first page is loading.
  final bool isLoadingInitial;

  /// Whether an additional page is loading.
  final bool isLoadingMore;

  /// Last retryable error while preserving query and filters.
  final Object? error;

  /// Canonical query parameters representing this search.
  Map<String, String> get queryParameters => <String, String>{
    if (query.trim().isNotEmpty) 'q': query.trim(),
    ...filters.toQueryParameters(),
  };

  /// Produces a changed state.
  CatalogSearchState copyWith({
    String? query,
    CatalogFilters? filters,
    List<catalog_item.CatalogItem>? items,
    int? totalCount,
    Object? nextOffset = _absent,
    double? scrollOffset,
    bool? initialized,
    bool? isLoadingInitial,
    bool? isLoadingMore,
    Object? error = _absent,
  }) {
    return CatalogSearchState(
      query: query ?? this.query,
      filters: filters ?? this.filters,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      nextOffset: nextOffset == _absent ? this.nextOffset : nextOffset as int?,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      initialized: initialized ?? this.initialized,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error == _absent ? this.error : error,
    );
  }
}

/// Loads, saves, and clears bounded recent-search history.
class RecentSearchesController extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() =>
      ref.watch(appDatabaseProvider).readRecentSearches();

  /// Records one meaningful query, keeping the eight newest unique values.
  Future<void> save(String query) async {
    await ref.read(appDatabaseProvider).saveRecentSearch(query);
    state = AsyncData(await ref.read(appDatabaseProvider).readRecentSearches());
  }

  /// Clears all recent query chips.
  Future<void> clear() async {
    await ref.read(appDatabaseProvider).clearRecentSearches();
    state = const AsyncData(<String>[]);
  }
}

/// Provides debounced, cancellable, paginated public product search.
class CatalogSearchController extends Notifier<CatalogSearchState> {
  static const _stateKey = 'catalog.search_state';

  Timer? _debounce;
  var _generation = 0;

  @override
  CatalogSearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    ref.listen(displayCurrencyControllerProvider, (previous, next) {
      if (previous == null || previous == next || !state.initialized) {
        return;
      }
      state = state.copyWith(
        filters: state.filters.copyWith(minimumPrice: null, maximumPrice: null),
      );
      unawaited(refresh());
    });
    ref.listen(localeControllerProvider, (previous, next) {
      if (previous == null ||
          previous.languageCode == next.languageCode ||
          !state.initialized) {
        return;
      }
      unawaited(refresh());
    });
    return const CatalogSearchState();
  }

  /// Restores URL state first, then safe local query and scroll state.
  Future<void> initialize({
    required String query,
    required CatalogFilters filters,
  }) async {
    if (state.initialized) {
      final incoming = <String, String>{
        if (query.trim().isNotEmpty) 'q': query.trim(),
        ...filters.toQueryParameters(),
      };
      if (incoming.isNotEmpty && !_sameParameters(incoming, state)) {
        state = state.copyWith(query: query, filters: filters, scrollOffset: 0);
        await refresh();
      }
      return;
    }

    var restoredQuery = query.trim();
    var restoredFilters = filters;
    var restoredOffset = 0.0;
    if (restoredQuery.isEmpty && filters.isEmpty) {
      final encoded = await ref
          .read(appDatabaseProvider)
          .readPreference(_stateKey);
      final restored = _decodeState(encoded);
      if (restored case final value?) {
        restoredQuery = value.query;
        restoredFilters = value.filters;
        restoredOffset = value.scrollOffset;
      }
    }
    state = state.copyWith(
      query: restoredQuery,
      filters: restoredFilters,
      scrollOffset: restoredOffset,
      initialized: true,
    );
    await refresh();
  }

  /// Updates text immediately and queries after a 300 millisecond pause.
  void updateQuery(String query) {
    _debounce?.cancel();
    _generation += 1;
    state = state.copyWith(query: query, scrollOffset: 0, error: null);
    _persist();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(refresh(saveRecent: query.trim().isNotEmpty));
    });
  }

  /// Applies a complete filter set and resets pagination.
  Future<void> applyFilters(CatalogFilters filters) async {
    _debounce?.cancel();
    state = state.copyWith(filters: filters, scrollOffset: 0, error: null);
    await refresh();
  }

  /// Clears all filters while preserving the query.
  Future<void> clearFilters() => applyFilters(const CatalogFilters());

  /// Requests a fresh first page for the current context.
  Future<void> refresh({bool saveRecent = false}) async {
    final generation = ++_generation;
    state = state.copyWith(
      isLoadingInitial: true,
      isLoadingMore: false,
      error: null,
      nextOffset: null,
    );
    try {
      final page = await _search(offset: 0);
      if (generation != _generation) {
        return;
      }
      state = state.copyWith(
        items: page.items,
        totalCount: page.totalCount,
        nextOffset: page.nextOffset,
        isLoadingInitial: false,
        error: null,
      );
      if (saveRecent && state.query.trim().isNotEmpty) {
        await ref.read(recentSearchesProvider.notifier).save(state.query);
      }
      _persist();
    } on Object catch (error) {
      if (generation != _generation) {
        return;
      }
      state = state.copyWith(isLoadingInitial: false, error: error);
    }
  }

  /// Loads one additional page while preventing duplicate concurrent requests.
  Future<void> loadMore() async {
    final offset = state.nextOffset;
    if (offset == null || state.isLoadingMore || state.isLoadingInitial) {
      return;
    }
    final generation = _generation;
    state = state.copyWith(isLoadingMore: true, error: null);
    try {
      final page = await _search(offset: offset);
      if (generation != _generation) {
        return;
      }
      state = state.copyWith(
        items: <catalog_item.CatalogItem>[...state.items, ...page.items],
        totalCount: page.totalCount,
        nextOffset: page.nextOffset,
        isLoadingMore: false,
      );
    } on Object catch (error) {
      if (generation != _generation) {
        return;
      }
      state = state.copyWith(isLoadingMore: false, error: error);
    }
  }

  /// Retains scroll state for product-detail round trips and app relaunch.
  void recordScrollOffset(double offset) {
    if ((offset - state.scrollOffset).abs() < 24) {
      return;
    }
    state = state.copyWith(scrollOffset: offset);
    _persist();
  }

  Future<CatalogPage> _search({required int offset}) {
    return ref
        .read(discoveryRepositoryProvider)
        .search(
          CatalogSearchRequest(
            languageCode: ref.read(localeControllerProvider).languageCode,
            displayCurrency: ref.read(displayCurrencyControllerProvider),
            query: state.query.trim(),
            filters: state.filters,
            offset: offset,
          ),
        );
  }

  void _persist() {
    final payload = jsonEncode(<String, Object?>{
      'query': state.query,
      'filters': state.filters.toQueryParameters(),
      'scroll_offset': state.scrollOffset,
    });
    unawaited(
      ref.read(appDatabaseProvider).writePreference(_stateKey, payload),
    );
  }

  CatalogSearchState? _decodeState(String? encoded) {
    try {
      final decoded = jsonDecode(encoded ?? '');
      if (decoded is! Map<Object?, Object?>) {
        return null;
      }
      final query = decoded['query'];
      final offset = decoded['scroll_offset'];
      final rawFilters = decoded['filters'];
      if (query is! String ||
          offset is! num ||
          rawFilters is! Map<Object?, Object?>) {
        return null;
      }
      final parameters = <String, String>{};
      for (final entry in rawFilters.entries) {
        if (entry.key is String && entry.value is String) {
          parameters[entry.key as String] = entry.value as String;
        }
      }
      return CatalogSearchState(
        query: query,
        filters: CatalogFilters.fromQueryParameters(parameters),
        scrollOffset: offset.toDouble().clamp(0, double.maxFinite).toDouble(),
      );
    } on FormatException {
      return null;
    }
  }

  bool _sameParameters(
    Map<String, String> incoming,
    CatalogSearchState current,
  ) {
    final currentParameters = current.queryParameters;
    if (incoming.length != currentParameters.length) {
      return false;
    }
    return incoming.entries.every(
      (entry) => currentParameters[entry.key] == entry.value,
    );
  }
}

/// Coordinates loading, paging, refreshing, and curator-follow rollback.
class EditorialDestinationsController
    extends Notifier<Map<EditorialKey, AsyncValue<EditorialDestination?>>> {
  @override
  Map<EditorialKey, AsyncValue<EditorialDestination?>> build() =>
      <EditorialKey, AsyncValue<EditorialDestination?>>{};

  /// Loads the destination once while it remains in app state.
  Future<void> load(EditorialKey key) async {
    if (state.containsKey(key)) {
      return;
    }
    await refresh(key);
  }

  /// Bypasses retained state and reloads the first page.
  Future<void> refresh(EditorialKey key) async {
    state = <EditorialKey, AsyncValue<EditorialDestination?>>{
      ...state,
      key: const AsyncLoading(),
    };
    try {
      final destination = await ref
          .read(discoveryRepositoryProvider)
          .fetchEditorial(key);
      state = <EditorialKey, AsyncValue<EditorialDestination?>>{
        ...state,
        key: AsyncData(destination),
      };
    } on Object catch (error, stackTrace) {
      state = <EditorialKey, AsyncValue<EditorialDestination?>>{
        ...state,
        key: AsyncError(error, stackTrace),
      };
    }
  }

  /// Appends the next bounded product page.
  Future<void> loadMore(EditorialKey key) async {
    final current = state[key]?.asData?.value;
    final offset = current?.nextOffset;
    if (current == null || offset == null || current.isLoadingMore) {
      return;
    }
    state = <EditorialKey, AsyncValue<EditorialDestination?>>{
      ...state,
      key: AsyncData(
        current.copyWith(isLoadingMore: true, paginationFailed: false),
      ),
    };
    try {
      final page = await ref
          .read(discoveryRepositoryProvider)
          .fetchEditorial(key, offset: offset);
      if (page == null) {
        return;
      }
      state = <EditorialKey, AsyncValue<EditorialDestination?>>{
        ...state,
        key: AsyncData(
          current.copyWith(
            products: <catalog_item.CatalogItem>[
              ...current.products,
              ...page.products,
            ],
            totalCount: page.totalCount,
            nextOffset: page.nextOffset,
            isLoadingMore: false,
            paginationFailed: false,
          ),
        ),
      };
    } on Object {
      state = <EditorialKey, AsyncValue<EditorialDestination?>>{
        ...state,
        key: AsyncData(
          current.copyWith(isLoadingMore: false, paginationFailed: true),
        ),
      };
    }
  }

  /// Optimistically follows or unfollows a curator and rolls back on failure.
  Future<void> toggleFollow(EditorialKey key) async {
    if (ref.read(authControllerProvider).asData?.value == null) {
      throw const AppFailure(
        code: AppFailureCode.unauthorized,
        message: 'Sign in to follow a curator.',
      );
    }
    final current = state[key]?.asData?.value;
    if (current == null || key.kind != EditorialKind.curator) {
      return;
    }
    final next = !current.isFollowing;
    state = <EditorialKey, AsyncValue<EditorialDestination?>>{
      ...state,
      key: AsyncData(current.copyWith(isFollowing: next)),
    };
    try {
      await ref
          .read(discoveryRepositoryProvider)
          .setCuratorFollowed(key.identifier, followed: next);
    } on Object {
      state = <EditorialKey, AsyncValue<EditorialDestination?>>{
        ...state,
        key: AsyncData(current),
      };
      rethrow;
    }
  }
}

const Object _absent = Object();
