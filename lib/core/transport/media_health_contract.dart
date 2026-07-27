import 'contract_validation.dart';

/// Health of one stored gallery reference, as the server reported it.
enum MediaHealth {
  /// The reference resolved.
  healthy('healthy'),

  /// The host answered a definite `404` or `410`.
  ///
  /// Only this state is ever removable, and only after the server re-probes it
  /// during cleanup.
  missing('missing'),

  /// The check was inconclusive: a timeout, an unapproved host, or a server
  /// error. Never treated as evidence that the image is gone.
  needsReview('needs_review');

  const MediaHealth(this.wireName);

  /// Value used in the `media-health` response.
  final String wireName;

  /// Reads a server value, defaulting an unknown state to [needsReview].
  ///
  /// Defaulting the unknown case to the state that cannot be cleaned up keeps
  /// a future server value from ever widening what this build will delete.
  static MediaHealth fromWire(Object? value) =>
      MediaHealth.values
          .where((health) => health.wireName == value)
          .firstOrNull ??
      MediaHealth.needsReview;
}

/// Typed result of one `media-health` scan page.
final class MediaHealthScan {
  /// Creates a parsed scan page.
  const MediaHealthScan({
    required this.offset,
    required this.limit,
    required this.hasMore,
    required this.checked,
    required this.healthy,
    required this.missing,
    required this.needsReview,
    required this.items,
  });

  /// Parses the closed scan response contract.
  factory MediaHealthScan.fromJson(Object? value) {
    const fields = <String>{'page', 'summary', 'items'};
    const pageFields = <String>{'offset', 'limit', 'has_more'};
    const summaryFields = <String>{
      'checked',
      'healthy',
      'missing',
      'needs_review',
    };
    const name = 'media-health scan';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);

    final page = ContractValidation.object(json['page'], '$name page');
    ContractValidation.requireFields(page, pageFields, '$name page');
    ContractValidation.rejectUnknownFields(page, pageFields, '$name page');

    final summary = ContractValidation.object(json['summary'], '$name summary');
    ContractValidation.requireFields(summary, summaryFields, '$name summary');
    ContractValidation.rejectUnknownFields(
      summary,
      summaryFields,
      '$name summary',
    );

    final items = json['items'];
    if (items is! List<Object?> || items.length > 40) {
      throw const FormatException('Expected "items" to be a bounded array.');
    }
    return MediaHealthScan(
      offset:
          ContractValidation.nullableNonNegativeInteger(page, 'offset') ?? 0,
      limit: ContractValidation.nullableNonNegativeInteger(page, 'limit') ?? 0,
      hasMore: ContractValidation.requiredBoolean(page, 'has_more'),
      checked:
          ContractValidation.nullableNonNegativeInteger(summary, 'checked') ??
          0,
      healthy:
          ContractValidation.nullableNonNegativeInteger(summary, 'healthy') ??
          0,
      missing:
          ContractValidation.nullableNonNegativeInteger(summary, 'missing') ??
          0,
      needsReview:
          ContractValidation.nullableNonNegativeInteger(
            summary,
            'needs_review',
          ) ??
          0,
      items: List.unmodifiable(items.map(MediaHealthItem.fromJson)),
    );
  }

  /// First row index of this page.
  final int offset;

  /// Rows requested for this page.
  final int limit;

  /// Whether another page follows.
  final bool hasMore;

  /// References probed in this page.
  final int checked;

  /// References that resolved.
  final int healthy;

  /// References the host answered as definitively gone.
  final int missing;

  /// References whose check was inconclusive.
  final int needsReview;

  /// The probed references themselves, in gallery order.
  final List<MediaHealthItem> items;
}

/// One probed gallery reference.
final class MediaHealthItem {
  /// Creates a parsed result row.
  const MediaHealthItem({
    required this.mediaId,
    required this.productId,
    required this.productSlug,
    required this.productTitle,
    required this.isHero,
    required this.health,
    required this.reason,
    this.sourceUrl,
    this.storagePath,
    this.host,
    this.httpStatus,
  });

  /// Parses one closed result row.
  factory MediaHealthItem.fromJson(Object? value) {
    const fields = <String>{
      'media_id',
      'product_id',
      'product_slug',
      'product_title',
      'source_url',
      'storage_path',
      'host',
      'is_hero',
      'health',
      'http_status',
      'reason',
    };
    const name = 'media-health item';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);
    return MediaHealthItem(
      mediaId: ContractValidation.requiredUuid(json, 'media_id'),
      productId: ContractValidation.requiredUuid(json, 'product_id'),
      productSlug: ContractValidation.requiredString(json, 'product_slug'),
      productTitle: ContractValidation.requiredString(json, 'product_title'),
      sourceUrl: ContractValidation.nullableString(json, 'source_url'),
      storagePath: ContractValidation.nullableString(json, 'storage_path'),
      host: ContractValidation.nullableString(json, 'host'),
      isHero: ContractValidation.requiredBoolean(json, 'is_hero'),
      health: MediaHealth.fromWire(json['health']),
      httpStatus: ContractValidation.nullableNonNegativeInteger(
        json,
        'http_status',
      ),
      reason: ContractValidation.requiredString(json, 'reason'),
    );
  }

  /// Identifier of the `product_media` row.
  final String mediaId;

  /// Product the reference belongs to.
  final String productId;

  /// Public slug of that product.
  final String productSlug;

  /// Arabic editorial title of that product.
  final String productTitle;

  /// Provider address, when the row references one.
  final String? sourceUrl;

  /// Stored object path, when the row references one instead.
  final String? storagePath;

  /// Host the reference points at, shown so a pattern is visible at a glance.
  final String? host;

  /// Whether this reference leads the gallery.
  final bool isHero;

  /// What the probe concluded.
  final MediaHealth health;

  /// Status the host answered with, where there was one.
  final int? httpStatus;

  /// Short machine reason behind [health].
  final String reason;
}

/// Typed result of a `media-health` cleanup.
final class MediaHealthCleanup {
  /// Creates a parsed cleanup result.
  const MediaHealthCleanup({
    required this.requested,
    required this.recovered,
    required this.removed,
    required this.productIds,
    required this.unpublishedProductIds,
  });

  /// Parses the closed cleanup response contract.
  factory MediaHealthCleanup.fromJson(Object? value) {
    const fields = <String>{
      'requested',
      'recovered',
      'removed',
      'product_ids',
      'unpublished_product_ids',
    };
    const name = 'media-health cleanup';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);
    return MediaHealthCleanup(
      requested:
          ContractValidation.nullableNonNegativeInteger(json, 'requested') ?? 0,
      recovered:
          ContractValidation.nullableNonNegativeInteger(json, 'recovered') ?? 0,
      removed:
          ContractValidation.nullableNonNegativeInteger(json, 'removed') ?? 0,
      productIds: _uuids(json['product_ids'], 'product_ids'),
      unpublishedProductIds: _uuids(
        json['unpublished_product_ids'],
        'unpublished_product_ids',
      ),
    );
  }

  /// References the administrator selected.
  final int requested;

  /// References that answered healthy on the re-probe and were left alone.
  final int recovered;

  /// References actually removed.
  final int removed;

  /// Products whose gallery changed.
  final List<String> productIds;

  /// Products withdrawn because they lost their last image.
  final List<String> unpublishedProductIds;

  static List<String> _uuids(Object? value, String fieldName) {
    if (value is! List<Object?>) {
      throw FormatException('Expected "$fieldName" to be an array.');
    }
    return List.unmodifiable(
      value.map((entry) {
        if (entry is! String || !ContractValidation.isUuid(entry)) {
          throw FormatException('Expected "$fieldName" to hold identifiers.');
        }
        return entry;
      }),
    );
  }
}
