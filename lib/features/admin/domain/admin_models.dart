/// Administrator moderation models.
///
/// These describe the catalogue as the whole-of-catalogue operator sees it,
/// which is a different shape again from the curator's owned view: an
/// administrator always sees the owning curator, and never filters by owner.
library;

import '../../../core/transport/ai_contract.dart';
import '../../curator/domain/curator_models.dart';

/// Counts an administrator acts on, from one `admin_catalog_overview` call.
class AdminOverview {
  /// Creates a catalogue overview.
  const AdminOverview({
    required this.productStatusCounts,
    required this.activeRoleCounts,
    required this.disabledAccountCount,
    required this.categoryCount,
    required this.tagCount,
    required this.activeTemplateCount,
    required this.categoryWithoutTemplateCount,
    required this.collectionCount,
    required this.activeHomepageSectionCount,
    required this.unmappedSourceCategoryCount,
    required this.unacknowledgedAlertCount,
    required this.driftedProductCount,
    required this.queuedBroadcastCount,
    required this.approvedWithoutHeroCount,
    required this.failedJobCount,
    this.oldestPendingAt,
  });

  /// Reads the RPC's JSON object.
  factory AdminOverview.fromJson(Map<String, Object?> json) {
    return AdminOverview(
      productStatusCounts: _statusCounts(json['product_status_counts']),
      activeRoleCounts: _stringCounts(json['active_role_counts']),
      disabledAccountCount: _count(json['disabled_account_count']),
      categoryCount: _count(json['category_count']),
      tagCount: _count(json['tag_count']),
      activeTemplateCount: _count(json['active_template_count']),
      categoryWithoutTemplateCount: _count(
        json['category_without_template_count'],
      ),
      collectionCount: _count(json['collection_count']),
      activeHomepageSectionCount: _count(json['active_homepage_section_count']),
      unmappedSourceCategoryCount: _count(
        json['unmapped_source_category_count'],
      ),
      unacknowledgedAlertCount: _count(json['unacknowledged_alert_count']),
      driftedProductCount: _count(json['drifted_product_count']),
      queuedBroadcastCount: _count(json['queued_broadcast_count']),
      approvedWithoutHeroCount: _count(json['approved_without_hero_count']),
      failedJobCount: _count(json['failed_job_count']),
      oldestPendingAt: DateTime.tryParse(
        json['oldest_pending_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  /// Product totals keyed by workflow status.
  final Map<ProductWorkflowStatus, int> productStatusCounts;

  /// Active account totals keyed by role name.
  final Map<String, int> activeRoleCounts;

  /// Accounts an administrator has disabled.
  final int disabledAccountCount;

  /// Editorial categories.
  final int categoryCount;

  /// Tags in the shared vocabulary.
  final int tagCount;

  /// Templates currently driving editor fields and public facets.
  final int activeTemplateCount;

  /// Categories with no active template.
  ///
  /// A draft in one of these can be created but never submitted, so this is a
  /// governance gap rather than a statistic.
  final int categoryWithoutTemplateCount;

  /// Editorial collections.
  final int collectionCount;

  /// Homepage sections currently composing the public Home.
  final int activeHomepageSectionCount;

  /// AliExpress source categories with no Lookta mapping.
  final int unmappedSourceCategoryCount;

  /// Affiliate data alerts nobody has acknowledged.
  final int unacknowledgedAlertCount;

  /// Products whose frozen snapshot no longer matches the provider.
  final int driftedProductCount;

  /// Broadcasts waiting for the dispatcher.
  final int queuedBroadcastCount;

  /// Approved products with no hero image.
  final int approvedWithoutHeroCount;

  /// Scheduled runs that ended in failure.
  final int failedJobCount;

  /// Submission time of the longest-waiting pending product.
  final DateTime? oldestPendingAt;

  /// Products in [status].
  int count(ProductWorkflowStatus status) => productStatusCounts[status] ?? 0;

  /// Every product in the catalogue.
  int get totalProducts =>
      productStatusCounts.values.fold(0, (sum, value) => sum + value);

  /// How long the oldest pending submission has waited.
  Duration? get oldestPendingAge => oldestPendingAt == null
      ? null
      : DateTime.now().difference(oldestPendingAt!);

  static Map<ProductWorkflowStatus, int> _statusCounts(Object? value) {
    return <ProductWorkflowStatus, int>{
      for (final entry in _stringCounts(value).entries)
        ProductWorkflowStatus.fromWire(entry.key): entry.value,
    };
  }

  static Map<String, int> _stringCounts(Object? value) {
    if (value is! Map<Object?, Object?>) return const <String, int>{};
    return <String, int>{
      for (final entry in value.entries)
        if (entry.key is String) entry.key! as String: _count(entry.value),
    };
  }

  static int _count(Object? value) => (value as num?)?.toInt() ?? 0;
}

/// One catalogue product as an administrator lists it.
class AdminProduct {
  /// Creates a listed product.
  const AdminProduct({
    required this.id,
    required this.slug,
    required this.status,
    required this.titleAr,
    required this.ownerId,
    required this.ownerName,
    required this.categoryName,
    required this.updatedAt,
    required this.isPinned,
    required this.hasDrift,
    this.submittedAt,
    this.curatorRating,
    this.adminRatingOverride,
    this.priceAmount,
    this.priceCurrency,
    this.heroUrl,
  });

  /// Reads a `products` row joined to its owner and category.
  factory AdminProduct.fromRow(Map<String, Object?> row) {
    final owner = row['profiles'];
    final category = row['categories'];
    return AdminProduct(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      status: ProductWorkflowStatus.fromWire(row['status']),
      titleAr: row['title_ar'] as String? ?? '',
      ownerId: row['owner_id'] as String? ?? '',
      ownerName: owner is Map<Object?, Object?>
          ? owner['display_name'] as String? ?? ''
          : '',
      categoryName: category is Map<Object?, Object?>
          ? category['default_name'] as String? ?? ''
          : '',
      curatorRating: _number(row['curator_rating']),
      adminRatingOverride: _number(row['admin_rating_override']),
      priceAmount: _number(row['price_amount']),
      priceCurrency: row['price_currency'] as String?,
      isPinned: row['is_discovery_pinned'] as bool? ?? false,
      hasDrift: row['snapshot_has_drift'] as bool? ?? false,
      submittedAt: DateTime.tryParse(
        row['submitted_at'] as String? ?? '',
      )?.toLocal(),
      updatedAt:
          DateTime.tryParse(row['updated_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Stable product identifier.
  final String id;

  /// Public slug.
  final String slug;

  /// Server-authoritative workflow status.
  final ProductWorkflowStatus status;

  /// Arabic editorial title.
  final String titleAr;

  /// Owning curator's identifier.
  final String ownerId;

  /// Owning curator's display name.
  final String ownerName;

  /// Editorial category name.
  final String categoryName;

  /// Curator's own `0–5` evaluation.
  final double? curatorRating;

  /// Administrator's replacement evaluation, when one was recorded.
  final double? adminRatingOverride;

  /// Frozen editorial price.
  final double? priceAmount;

  /// Currency of [priceAmount].
  final String? priceCurrency;

  /// Whether the product is pinned in discovery.
  final bool isPinned;

  /// Whether the provider's values have moved away from the frozen snapshot.
  final bool hasDrift;

  /// When the curator submitted it for review.
  final DateTime? submittedAt;

  /// When the row last changed.
  final DateTime updatedAt;

  /// Hero image, only populated by the review read.
  final String? heroUrl;

  /// How long a pending submission has waited.
  Duration? get waitingFor =>
      submittedAt == null ? null : DateTime.now().difference(submittedAt!);

  /// The rating that governs, which is the override when one exists.
  double? get effectiveRating => adminRatingOverride ?? curatorRating;

  /// Copies this product with a hero image attached.
  AdminProduct withHero(String? url) => AdminProduct(
    id: id,
    slug: slug,
    status: status,
    titleAr: titleAr,
    ownerId: ownerId,
    ownerName: ownerName,
    categoryName: categoryName,
    curatorRating: curatorRating,
    adminRatingOverride: adminRatingOverride,
    priceAmount: priceAmount,
    priceCurrency: priceCurrency,
    isPinned: isPinned,
    hasDrift: hasDrift,
    submittedAt: submittedAt,
    updatedAt: updatedAt,
    heroUrl: url,
  );

  static double? _number(Object? value) => switch (value) {
    final num number => number.toDouble(),
    // PostgREST returns `numeric` as a string, the same reason the curator
    // parser accepts one.
    final String text => double.tryParse(text),
    _ => null,
  };
}

/// One product with everything a review decision rests on.
///
/// Kept separate from [AdminProduct] because a queue of three hundred rows
/// should not carry every editorial paragraph with it.
class AdminProductDetail {
  /// Creates a reviewable product.
  const AdminProductDetail({
    required this.summary,
    required this.descriptionAr,
    required this.editorialReasonAr,
    required this.pros,
    required this.cons,
    required this.useCases,
    required this.aliProductId,
    required this.sourceUrl,
    required this.editorRevision,
    this.sourceShopName,
    this.positiveFeedbackPercent,
    this.orders30d,
    this.adminRatingReason,
    this.rejectionNote,
    this.approvedAt,
    this.rejectedAt,
  });

  /// Reads a full `products` row joined to its owner and category.
  factory AdminProductDetail.fromRow(Map<String, Object?> row) {
    return AdminProductDetail(
      summary: AdminProduct.fromRow(row),
      descriptionAr: row['description_ar'] as String? ?? '',
      editorialReasonAr: row['editorial_reason_ar'] as String? ?? '',
      pros: _strings(row['pros']),
      cons: _strings(row['cons']),
      useCases: _strings(row['use_cases']),
      aliProductId: row['ali_product_id'] as String? ?? '',
      sourceUrl: row['source_url'] as String? ?? '',
      sourceShopName: row['source_shop_name'] as String?,
      positiveFeedbackPercent: AdminProduct._number(
        row['positive_feedback_percent'],
      ),
      orders30d: (row['orders_30d'] as num?)?.toInt(),
      adminRatingReason: row['admin_rating_reason'] as String?,
      rejectionNote: row['rejection_note'] as String?,
      editorRevision: (row['editor_revision'] as num?)?.toInt() ?? 1,
      approvedAt: DateTime.tryParse(
        row['approved_at'] as String? ?? '',
      )?.toLocal(),
      rejectedAt: DateTime.tryParse(
        row['rejected_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  /// The list-level view of the same product.
  final AdminProduct summary;

  /// Arabic editorial description.
  final String descriptionAr;

  /// Arabic rationale explaining why the product made the edit.
  final String editorialReasonAr;

  /// Reasons to buy, as the curator wrote them.
  final List<String> pros;

  /// Reasons not to, as the curator wrote them.
  final List<String> cons;

  /// Situations the product suits.
  final List<String> useCases;

  /// AliExpress product identifier.
  final String aliProductId;

  /// AliExpress source address.
  final String sourceUrl;

  /// Seller name recorded at ingest.
  final String? sourceShopName;

  /// AliExpress positive-feedback percentage.
  ///
  /// Never Lookta reviews and never stars; a separate figure with its own
  /// label, exactly as the public product page treats it.
  final double? positiveFeedbackPercent;

  /// AliExpress orders over 30 days.
  final int? orders30d;

  /// Why an administrator replaced the curator's evaluation.
  final String? adminRatingReason;

  /// Feedback recorded on the last rejection.
  final String? rejectionNote;

  /// Editing revision, shown so a decision names a specific version.
  final int editorRevision;

  /// When it was published.
  final DateTime? approvedAt;

  /// When it was last returned.
  final DateTime? rejectedAt;

  /// Content the specification expects but the curator has not supplied.
  ///
  /// Advisory only: `submit_product` already refuses a submission missing the
  /// description, the rationale, a hero image, or a required specification, so
  /// anything listed here is a quality note rather than a blocker.
  List<String> missingContent({required bool hasMedia}) => [
    if (descriptionAr.trim().isEmpty) 'description',
    if (editorialReasonAr.trim().isEmpty) 'editorial_reason',
    if (!hasMedia) 'media',
    if (pros.isEmpty) 'pros',
    if (cons.isEmpty) 'cons',
    if (useCases.isEmpty) 'use_cases',
    if (summary.priceAmount == null) 'price',
    if (positiveFeedbackPercent == null) 'positive_feedback',
    if (orders30d == null) 'orders_30d',
    if (summary.curatorRating == null) 'curator_rating',
  ];

  static List<String> _strings(Object? value) => value is List<Object?>
      ? List.unmodifiable(value.whereType<String>())
      : const <String>[];
}

/// One answered specification, with the label the template gave it.
class ReviewedSpec {
  /// Creates a specification answer.
  const ReviewedSpec({
    required this.label,
    required this.value,
    required this.isCritical,
    this.unit,
  });

  /// Reads a `product_specs` row joined to its template field.
  factory ReviewedSpec.fromRow(Map<String, Object?> row) {
    final field = row['template_fields'];
    final map = field is Map<Object?, Object?>
        ? field
        : const <Object?, Object?>{};
    return ReviewedSpec(
      label: map['default_label'] as String? ?? '',
      value: _readable(row['canonical_value']),
      unit: map['unit'] as String?,
      isCritical: map['is_critical'] as bool? ?? false,
    );
  }

  /// Field label.
  final String label;

  /// Stored answer, rendered as text.
  final String value;

  /// Unit shown after the value.
  final String? unit;

  /// Whether the field is critical to comparability.
  final bool isCritical;

  static String _readable(Object? value) => switch (value) {
    null => '',
    final bool flag => flag ? 'true' : 'false',
    final List<Object?> list => list.map(_readable).join(', '),
    _ => '$value',
  };
}

/// Result of one product in a bulk moderation run.
class BulkOutcome {
  /// Creates a per-product outcome.
  const BulkOutcome({
    required this.productId,
    required this.title,
    required this.succeeded,
    this.reason,
  });

  /// Product the outcome belongs to.
  final String productId;

  /// Arabic title, so the report is readable without another lookup.
  final String title;

  /// Whether the action was applied.
  final bool succeeded;

  /// Server's own explanation when it was refused.
  final String? reason;
}

/// Totals of a bulk moderation run.
extension BulkOutcomeTotals on List<BulkOutcome> {
  /// Products the server accepted.
  int get applied => where((outcome) => outcome.succeeded).length;

  /// Products the server refused.
  int get refused => length - applied;
}

/// Which way one catalogue translation run writes.
enum TranslationDirection {
  /// The product's Arabic columns into an English `product_translations` row.
  toEnglish('en', 'ar'),

  /// Whatever `title_ar` currently holds into the product's Arabic columns.
  toArabic('ar', 'auto');

  const TranslationDirection(this.languageCode, this.sourceLanguage);

  /// Language the reply has to come back in.
  final String languageCode;

  /// Language the request declares its source to be.
  ///
  /// `auto` for the Arabic direction because the column claims Arabic while
  /// holding the provider's own English, which is the whole reason the
  /// direction exists.
  final String sourceLanguage;
}

/// Arabic letters and marks, excluding both digit ranges and the sign block.
///
/// ponytail: script presence, not language. Persian and Urdu are written in
/// this script and read as Arabic here; a per-language detector is the upgrade
/// path if the catalogue ever carries a third right-to-left language.
final _arabicScript = RegExp(
  r'[\u0620-\u065F\u066E-\u06EF\u06FA-\u06FF\u0750-\u077F\u08A0-\u08FF]',
);

/// Whether [text] carries at least one Arabic letter.
///
/// `title_ar` is `not null` and `create_product_draft` is passed the provider's
/// own title for it, so every import stores English in the Arabic column. A
/// product still awaiting Arabic copy therefore looks exactly like one that
/// has it, and emptiness cannot tell them apart — script can.
bool hasArabicScript(String text) => _arabicScript.hasMatch(text);

/// One product's catalogue copy, with the language it is missing.
class TranslationCandidate {
  /// Creates a translation candidate.
  const TranslationCandidate({
    required this.id,
    required this.status,
    required this.titleAr,
    required this.descriptionAr,
    required this.editorialReasonAr,
    required this.pros,
    required this.cons,
    required this.useCases,
    required this.editorRevision,
    required this.hasEnglish,
  });

  /// Reads a `products` row joined to its translation languages.
  factory TranslationCandidate.fromRow(Map<String, Object?> row) {
    final translations = row['product_translations'];
    return TranslationCandidate(
      id: row['id']! as String,
      status: ProductWorkflowStatus.fromWire(row['status']),
      titleAr: row['title_ar'] as String? ?? '',
      descriptionAr: row['description_ar'] as String? ?? '',
      editorialReasonAr: row['editorial_reason_ar'] as String? ?? '',
      pros: _strings(row['pros']),
      cons: _strings(row['cons']),
      useCases: _strings(row['use_cases']),
      editorRevision: (row['editor_revision'] as num?)?.toInt() ?? 0,
      hasEnglish:
          translations is List<Object?> &&
          translations.any(
            (entry) =>
                entry is Map<Object?, Object?> &&
                entry['language_code'] == 'en',
          ),
    );
  }

  /// Stable product identifier.
  final String id;

  /// Server-authoritative workflow status.
  final ProductWorkflowStatus status;

  /// Whatever the Arabic title column holds, which may be English.
  final String titleAr;

  /// Arabic description column.
  final String descriptionAr;

  /// Arabic editorial rationale column.
  final String editorialReasonAr;

  /// Arabic advantages.
  final List<String> pros;

  /// Arabic drawbacks.
  final List<String> cons;

  /// Arabic use cases.
  final List<String> useCases;

  /// Revision the candidate was read at, sent back as the expected revision.
  final int editorRevision;

  /// Whether a `product_translations` row for `en` exists.
  final bool hasEnglish;

  /// Whether the English row is simply absent.
  bool get needsEnglish => !hasEnglish;

  /// Whether the Arabic title carries no Arabic letters.
  bool get needsArabic => !hasArabicScript(titleAr);

  /// Whether [direction] has anything to do for this product.
  bool needs(TranslationDirection direction) => switch (direction) {
    TranslationDirection.toEnglish => needsEnglish,
    TranslationDirection.toArabic => needsArabic,
  };

  /// The product's own copy, as the `content` of a translation request.
  ///
  /// Empty fields are left out so the provider is never asked to translate
  /// nothing and the patch never writes a blank over a blank.
  Map<String, Object?> get sourceContent => <String, Object?>{
    'title': titleAr,
    if (descriptionAr.isNotEmpty) 'description': descriptionAr,
    if (editorialReasonAr.isNotEmpty) 'editorial_reason': editorialReasonAr,
    if (pros.isNotEmpty) 'pros': pros,
    if (cons.isNotEmpty) 'cons': cons,
    if (useCases.isNotEmpty) 'use_cases': useCases,
  };

  /// A `save_product_draft` patch carrying [translated] in [direction].
  ///
  /// One RPC covers both sides: Arabic is the product's own columns and
  /// English is a `product_translations` row. A key the provider dropped
  /// entirely falls back to the source for the title, which the RPC refuses
  /// empty, and for every Arabic column, which already holds copy this run
  /// must not clear.
  ///
  /// ponytail: the English patch replaces the whole non-Arabic set, because
  /// that is what the RPC's `translations` key means. Harmless while the
  /// catalogue speaks two languages; carry the other stored rows through here
  /// the day it speaks three.
  Map<String, Object?> patchFor(
    TranslationDirection direction,
    Map<String, Object?> translated,
  ) => switch (direction) {
    TranslationDirection.toEnglish => <String, Object?>{
      'translations': <Map<String, Object?>>[
        <String, Object?>{
          'language_code': 'en',
          'title': aiText(translated, 'title') ?? titleAr,
          'description': aiText(translated, 'description') ?? '',
          'editorial_reason': aiText(translated, 'editorial_reason') ?? '',
          'pros': aiTextList(translated, 'pros'),
          'cons': aiTextList(translated, 'cons'),
          'use_cases': aiTextList(translated, 'use_cases'),
        },
      ],
    },
    TranslationDirection.toArabic => <String, Object?>{
      'title_ar': aiText(translated, 'title') ?? titleAr,
      if (descriptionAr.isNotEmpty)
        'description_ar': aiText(translated, 'description') ?? descriptionAr,
      if (editorialReasonAr.isNotEmpty)
        'editorial_reason_ar':
            aiText(translated, 'editorial_reason') ?? editorialReasonAr,
      if (pros.isNotEmpty) 'pros': aiTextList(translated, 'pros'),
      if (cons.isNotEmpty) 'cons': aiTextList(translated, 'cons'),
      if (useCases.isNotEmpty) 'use_cases': aiTextList(translated, 'use_cases'),
    },
  };

  static List<String> _strings(Object? value) {
    if (value is! List<Object?>) return const <String>[];
    return <String>[
      for (final item in value)
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
  }
}

/// State of one recorded job run.
///
/// All four values of `public.queue_status` are here, not only the two an
/// Edge Function answers with: a row is inserted `running` before the work
/// starts, so a run whose function died mid-flight stays `running` forever and
/// is exactly the stalled case `/admin/jobs` exists to surface.
enum JobRunStatus {
  /// Recorded, but not started.
  queued('queued'),

  /// Started and not yet finished — or abandoned mid-flight.
  running('running'),

  /// The job ran to completion.
  succeeded('succeeded'),

  /// The job ended in error.
  failed('failed'),

  /// A status this build does not recognize.
  ///
  /// The safest reading of a widened enum: an unfamiliar value is never shown
  /// as success, so a new terminal state cannot be triaged as "nothing to do
  /// here" by a build that has never heard of it.
  unknown('');

  const JobRunStatus(this.wireName);

  /// Value the `job_runs.status` column holds.
  final String wireName;

  /// Whether this state means the run is over.
  bool get isFinished =>
      this == JobRunStatus.succeeded || this == JobRunStatus.failed;

  /// Reads a server value without failing on an unrecognized status.
  static JobRunStatus fromWire(Object? value) =>
      JobRunStatus.values
          .where((status) => status.wireName == value)
          .firstOrNull ??
      JobRunStatus.unknown;
}

/// Result of one manually triggered `ali-orders` or `ali-sync` run.
///
/// Both Edge Functions answer with this exact shape whether they succeed or
/// fail, and also append a matching row to `job_runs`. Fields are read
/// null-tolerant, the same convention every other server response in this file
/// follows, because a job that fails before writing a count should still
/// render rather than crash the dashboard.
class JobRunResult {
  /// Creates a job run result.
  const JobRunResult({
    required this.jobRunId,
    required this.status,
    this.scannedCount = 0,
    this.changedCount = 0,
    this.skippedCount = 0,
    this.failedCount = 0,
  });

  /// Reads an Edge Function's completion payload.
  factory JobRunResult.fromJson(Map<String, Object?> json) {
    return JobRunResult(
      jobRunId: json['job_run_id'] as String? ?? '',
      status: JobRunStatus.fromWire(json['status']),
      scannedCount: _count(json['scanned_count']),
      changedCount: _count(json['changed_count']),
      skippedCount: _count(json['skipped_count']),
      failedCount: _count(json['failed_count']),
    );
  }

  /// Identifier of the `job_runs` row this call appended.
  final String jobRunId;

  /// Whether the job succeeded or failed.
  final JobRunStatus status;

  /// Rows the job examined.
  final int scannedCount;

  /// Rows the job wrote a change to.
  final int changedCount;

  /// Rows the job left untouched because nothing had changed.
  final int skippedCount;

  /// Rows the job could not process.
  final int failedCount;

  /// Whether the job reported success.
  bool get succeeded => status == JobRunStatus.succeeded;

  static int _count(Object? value) => (value as num?)?.toInt() ?? 0;
}

/// One recorded administrator action.
class AuditEvent {
  /// Creates an audit entry.
  const AuditEvent({
    required this.id,
    required this.action,
    required this.entityType,
    required this.createdAt,
    this.entityId,
    this.actorName,
  });

  /// Reads an `audit_events` row joined to its actor.
  factory AuditEvent.fromRow(Map<String, Object?> row) {
    final actor = row['profiles'];
    return AuditEvent(
      id: (row['id'] as num).toInt(),
      action: row['action'] as String? ?? '',
      entityType: row['entity_type'] as String? ?? '',
      entityId: row['entity_id'] as String?,
      actorName: actor is Map<Object?, Object?>
          ? actor['display_name'] as String?
          : null,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Row identifier.
  final int id;

  /// Dotted action name, such as `product.approve`.
  final String action;

  /// Kind of record the action touched.
  final String entityType;

  /// Identifier of that record, where one was written.
  final String? entityId;

  /// Display name of whoever acted, when the account still exists.
  final String? actorName;

  /// When it happened.
  final DateTime createdAt;
}

/// One account as an administrator manages it.
class AdminUser {
  /// Creates a listed account.
  const AdminUser({
    required this.id,
    required this.displayName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.bio,
  });

  /// Reads a `profiles` row.
  factory AdminUser.fromRow(Map<String, Object?> row) {
    return AdminUser(
      id: row['id']! as String,
      displayName: row['display_name'] as String? ?? '',
      role: AppUserRole.fromWire(row['role']),
      isActive: row['is_active'] as bool? ?? false,
      bio: row['bio'] as String?,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Account identifier, which is also the `auth.users` identifier.
  final String id;

  /// Name shown wherever the account appears.
  final String displayName;

  /// Server-authoritative role.
  final AppUserRole role;

  /// Whether the account may sign in and act.
  final bool isActive;

  /// Public curator biography.
  final String? bio;

  /// When the profile row was created.
  final DateTime createdAt;
}

/// Roles the backend authorizes against.
enum AppUserRole {
  /// Discovers and saves products.
  shopper('shopper'),

  /// Curates products into the catalogue.
  curator('curator'),

  /// Operates the catalogue and its workflows.
  administrator('administrator'),

  /// A role this build does not recognize.
  unknown('');

  const AppUserRole(this.wireName);

  /// Value stored in the `public.app_role` column.
  final String wireName;

  /// Reads a server value without failing on an unrecognized role.
  ///
  /// An unknown role is shown but never assignable, so a future backend role
  /// cannot be silently downgraded by this build.
  static AppUserRole fromWire(Object? value) =>
      AppUserRole.values.where((role) => role.wireName == value).firstOrNull ??
      AppUserRole.unknown;

  /// Roles an administrator may assign.
  static const assignable = [shopper, curator, administrator];
}

/// One curator's productivity and reach.
///
/// The workflow counts can be derived client-side from a product list, and
/// [CuratorMetrics.of] still does that. Views, saves, clicks, and followers
/// cannot: `product_events` is readable only by the account that generated
/// the event, so those figures come from the `curator_metrics` RPC and are
/// null-free zeros only when the window genuinely holds nothing.
class CuratorMetrics {
  /// Creates one curator's metrics.
  const CuratorMetrics({
    required this.curatorId,
    required this.curatorName,
    required this.counts,
    this.isActive = true,
    this.views = 0,
    this.saves = 0,
    this.clicks = 0,
    this.followers = 0,
    this.serverApprovalRate,
    this.lastSubmittedAt,
  });

  /// Reads one `curator_metrics` entry.
  factory CuratorMetrics.fromRow(Map<String, Object?> row) {
    final counts = row['counts'];
    return CuratorMetrics(
      curatorId: row['curator_id']! as String,
      curatorName: row['curator_name'] as String? ?? '',
      isActive: row['is_active'] as bool? ?? true,
      counts: <ProductWorkflowStatus, int>{
        for (final status in ProductWorkflowStatus.values)
          if (status != ProductWorkflowStatus.unknown)
            status: counts is Map<Object?, Object?>
                ? (counts[status.wireName] as num?)?.toInt() ?? 0
                : 0,
      },
      views: (row['views'] as num?)?.toInt() ?? 0,
      saves: (row['saves'] as num?)?.toInt() ?? 0,
      clicks: (row['clicks'] as num?)?.toInt() ?? 0,
      followers: (row['followers'] as num?)?.toInt() ?? 0,
      serverApprovalRate: (row['approval_rate'] as num?)?.toDouble(),
      lastSubmittedAt: DateTime.tryParse(
        row['last_submitted_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  /// Groups [products] by owning curator.
  static List<CuratorMetrics> of(Iterable<AdminProduct> products) {
    final grouped = <String, List<AdminProduct>>{};
    final names = <String, String>{};
    for (final product in products) {
      grouped.putIfAbsent(product.ownerId, () => []).add(product);
      names[product.ownerId] = product.ownerName;
    }
    final metrics = [
      for (final entry in grouped.entries)
        CuratorMetrics(
          curatorId: entry.key,
          curatorName: names[entry.key] ?? '',
          counts: <ProductWorkflowStatus, int>{
            for (final status in ProductWorkflowStatus.values)
              status: entry.value.where((p) => p.status == status).length,
          },
        ),
    ]..sort((a, b) => b.total.compareTo(a.total));
    return List.unmodifiable(metrics);
  }

  /// Curator identifier.
  final String curatorId;

  /// Curator display name.
  final String curatorName;

  /// Product totals by workflow status.
  final Map<ProductWorkflowStatus, int> counts;

  /// Whether the account may still sign in and act.
  final bool isActive;

  /// Product views across this curator's products, in the reporting window.
  final int views;

  /// Net saves — saves minus unsaves — in the reporting window.
  final int saves;

  /// Outbound buy taps in the reporting window.
  final int clicks;

  /// Shoppers following this curator.
  final int followers;

  /// Approval rate as the server computed it, over all time.
  final double? serverApprovalRate;

  /// When this curator last submitted anything for review.
  final DateTime? lastSubmittedAt;

  /// Products in [status].
  int count(ProductWorkflowStatus status) => counts[status] ?? 0;

  /// Every product this curator owns.
  int get total => counts.values.fold(0, (sum, value) => sum + value);

  /// Approved over approved plus rejected, or null when neither has happened.
  ///
  /// Drafts and pending work are excluded deliberately: including them would
  /// penalise a curator for work nobody has reviewed yet.
  double? get approvalRatio {
    if (serverApprovalRate != null) {
      return serverApprovalRate;
    }
    final approved = count(ProductWorkflowStatus.approved);
    final decided = approved + count(ProductWorkflowStatus.rejected);
    return decided == 0 ? null : approved / decided;
  }
}

/// Catalogue-wide engagement over a trailing window, from `admin_stats`.
///
/// Every figure is counted the same way the curator's own statistics are, so
/// an administrator and a curator never read different numbers for the same
/// product: a view is a view event, a save is saves minus unsaves floored at
/// zero, and a click is an outbound buy tap.
class EngagementStats {
  /// Creates catalogue engagement totals.
  const EngagementStats({
    required this.windowDays,
    required this.productEventCounts,
    required this.pageViewCounts,
    required this.clicksByCountry,
    required this.clicksByPlacement,
    required this.topProducts,
    required this.reach,
    this.signedInShare,
  });

  /// Reads one `admin_stats` response.
  factory EngagementStats.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return EngagementStats(
      windowDays: (json['window_days'] as num?)?.toInt() ?? 30,
      productEventCounts: _counts(json['product_event_counts']),
      pageViewCounts: _counts(json['page_view_counts']),
      clicksByCountry: _counts(json['countries']),
      clicksByPlacement: _counts(json['placements']),
      reach: (json['reach'] as num?)?.toInt() ?? 0,
      signedInShare: (json['signed_in_share'] as num?)?.toDouble(),
      topProducts: switch (json['top_products']) {
        final List<Object?> rows => List.unmodifiable(
          rows.whereType<Map<String, Object?>>().map(ProductEngagement.fromRow),
        ),
        _ => const <ProductEngagement>[],
      },
    );
  }

  /// Days the window covers.
  final int windowDays;

  /// Product event totals keyed by event type.
  final Map<String, int> productEventCounts;

  /// Page view totals keyed by page kind.
  final Map<String, int> pageViewCounts;

  /// Outbound taps keyed by shipping country.
  final Map<String, int> clicksByCountry;

  /// Outbound taps keyed by the placement that produced them.
  final Map<String, int> clicksByPlacement;

  /// The busiest products in the window, most clicked first.
  final List<ProductEngagement> topProducts;

  /// Distinct accounts and anonymous sessions that generated an event.
  final int reach;

  /// Share of product events from signed-in accounts, or null with no events.
  final double? signedInShare;

  /// Product views in the window.
  int get views => productEventCounts['view'] ?? 0;

  /// Net saves in the window.
  int get saves =>
      ((productEventCounts['save'] ?? 0) - (productEventCounts['unsave'] ?? 0))
          .clamp(0, 1 << 30);

  /// Outbound buy taps in the window.
  int get clicks => productEventCounts['outbound_buy_tap'] ?? 0;

  /// Shares in the window.
  int get shares => productEventCounts['share'] ?? 0;

  /// Whether the window produced nothing at all.
  bool get isEmpty => productEventCounts.isEmpty && pageViewCounts.isEmpty;

  static Map<String, int> _counts(Object? value) {
    if (value is! Map<Object?, Object?>) {
      return const <String, int>{};
    }
    return Map.unmodifiable(<String, int>{
      for (final entry in value.entries)
        if (entry.key is String && entry.value is num)
          entry.key! as String: (entry.value! as num).toInt(),
    });
  }
}

/// One product's engagement inside a reporting window.
class ProductEngagement {
  /// Creates a product engagement row.
  const ProductEngagement({
    required this.productId,
    required this.title,
    required this.views,
    required this.saves,
    required this.clicks,
    this.ownerName,
    this.slug,
  });

  /// Reads one ranked row from `admin_stats` or `curator_product_stats`.
  factory ProductEngagement.fromRow(Map<String, Object?> row) {
    return ProductEngagement(
      productId: row['product_id']! as String,
      title: row['title_ar'] as String? ?? '',
      slug: row['slug'] as String?,
      ownerName: row['owner_name'] as String?,
      views: (row['views'] as num?)?.toInt() ?? 0,
      saves: (row['saves'] as num?)?.toInt() ?? 0,
      clicks: (row['clicks'] as num?)?.toInt() ?? 0,
    );
  }

  /// Product identifier.
  final String productId;

  /// Arabic editorial title.
  final String title;

  /// Public slug, present on a curator's own statistics.
  final String? slug;

  /// Owning curator, present on the catalogue-wide statistics.
  final String? ownerName;

  /// Views in the window.
  final int views;

  /// Net saves in the window.
  final int saves;

  /// Outbound buy taps in the window.
  final int clicks;
}
