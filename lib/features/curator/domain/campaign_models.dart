/// Curator-owned campaign scheduling models.
///
/// A campaign is independent of the product draft lifecycle: it groups
/// already-approved products behind a schedule. Direct table access covers
/// creating and editing a draft campaign; moving it forward or ending it
/// early goes through `set_campaign_status`, since only that stays possible
/// once the row is no longer `draft`.
library;

/// Lifecycle state of a campaign.
enum CampaignStatus {
  /// Being edited; only visible to its owner and administrators.
  draft('draft'),

  /// Has a start and end time and is waiting for `starts_at`.
  scheduled('scheduled'),

  /// Currently live in the public catalogue.
  published('published'),

  /// No longer live, either by schedule or by an early stop.
  archived('archived'),

  /// A status this build does not recognize.
  unknown('');

  const CampaignStatus(this.wireName);

  /// Value stored in the `public.campaign_status` column.
  final String wireName;

  /// Reads a server value without failing on an unrecognized state.
  static CampaignStatus fromWire(Object? value) =>
      CampaignStatus.values
          .where((status) => status.wireName == value)
          .firstOrNull ??
      CampaignStatus.unknown;
}

/// Statuses `set_campaign_status` accepts from [status].
///
/// Mirrors the transition table inside the RPC; publishing and archiving by
/// schedule are deliberately absent because `process_product_campaign_schedule`
/// makes those two, strictly by `starts_at`/`ends_at`. Kept here only to
/// decide what to offer — the server stays the authority.
List<CampaignStatus> allowedNextCampaignStatuses(CampaignStatus status) =>
    switch (status) {
      CampaignStatus.draft => const [CampaignStatus.scheduled],
      CampaignStatus.scheduled => const [
        CampaignStatus.draft,
        CampaignStatus.archived,
      ],
      CampaignStatus.published => const [CampaignStatus.archived],
      CampaignStatus.archived || CampaignStatus.unknown => const [],
    };

/// One campaign owned by the signed-in curator.
class CuratorCampaign {
  /// Creates an owned campaign.
  const CuratorCampaign({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.status,
    required this.updatedAt,
    this.startsAt,
    this.endsAt,
    this.publishedAt,
    this.archivedAt,
  });

  /// Reads one `product_campaigns` row.
  factory CuratorCampaign.fromRow(Map<String, Object?> row) => CuratorCampaign(
    id: row['id']! as String,
    slug: row['slug'] as String? ?? '',
    title: row['default_title'] as String? ?? '',
    description: row['default_description'] as String? ?? '',
    status: CampaignStatus.fromWire(row['status']),
    startsAt: _dateTime(row['starts_at']),
    endsAt: _dateTime(row['ends_at']),
    publishedAt: _dateTime(row['published_at']),
    archivedAt: _dateTime(row['archived_at']),
    updatedAt: _dateTime(row['updated_at']) ?? DateTime.now(),
  );

  /// Stable campaign identifier.
  final String id;

  /// Public slug.
  final String slug;

  /// Default-language title.
  final String title;

  /// Default-language description.
  final String description;

  /// Server-authoritative lifecycle status.
  final CampaignStatus status;

  /// When the campaign is due to go live, once scheduled.
  final DateTime? startsAt;

  /// When the campaign is due to end, once scheduled.
  final DateTime? endsAt;

  /// When the campaign actually went live.
  final DateTime? publishedAt;

  /// When the campaign actually stopped being live.
  final DateTime? archivedAt;

  /// Last server-recorded change.
  final DateTime updatedAt;

  /// Whether the curator can still edit the row directly.
  bool get isEditable => status == CampaignStatus.draft;

  /// Whether `set_campaign_status(id, 'scheduled')` would succeed.
  bool get canSchedule => isEditable && startsAt != null && endsAt != null;
}

/// One product placed inside a campaign.
class CuratorCampaignItem {
  /// Creates a campaign item.
  const CuratorCampaignItem({
    required this.productId,
    required this.productTitleAr,
    required this.sortOrder,
  });

  /// Reads one `product_campaign_items` row joined with its product title.
  factory CuratorCampaignItem.fromRow(Map<String, Object?> row) {
    final product = row['products'] as Map<String, Object?>? ?? const {};
    return CuratorCampaignItem(
      productId: row['product_id']! as String,
      productTitleAr: product['title_ar'] as String? ?? '',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  /// Product placed in the campaign.
  final String productId;

  /// The product's Arabic title, for display without a second lookup.
  final String productTitleAr;

  /// Display order within the campaign.
  final int sortOrder;
}

/// Builds a readable, likely-unique campaign slug from its title.
///
/// A campaign has no external identifier to anchor the slug the way a
/// product's AliExpress id does, so a short time-based suffix stands in. The
/// `slug` column is unique, and a collision — vanishingly unlikely for one
/// curator creating one campaign at a time — surfaces as an ordinary `23505`
/// the create form already reports and lets the curator retry.
String campaignSlug(String title) {
  final words = title
      .toLowerCase()
      .split(RegExp('[^a-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .take(8);
  final suffix = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final parts = <String>[...words, suffix];
  while (parts.length > 1 && parts.join('-').length > 180) {
    parts.removeAt(0);
  }
  return parts.join('-');
}

DateTime? _dateTime(Object? value) =>
    DateTime.tryParse(value as String? ?? '')?.toLocal();
