import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/features/curator/data/curator_repository.dart';
import 'package:lookta/features/curator/domain/campaign_models.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/operations/data/ai_repository.dart';

/// The editorial workflow a curator owns, held in memory as wire rows.
///
/// Rows are stored the way PostgREST returns them and read back through the
/// same `fromRow` factories the live repository uses, so a journey exercises
/// the real parsing rather than hand-built domain objects that can drift from
/// the server's shape.
///
/// The three workflow functions are modelled including their refusals, because
/// a fake that always says yes proves nothing: `save_product_draft` and
/// `submit_product` re-check ownership, the expected revision, and every
/// submission blocker, and each refusal is raised with the SQLSTATE the real
/// function raises. The app's own [curatorFailureCode] then maps it, so the
/// failure handling under test is the shipped one.
class FakeCuratorRepository implements CuratorRepository {
  /// Creates an empty workspace owned by [ownerId].
  FakeCuratorRepository({
    this.ownerId = 'user-curator',
    this.languageCode = 'ar',
  });

  /// Signed-in curator these rows belong to.
  @override
  final String ownerId;

  /// Interface language template and tag labels are resolved in.
  @override
  final String languageCode;

  /// `products` rows.
  final List<Map<String, Object?>> products = <Map<String, Object?>>[];

  /// `product_media` rows.
  final List<Map<String, Object?>> media = <Map<String, Object?>>[];

  /// `product_variants` rows.
  final List<Map<String, Object?>> variants = <Map<String, Object?>>[];

  /// `product_specs` rows.
  final List<Map<String, Object?>> specs = <Map<String, Object?>>[];

  /// `templates` rows.
  final List<Map<String, Object?>> templates = <Map<String, Object?>>[];

  /// `template_fields` rows.
  final List<Map<String, Object?>> templateFields = <Map<String, Object?>>[];

  /// `tags` rows, the administrator-governed vocabulary.
  final List<Map<String, Object?>> tags = <Map<String, Object?>>[];

  /// `product_tags` assignments.
  final List<Map<String, Object?>> productTags = <Map<String, Object?>>[];

  /// `product_translations` rows.
  final List<Map<String, Object?>> translations = <Map<String, Object?>>[];

  /// `product_revisions` rows, one per save and per submission.
  final List<Map<String, Object?>> revisions = <Map<String, Object?>>[];

  /// Every workflow call that changed something, as `action:identifier`.
  final List<String> mutations = <String>[];

  var _nextId = 1;

  // --- Seeding ---------------------------------------------------------

  /// Adds the category's single active specification template.
  ///
  /// A category has at most one, which is why `create_product_draft` can adopt
  /// it without being told which, and why the editor reads by category.
  String addTemplate(String categoryId) {
    final id = _uuid();
    templates.add(<String, Object?>{
      'id': id,
      'category_id': categoryId,
      'is_active': true,
      'archived_at': null,
    });
    return id;
  }

  /// Adds one field to [templateId] and returns its identifier.
  String addTemplateField({
    required String templateId,
    required String fieldKey,
    required String label,
    String fieldType = 'text',
    List<String> options = const <String>[],
    bool isRequired = false,
    String? unit,
  }) {
    final id = _uuid();
    templateFields.add(<String, Object?>{
      'id': id,
      'template_id': templateId,
      'field_key': fieldKey,
      'default_label': label,
      'default_placeholder': null,
      'field_type': fieldType,
      'canonical_options': options,
      'unit': unit,
      'is_required': isRequired,
      'sort_order': templateFields.length,
      'template_field_translations': const <Map<String, Object?>>[],
    });
    return id;
  }

  /// Adds one tag of the governed vocabulary and returns its identifier.
  String addTag({required String slug, required String name}) {
    final id = _uuid();
    tags.add(<String, Object?>{
      'id': id,
      'slug': slug,
      'default_name': name,
      'translations': const <String, Object?>{},
    });
    return id;
  }

  /// Records an administrator returning [productId] with [note].
  ///
  /// This is `set_product_status`, not a curator action: the workflow only
  /// reaches `rejected` from a reviewer's seat, and the note is required for
  /// that transition. Modelled here so a journey can cover the repair.
  void rejectFromReview(String productId, String note) {
    final product = _productRow(productId);
    product['status'] = 'rejected';
    product['rejection_note'] = note;
    product['rejected_at'] = _now();
    _advance(product);
  }

  /// Records another device saving [productId] while an editor is open.
  ///
  /// The revision moves without this client knowing, which is exactly the race
  /// `expected_revision` exists to catch.
  void saveElsewhere(String productId, {required String titleAr}) {
    final product = _productRow(productId);
    product['title_ar'] = titleAr;
    _advance(product);
  }

  // --- Reads -----------------------------------------------------------

  @override
  Future<List<CuratorProduct>> fetchOwnedProducts() async {
    final owned = products.where((row) => row['owner_id'] == ownerId).toList()
      ..sort(
        (first, second) =>
            '${second['updated_at']}'.compareTo('${first['updated_at']}'),
      );
    return owned.map(CuratorProduct.fromRow).toList(growable: false);
  }

  @override
  Future<CuratorProduct> fetchProduct(String productId) async =>
      CuratorProduct.fromRow(_productRow(productId));

  @override
  Future<List<CuratorMedia>> fetchMedia(String productId) async {
    final rows = _mediaOf(productId)
      ..sort((first, second) {
        final hero = (second['is_hero']! as bool ? 1 : 0).compareTo(
          first['is_hero']! as bool ? 1 : 0,
        );
        return hero != 0
            ? hero
            : (first['sort_order']! as int).compareTo(
                second['sort_order']! as int,
              );
      });
    return rows.map(CuratorMedia.fromRow).toList(growable: false);
  }

  @override
  Future<List<CuratorVariant>> fetchVariants(String productId) async {
    final rows = _variantsOf(productId)
      ..sort(
        (first, second) => (first['sort_order']! as int).compareTo(
          second['sort_order']! as int,
        ),
      );
    return rows.map(CuratorVariant.fromRow).toList(growable: false);
  }

  @override
  Future<List<TemplateField>> fetchTemplateFields(String categoryId) async {
    final template = _activeTemplate(categoryId);
    if (template == null) {
      return const <TemplateField>[];
    }
    final rows =
        templateFields.where((row) => row['template_id'] == template).toList()
          ..sort(
            (first, second) => (first['sort_order']! as int).compareTo(
              second['sort_order']! as int,
            ),
          );
    return rows
        .map((row) => TemplateField.fromRow(row, languageCode: languageCode))
        .toList(growable: false);
  }

  @override
  Future<Map<String, Object?>> fetchSpecs(String productId) async {
    return <String, Object?>{
      for (final row in specs)
        if (row['product_id'] == productId)
          row['field_id']! as String: row['canonical_value'],
    };
  }

  /// `ali_product_snapshots.source_payload`, keyed by product.
  ///
  /// Empty by default, which is the honest default: a product imported while
  /// the Dropshipping grant was lapsed has no snapshot, and the editor has to
  /// open perfectly well without one.
  final Map<String, Object?> sourcePayloads = <String, Object?>{};

  @override
  Future<List<SourceProperty>> fetchSourceProperties(String productId) async =>
      sourcePropertiesFrom(sourcePayloads[productId]);

  /// What a re-read of the provider's options will answer, per product.
  ///
  /// Absent by default so a journey that never asks is unaffected, and the
  /// refusal is the honest default for a workspace with no provider grant.
  final Map<String, VariantRefresh> variantRefreshes =
      <String, VariantRefresh>{};

  @override
  Future<VariantRefresh> refreshVariants(String productId) async {
    final refresh = variantRefreshes[productId];
    if (refresh == null) {
      throw const AiException(
        'The Dropshipping grant is not connected. Reconnect it on '
        '/admin/settings and try again.',
      );
    }
    return refresh;
  }

  @override
  Future<Set<String>> fetchKnownSourceIds(
    Iterable<String> aliProductIds,
  ) async {
    final wanted = aliProductIds.toSet();
    return <String>{
      for (final row in products)
        if (row['ali_product_id'] case final String value
            when wanted.contains(value))
          value,
    };
  }

  @override
  Future<List<ProductTag>> fetchTags() async {
    final rows = tags.toList()
      ..sort(
        (first, second) => '${first['slug']}'.compareTo('${second['slug']}'),
      );
    return rows
        .map((row) => ProductTag.fromRow(row, languageCode: languageCode))
        .toList(growable: false);
  }

  @override
  Future<Set<String>> fetchProductTagIds(String productId) async => <String>{
    for (final row in productTags)
      if (row['product_id'] == productId) row['tag_id']! as String,
  };

  @override
  Future<Map<String, ProductTranslation>> fetchTranslations(
    String productId,
  ) async {
    return <String, ProductTranslation>{
      for (final row in translations)
        if (row['product_id'] == productId && row['language_code'] != 'ar')
          row['language_code']! as String: ProductTranslation.fromRow(row),
    };
  }

  @override
  Future<List<ProductRevision>> fetchRevisions(String productId) async {
    final rows =
        revisions.where((row) => row['product_id'] == productId).toList()..sort(
          (first, second) =>
              (second['revision']! as int).compareTo(first['revision']! as int),
        );
    return rows.map(ProductRevision.fromRow).toList(growable: false);
  }

  // --- Workflow --------------------------------------------------------

  @override
  Future<CuratorProduct> createDraft({
    required String slug,
    required String categoryId,
    required String titleAr,
    required String aliProductId,
    required String sourceUrl,
    required List<Uri> media,
    List<Object?> variants = const <Object?>[],
    Map<String, Object?> sourcePayload = const <String, Object?>{},
    num? priceAmount,
    String? priceCurrency,
    num? positiveFeedbackPercent,
    int? orders30d,
    num? marketplaceRating,
    int? marketplaceReviewCount,
  }) async {
    if (products.any((row) => row['ali_product_id'] == aliProductId)) {
      // `products_ali_product_id_key`: the catalogue holds one editorial
      // record per source product, whoever imported it.
      _refuse('23505', 'This product is already in the catalogue.');
    }
    final product = <String, Object?>{
      'id': _uuid(),
      'owner_id': ownerId,
      'slug': slug,
      'status': 'draft',
      'title_ar': titleAr,
      'description_ar': '',
      'editorial_reason_ar': '',
      'pros': const <String>[],
      'cons': const <String>[],
      'use_cases': const <String>[],
      'curator_rating': null,
      'editor_revision': 1,
      'ali_product_id': aliProductId,
      'source_url': sourceUrl,
      'category_id': categoryId,
      // Adopted from the category, exactly as the function does, so the editor
      // offers the fields the review will check.
      'template_id': _activeTemplate(categoryId),
      'rejection_note': null,
      'rejected_at': null,
      'snapshot_has_drift': false,
      'source_payload': sourcePayload.isEmpty ? null : sourcePayload,
      'price_amount': priceAmount,
      'price_currency': priceCurrency,
      'positive_feedback_percent': positiveFeedbackPercent,
      'orders_30d': orders30d,
      'avg_evaluation_rating': marketplaceRating,
      'evaluation_count': marketplaceReviewCount,
      'updated_at': _now(),
    };
    products.add(product);
    final productId = product['id']! as String;
    for (final (index, image) in media.indexed) {
      this.media.add(<String, Object?>{
        'id': _uuid(),
        'product_id': productId,
        'source_url': image.toString(),
        'storage_path': null,
        'sort_order': index,
        'is_hero': index == 0,
        'crop_metadata': const <String, Object?>{},
        'provenance': <String, Object?>{
          'origin': 'ali-ingest',
          'source_url': image.toString(),
        },
      });
    }
    for (final (index, option) in variants.indexed) {
      final source = option is Map<Object?, Object?>
          ? option.map((key, value) => MapEntry('$key', value))
          : const <String, Object?>{};
      this.variants.add(<String, Object?>{
        'id': _uuid(),
        'product_id': productId,
        'source_variant_id': source['source_variant_id'],
        'default_label': source['default_label'],
        'image_url': source['image_url'],
        'price_amount': source['price_amount'],
        'price_currency': source['price_currency'],
        'sort_order': source['sort_order'] ?? index,
        'is_available': source['is_available'] ?? true,
      });
    }
    _record('create', productId);
    _snapshot(product);
    return CuratorProduct.fromRow(product);
  }

  @override
  Future<CuratorProduct> saveDraft({
    required String productId,
    required int expectedRevision,
    required Map<String, Object?> patch,
  }) async {
    final product = _editable(productId, expectedRevision);
    // Reclassification. The template is resolved from the category the
    // product is moving *to*, which is what makes the specification structure
    // move with it: the removal below then drops every value belonging to the
    // template it is leaving. There is no `categories` table here, so the
    // server's refusal for a category that does not exist is the one part of
    // this the fake cannot model.
    final category = switch (patch['category_id']) {
      final String chosen when chosen.isNotEmpty => chosen,
      _ => product['category_id']! as String,
    };
    final template = _activeTemplate(category);
    // An editable draft always follows its category's current active template,
    // so a value belonging to a field the catalogue has archived is dropped
    // before the patch is even read.
    specs.removeWhere(
      (row) =>
          row['product_id'] == productId &&
          !templateFields.any(
            (field) =>
                field['id'] == row['field_id'] &&
                field['template_id'] == template,
          ),
    );
    _applySpecs(productId, template, patch);
    _applyTags(productId, patch);
    _applyTranslations(productId, patch);
    _applyMedia(productId, patch);
    _applyVariants(productId, patch);

    for (final key in const <String>[
      'title_ar',
      'description_ar',
      'editorial_reason_ar',
      'pros',
      'cons',
      'use_cases',
      'curator_rating',
    ]) {
      if (patch.containsKey(key)) {
        product[key] = key == 'title_ar' ? '${patch[key]}'.trim() : patch[key];
      }
    }
    product['category_id'] = category;
    product['template_id'] = template;
    // `rejection_note` and `rejected_at` deliberately survive the edit. See
    // migration 20260727210000: clearing them here left `status = 'rejected'`
    // with no note, which the check constraint refuses, so a returned product
    // could not be repaired at all.
    _record('save', productId);
    _advance(product);
    return CuratorProduct.fromRow(product);
  }

  @override
  Future<CuratorProduct> reclassifyProduct({
    required String productId,
    required int expectedRevision,
    required String categoryId,
  }) => saveDraft(
    productId: productId,
    expectedRevision: expectedRevision,
    patch: <String, Object?>{'category_id': categoryId},
  );

  @override
  Future<CuratorProduct> submitProduct({
    required String productId,
    required int expectedRevision,
  }) async {
    final product = _editable(
      productId,
      expectedRevision,
      missingCode: '42501',
      missingMessage: 'This product cannot be submitted by the current user.',
    );
    // Every blocker the editor pre-checks is re-checked here, which is what
    // makes the four of them impossible to override from a client.
    if ('${product['description_ar']}'.trim().isEmpty ||
        '${product['editorial_reason_ar']}'.trim().isEmpty) {
      _refuse('23514', 'Description and editorial rationale are required.');
    }
    if (!_mediaOf(productId).any((row) => row['is_hero'] == true)) {
      _refuse('23514', 'A hero image is required.');
    }
    final answered = specs
        .where((row) => row['product_id'] == productId)
        .map((row) => row['field_id'])
        .toSet();
    final unanswered = templateFields.any(
      (field) =>
          field['template_id'] == product['template_id'] &&
          field['is_required'] == true &&
          !answered.contains(field['id']),
    );
    if (unanswered) {
      _refuse('23514', 'Required product specifications are incomplete.');
    }
    product['status'] = 'pending';
    product['submitted_at'] = _now();
    product['rejected_at'] = null;
    // Cleared here and nowhere else: resubmission is the moment the
    // administrator's rejection stops applying.
    product['rejection_note'] = null;
    _record('submit', productId);
    _advance(product);
    return CuratorProduct.fromRow(product);
  }

  @override
  Future<void> deleteDraft(String productId) async {
    final product = products.where((row) => row['id'] == productId).firstOrNull;
    // Row-level security answers a forbidden delete by removing nothing rather
    // than by raising, so the repository has to read the deleted rows back.
    if (product == null ||
        product['owner_id'] != ownerId ||
        !ProductWorkflowStatus.fromWire(product['status']).isCuratorEditable) {
      throw const AppFailure(
        code: AppFailureCode.forbidden,
        message: 'Only your own draft or returned product can be deleted.',
      );
    }
    products.remove(product);
    media.removeWhere((row) => row['product_id'] == productId);
    variants.removeWhere((row) => row['product_id'] == productId);
    specs.removeWhere((row) => row['product_id'] == productId);
    _record('delete', productId);
  }

  // --- Reporting -------------------------------------------------------

  @override
  Future<CuratorReach> fetchOwnReach({int days = 30}) async =>
      CuratorReach.fromJson(<String, Object?>{
        'window_days': days,
        'views': 0,
        'saves': 0,
        'clicks': 0,
        'products': const <Object?>[],
      });

  @override
  Future<CuratorPerformance> fetchOwnPerformance({
    int days = 30,
    String? curatorId,
  }) async => CuratorPerformance.fromJson(<String, Object?>{
    'window_days': days,
    'clicks': 0,
    'attributed_orders': 0,
    'conversion_rate': null,
    'attributed_gmv': const <Object?>[],
    'estimated_commission': const <Object?>[],
    'settled_commission': const <Object?>[],
    'top_categories': const <Object?>[],
  });

  // --- Campaigns -------------------------------------------------------
  //
  // Campaign authoring is its own surface with its own journey still to
  // write. The reads answer emptily so a workspace that touches them renders;
  // the writes refuse loudly rather than pretending to have stored anything.

  @override
  Future<List<CuratorCampaign>> fetchCampaigns() async =>
      const <CuratorCampaign>[];

  @override
  Future<CuratorCampaign> fetchCampaign(String campaignId) =>
      throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<List<CuratorCampaignItem>> fetchCampaignItems(String campaignId) =>
      throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<CuratorCampaign> createCampaign({required String title}) =>
      throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<CuratorCampaign> updateCampaign({
    required String campaignId,
    required String title,
    required String description,
    DateTime? startsAt,
    DateTime? endsAt,
  }) => throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<void> addCampaignItem({
    required String campaignId,
    required String productId,
    required int sortOrder,
  }) => throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<void> removeCampaignItem({
    required String campaignId,
    required String productId,
  }) => throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<CuratorCampaign> setCampaignStatus({
    required String campaignId,
    required CampaignStatus status,
  }) => throw UnimplementedError('No journey covers campaign authoring yet.');

  @override
  Future<CampaignPerformance> fetchCampaignPerformance(
    String campaignId, {
    int days = 30,
  }) => throw UnimplementedError('No journey covers campaign authoring yet.');

  // --- Patch handling --------------------------------------------------

  void _applySpecs(
    String productId,
    String? template,
    Map<String, Object?> patch,
  ) {
    if (!patch.containsKey('specs')) {
      return;
    }
    final items = patch['specs'];
    if (items is! List<Object?>) {
      _refuse('22023', 'Specifications must be an array.');
    }
    for (final item in items.whereType<Map<String, Object?>>()) {
      final field = templateFields
          .where(
            (row) =>
                row['id'] == item['field_id'] && row['template_id'] == template,
          )
          .firstOrNull;
      // A specification reaches the public catalogue and its filters, so a
      // value of the wrong shape is refused rather than stored and rendered
      // wrongly.
      if (field == null || !_matchesFieldType(field, item['value'])) {
        _refuse('22023', 'A specification does not match its template field.');
      }
    }
    specs.removeWhere((row) => row['product_id'] == productId);
    for (final item in items.whereType<Map<String, Object?>>()) {
      specs.add(<String, Object?>{
        'product_id': productId,
        'field_id': item['field_id'],
        'canonical_value': item['value'],
      });
    }
  }

  bool _matchesFieldType(Map<String, Object?> field, Object? value) {
    final options = (field['canonical_options'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toSet();
    return switch (field['field_type']) {
      'number' => value is num,
      'boolean' => value is bool,
      'single_select' => value is String && options.contains(value),
      'multi_select' => value is List<Object?> && value.every(options.contains),
      _ => value is String,
    };
  }

  void _applyTags(String productId, Map<String, Object?> patch) {
    if (!patch.containsKey('tags')) {
      return;
    }
    final chosen = patch['tags'];
    if (chosen is! List<Object?> || chosen.length > 12) {
      _refuse('22023', 'Tags must be an array containing at most 12 items.');
    }
    final known = tags.map((row) => row['id']).toSet();
    if (chosen.any((id) => !known.contains(id))) {
      // The vocabulary stays administrator-governed: a curator chooses from
      // `tags` and cannot invent one from the editor.
      _refuse('22023', 'A tag does not exist.');
    }
    productTags.removeWhere((row) => row['product_id'] == productId);
    for (final id in chosen) {
      productTags.add(<String, Object?>{'product_id': productId, 'tag_id': id});
    }
  }

  void _applyTranslations(String productId, Map<String, Object?> patch) {
    if (!patch.containsKey('translations')) {
      return;
    }
    final items = patch['translations'];
    if (items is! List<Object?> || items.length > 8) {
      _refuse(
        '22023',
        'Translations must be an array containing at most 8 items.',
      );
    }
    final rows = items.whereType<Map<String, Object?>>().toList();
    final invalid = rows.any(
      (row) =>
          row['language_code'] is! String ||
          // Arabic lives in the product's own columns; a stored `ar` row would
          // shadow them in every public read model.
          row['language_code'] == 'ar' ||
          '${row['title'] ?? ''}'.trim().isEmpty,
    );
    if (invalid) {
      _refuse(
        '22023',
        'Each translation needs a language other than Arabic and a title.',
      );
    }
    translations.removeWhere(
      (row) => row['product_id'] == productId && row['language_code'] != 'ar',
    );
    for (final row in rows) {
      translations.add(<String, Object?>{'product_id': productId, ...row});
    }
  }

  void _applyMedia(String productId, Map<String, Object?> patch) {
    if (!patch.containsKey('media')) {
      return;
    }
    final items = patch['media'];
    if (items is! List<Object?> || items.length > 24) {
      _refuse('22023', 'Media must be an array containing at most 24 items.');
    }
    final rows = items.whereType<Map<String, Object?>>().toList();
    // The single-hero index allows zero heroes, but a draft with none can
    // never be submitted, so the gap is refused where the curator can still
    // see which image they meant.
    if (rows.isNotEmpty &&
        rows.where((row) => row['is_hero'] == true).length != 1) {
      _refuse('23514', 'Exactly one image must be the hero image.');
    }
    final owned = _mediaOf(productId).map((row) => row['id']).toSet();
    if (rows.any((row) => row['id'] != null && !owned.contains(row['id']))) {
      _refuse('22023', 'An image does not belong to this product.');
    }
    if (rows.any((row) => !_isBoundedCrop(row['crop']))) {
      _refuse('22023', 'A crop must be fractions of the image within bounds.');
    }
    final kept = rows.map((row) => row['id']).whereType<String>().toSet();
    media.removeWhere(
      (row) => row['product_id'] == productId && !kept.contains(row['id']),
    );
    for (final row in rows) {
      final existing = media
          .where((stored) => stored['id'] == row['id'])
          .firstOrNull;
      if (existing == null) {
        media.add(<String, Object?>{
          'id': _uuid(),
          'product_id': productId,
          'source_url': row['source_url'],
          'storage_path': null,
          'sort_order': row['sort_order'],
          'is_hero': row['is_hero'],
          // The editor sends the framing as `crop`; the column it lands in is
          // `crop_metadata`, and reading it back is how the gallery shows the
          // framing the catalogue will publish.
          'crop_metadata': row['crop'],
          'provenance': <String, Object?>{
            'origin': 'curator',
            'source_url': row['source_url'],
          },
        });
      } else {
        existing['sort_order'] = row['sort_order'];
        existing['is_hero'] = row['is_hero'];
        existing['crop_metadata'] = row['crop'];
      }
    }
  }

  bool _isBoundedCrop(Object? crop) {
    if (crop == null) {
      return true;
    }
    if (crop is! Map<String, Object?>) {
      return false;
    }
    if (crop.isEmpty) {
      return true;
    }
    final rectangle = <String, num>{};
    for (final key in const <String>['x', 'y', 'width', 'height']) {
      final value = crop[key];
      if (value is! num) {
        return false;
      }
      rectangle[key] = value;
    }
    return rectangle['width']! > 0 &&
        rectangle['height']! > 0 &&
        rectangle['x']! >= 0 &&
        rectangle['y']! >= 0 &&
        rectangle['x']! + rectangle['width']! <= 1 &&
        rectangle['y']! + rectangle['height']! <= 1;
  }

  void _applyVariants(String productId, Map<String, Object?> patch) {
    if (!patch.containsKey('variants')) {
      return;
    }
    final listed = patch['variants'];
    if (listed is! List<Object?> || listed.length > 100) {
      _refuse('22023', 'Variants must be an array of at most 100 items.');
    }
    final owned = _variantsOf(productId).map((row) => row['id']).toSet();
    if (listed.any((id) => !owned.contains(id))) {
      _refuse('22023', 'A variant does not belong to this product.');
    }
    // Position is the order, so the same variant listed twice has no single
    // answer.
    if (listed.toSet().length != listed.length) {
      _refuse('22023', 'A variant is listed more than once.');
    }
    variants.removeWhere(
      (row) => row['product_id'] == productId && !listed.contains(row['id']),
    );
    for (final (index, id) in listed.indexed) {
      _variantsOf(productId)
          .where((row) => row['id'] == id)
          .forEach((row) => row['sort_order'] = index);
    }
  }

  // --- Server rules ----------------------------------------------------

  /// The row [productId] names, refusing the way the workflow functions do.
  ///
  /// `private.can_edit_product` is the authority on who may write: its owner,
  /// and only while the product is a draft or has been returned.
  Map<String, Object?> _editable(
    String productId,
    int expectedRevision, {
    String missingCode = 'P0002',
    String missingMessage = 'Product not found.',
  }) {
    final product = products.where((row) => row['id'] == productId).firstOrNull;
    if (product == null) {
      _refuse(missingCode, missingMessage);
    }
    if (product['owner_id'] != ownerId ||
        !ProductWorkflowStatus.fromWire(product['status']).isCuratorEditable) {
      _refuse('42501', 'This product is not editable by the current user.');
    }
    if (product['editor_revision'] != expectedRevision) {
      _refuse('40001', 'The product changed on another device.');
    }
    return product;
  }

  /// Raises the failure the repository would have built from [sqlState].
  ///
  /// The mapping is the app's own, so a journey proves the shipped
  /// classification rather than a category the fake chose for it.
  Never _refuse(String sqlState, String message) => throw AppFailure(
    code: curatorFailureCode(sqlState),
    message: message,
    retryable: sqlState == '40001',
  );

  void _advance(Map<String, Object?> product) {
    product['editor_revision'] = (product['editor_revision']! as int) + 1;
    product['updated_at'] = _now();
    _snapshot(product);
  }

  void _snapshot(Map<String, Object?> product) {
    revisions.add(<String, Object?>{
      'product_id': product['id'],
      'revision': product['editor_revision'],
      'created_at': _now(),
      'snapshot': Map<String, Object?>.from(product),
    });
  }

  void _record(String action, String productId) =>
      mutations.add('$action:$productId');

  Map<String, Object?> _productRow(String productId) {
    final product = products.where((row) => row['id'] == productId).firstOrNull;
    if (product == null) {
      _refuse('PGRST116', 'Product not found.');
    }
    return product;
  }

  List<Map<String, Object?>> _mediaOf(String productId) =>
      media.where((row) => row['product_id'] == productId).toList();

  List<Map<String, Object?>> _variantsOf(String productId) =>
      variants.where((row) => row['product_id'] == productId).toList();

  String? _activeTemplate(String categoryId) =>
      templates
              .where(
                (row) =>
                    row['category_id'] == categoryId &&
                    row['is_active'] == true &&
                    row['archived_at'] == null,
              )
              .firstOrNull?['id']
          as String?;

  String _now() => DateTime.now().toUtc().toIso8601String();

  String _uuid() {
    final tail = (_nextId++).toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$tail';
  }
}
