import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../domain/engagement_models.dart';

/// Reads and writes the shopper's own monitoring and messaging state.
///
/// Every table below is owner-scoped by row-level security, so the client
/// never filters by user identifier: the server decides what belongs to the
/// caller. There is a single implementation on purpose — these surfaces are
/// meaningless without a session, so there is no demo variant to fall back to.
class EngagementRepository {
  /// Creates a repository over the authenticated public client.
  const EngagementRepository(this._client, {required this.languageCode});

  /// Newest notifications the inbox shows at once.
  static const notificationLimit = 50;

  final SupabaseClient _client;

  /// Active interface language for localized product titles.
  final String languageCode;

  /// Loads the newest inbox messages.
  Future<List<AppNotification>> fetchNotifications() {
    return _guard('Notifications could not be loaded.', () async {
      final rows = await _client
          .from('notifications')
          .select('id, kind, title, body, internal_path, read_at, created_at')
          .order('created_at', ascending: false)
          .limit(notificationLimit);
      return rows.map(AppNotification.fromRow).toList(growable: false);
    });
  }

  /// Counts unread messages without loading their content.
  Future<int> fetchUnreadCount() {
    return _guard('The unread count could not be read.', () async {
      final rows = await _client
          .from('notifications')
          .select('id')
          .isFilter('read_at', null)
          .limit(notificationLimit);
      return rows.length;
    });
  }

  /// Marks [ids] read at the server's clock.
  ///
  /// A trigger rejects any other column change, so this is the only mutation
  /// the shopper is permitted to make on a notification.
  Future<void> markNotificationsRead(List<String> ids) {
    if (ids.isEmpty) {
      return Future<void>.value();
    }
    return _guard('The read state could not be saved.', () async {
      await _client
          .from('notifications')
          .update(<String, Object?>{
            'read_at': DateTime.now().toUtc().toIso8601String(),
          })
          .inFilter('id', ids)
          .isFilter('read_at', null);
    });
  }

  /// Registers or refreshes this device's push token.
  Future<void> registerPushToken({
    required String userId,
    required String token,
    required String platform,
  }) {
    return _guard('The device could not be registered.', () async {
      await _client.from('push_tokens').upsert(<String, Object?>{
        'user_id': userId,
        'token': token,
        'platform': platform,
        'is_active': true,
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
        'invalidated_at': null,
      }, onConflict: 'token');
    });
  }

  /// Stops device delivery to [token] without discarding its history.
  Future<void> deactivatePushToken(String token) {
    return _guard('The device could not be unregistered.', () async {
      await _client
          .from('push_tokens')
          .update(<String, Object?>{
            'is_active': false,
            'invalidated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('token', token);
    });
  }

  /// Loads the shopper's saved searches, newest change first.
  Future<List<SavedSearch>> fetchSavedSearches() {
    return _guard('Saved searches could not be loaded.', () async {
      final rows = await _client
          .from('saved_searches')
          .select()
          .order('updated_at', ascending: false);
      return rows.map(SavedSearch.fromRow).toList(growable: false);
    });
  }

  /// Stores a new saved search and returns the server's record of it.
  Future<SavedSearch> createSavedSearch({
    required String name,
    required String? query,
    required Map<String, String> filters,
    required String countryCode,
    required String currencyCode,
    required DeliveryMode delivery,
    int digestIntervalHours = 24,
  }) {
    return _guard('The search could not be saved.', () async {
      final row = await _client
          .from('saved_searches')
          .insert(<String, Object?>{
            'name': name,
            'query': query,
            'filters': filters,
            // Newest is the useful default for a recurring monitor: a saved
            // search exists to surface what appeared since the last run.
            'sort_key': 'newest',
            'country_code': countryCode,
            'currency_code': currencyCode,
            'digest_interval_hours': digestIntervalHours,
            'delivery': delivery.wireName,
          })
          .select()
          .single();
      return SavedSearch.fromRow(row);
    });
  }

  /// Pauses or resumes backend evaluation of a saved search.
  Future<void> setSavedSearchActive(String id, {required bool isActive}) {
    return _guard('The saved search could not be updated.', () async {
      await _client
          .from('saved_searches')
          .update(<String, Object?>{
            'is_active': isActive,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id);
    });
  }

  /// Removes a saved search and its delivery history.
  Future<void> deleteSavedSearch(String id) {
    return _guard('The saved search could not be deleted.', () async {
      await _client.from('saved_searches').delete().eq('id', id);
    });
  }

  /// Loads the shopper's watchlists, newest change first.
  Future<List<Watchlist>> fetchWatchlists() {
    return _guard('Watchlists could not be loaded.', () async {
      final rows = await _client
          .from('product_watchlists')
          .select()
          .order('updated_at', ascending: false);
      return rows.map(Watchlist.fromRow).toList(growable: false);
    });
  }

  /// Creates a watchlist and returns the server's record of it.
  Future<Watchlist> createWatchlist(String name) {
    return _guard('The watchlist could not be created.', () async {
      final row = await _client
          .from('product_watchlists')
          .insert(<String, Object?>{'name': name})
          .select()
          .single();
      return Watchlist.fromRow(row);
    });
  }

  /// Pauses or resumes the hourly evaluator for one watchlist.
  Future<void> setWatchlistActive(String id, {required bool isActive}) {
    return _guard('The watchlist could not be updated.', () async {
      await _client
          .from('product_watchlists')
          .update(<String, Object?>{
            'is_active': isActive,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id);
    });
  }

  /// Deletes a watchlist together with its items and delivery history.
  Future<void> deleteWatchlist(String id) {
    return _guard('The watchlist could not be deleted.', () async {
      await _client.from('product_watchlists').delete().eq('id', id);
    });
  }

  /// Loads every item across the shopper's watchlists.
  Future<List<WatchlistItem>> fetchWatchlistItems() {
    return _guard('Watched items could not be loaded.', () async {
      final rows = await _client
          .from('product_watchlist_items')
          .select('id, watchlist_id, product_id, category_id')
          .order('created_at', ascending: false);
      return rows.map(WatchlistItem.fromRow).toList(growable: false);
    });
  }

  /// Adds a product or category rule to [watchlistId].
  ///
  /// Exactly one of [productId] and [categoryId] must be supplied; the table
  /// enforces the same rule, so a mistake here fails loudly rather than
  /// storing a rule the evaluator cannot interpret.
  Future<void> addWatchlistItem({
    required String watchlistId,
    String? productId,
    String? categoryId,
  }) {
    assert(
      (productId == null) != (categoryId == null),
      'A watchlist item watches either a product or a category.',
    );
    return _guard('The item could not be watched.', () async {
      await _client.from('product_watchlist_items').upsert(<String, Object?>{
        'watchlist_id': watchlistId,
        'product_id': productId,
        'category_id': categoryId,
      }, onConflict: 'watchlist_id, product_id, category_id');
    });
  }

  /// Removes one watched item.
  Future<void> removeWatchlistItem(String id) {
    return _guard('The item could not be removed.', () async {
      await _client.from('product_watchlist_items').delete().eq('id', id);
    });
  }

  /// Loads recent delivered changes across the shopper's watched items.
  Future<List<WatchlistAlert>> fetchWatchlistAlerts() {
    return _guard('Alert history could not be loaded.', () async {
      final rows = await _client
          .from('product_watchlist_deliveries')
          .select('id, item_id, change_key, delivered_at')
          .order('delivered_at', ascending: false)
          .limit(50);
      return rows.map(WatchlistAlert.fromRow).toList(growable: false);
    });
  }

  /// Resolves localized titles for watched products.
  Future<List<WatchedProduct>> fetchWatchedProducts(List<String> ids) {
    if (ids.isEmpty) {
      return Future.value(const <WatchedProduct>[]);
    }
    return _guard('Watched products could not be loaded.', () async {
      final response = await _client.rpc<Object?>(
        'products_by_ids_locale',
        params: <String, Object?>{
          'p_product_ids': ids,
          'p_language_code': languageCode,
        },
      );
      if (response is! List<Object?>) {
        return const <WatchedProduct>[];
      }
      return response
          .whereType<Map<String, Object?>>()
          .map(WatchedProduct.fromRow)
          .toList(growable: false);
    });
  }

  Future<T> _guard<T>(String message, Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (error) {
      throw AppFailure(
        // A denied row-level-security check is an authorization answer, not a
        // transient outage, so retrying it would only repeat the refusal.
        code: error.code == '42501'
            ? AppFailureCode.forbidden
            : AppFailureCode.unavailable,
        message: message,
        retryable: error.code != '42501',
        cause: error,
      );
    }
  }
}
