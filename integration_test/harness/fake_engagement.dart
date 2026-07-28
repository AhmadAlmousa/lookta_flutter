import 'package:lookta/features/engagement/data/engagement_repository.dart';
import 'package:lookta/features/engagement/domain/engagement_models.dart';

/// In-memory monitoring and messaging state that outlives an app restart.
///
/// Rows are stored in their wire shape and read back through the same
/// `fromRow` factories the live repository uses, so a journey exercises the
/// real parsing — including the rule that drops an external `internal_path`
/// rather than turning it into a tappable link.
class FakeEngagementRepository implements EngagementRepository {
  /// Language the live repository would resolve titles in.
  @override
  final String languageCode = 'en';

  /// `notifications` rows, newest first.
  final List<Map<String, Object?>> notifications = <Map<String, Object?>>[];

  /// `saved_searches` rows.
  final List<Map<String, Object?>> savedSearches = <Map<String, Object?>>[];

  /// `product_watchlists` rows.
  final List<Map<String, Object?>> watchlists = <Map<String, Object?>>[];

  /// `product_watchlist_items` rows.
  final List<Map<String, Object?>> watchlistItems = <Map<String, Object?>>[];

  /// `product_watchlist_deliveries` rows.
  final List<Map<String, Object?>> alerts = <Map<String, Object?>>[];

  /// Device tokens currently registered.
  final Set<String> activeTokens = <String>{};

  var _nextId = 1;

  /// Delivers a message to the inbox exactly as the backend processors do.
  ///
  /// [internalPath] is stored unvalidated on purpose: validation is the
  /// client's job and the journey has to be able to test a hostile value.
  void deliverNotification({
    required String title,
    String kind = 'price_drop',
    String body = 'A watched product changed.',
    String? internalPath,
  }) {
    notifications.insert(0, <String, Object?>{
      'id': 'notification-${_nextId++}',
      'kind': kind,
      'title': title,
      'body': body,
      'internal_path': internalPath,
      'read_at': null,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<AppNotification>> fetchNotifications() async =>
      notifications.map(AppNotification.fromRow).toList(growable: false);

  @override
  Future<int> fetchUnreadCount() async =>
      notifications.where((row) => row['read_at'] == null).length;

  @override
  Future<void> markNotificationsRead(List<String> ids) async {
    final readAt = DateTime.now().toUtc().toIso8601String();
    for (final row in notifications) {
      if (ids.contains(row['id']) && row['read_at'] == null) {
        row['read_at'] = readAt;
      }
    }
  }

  @override
  Future<void> registerPushToken({
    required String userId,
    required String token,
    required String platform,
  }) async {
    activeTokens.add(token);
  }

  @override
  Future<void> deactivatePushToken(String token) async {
    activeTokens.remove(token);
  }

  @override
  Future<List<SavedSearch>> fetchSavedSearches() async =>
      savedSearches.map(SavedSearch.fromRow).toList(growable: false);

  @override
  Future<SavedSearch> createSavedSearch({
    required String name,
    required String? query,
    required Map<String, String> filters,
    required String countryCode,
    required String currencyCode,
    required DeliveryMode delivery,
    int digestIntervalHours = 24,
  }) async {
    final row = <String, Object?>{
      'id': 'saved-search-${_nextId++}',
      'name': name,
      'query': query,
      'filters': filters,
      'sort_key': 'newest',
      'country_code': countryCode,
      'currency_code': currencyCode,
      'digest_interval_hours': digestIntervalHours,
      'delivery': delivery.wireName,
      'is_active': true,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    savedSearches.insert(0, row);
    return SavedSearch.fromRow(row);
  }

  @override
  Future<void> setSavedSearchActive(String id, {required bool isActive}) async {
    _rowWithId(savedSearches, id)?['is_active'] = isActive;
  }

  @override
  Future<void> deleteSavedSearch(String id) async {
    savedSearches.removeWhere((row) => row['id'] == id);
  }

  @override
  Future<List<Watchlist>> fetchWatchlists() async =>
      watchlists.map(Watchlist.fromRow).toList(growable: false);

  @override
  Future<Watchlist> createWatchlist(String name) async {
    final row = <String, Object?>{
      'id': 'watchlist-${_nextId++}',
      'name': name,
      'is_active': true,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    watchlists.insert(0, row);
    return Watchlist.fromRow(row);
  }

  @override
  Future<void> setWatchlistActive(String id, {required bool isActive}) async {
    _rowWithId(watchlists, id)?['is_active'] = isActive;
  }

  @override
  Future<void> deleteWatchlist(String id) async {
    watchlists.removeWhere((row) => row['id'] == id);
    watchlistItems.removeWhere((row) => row['watchlist_id'] == id);
  }

  @override
  Future<List<WatchlistItem>> fetchWatchlistItems() async =>
      watchlistItems.map(WatchlistItem.fromRow).toList(growable: false);

  @override
  Future<void> addWatchlistItem({
    required String watchlistId,
    String? productId,
    String? categoryId,
  }) async {
    final duplicate = watchlistItems.any(
      (row) =>
          row['watchlist_id'] == watchlistId &&
          row['product_id'] == productId &&
          row['category_id'] == categoryId,
    );
    if (duplicate) {
      return;
    }
    watchlistItems.insert(0, <String, Object?>{
      'id': 'watchlist-item-${_nextId++}',
      'watchlist_id': watchlistId,
      'product_id': productId,
      'category_id': categoryId,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> removeWatchlistItem(String id) async {
    watchlistItems.removeWhere((row) => row['id'] == id);
  }

  @override
  Future<List<WatchlistAlert>> fetchWatchlistAlerts() async =>
      alerts.map(WatchlistAlert.fromRow).toList(growable: false);

  @override
  Future<List<WatchedProduct>> fetchWatchedProducts(List<String> ids) async {
    return ids
        .map(
          (id) => WatchedProduct.fromRow(<String, Object?>{
            'id': id,
            'slug': id,
            'title': 'Watched product $id',
          }),
        )
        .toList(growable: false);
  }

  Map<String, Object?>? _rowWithId(
    List<Map<String, Object?>> rows,
    String id,
  ) => rows.where((row) => row['id'] == id).firstOrNull;
}
