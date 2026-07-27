import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../auth/application/auth_controller.dart';
import '../data/engagement_repository.dart';
import '../domain/engagement_models.dart';

/// Provides monitoring and messaging access for the signed-in shopper.
///
/// Returns `null` for a guest or an unconfigured build. Every engagement
/// surface reads that as "sign in to use this" rather than as a failure.
final engagementRepositoryProvider = Provider<EngagementRepository?>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  if (ref.watch(authControllerProvider).asData?.value == null) {
    return null;
  }
  try {
    return EngagementRepository(
      Supabase.instance.client,
      languageCode: ref.watch(localeControllerProvider).languageCode,
    );
  } on StateError {
    return null;
  }
});

/// Newest inbox messages, or an empty list for a guest.
final notificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  final repository = ref.watch(engagementRepositoryProvider);
  return repository == null
      ? const <AppNotification>[]
      : repository.fetchNotifications();
});

/// Unread message count backing the header bell.
///
/// A failure here resolves to zero: an unread dot is a hint, and a broken
/// count must never replace the rest of the header with an error.
final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(engagementRepositoryProvider);
  if (repository == null) {
    return 0;
  }
  try {
    return await repository.fetchUnreadCount();
  } on Object {
    return 0;
  }
});

/// The shopper's saved searches.
final savedSearchesProvider = FutureProvider<List<SavedSearch>>((ref) async {
  final repository = ref.watch(engagementRepositoryProvider);
  return repository == null
      ? const <SavedSearch>[]
      : repository.fetchSavedSearches();
});

/// The shopper's watchlists.
final watchlistsProvider = FutureProvider<List<Watchlist>>((ref) async {
  final repository = ref.watch(engagementRepositoryProvider);
  return repository == null
      ? const <Watchlist>[]
      : repository.fetchWatchlists();
});

/// Every watched product and category, grouped by watchlist identifier.
final watchlistItemsProvider = FutureProvider<Map<String, List<WatchlistItem>>>(
  (ref) async {
    final repository = ref.watch(engagementRepositoryProvider);
    if (repository == null) {
      return const <String, List<WatchlistItem>>{};
    }
    final items = await repository.fetchWatchlistItems();
    final grouped = <String, List<WatchlistItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.watchlistId, () => <WatchlistItem>[]).add(item);
    }
    return Map.unmodifiable(grouped);
  },
);

/// Localized titles for every watched product, keyed by product identifier.
final watchedProductsProvider = FutureProvider<Map<String, WatchedProduct>>((
  ref,
) async {
  final repository = ref.watch(engagementRepositoryProvider);
  final grouped = await ref.watch(watchlistItemsProvider.future);
  final ids = <String>{
    for (final items in grouped.values)
      for (final item in items) ?item.productId,
  };
  if (repository == null || ids.isEmpty) {
    return const <String, WatchedProduct>{};
  }
  final products = await repository.fetchWatchedProducts(ids.toList());
  return Map.unmodifiable(<String, WatchedProduct>{
    for (final product in products) product.id: product,
  });
});

/// Recent delivered watchlist changes, newest first.
final watchlistAlertsProvider = FutureProvider<List<WatchlistAlert>>((
  ref,
) async {
  final repository = ref.watch(engagementRepositoryProvider);
  return repository == null
      ? const <WatchlistAlert>[]
      : repository.fetchWatchlistAlerts();
});
