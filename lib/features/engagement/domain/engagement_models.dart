import '../../../core/navigation/internal_destination.dart';

/// How a monitor reaches the shopper.
enum DeliveryMode {
  /// Only the in-app inbox.
  inApp('in_app'),

  /// Only a device notification.
  device('device'),

  /// Both the inbox and the device.
  both('both');

  const DeliveryMode(this.wireName);

  /// Value stored in the `public.delivery_mode` column.
  final String wireName;

  /// Reads a server value, tolerating an unknown future mode.
  static DeliveryMode fromWire(Object? value) {
    return DeliveryMode.values
            .where((mode) => mode.wireName == value)
            .firstOrNull ??
        DeliveryMode.inApp;
  }

  /// Whether this mode asks for a device notification.
  bool get sendsToDevice => this != DeliveryMode.inApp;
}

/// One durable message in the shopper's inbox.
class AppNotification {
  /// Creates an inbox entry.
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.internalPath,
    this.readAt,
  });

  /// Reads one `notifications` row.
  ///
  /// [internalPath] is dropped unless it is a safe in-app path, so a stored
  /// external destination can never become a tappable link.
  factory AppNotification.fromRow(Map<String, Object?> row) {
    return AppNotification(
      id: row['id']! as String,
      kind: row['kind'] as String? ?? 'general',
      title: row['title'] as String? ?? '',
      body: row['body'] as String? ?? '',
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      internalPath: validInternalDestination(row['internal_path'] as String?),
      readAt: DateTime.tryParse(row['read_at'] as String? ?? '')?.toLocal(),
    );
  }

  /// Stable notification identifier.
  final String id;

  /// Server-defined message category, used only for its icon.
  final String kind;

  /// Short headline.
  final String title;

  /// Explanatory text.
  final String body;

  /// When the backend created the message.
  final DateTime createdAt;

  /// Validated in-app destination, or `null` when there is nothing to open.
  final String? internalPath;

  /// When the shopper read the message.
  final DateTime? readAt;

  /// Whether the message still needs attention.
  bool get isUnread => readAt == null;
}

/// A stored search definition evaluated on a schedule by the backend.
class SavedSearch {
  /// Creates a saved search.
  const SavedSearch({
    required this.id,
    required this.name,
    required this.filters,
    required this.countryCode,
    required this.currencyCode,
    required this.digestIntervalHours,
    required this.delivery,
    required this.isActive,
    required this.createdAt,
    this.query,
    this.lastEvaluatedAt,
  });

  /// Reads one `saved_searches` row.
  factory SavedSearch.fromRow(Map<String, Object?> row) {
    final filters = row['filters'];
    return SavedSearch(
      id: row['id']! as String,
      name: row['name'] as String? ?? '',
      query: switch (row['query']) {
        final String value when value.trim().isNotEmpty => value,
        _ => null,
      },
      filters: filters is Map
          ? Map.unmodifiable(<String, String>{
              for (final entry in filters.entries)
                if (entry.key is String && entry.value is String)
                  entry.key as String: entry.value as String,
            })
          : const <String, String>{},
      countryCode: row['country_code'] as String? ?? 'SA',
      currencyCode: row['currency_code'] as String? ?? 'SAR',
      digestIntervalHours:
          (row['digest_interval_hours'] as num?)?.toInt() ?? 24,
      delivery: DeliveryMode.fromWire(row['delivery']),
      isActive: row['is_active'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      lastEvaluatedAt: DateTime.tryParse(
        row['last_evaluated_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  /// Stable saved-search identifier.
  final String id;

  /// Shopper-supplied name.
  final String name;

  /// Optional free-text query.
  final String? query;

  /// Canonical catalog query parameters, as produced by `CatalogFilters`.
  final Map<String, String> filters;

  /// Market the results are evaluated for.
  final String countryCode;

  /// Currency the results are priced in.
  final String currencyCode;

  /// Hours between backend evaluations.
  final int digestIntervalHours;

  /// Where matches are delivered.
  final DeliveryMode delivery;

  /// Whether the backend still evaluates this search.
  final bool isActive;

  /// When the shopper created the search.
  final DateTime createdAt;

  /// When the backend last evaluated it, or `null` when it never has.
  final DateTime? lastEvaluatedAt;

  /// Canonical in-app route that reproduces this search.
  String get route => Uri(
    path: '/search',
    queryParameters: <String, String>{'q': ?query, ...filters},
  ).toString();
}

/// A named collection of monitored products and categories.
class Watchlist {
  /// Creates a watchlist.
  const Watchlist({
    required this.id,
    required this.name,
    required this.isActive,
    required this.createdAt,
    this.lastCheckedAt,
  });

  /// Reads one `product_watchlists` row.
  factory Watchlist.fromRow(Map<String, Object?> row) {
    return Watchlist(
      id: row['id']! as String,
      name: row['name'] as String? ?? '',
      isActive: row['is_active'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      lastCheckedAt: DateTime.tryParse(
        row['last_checked_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  /// Stable watchlist identifier.
  final String id;

  /// Shopper-supplied name.
  final String name;

  /// Whether the hourly evaluator still checks this list.
  final bool isActive;

  /// When the shopper created the list.
  final DateTime createdAt;

  /// When the evaluator last ran, or `null` when it has not run yet.
  final DateTime? lastCheckedAt;
}

/// One monitored product or category inside a watchlist.
class WatchlistItem {
  /// Creates a watchlist item.
  const WatchlistItem({
    required this.id,
    required this.watchlistId,
    this.productId,
    this.categoryId,
  });

  /// Reads one `product_watchlist_items` row.
  factory WatchlistItem.fromRow(Map<String, Object?> row) {
    return WatchlistItem(
      id: row['id']! as String,
      watchlistId: row['watchlist_id']! as String,
      productId: row['product_id'] as String?,
      categoryId: row['category_id'] as String?,
    );
  }

  /// Stable item identifier.
  final String id;

  /// Owning watchlist.
  final String watchlistId;

  /// Watched product, when this item is a product rule.
  final String? productId;

  /// Watched category, when this item is a category rule.
  final String? categoryId;
}

/// A delivered watchlist change, kept so the shopper can see alert history.
class WatchlistAlert {
  /// Creates an alert record.
  const WatchlistAlert({
    required this.id,
    required this.itemId,
    required this.changeKey,
    required this.deliveredAt,
  });

  /// Reads one `product_watchlist_deliveries` row.
  factory WatchlistAlert.fromRow(Map<String, Object?> row) {
    return WatchlistAlert(
      id: row['id']! as String,
      itemId: row['item_id']! as String,
      changeKey: row['change_key'] as String? ?? '',
      deliveredAt:
          DateTime.tryParse(row['delivered_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Stable delivery identifier.
  final String id;

  /// Item the change was observed on.
  final String itemId;

  /// Backend-defined change category, for example `price` or `availability`.
  final String changeKey;

  /// When the change was delivered.
  final DateTime deliveredAt;
}

/// Minimal localized product identity for monitoring surfaces.
class WatchedProduct {
  /// Creates a watched-product summary.
  const WatchedProduct({
    required this.id,
    required this.slug,
    required this.title,
    this.imageUrl,
  });

  /// Reads one `products_by_ids_locale` element.
  factory WatchedProduct.fromRow(Map<String, Object?> row) {
    return WatchedProduct(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      title: row['title'] as String? ?? '',
      imageUrl: row['hero_image_url'] as String?,
    );
  }

  /// Stable product identifier.
  final String id;

  /// Canonical public slug.
  final String slug;

  /// Localized product title.
  final String title;

  /// Hero image, when the product has one.
  final String? imageUrl;
}
