/// Curator-owned editorial workflow models.
///
/// These describe a product as its owner sees it, which is a different shape
/// from the public read models: the workflow status, the editor revision, and
/// the rejection note only exist inside Curator Studio.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/domain/media_crop.dart';
import '../../../core/domain/money.dart';
import '../../../core/transport/contract_validation.dart';

/// Which single price a product with differently-priced options presents.
///
/// The catalogue needs one number for a card, a filter and a sort, and a
/// product with six options priced apart does not have one. This is the rule
/// the server applies to pick it, not the number itself.
enum PriceDisplayMode {
  /// The lowest option's price, shown as a range where the page has room.
  ///
  /// The default, and the lowest rather than the mean because a shopper reads
  /// an unqualified figure as what they will pay — and the lowest is the only
  /// one of the three that is true of an option they can actually buy.
  range('range'),

  /// The mean of every priced option.
  average('average'),

  /// One option the curator pinned.
  variant('variant');

  const PriceDisplayMode(this.wireName);

  /// Value stored in the `public.price_display_mode` column.
  final String wireName;

  /// Reads the column, falling back to [range] for anything unrecognized.
  ///
  /// Unlike a workflow status there is no `unknown` member: every mode has to
  /// resolve to a price, so a value this build does not know becomes the
  /// default rather than a state the editor cannot render.
  static PriceDisplayMode fromWire(Object? value) => values.firstWhere(
    (mode) => mode.wireName == value,
    orElse: () => PriceDisplayMode.range,
  );
}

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
    this.templateId,
    this.hasSourceDrift = false,
    this.priceDisplay = PriceDisplayMode.range,
    this.priceVariantId,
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
      templateId: row['template_id'] as String?,
      rejectionNote: row['rejection_note'] as String?,
      hasSourceDrift: row['snapshot_has_drift'] as bool? ?? false,
      priceDisplay: PriceDisplayMode.fromWire(row['price_display']),
      priceVariantId: row['price_variant_id'] as String?,
      updatedAt:
          DateTime.tryParse(row['updated_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  /// Stable product identifier.
  final String id;

  /// Public slug reserved when the draft was created.
  final String slug;

  /// Whether the provider's listing has moved away from the frozen snapshot.
  ///
  /// Set by drift detection, which does not run yet, so this is false for
  /// every product today. The banner that reads it therefore renders nothing
  /// until the day the job lands — and an administrator resolving the drift
  /// clears it again.
  final bool hasSourceDrift;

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

  /// Which of the option prices this product presents as its headline.
  ///
  /// Only meaningful where the product sells options that differ in price.
  /// The amount itself is never carried here because it is derived: the server
  /// recomputes it from `product_variants` whenever either this or the
  /// variants change, so a copy on the client could only ever be stale.
  final PriceDisplayMode priceDisplay;

  /// Option whose price is the headline, when [priceDisplay] is
  /// [PriceDisplayMode.variant].
  final String? priceVariantId;

  /// Optimistic-concurrency token the workflow RPCs check.
  final int editorRevision;

  /// AliExpress source product identifier, never editable.
  final String aliProductId;

  /// Validated AliExpress source URL, never editable.
  final String sourceUrl;

  /// Owning category identifier.
  final String categoryId;

  /// Specification template the product is reviewed against, when the category
  /// has an active one.
  ///
  /// The server re-adopts the category's active template on every save, so
  /// this follows the category rather than being chosen in the workspace.
  final String? templateId;

  /// Administrator feedback recorded with a rejection.
  final String? rejectionNote;

  /// Last server-recorded change.
  final DateTime updatedAt;

  /// Whether this build would offer editing for the current status.
  bool get isEditable => status.isCuratorEditable;

  /// Editorial blockers that `submit_product` would reject, checked before
  /// asking.
  ///
  /// The server re-checks all of these; listing them here turns a `23514`
  /// round trip into an explanation the curator can act on. Unanswered
  /// required specifications are deliberately not included: they need the
  /// category's template and the stored values, which only the editor loads.
  /// See [missingRequiredSpecs].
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

  /// A required template specification has no value.
  specifications,

  /// The gallery is empty, so there is no hero image to publish.
  heroImage,
}

/// A quality problem that does not stop a submission.
///
/// Every [SubmissionBlocker] is re-checked and refused by `submit_product`,
/// so none of them can be overridden — offering "submit anyway" over one
/// would only produce a `23514` from the server. These are the opposite: the
/// server accepts them, and a reviewer would rather they had been fixed.
enum SubmissionWarning {
  /// No tags assigned, so the product appears under no tag facet.
  noTags,

  /// A single gallery image, so a shopper has nothing to inspect.
  singleImage,

  /// No non-Arabic copy, so an English reader sees Arabic.
  noTranslation,

  /// The gallery contains an AI-generated photograph.
  ///
  /// A warning rather than a blocker, and one that cannot be cleared by
  /// editing: it is a standing statement that a person must confirm the image
  /// still shows the product a shopper will receive. `image-edit` returns
  /// `human_fidelity_review_required` on every reply for the same reason.
  generatedImage,
}

/// Quality warnings for a draft about to be submitted.
///
/// Deliberately not a blocker list: a curator working in one language with a
/// single provider photograph is making a judgement call, not a mistake.
List<SubmissionWarning> submissionWarnings({
  required int tagCount,
  required int imageCount,
  required int translationCount,
  bool hasGeneratedImage = false,
}) => <SubmissionWarning>[
  if (tagCount == 0) SubmissionWarning.noTags,
  if (imageCount == 1) SubmissionWarning.singleImage,
  if (translationCount == 0) SubmissionWarning.noTranslation,
  if (hasGeneratedImage) SubmissionWarning.generatedImage,
];

/// Kind of value one template field accepts.
enum TemplateFieldType {
  /// Free Arabic or Latin text.
  text('text'),

  /// A single number, optionally qualified by the field's unit.
  number('number'),

  /// A yes or no answer.
  boolean('boolean'),

  /// Exactly one of the field's canonical options.
  singleSelect('single_select'),

  /// Any number of the field's canonical options.
  multiSelect('multi_select'),

  /// A type this build cannot edit.
  ///
  /// A future backend field type must not break the whole editor, so the field
  /// is listed and left to a build that understands it.
  unknown('');

  const TemplateFieldType(this.wireName);

  /// Value stored in the `public.template_field_type` column.
  final String wireName;

  /// Reads a server value without failing on an unrecognized type.
  static TemplateFieldType fromWire(Object? value) =>
      TemplateFieldType.values
          .where((type) => type.wireName == value)
          .firstOrNull ??
      TemplateFieldType.unknown;
}

/// One specification field of a category's active template.
class TemplateField {
  /// Creates a template field.
  const TemplateField({
    required this.id,
    required this.fieldKey,
    required this.label,
    required this.type,
    required this.options,
    required this.optionLabels,
    required this.isRequired,
    this.placeholder,
    this.unit,
  });

  /// Reads one `template_fields` row with its nested translations.
  ///
  /// [languageCode] selects the translated label; the administrator-authored
  /// default is used when the field has not been translated yet, so a missing
  /// translation shows the field rather than hiding it.
  factory TemplateField.fromRow(
    Map<String, Object?> row, {
    required String languageCode,
  }) {
    final translation = _translation(
      row['template_field_translations'],
      languageCode,
    );
    return TemplateField(
      id: row['id']! as String,
      fieldKey: row['field_key'] as String? ?? '',
      label:
          translation?['label'] as String? ??
          row['default_label'] as String? ??
          '',
      placeholder:
          translation?['placeholder'] as String? ??
          row['default_placeholder'] as String?,
      type: TemplateFieldType.fromWire(row['field_type']),
      options: _strings(row['canonical_options']),
      optionLabels: _optionLabels(translation?['option_labels']),
      unit: row['unit'] as String?,
      isRequired: row['is_required'] as bool? ?? false,
    );
  }

  /// Stable field identifier, and the key a stored value is filed under.
  final String id;

  /// Machine name the catalogue filters on.
  final String fieldKey;

  /// Label in the interface language.
  final String label;

  /// Hint shown in an empty input, when the template defines one.
  final String? placeholder;

  /// Kind of value the field accepts.
  final TemplateFieldType type;

  /// Canonical option values, for the two select types.
  final List<String> options;

  /// Translated labels for [options], keyed by canonical value.
  final Map<String, String> optionLabels;

  /// Measurement unit shown beside a number, when the template defines one.
  final String? unit;

  /// Whether submission is blocked until the field has a value.
  final bool isRequired;

  /// Label shown for [option], falling back to the canonical value.
  String optionLabel(String option) => optionLabels[option] ?? option;
}

/// Whether [value] is a specification value worth storing.
///
/// An empty string or an empty selection is an absent answer, not an answer.
/// A `false` boolean and a zero number are real answers and are kept, which is
/// what makes them satisfy a required field.
bool isUsableSpecValue(Object? value) => switch (value) {
  null => false,
  final String text => text.trim().isNotEmpty,
  final List<Object?> items => items.isNotEmpty,
  _ => true,
};

/// Required fields of [fields] that [values] does not answer.
///
/// `submit_product` refuses a draft with an unanswered required field, so this
/// turns a `23514` round trip into a list the curator can act on. The server
/// stays the authority.
List<TemplateField> missingRequiredSpecs(
  Iterable<TemplateField> fields,
  Map<String, Object?> values,
) => fields
    .where((field) => field.isRequired && !isUsableSpecValue(values[field.id]))
    .toList(growable: false);

Map<String, Object?>? _translation(Object? value, String languageCode) {
  if (value is! List<Object?>) {
    return null;
  }
  return value
      .whereType<Map<String, Object?>>()
      .where((row) => row['language_code'] == languageCode)
      .firstOrNull;
}

Map<String, String> _optionLabels(Object? value) {
  if (value is! Map<String, Object?>) {
    return const <String, String>{};
  }
  return Map.unmodifiable(<String, String>{
    for (final entry in value.entries)
      if (entry.value case final String label) entry.key: label,
  });
}

/// One image belonging to a product, displayed from its provider URL.
///
/// Lookta never re-hosts a provider image. A curator's framing is kept as a
/// [MediaCrop] and applied when the image is displayed, so the AliExpress URL
/// stays the only source of the pixels.
class CuratorMedia {
  /// Creates a media record.
  const CuratorMedia({
    required this.isHero,
    required this.sortOrder,
    this.id,
    this.sourceUrl,
    this.storagePath,
    this.isGenerated = false,
    this.isHidden = false,
    this.crop,
  });

  /// Reads one `product_media` row.
  factory CuratorMedia.fromRow(Map<String, Object?> row) => CuratorMedia(
    id: row['id']! as String,
    isHero: row['is_hero'] as bool? ?? false,
    sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
    sourceUrl: row['source_url'] as String?,
    storagePath: row['storage_path'] as String?,
    isGenerated: _generated(row['provenance']),
    isHidden: row['is_hidden'] as bool? ?? false,
    crop: MediaCrop.fromJson(row['crop_metadata']),
  );

  /// Whether `save_product_draft` recorded this image as AI-generated.
  ///
  /// Read from the server's own provenance, never inferred from the presence
  /// of a stored path: the origin is what every surface marks the image by, so
  /// it has to come from the writer that is allowed to set it.
  static bool _generated(Object? provenance) =>
      provenance is Map<Object?, Object?> &&
      provenance['origin'] == 'ai_generated';

  /// Stable media identifier, absent until the gallery change is saved.
  final String? id;

  /// Whether this is the single hero image the workflow requires.
  final bool isHero;

  /// Display order within the product gallery.
  final int sortOrder;

  /// Provider image address, for an image displayed from its own host.
  final String? sourceUrl;

  /// Object key in `product-media`, for an image this product generated.
  ///
  /// Exactly one of this and [sourceUrl] is ever set: Lookta does not re-host
  /// provider photographs, so a stored object can only be one C10 produced.
  final String? storagePath;

  /// Whether this image was produced by AI rather than by the seller.
  ///
  /// Marked wherever the image appears, and the reason the editor keeps a
  /// standing caution: a generated photograph is still a claim about what a
  /// shopper will receive, and a person has to confirm it.
  final bool isGenerated;

  /// Whether the catalogue withholds this image from shoppers.
  ///
  /// Hiding is what the editor offers instead of deleting. A curator who
  /// misjudges an image can put it back, which a delete cannot: the row and
  /// its crop survive, and only the public read models skip it.
  final bool isHidden;

  /// Curator framing applied on load, when one was recorded.
  final MediaCrop? crop;

  /// Identity within an unsaved gallery, where a new image has no server
  /// identifier yet.
  String get key => id ?? sourceUrl ?? storagePath ?? '';

  /// Copies this image with individual fields replaced.
  ///
  /// [crop] is passed through a wrapper so that clearing it is expressible;
  /// a plain nullable parameter cannot tell "unchanged" from "removed".
  CuratorMedia copyWith({
    int? sortOrder,
    bool? isHero,
    bool? isHidden,
    ({MediaCrop? value})? crop,
  }) => CuratorMedia(
    id: id,
    isHero: isHero ?? this.isHero,
    sortOrder: sortOrder ?? this.sortOrder,
    sourceUrl: sourceUrl,
    storagePath: storagePath,
    isGenerated: isGenerated,
    isHidden: isHidden ?? this.isHidden,
    crop: crop == null ? this.crop : crop.value,
  );
}

/// Renumbers [media] and guarantees the single visible hero the workflow needs.
///
/// Every gallery edit routes through this, so the one-hero rule lives in one
/// place instead of in each action. `save_product_draft` refuses a non-empty
/// gallery without exactly one hero, and `submit_product` refuses a product
/// without one at all, so leaving the set heroless is never a useful state.
///
/// The hero is additionally always visible, because a hidden hero would mean a
/// published product whose first image no shopper may see. Where hiding would
/// leave nothing visible, the first image is shown again rather than the
/// invariant broken — [toggledMediaVisibility] refuses that move before it
/// gets here, so this only guards callers that do not.
List<CuratorMedia> normalizedMedia(List<CuratorMedia> media) {
  if (media.isEmpty) {
    return const <CuratorMedia>[];
  }
  final anyVisible = media.any((item) => !item.isHidden);
  final declared = media.indexWhere((item) => item.isHero && !item.isHidden);
  final hero = declared != -1
      ? declared
      : anyVisible
      ? media.indexWhere((item) => !item.isHidden)
      : 0;
  return List.unmodifiable(<CuratorMedia>[
    for (final (index, item) in media.indexed)
      item.copyWith(
        sortOrder: index,
        isHero: index == hero,
        isHidden: index == hero ? false : item.isHidden,
      ),
  ]);
}

/// The images a shopper would actually be shown.
List<CuratorMedia> visibleMedia(List<CuratorMedia> media) =>
    media.where((item) => !item.isHidden).toList(growable: false);

/// Moves the image at [from] to [to], keeping the rest of the order.
List<CuratorMedia> movedMedia(List<CuratorMedia> media, int from, int to) {
  if (from < 0 || from >= media.length || to < 0 || to >= media.length) {
    return normalizedMedia(media);
  }
  final next = <CuratorMedia>[...media];
  next.insert(to, next.removeAt(from));
  return normalizedMedia(next);
}

/// Makes the image identified by [key] the single hero image.
List<CuratorMedia> promotedHero(List<CuratorMedia> media, String key) {
  if (!media.any((item) => item.key == key)) {
    return normalizedMedia(media);
  }
  return normalizedMedia(<CuratorMedia>[
    for (final item in media) item.copyWith(isHero: item.key == key),
  ]);
}

/// Shows or withholds the image identified by [key].
///
/// This is what the editor offers where a delete used to be. A removed image
/// took its row, its position and its crop with it, so a misjudged tap cost
/// work that could only be redone by hand; a hidden one is still there, and
/// putting it back is the same tap again.
///
/// Hiding the last visible image is refused rather than silently reversed: a
/// product with no visible image has no hero, which neither `save_product_draft`
/// nor `submit_product` will accept. Hiding the hero is allowed, and promotes
/// the next visible image exactly as removing the hero used to.
List<CuratorMedia> toggledMediaVisibility(
  List<CuratorMedia> media,
  String key,
) {
  final target = media.where((item) => item.key == key).firstOrNull;
  if (target == null) {
    return normalizedMedia(media);
  }
  if (!target.isHidden && visibleMedia(media).length <= 1) {
    return normalizedMedia(media);
  }
  return normalizedMedia(<CuratorMedia>[
    for (final item in media)
      if (item.key == key)
        // Cleared alongside the hide so the hero moves on rather than being
        // dragged back into view by the invariant above.
        item.copyWith(isHidden: !item.isHidden, isHero: false)
      else
        item,
  ]);
}

/// Provider hosts a gallery image may be served from.
///
/// The same list the `media-health` probe and the database constraint use.
/// A row outside it could never be probed, so it would sit permanently
/// inconclusive — and by the cleanup rule an inconclusive reference is never
/// selectable, so it could never be removed either.
const approvedMediaHostSuffixes = <String>[
  '.alicdn.com',
  '.aliexpress-media.com',
];

/// Whether [value] is an image address the catalogue will accept.
///
/// The server enforces the same rule; this only lets the editor say so before
/// a round trip. Credentials, a port, and a plain-text scheme are all refused,
/// because each is a way to dress an unapproved host as an approved one.
bool isApprovedMediaUrl(String value) {
  final url = Uri.tryParse(value.trim());
  if (url == null ||
      url.scheme.toLowerCase() != 'https' ||
      url.userInfo.isNotEmpty ||
      url.hasPort ||
      url.host.isEmpty) {
    return false;
  }
  final host = url.host.toLowerCase();
  return approvedMediaHostSuffixes.any(host.endsWith);
}

/// Appends an image by address, refusing an unapproved host or a duplicate.
///
/// Returns the gallery unchanged when the address cannot be added, so the
/// caller decides what to say about it.
List<CuratorMedia> addedMedia(List<CuratorMedia> media, String url) {
  final trimmed = url.trim();
  if (!isApprovedMediaUrl(trimmed) ||
      media.any((item) => item.sourceUrl == trimmed)) {
    return normalizedMedia(media);
  }
  return normalizedMedia(<CuratorMedia>[
    ...media,
    CuratorMedia(
      isHero: media.isEmpty,
      sortOrder: media.length,
      sourceUrl: trimmed,
    ),
  ]);
}

/// Reframes the image identified by [key]; a null [crop] restores the whole
/// image.
List<CuratorMedia> croppedMedia(
  List<CuratorMedia> media,
  String key,
  MediaCrop? crop,
) => normalizedMedia(<CuratorMedia>[
  for (final item in media)
    if (item.key == key) item.copyWith(crop: (value: crop)) else item,
]);

/// The gallery as the `media` key of a `save_product_draft` patch.
///
/// The whole set is sent, and the RPC deletes any stored row this omits. A
/// hidden image is therefore present here with `is_hidden` set, never absent —
/// that is precisely what keeps hiding reversible. An absent crop is sent as
/// an empty object, which is what clears a framing the curator undid.
///
/// The gallery is normalized on the way out as well as on the way in, so a
/// caller cannot send duplicate positions or a set without a visible hero,
/// which the RPC would refuse.
List<Map<String, Object?>> mediaPatch(List<CuratorMedia> media) =>
    <Map<String, Object?>>[
      for (final item in normalizedMedia(media))
        <String, Object?>{
          'id': item.id,
          'source_url': item.sourceUrl,
          // Only ever set on a new item: `save_product_draft` accepts a stored
          // path exclusively where `id` is null, and refuses any path that is
          // not an object this product generated.
          'storage_path': item.storagePath,
          'sort_order': item.sortOrder,
          'is_hero': item.isHero,
          'is_hidden': item.isHidden,
          'crop': item.crop?.toJson() ?? const <String, double>{},
        },
    ];

/// One purchasable option of a product, as the provider described it.
///
/// A variant is imported, never authored: `ali-ingest` reads the SKU list from
/// the provider and `create_product_draft` stores it. The editor therefore
/// offers order and removal and nothing else — a label, price, or image typed
/// here would be a claim about the seller's catalogue that Lookta cannot make.
class CuratorVariant {
  /// Creates a variant record.
  const CuratorVariant({
    required this.id,
    required this.label,
    required this.sortOrder,
    required this.isAvailable,
    this.imageUrl,
    this.price,
  });

  /// Reads one `product_variants` row.
  ///
  /// The provider's own label is shown rather than a translated one: this is
  /// the curator's working surface, and the shopper's page is where
  /// `translated_labels` is resolved.
  factory CuratorVariant.fromRow(Map<String, Object?> row) {
    final amount = row['price_amount'] as num?;
    final currency = row['price_currency'] as String?;
    return CuratorVariant(
      id: row['id']! as String,
      label: row['default_label'] as String? ?? '',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      isAvailable: row['is_available'] as bool? ?? true,
      imageUrl: row['image_url'] as String?,
      price: amount == null || currency == null
          ? null
          : Money(minorUnits: (amount * 100).round(), currency: currency),
    );
  }

  /// Stable variant identifier.
  ///
  /// Never absent, unlike a gallery image: a variant only ever arrives from
  /// the provider through an import that has already stored it.
  final String id;

  /// The provider's own option name.
  final String label;

  /// Display order within the product's options.
  final int sortOrder;

  /// Whether the source still lists this option.
  final bool isAvailable;

  /// Provider image for this option, when it carries one.
  final String? imageUrl;

  /// Option price, when the provider quoted one.
  final Money? price;

  /// Copies this variant with individual fields replaced.
  CuratorVariant copyWith({int? sortOrder}) => CuratorVariant(
    id: id,
    label: label,
    sortOrder: sortOrder ?? this.sortOrder,
    isAvailable: isAvailable,
    imageUrl: imageUrl,
    price: price,
  );
}

/// Renumbers [variants] so their positions are contiguous from zero.
///
/// Every variant edit routes through this, so the ordering rule lives in one
/// place. There is no hero equivalent: a product with no variants is ordinary,
/// which is why removal has no floor to defend.
List<CuratorVariant> normalizedVariants(List<CuratorVariant> variants) =>
    List.unmodifiable(<CuratorVariant>[
      for (final (index, item) in variants.indexed)
        item.copyWith(sortOrder: index),
    ]);

/// Moves the variant at [from] to [to], keeping the rest of the order.
List<CuratorVariant> movedVariant(
  List<CuratorVariant> variants,
  int from,
  int to,
) {
  if (from < 0 || from >= variants.length || to < 0 || to >= variants.length) {
    return normalizedVariants(variants);
  }
  final next = <CuratorVariant>[...variants];
  next.insert(to, next.removeAt(from));
  return normalizedVariants(next);
}

/// Drops the variant identified by [id].
List<CuratorVariant> removedVariant(List<CuratorVariant> variants, String id) =>
    normalizedVariants(
      variants.where((item) => item.id != id).toList(growable: false),
    );

/// The options as the `variants` key of a `save_product_draft` patch.
///
/// Identifiers only, in order. The whole set is sent, so a variant the curator
/// removed is simply absent, which is what deletes the stored row — the same
/// rule the gallery and the tag set already follow. Nothing else travels:
/// label, price, image and availability are the provider's, and a patch that
/// could carry them would be a way to edit source evidence from a client.
List<String> variantsPatch(List<CuratorVariant> variants) => <String>[
  for (final item in normalizedVariants(variants)) item.id,
];

/// One tag of the administrator-governed discovery vocabulary.
///
/// A curator assigns tags but never creates one: the same tag filters the
/// public catalogue for every product, so the vocabulary is catalogue
/// governance rather than a per-product editorial decision.
class ProductTag {
  /// Creates a tag.
  const ProductTag({required this.id, required this.slug, required this.name});

  /// Reads one `tags` row, labelled in [languageCode].
  ///
  /// Falls back to the administrator-authored default name, the same order
  /// the public read models use, so an untranslated tag is still selectable.
  factory ProductTag.fromRow(
    Map<String, Object?> row, {
    required String languageCode,
  }) {
    final translations = row['translations'];
    final translated = translations is Map<String, Object?>
        ? translations[languageCode]
        : null;
    return ProductTag(
      id: row['id']! as String,
      slug: row['slug'] as String? ?? '',
      name:
          translated as String? ??
          row['default_name'] as String? ??
          row['slug'] as String? ??
          '',
    );
  }

  /// Stable tag identifier, and what the patch carries.
  final String id;

  /// Public filter slug.
  final String slug;

  /// Label in the interface language.
  final String name;
}

/// The governed tags [suggestions] name, and how many named nothing.
///
/// An assistant suggests tags as free text, but `save_product_draft` takes
/// identifiers and raises `22023` for one it does not know, so a suggestion
/// that matches no tag is dropped rather than sent. A tag answers to either
/// its label or its public slug, compared case-insensitively, because a model
/// asked for tags in Arabic can still answer with the English slug.
({Set<String> ids, int unknown}) resolveSuggestedTags(
  Iterable<ProductTag> vocabulary,
  Iterable<String> suggestions,
) {
  final known = <String, String>{};
  for (final tag in vocabulary) {
    for (final label in <String>[tag.name, tag.slug]) {
      final key = label.trim().toLowerCase();
      if (key.isNotEmpty) {
        known[key] = tag.id;
      }
    }
  }
  final ids = <String>{};
  var unknown = 0;
  for (final suggestion in suggestions) {
    final key = suggestion.trim().toLowerCase();
    if (key.isEmpty) {
      continue;
    }
    final id = known[key];
    if (id == null) {
      unknown += 1;
    } else {
      ids.add(id);
    }
  }
  return (ids: ids, unknown: unknown);
}

/// The template answers [suggestions] gives, keyed by field, and what was
/// dropped.
///
/// The assistant answers by `field_key` because it cannot know a field's
/// identifier, and the form is keyed by identifier — so this is the
/// translation between them. It is also the only thing standing between a
/// model's output and a specification, which is a published claim about what a
/// shopper will receive, so it is deliberately strict:
///
///  * a key naming no field of this template is dropped;
///  * a select answer that is not one of the field's canonical options is
///    dropped rather than coerced, because `save_product_draft` refuses it and
///    a near-miss is a different claim;
///  * a number that does not parse, and a boolean that is neither, are
///    dropped;
///  * an empty answer is dropped, since [isUsableSpecValue] would read it as
///    unanswered anyway.
///
/// A dropped answer is counted, never silently discarded: the editor reports
/// the tally so a template the model keeps failing to answer is visible rather
/// than merely unfilled.
({Map<String, Object?> values, int unknown}) resolveSuggestedSpecs(
  Iterable<TemplateField> fields,
  Object? suggestions,
) {
  if (suggestions is! List<Object?>) {
    return (values: const <String, Object?>{}, unknown: 0);
  }
  final byKey = <String, TemplateField>{
    for (final field in fields)
      if (field.fieldKey.trim().isNotEmpty)
        field.fieldKey.trim().toLowerCase(): field,
  };
  final values = <String, Object?>{};
  var unknown = 0;
  for (final suggestion in suggestions.take(120)) {
    if (suggestion is! Map<String, Object?>) {
      unknown += 1;
      continue;
    }
    final key = _text(suggestion['field_key'])?.toLowerCase();
    final field = key == null ? null : byKey[key];
    if (field == null) {
      unknown += 1;
      continue;
    }
    final value = _specValue(field, suggestion['value']);
    if (value == null || !isUsableSpecValue(value)) {
      unknown += 1;
      continue;
    }
    values[field.id] = value;
  }
  return (values: values, unknown: unknown);
}

/// Coerces one suggested answer into what [field] accepts, or nothing.
Object? _specValue(TemplateField field, Object? value) {
  switch (field.type) {
    case TemplateFieldType.text:
      return _text(value);
    case TemplateFieldType.number:
      if (value is num) return value;
      final text = _text(value);
      // The unit travels beside the field, so "48 dB" answers a `dB` field
      // with the number and nothing else.
      return text == null ? null : num.tryParse(text.replaceAll(',', '.'));
    case TemplateFieldType.boolean:
      if (value is bool) return value;
      return switch (_text(value)?.toLowerCase()) {
        'true' || 'yes' => true,
        'false' || 'no' => false,
        _ => null,
      };
    case TemplateFieldType.singleSelect:
      return _canonicalOption(field, value);
    case TemplateFieldType.multiSelect:
      final items = value is List<Object?> ? value : <Object?>[value];
      final chosen = <String>[
        for (final item in items.take(40)) ?_canonicalOption(field, item),
      ];
      return chosen.isEmpty ? null : chosen;
    case TemplateFieldType.unknown:
      // A field type this build cannot edit is one it must not answer either.
      return null;
  }
}

/// The canonical option [value] names, compared case-insensitively.
///
/// The translated label is accepted as well as the canonical value, because a
/// model shown an Arabic label will answer with it, and the column stores the
/// canonical value either way.
String? _canonicalOption(TemplateField field, Object? value) {
  final text = _text(value)?.toLowerCase();
  if (text == null) return null;
  for (final option in field.options) {
    if (option.toLowerCase() == text) return option;
    if (field.optionLabel(option).trim().toLowerCase() == text) return option;
  }
  return null;
}

/// Catalogue copy for one language other than Arabic.
///
/// Arabic is authored in the product's own fields; `save_product_draft`
/// refuses an `ar` row because it would shadow them in every public read.
class ProductTranslation {
  /// Creates a translation.
  const ProductTranslation({
    required this.languageCode,
    required this.title,
    required this.description,
    required this.editorialReason,
    required this.pros,
    required this.cons,
    required this.useCases,
  });

  /// An empty translation for [languageCode], the state of a language nobody
  /// has written yet.
  factory ProductTranslation.empty(String languageCode) => ProductTranslation(
    languageCode: languageCode,
    title: '',
    description: '',
    editorialReason: '',
    pros: const <String>[],
    cons: const <String>[],
    useCases: const <String>[],
  );

  /// Reads one `product_translations` row.
  factory ProductTranslation.fromRow(Map<String, Object?> row) =>
      ProductTranslation(
        languageCode: row['language_code'] as String? ?? '',
        title: row['title'] as String? ?? '',
        description: row['description'] as String? ?? '',
        editorialReason: row['editorial_reason'] as String? ?? '',
        pros: _strings(row['pros']),
        cons: _strings(row['cons']),
        useCases: _strings(row['use_cases']),
      );

  /// Language this copy is written in.
  final String languageCode;

  /// Translated title, required for the row to be stored at all.
  final String title;

  /// Translated description.
  final String description;

  /// Translated editorial rationale.
  final String editorialReason;

  /// Translated strengths.
  final List<String> pros;

  /// Translated reservations.
  final List<String> cons;

  /// Translated use cases.
  final List<String> useCases;

  /// Whether this language carries any copy worth storing.
  ///
  /// The title is what the server requires, so copy without one is treated as
  /// an unwritten language rather than sent and refused.
  bool get isWritten => title.trim().isNotEmpty;
}

/// Non-Arabic copy as the `translations` key of a `save_product_draft` patch.
///
/// The whole set is sent, so a language the curator emptied is absent, which
/// is what deletes the stored row. A language nobody wrote is dropped rather
/// than sent as a blank the server would refuse.
List<Map<String, Object?>> translationsPatch(
  Iterable<ProductTranslation> translations,
) => <Map<String, Object?>>[
  for (final translation in translations)
    if (translation.isWritten)
      <String, Object?>{
        'language_code': translation.languageCode,
        'title': translation.title.trim(),
        'description': translation.description.trim(),
        'editorial_reason': translation.editorialReason.trim(),
        'pros': translation.pros,
        'cons': translation.cons,
        'use_cases': translation.useCases,
      },
];

/// One recorded snapshot of a product at a past revision.
///
/// Every workflow RPC inserts a row here on save and submit, so history is
/// already complete; this only reads it. There is no restore action yet.
class ProductRevision {
  /// Creates a revision entry.
  const ProductRevision({
    required this.revision,
    required this.createdAt,
    required this.status,
    required this.titleAr,
    this.rejectionNote,
  });

  /// Reads one `product_revisions` row.
  ///
  /// `snapshot` is the full `products` row as it stood at that revision, so
  /// the fields worth showing are pulled out of it rather than stored twice.
  factory ProductRevision.fromRow(Map<String, Object?> row) {
    final snapshot = row['snapshot'] as Map<String, Object?>? ?? const {};
    return ProductRevision(
      revision: (row['revision'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      status: ProductWorkflowStatus.fromWire(snapshot['status']),
      titleAr: snapshot['title_ar'] as String? ?? '',
      rejectionNote: snapshot['rejection_note'] as String?,
    );
  }

  /// Revision number, matching `products.editor_revision` at that point.
  final int revision;

  /// When this revision was recorded.
  final DateTime createdAt;

  /// Workflow status at this revision.
  final ProductWorkflowStatus status;

  /// Arabic title at this revision.
  final String titleAr;

  /// Administrator feedback recorded with this revision, if any.
  final String? rejectionNote;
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

/// What one re-read of a product's options actually changed.
///
/// Counts rather than a bare success, because the two outcomes a curator most
/// needs to tell apart look identical otherwise: options arrived, or the
/// seller still publishes none of the per-option photographs the page wants.
/// [withImage] is the one that answers the second question.
class VariantRefresh {
  /// Creates a refresh outcome.
  const VariantRefresh({
    required this.added,
    required this.updated,
    required this.removed,
    required this.withImage,
    this.detail,
  });

  /// Reads the `ali-refresh-variants` reply, tolerating an absent count.
  factory VariantRefresh.fromJson(Object? value) {
    final json = value is Map<Object?, Object?>
        ? value
        : const <Object?, Object?>{};
    int count(String key) => (json[key] as num?)?.toInt() ?? 0;
    final detail = json['detail'];
    return VariantRefresh(
      added: count('added'),
      updated: count('updated'),
      removed: count('removed'),
      withImage: count('with_image'),
      detail: detail is String && detail.trim().isNotEmpty ? detail : null,
    );
  }

  /// Options the provider lists that Lookta did not hold.
  final int added;

  /// Options that already existed and were restated.
  final int updated;

  /// Options the seller has withdrawn.
  final int removed;

  /// Options that now carry a photograph of their own.
  final int withImage;

  /// The server's own note, when it declined to change anything.
  final String? detail;

  /// Whether the product's stored options differ because of this.
  bool get changedAnything => added > 0 || updated > 0 || removed > 0;
}

/// One attribute the provider published, as the frozen snapshot recorded it.
///
/// Source evidence, never a specification: `product_specs.field_id` points at
/// a governed template field, and a provider's own attribute name is not one.
/// These exist so the assistant can be shown what the seller actually said
/// when it is asked to answer the template — and so a curator can check it.
class SourceProperty {
  /// Creates a source attribute.
  const SourceProperty({required this.name, required this.value});

  /// The provider's own attribute name, such as `Brand Name`.
  final String name;

  /// The provider's own value for it.
  final String value;
}

/// Reads the provider's attribute list out of a stored snapshot payload.
///
/// The payload is the whole `aliexpress.ds.product.get` reply, wrapped in its
/// `<method>_response` envelope and with the provider's habit of naming every
/// array after its singular element type — `{ae_item_property: [...]}` — and
/// that spelling has changed before. So the list is found by searching for the
/// key rather than by walking a fixed path, and whichever value under it is an
/// array is taken. A payload that says nothing yields nothing, which is the
/// ordinary case for a product imported while the Dropshipping grant lapsed.
List<SourceProperty> sourcePropertiesFrom(Object? payload) {
  final container = _findKey(payload, 'ae_item_properties', 0);
  final entries = _asList(container);
  final properties = <SourceProperty>[];
  for (final entry in entries.take(60)) {
    if (entry is! Map<String, Object?>) continue;
    final name = _text(entry['attr_name']);
    final value = _text(entry['attr_value']);
    if (name != null && value != null) {
      properties.add(
        SourceProperty(
          name: name.length > 120 ? name.substring(0, 120) : name,
          value: value.length > 400 ? value.substring(0, 400) : value,
        ),
      );
    }
  }
  return List.unmodifiable(properties);
}

/// The first value stored under [key], at any depth, or null.
Object? _findKey(Object? node, String key, int depth) {
  if (depth > 6) return null;
  if (node is Map<String, Object?>) {
    if (node.containsKey(key)) return node[key];
    for (final child in node.values) {
      final found = _findKey(child, key, depth + 1);
      if (found != null) return found;
    }
  } else if (node is List<Object?>) {
    for (final child in node.take(40)) {
      final found = _findKey(child, key, depth + 1);
      if (found != null) return found;
    }
  }
  return null;
}

/// Unwraps the provider's one-key list wrappers.
List<Object?> _asList(Object? value) {
  if (value is List<Object?>) return value;
  if (value is Map<String, Object?>) {
    for (final child in value.values) {
      if (child is List<Object?>) return child;
    }
  }
  return const <Object?>[];
}

String? _text(Object? value) {
  if (value is num) return value.toString();
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// The product a rejected import collided with, when the curator owns it.
///
/// `create_product_draft` refuses a second import of the same AliExpress
/// product and puts the existing product's identifier in the error's `detail`
/// — but only when the caller owns it, because the editor route refuses
/// anybody else's product and a link into a refusal is worse than none. So an
/// answer here means "offer to open it", and null means "say why and stop".
String? alreadyImportedProductId(Object error) {
  if (error is! AppFailure) {
    return null;
  }
  final cause = error.cause;
  if (cause is! PostgrestException ||
      cause.hint != 'product_already_imported_by_caller') {
    return null;
  }
  final detail = cause.details;
  return detail is String && ContractValidation.isUuid(detail.trim())
      ? detail.trim()
      : null;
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

/// A curator's own engagement totals over a trailing window.
///
/// Counted by `curator_product_stats` the same way the administrator's
/// `admin_stats` counts them, so the two surfaces can never disagree about
/// the same product.
class CuratorReach {
  /// Creates a curator's reach.
  const CuratorReach({
    required this.windowDays,
    required this.views,
    required this.saves,
    required this.clicks,
    required this.products,
  });

  /// Reads one `curator_product_stats` response.
  factory CuratorReach.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return CuratorReach(
      windowDays: (json['window_days'] as num?)?.toInt() ?? 30,
      views: (json['views'] as num?)?.toInt() ?? 0,
      saves: (json['saves'] as num?)?.toInt() ?? 0,
      clicks: (json['clicks'] as num?)?.toInt() ?? 0,
      products: switch (json['products']) {
        final List<Object?> rows => List.unmodifiable(
          rows.whereType<Map<String, Object?>>().map(
            CuratorProductReach.fromRow,
          ),
        ),
        _ => const <CuratorProductReach>[],
      },
    );
  }

  /// Days the window covers.
  final int windowDays;

  /// Views across the curator's products.
  final int views;

  /// Net saves across the curator's products.
  final int saves;

  /// Outbound buy taps across the curator's products.
  final int clicks;

  /// Per-product totals, busiest first, excluding products with no activity.
  final List<CuratorProductReach> products;

  /// Whether the window recorded nothing at all.
  ///
  /// The panel hides itself entirely on this, rather than showing three zeros
  /// that read as a measurement of failure instead of an absence of data.
  bool get isEmpty => views == 0 && saves == 0 && clicks == 0;
}

/// One of the curator's products inside a reporting window.
class CuratorProductReach {
  /// Creates a per-product reach row.
  const CuratorProductReach({
    required this.productId,
    required this.slug,
    required this.title,
    required this.views,
    required this.saves,
    required this.clicks,
  });

  /// Reads one row from `curator_product_stats`.
  factory CuratorProductReach.fromRow(Map<String, Object?> row) {
    return CuratorProductReach(
      productId: row['product_id']! as String,
      slug: row['slug'] as String? ?? '',
      title: row['title_ar'] as String? ?? '',
      views: (row['views'] as num?)?.toInt() ?? 0,
      saves: (row['saves'] as num?)?.toInt() ?? 0,
      clicks: (row['clicks'] as num?)?.toInt() ?? 0,
    );
  }

  /// Product identifier.
  final String productId;

  /// Public slug.
  final String slug;

  /// Arabic editorial title.
  final String title;

  /// Views in the window.
  final int views;

  /// Net saves in the window.
  final int saves;

  /// Outbound buy taps in the window.
  final int clicks;
}

/// One money total in the currency it was measured in.
///
/// The amount stays the server's own decimal text from the first read to the
/// final render. Orders settle in the buyer's currency, so a figure only
/// means anything beside the currency it was recorded in, and rounding it
/// through a `double` on the way to the screen would throw away the
/// precision `numeric(16, 2)` exists to keep.
class CuratorMoney {
  /// Creates one currency's total.
  const CuratorMoney({required this.currencyCode, required this.amount});

  /// Reads one `{ currency_code, amount }` row.
  ///
  /// The server casts every amount to text, and an amount that arrives as
  /// anything else is refused rather than carried across. A number has
  /// already been through a `double` by the time it is read here, so the cent
  /// `numeric(16, 2)` exists to keep is gone; stringifying it would put a
  /// figure on screen that looks exact and is not.
  factory CuratorMoney.fromRow(Map<String, Object?> row) => CuratorMoney(
    currencyCode: ContractValidation.nullableString(row, 'currency_code') ?? '',
    amount: ContractValidation.requiredNonEmptyString(row, 'amount'),
  );

  /// Reads a whole `[{ currency_code, amount }]` array.
  ///
  /// A missing or unreadable field reads as no figures at all rather than as
  /// a zero: before the first order arrives the two mean different things.
  static List<CuratorMoney> listFrom(Object? value) => switch (value) {
    final List<Object?> rows => List.unmodifiable(
      rows.whereType<Map<String, Object?>>().map(CuratorMoney.fromRow),
    ),
    _ => const <CuratorMoney>[],
  };

  /// Currency the amount was measured in.
  final String currencyCode;

  /// Amount, exactly as the server wrote it.
  final String amount;
}

/// One category ranked by the outbound clicks it drew.
class CuratorCategoryClicks {
  /// Creates a ranked category row.
  const CuratorCategoryClicks({
    required this.categoryId,
    required this.slug,
    required this.name,
    required this.clicks,
  });

  /// Reads one `top_categories` row.
  factory CuratorCategoryClicks.fromRow(Map<String, Object?> row) {
    return CuratorCategoryClicks(
      categoryId: row['category_id'] as String? ?? '',
      slug: row['slug'] as String? ?? '',
      name: row['name_ar'] as String? ?? '',
      clicks: (row['clicks'] as num?)?.toInt() ?? 0,
    );
  }

  /// Category identifier.
  final String categoryId;

  /// Public slug.
  final String slug;

  /// Category name, Arabic where the catalogue has it.
  final String name;

  /// Outbound clicks in the window.
  final int clicks;
}

/// What a curator's work earned over a trailing window.
///
/// Only [clicks] and [topCategories] are measured. Everything else is
/// modelled from the orders the provider has reported, and stays an estimate
/// until [settledCommission] carries a figure.
class CuratorPerformance {
  /// Creates a curator's performance.
  const CuratorPerformance({
    required this.windowDays,
    required this.clicks,
    required this.attributedOrders,
    required this.conversionRate,
    required this.attributedGmv,
    required this.estimatedCommission,
    required this.settledCommission,
    required this.topCategories,
  });

  /// Reads one `curator_performance` response.
  factory CuratorPerformance.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return CuratorPerformance(
      windowDays: (json['window_days'] as num?)?.toInt() ?? 30,
      clicks: (json['clicks'] as num?)?.toInt() ?? 0,
      attributedOrders: (json['attributed_orders'] as num?)?.toInt() ?? 0,
      conversionRate: ContractValidation.nullableNumber(
        json,
        'conversion_rate',
        minimum: 0,
      ),
      attributedGmv: CuratorMoney.listFrom(json['attributed_gmv']),
      estimatedCommission: CuratorMoney.listFrom(json['estimated_commission']),
      settledCommission: CuratorMoney.listFrom(json['settled_commission']),
      topCategories: switch (json['top_categories']) {
        final List<Object?> rows => List.unmodifiable(
          rows.whereType<Map<String, Object?>>().map(
            CuratorCategoryClicks.fromRow,
          ),
        ),
        _ => const <CuratorCategoryClicks>[],
      },
    );
  }

  /// Days the window covers.
  final int windowDays;

  /// Outbound clicks on the curator's products.
  final int clicks;

  /// Orders the provider's feed could be matched back to a click.
  final int attributedOrders;

  /// Attributed orders per click, or null when nothing was clicked.
  final double? conversionRate;

  /// Order value, one figure per currency.
  final List<CuratorMoney> attributedGmv;

  /// Commission the provider has estimated, one figure per currency.
  final List<CuratorMoney> estimatedCommission;

  /// Commission the provider has settled, one figure per currency.
  final List<CuratorMoney> settledCommission;

  /// Categories drawing the most clicks, strongest first.
  final List<CuratorCategoryClicks> topCategories;

  /// Whether the window recorded nothing at all.
  ///
  /// Unlike the engagement panel, which hides itself on this, the performance
  /// panel keeps rendering and says why it is empty: a bare zero would read
  /// as a measurement of failure rather than as an absence of data.
  bool get isEmpty =>
      clicks == 0 &&
      attributedOrders == 0 &&
      attributedGmv.isEmpty &&
      estimatedCommission.isEmpty &&
      settledCommission.isEmpty;

  /// Whether any order has been matched back to a click yet.
  bool get hasAttribution => attributedOrders > 0;
}

/// What one campaign earned over a trailing window.
class CampaignPerformance {
  /// Creates a campaign's performance.
  const CampaignPerformance({
    required this.days,
    required this.clicks,
    required this.attributedOrders,
    required this.conversionRate,
    required this.attributedGmv,
    required this.estimatedCommission,
    required this.settledCommission,
  });

  /// Reads one `campaign_performance` response.
  factory CampaignPerformance.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return CampaignPerformance(
      days: (json['days'] as num?)?.toInt() ?? 30,
      clicks: (json['clicks'] as num?)?.toInt() ?? 0,
      attributedOrders: (json['attributed_orders'] as num?)?.toInt() ?? 0,
      conversionRate: ContractValidation.nullableNumber(
        json,
        'conversion_rate',
        minimum: 0,
      ),
      attributedGmv: CuratorMoney.listFrom(json['attributed_gmv']),
      estimatedCommission: CuratorMoney.listFrom(json['estimated_commission']),
      settledCommission: CuratorMoney.listFrom(json['settled_commission']),
    );
  }

  /// Days the window covers.
  final int days;

  /// Outbound clicks carrying this campaign.
  final int clicks;

  /// Orders matched back to one of those clicks.
  final int attributedOrders;

  /// Attributed orders per click, or null when nothing was clicked.
  final double? conversionRate;

  /// Order value, one figure per currency.
  final List<CuratorMoney> attributedGmv;

  /// Commission the provider has estimated, one figure per currency.
  final List<CuratorMoney> estimatedCommission;

  /// Commission the provider has settled, one figure per currency.
  final List<CuratorMoney> settledCommission;

  /// Whether the window recorded nothing at all.
  bool get isEmpty =>
      clicks == 0 &&
      attributedOrders == 0 &&
      attributedGmv.isEmpty &&
      estimatedCommission.isEmpty &&
      settledCommission.isEmpty;
}
