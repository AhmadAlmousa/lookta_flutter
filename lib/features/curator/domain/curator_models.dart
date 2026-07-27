/// Curator-owned editorial workflow models.
///
/// These describe a product as its owner sees it, which is a different shape
/// from the public read models: the workflow status, the editor revision, and
/// the rejection note only exist inside Curator Studio.
library;

/// Lifecycle state of a product in the editorial workflow.
enum ProductWorkflowStatus {
  /// Being written; only its owner and administrators can see it.
  draft('draft'),

  /// Submitted and awaiting an administrator decision.
  pending('pending'),

  /// Published in the public catalogue.
  approved('approved'),

  /// Returned to the curator with a required rejection note.
  rejected('rejected'),

  /// Withdrawn from the public catalogue by an administrator.
  unpublished('unpublished'),

  /// A status this build does not recognize.
  ///
  /// Tolerating an unknown server enum keeps a future backend state from
  /// crashing the workspace; the row is still listed, just not acted on.
  unknown('');

  const ProductWorkflowStatus(this.wireName);

  /// Value stored in the `public.product_status` column.
  final String wireName;

  /// Reads a server value without failing on an unrecognized state.
  static ProductWorkflowStatus fromWire(Object? value) {
    return ProductWorkflowStatus.values
            .where((status) => status.wireName == value)
            .firstOrNull ??
        ProductWorkflowStatus.unknown;
  }

  /// Whether a curator may still edit a product in this state.
  ///
  /// Mirrors `private.can_edit_product`, which stays the authority. This is
  /// only used to decide what to offer, never what the backend will permit.
  bool get isCuratorEditable =>
      this == ProductWorkflowStatus.draft ||
      this == ProductWorkflowStatus.rejected;
}

/// One product owned by the signed-in curator.
class CuratorProduct {
  /// Creates an owned product.
  const CuratorProduct({
    required this.id,
    required this.slug,
    required this.status,
    required this.titleAr,
    required this.descriptionAr,
    required this.editorialReasonAr,
    required this.pros,
    required this.cons,
    required this.useCases,
    required this.editorRevision,
    required this.aliProductId,
    required this.sourceUrl,
    required this.categoryId,
    required this.updatedAt,
    this.curatorRating,
    this.rejectionNote,
  });

  /// Reads one `products` row returned by a table read or a workflow RPC.
  factory CuratorProduct.fromRow(Map<String, Object?> row) {
    return CuratorProduct(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      status: ProductWorkflowStatus.fromWire(row['status']),
      titleAr: row['title_ar'] as String? ?? '',
      descriptionAr: row['description_ar'] as String? ?? '',
      editorialReasonAr: row['editorial_reason_ar'] as String? ?? '',
      pros: _strings(row['pros']),
      cons: _strings(row['cons']),
      useCases: _strings(row['use_cases']),
      curatorRating: _number(row['curator_rating']),
      editorRevision: (row['editor_revision'] as num?)?.toInt() ?? 1,
      aliProductId: row['ali_product_id'] as String? ?? '',
      sourceUrl: row['source_url'] as String? ?? '',
      categoryId: row['category_id'] as String? ?? '',
      rejectionNote: row['rejection_note'] as String?,
      updatedAt:
          DateTime.tryParse(row['updated_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Stable product identifier.
  final String id;

  /// Public slug reserved when the draft was created.
  final String slug;

  /// Server-authoritative workflow status.
  final ProductWorkflowStatus status;

  /// Arabic editorial title.
  final String titleAr;

  /// Arabic editorial description.
  final String descriptionAr;

  /// Arabic rationale explaining why the product made the edit.
  final String editorialReasonAr;

  /// Curator-authored strengths.
  final List<String> pros;

  /// Curator-authored reservations.
  final List<String> cons;

  /// Curator-authored use cases.
  final List<String> useCases;

  /// Internal Lookta evaluation on a `0`–`5` scale.
  final double? curatorRating;

  /// Optimistic-concurrency token the workflow RPCs check.
  final int editorRevision;

  /// AliExpress source product identifier, never editable.
  final String aliProductId;

  /// Validated AliExpress source URL, never editable.
  final String sourceUrl;

  /// Owning category identifier.
  final String categoryId;

  /// Administrator feedback recorded with a rejection.
  final String? rejectionNote;

  /// Last server-recorded change.
  final DateTime updatedAt;

  /// Whether this build would offer editing for the current status.
  bool get isEditable => status.isCuratorEditable;

  /// Blockers that `submit_product` would reject, checked before asking.
  ///
  /// The server re-checks all of these; listing them here turns a `23514`
  /// round trip into an explanation the curator can act on.
  List<SubmissionBlocker> get submissionBlockers => <SubmissionBlocker>[
    if (descriptionAr.trim().isEmpty) SubmissionBlocker.description,
    if (editorialReasonAr.trim().isEmpty) SubmissionBlocker.editorialReason,
  ];
}

/// A reason the current draft cannot be submitted yet.
enum SubmissionBlocker {
  /// The Arabic description is empty.
  description,

  /// The Arabic editorial rationale is empty.
  editorialReason,
}

/// One stored source or curated image belonging to a product.
class CuratorMedia {
  /// Creates a media record.
  const CuratorMedia({
    required this.id,
    required this.isHero,
    required this.sortOrder,
    this.sourceUrl,
    this.storagePath,
  });

  /// Reads one `product_media` row.
  factory CuratorMedia.fromRow(Map<String, Object?> row) => CuratorMedia(
    id: row['id']! as String,
    isHero: row['is_hero'] as bool? ?? false,
    sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    sourceUrl: row['source_url'] as String?,
    storagePath: row['storage_path'] as String?,
  );

  /// Stable media identifier.
  final String id;

  /// Whether this is the single hero image the workflow requires.
  final bool isHero;

  /// Display order within the product gallery.
  final int sortOrder;

  /// Original provider URL, when the image was not re-hosted.
  final String? sourceUrl;

  /// Lookta storage path, when the image was uploaded.
  final String? storagePath;
}

/// Counts of the curator's own products by workflow status.
class CuratorWorkload {
  /// Creates a workload summary.
  const CuratorWorkload(this.countsByStatus);

  /// Summarizes [products] without a second server round trip.
  factory CuratorWorkload.of(Iterable<CuratorProduct> products) {
    final counts = <ProductWorkflowStatus, int>{};
    for (final product in products) {
      counts.update(product.status, (value) => value + 1, ifAbsent: () => 1);
    }
    return CuratorWorkload(Map.unmodifiable(counts));
  }

  /// Product count per status; an absent status has no products.
  final Map<ProductWorkflowStatus, int> countsByStatus;

  /// Products in [status].
  int count(ProductWorkflowStatus status) => countsByStatus[status] ?? 0;

  /// Total owned products.
  int get total => countsByStatus.values.fold(0, (sum, value) => sum + value);

  /// Products needing curator attention before anything else.
  int get needsAttention =>
      count(ProductWorkflowStatus.rejected) +
      count(ProductWorkflowStatus.draft);
}

/// Builds a valid, unique public slug for a new draft.
///
/// `private.slug_is_valid` accepts only lowercase alphanumeric words joined by
/// single hyphens, and the column is unique. An Arabic or CJK source title
/// leaves nothing usable, so the AliExpress product identifier is always
/// appended: it makes every slug unique and keeps the fallback readable.
String draftSlug({required String? sourceTitle, required String aliProductId}) {
  final words = (sourceTitle ?? '')
      .toLowerCase()
      .split(RegExp('[^a-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .take(8);
  final suffix = aliProductId.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  final parts = <String>[...words, if (suffix.isNotEmpty) suffix];
  if (parts.isEmpty) {
    return 'product';
  }
  // The column allows 180 characters; drop leading words rather than cutting a
  // word in half, so the identifier suffix always survives.
  while (parts.length > 1 && parts.join('-').length > 180) {
    parts.removeAt(0);
  }
  return parts.join('-');
}

List<String> _strings(Object? value) {
  if (value is! List<Object?>) {
    return const <String>[];
  }
  return List.unmodifiable(
    value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty),
  );
}

double? _number(Object? value) => switch (value) {
  final num number => number.toDouble(),
  final String text => double.tryParse(text),
  _ => null,
};
