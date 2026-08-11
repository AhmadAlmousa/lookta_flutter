import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/core/transport/media_health_contract.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/domain/catalog_governance_models.dart';
import 'package:lookta/features/admin/domain/drift_models.dart';
import 'package:lookta/features/admin/domain/earnings_models.dart';
import 'package:lookta/features/admin/domain/homepage_layout_models.dart';
import 'package:lookta/features/admin/domain/job_run.dart';
import 'package:lookta/features/admin/domain/operations_models.dart';
import 'package:lookta/features/admin/domain/product_analytics.dart';
import 'package:lookta/features/admin/domain/report_subscription.dart';
import 'package:lookta/features/admin/domain/shop_analytics.dart';
import 'package:lookta/features/admin/domain/system_health.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/operations/domain/promotion_calendar.dart';

/// The catalogue an administrator governs, held in memory as wire rows.
///
/// Rows are read back through the same `fromRow` factories the live
/// repository uses, so the journeys exercise the real parsing rather than
/// hand-built domain objects that can drift from the server's shape.
class FakeAdminRepository implements AdminRepository {
  /// Creates a fake seeded with one pending submission to review.
  FakeAdminRepository() {
    addProduct(id: _uuid(1), title: 'Pending lamp', status: 'pending');
    addProduct(id: _uuid(2), title: 'Approved kettle', status: 'approved');
  }

  /// Identifier the administrator acts as.
  @override
  final String actorId = 'user-admin';

  /// `products` rows.
  final List<Map<String, Object?>> products = <Map<String, Object?>>[];

  /// `categories` rows.
  final List<Map<String, Object?>> categories = <Map<String, Object?>>[];

  /// `tags` rows.
  final List<Map<String, Object?>> tags = <Map<String, Object?>>[];

  /// `product_templates` rows.
  final List<Map<String, Object?>> templates = <Map<String, Object?>>[];

  /// `template_fields` rows.
  final List<Map<String, Object?>> templateFields = <Map<String, Object?>>[];

  /// `collections` rows.
  final List<Map<String, Object?>> collections = <Map<String, Object?>>[];

  /// `homepage_sections` rows.
  final List<Map<String, Object?>> homepageSections = <Map<String, Object?>>[];

  /// Blocks of the draft layout an administrator is editing.
  final List<HomepageDraftBlock> homepageDraft = <HomepageDraftBlock>[];

  /// Blocks of the layout shoppers currently see.
  final List<HomepageDraftBlock> publishedHomepage = <HomepageDraftBlock>[];

  /// `source_categories` rows.
  final List<Map<String, Object?>> sourceCategories = <Map<String, Object?>>[];

  /// `profiles` rows.
  final List<Map<String, Object?>> users = <Map<String, Object?>>[];

  /// `notification_campaigns` rows.
  final List<Map<String, Object?>> broadcasts = <Map<String, Object?>>[];

  /// `audit_events` rows, newest first.
  final List<Map<String, Object?>> auditEvents = <Map<String, Object?>>[];

  /// Every mutation this run performed, as `action:identifier`.
  final List<String> mutations = <String>[];

  /// Product identifiers whose next mutation must fail.
  ///
  /// Used to prove a bulk action reports each product's own outcome instead
  /// of abandoning the batch at the first refusal.
  final Set<String> refuse = <String>{};

  /// Adds one product row in the shape PostgREST returns.
  void addProduct({
    required String id,
    required String title,
    required String status,
    String ownerName = 'Nadia',
    String categoryName = 'Home',
  }) {
    products.add(<String, Object?>{
      'id': id,
      'slug': title.toLowerCase().replaceAll(' ', '-'),
      'status': status,
      'title_ar': title,
      'owner_id': 'user-curator',
      'profiles': <String, Object?>{'display_name': ownerName},
      'categories': <String, Object?>{'default_name': categoryName},
      'curator_rating': 4.5,
      'price_amount': 129.0,
      'price_currency': 'SAR',
      'is_discovery_pinned': false,
      'snapshot_has_drift': false,
      'submitted_at': DateTime.now().toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
      'description_ar': 'A description.',
      'editorial_reason_ar': 'It is genuinely good.',
      'pros': <String>['Bright'],
      'cons': <String>['Heavy'],
      'use_cases': <String>['Desk'],
      'ali_product_id': '1005001',
      'source_url': 'https://www.aliexpress.com/item/1005001.html',
      'editor_revision': 1,
    });
  }

  @override
  Future<AdminOverview> fetchOverview() async {
    return AdminOverview.fromJson(<String, Object?>{
      'product_status_counts': <String, Object?>{
        for (final row in products)
          row['status']! as String: products
              .where((other) => other['status'] == row['status'])
              .length,
      },
      'active_role_counts': <String, Object?>{
        'shopper': 3,
        'curator': 1,
        'administrator': 1,
      },
      'disabled_account_count': 0,
      'category_count': categories.length,
      'tag_count': tags.length,
      'active_template_count': templates.length,
      'category_without_template_count': 0,
      'collection_count': collections.length,
      'active_homepage_section_count': homepageSections.length,
      'unmapped_source_category_count': 0,
      'unacknowledged_alert_count': 0,
      'drifted_product_count': 0,
      'queued_broadcast_count': 0,
      'approved_without_hero_count': 0,
      'failed_job_count': 0,
      'oldest_pending_at': null,
    });
  }

  @override
  Future<List<AdminProduct>> fetchProducts({
    ProductWorkflowStatus? status,
  }) async {
    return products
        .where((row) => status == null || row['status'] == status.wireName)
        .map(AdminProduct.fromRow)
        .toList(growable: false);
  }

  @override
  Future<List<AdminProduct>> fetchReviewQueue() =>
      fetchProducts(status: ProductWorkflowStatus.pending);

  @override
  Future<AdminProduct> fetchProduct(String productId) async =>
      AdminProduct.fromRow(_product(productId));

  @override
  Future<AdminProductDetail> fetchProductDetail(String productId) async =>
      AdminProductDetail.fromRow(_product(productId));

  @override
  Future<List<ReviewedSpec>> fetchSpecs(String productId) async {
    return const <ReviewedSpec>[];
  }

  /// One hero reference, deliberately without a source address.
  ///
  /// A real URL would start the shared image cache, whose ten-second
  /// housekeeping timer outlives the test and fails it. The gallery's hero
  /// rule is what the review journey is checking, not image decoding.
  @override
  Future<List<CuratorMedia>> fetchMedia(String productId) async {
    return <CuratorMedia>[
      CuratorMedia.fromRow(<String, Object?>{
        'id': _uuid(90),
        'is_hero': true,
        'sort_order': 0,
        'source_url': null,
        'crop_metadata': null,
      }),
    ];
  }

  @override
  Future<AdminProduct> reviewProduct({
    required String productId,
    required bool approve,
    String? rejectionNote,
  }) async {
    _record('review', productId);
    _product(productId)['status'] = approve ? 'approved' : 'rejected';
    return fetchProduct(productId);
  }

  @override
  Future<AdminProduct> setPublication({
    required String productId,
    required ProductWorkflowStatus status,
    String? note,
  }) async {
    _record('publication', productId);
    _product(productId)['status'] = status.wireName;
    return fetchProduct(productId);
  }

  @override
  Future<AdminProduct> overrideRating({
    required String productId,
    required double? rating,
    required String rationale,
  }) async {
    _record('rating', productId);
    _product(productId)['admin_rating_override'] = rating;
    return fetchProduct(productId);
  }

  @override
  Future<void> setPinned({
    required String productId,
    required bool pinned,
  }) async {
    _record('pin', productId);
    _product(productId)['is_discovery_pinned'] = pinned;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _record('delete', productId);
    products.removeWhere((row) => row['id'] == productId);
  }

  @override
  Future<List<BulkOutcome>> applyBulk(
    List<AdminProduct> products,
    Future<void> Function(AdminProduct product) action,
  ) async {
    final outcomes = <BulkOutcome>[];
    for (final product in products) {
      try {
        await action(product);
        outcomes.add(
          BulkOutcome(
            productId: product.id,
            title: product.titleAr,
            succeeded: true,
          ),
        );
      } on AppFailure catch (failure) {
        outcomes.add(
          BulkOutcome(
            productId: product.id,
            title: product.titleAr,
            succeeded: false,
            reason: failure.message,
          ),
        );
      }
    }
    return outcomes;
  }

  @override
  Future<List<TranslationCandidate>> fetchTranslationCandidates() async {
    return products
        .map(TranslationCandidate.fromRow)
        .where((candidate) => candidate.needsEnglish || candidate.needsArabic)
        .toList(growable: false);
  }

  @override
  Future<void> saveProductDraft({
    required String productId,
    required int expectedRevision,
    required Map<String, Object?> patch,
  }) async {
    _record('product.save', productId);
    final product = _product(productId);
    if (product['editor_revision'] != expectedRevision) {
      throw const AppFailure(
        code: AppFailureCode.conflict,
        message: 'The product changed on another device.',
      );
    }
    // Only the keys a patch actually carries, the same way the RPC leaves an
    // absent column alone. `translations` lands where the read joins it from.
    for (final entry in patch.entries) {
      product[entry.key == 'translations'
              ? 'product_translations'
              : entry.key] =
          entry.value;
    }
    product['editor_revision'] = expectedRevision + 1;
  }

  @override
  Future<List<CatalogCategory>> fetchCategories() async =>
      categories.map(CatalogCategory.fromRow).toList(growable: false);

  @override
  Future<String> createCategory({
    required String name,
    required String slug,
    String? parentId,
    String? emoji,
    int sortOrder = 0,
  }) async {
    _record('category.create', slug);
    final id = _uuid(categories.length + 100);
    categories.add(<String, Object?>{
      'id': id,
      'slug': slug,
      'default_name': name,
      'parent_id': parentId,
      'emoji': emoji,
      'sort_order': sortOrder,
      'is_visible': true,
    });
    return id;
  }

  @override
  Future<void> updateCategory(
    String categoryId,
    Map<String, Object?> patch,
  ) async {
    _record('category.update', categoryId);
    _row(categories, categoryId)?.addAll(patch);
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    _record('category.delete', categoryId);
    categories.removeWhere((row) => row['id'] == categoryId);
  }

  @override
  Future<List<BlockTargetOption>> fetchBlockTargets(BlockSource source) async {
    _record('homepage.targets', source.name);
    // Only the sources this harness seeds rows for. A picker with nothing to
    // choose is the honest answer for the rest, and matches what an
    // unconfigured build shows.
    final rows = switch (source) {
      BlockSource.category => categories,
      BlockSource.collection => collections,
      BlockSource.tag => tags,
      BlockSource.product => products,
      _ => const <Map<String, Object?>>[],
    };
    return rows
        .map((row) => BlockTargetOption.fromRow(source, row))
        .toList(growable: false);
  }

  @override
  Future<List<HomepageRevision>> fetchHomepageRevisions({
    String? countryCode,
  }) async {
    _record('homepage.revisions', countryCode ?? 'default');
    return const <HomepageRevision>[];
  }

  @override
  Future<List<HomepageDraftBlock>> fetchHomepageDraft({
    String? countryCode,
  }) async {
    _record('homepage.draft.read', countryCode ?? 'default');
    return List<HomepageDraftBlock>.unmodifiable(homepageDraft);
  }

  @override
  Future<void> saveHomepageDraft(
    List<HomepageDraftBlock> blocks, {
    String? countryCode,
  }) async {
    _record('homepage.draft.save', '${blocks.length}');
    homepageDraft
      ..clear()
      ..addAll(blocks);
  }

  @override
  Future<LayoutChangeSummary> publishHomepageLayout({
    String? countryCode,
    String? label,
  }) async {
    _record('homepage.publish', countryCode ?? 'default');
    final summary = LayoutChangeSummary(
      added: homepageDraft.length - publishedHomepage.length,
      removed: 0,
      unchanged: publishedHomepage.length,
    );
    publishedHomepage
      ..clear()
      ..addAll(homepageDraft);
    return summary;
  }

  @override
  Future<void> restoreHomepageLayout(String layoutId) async {
    _record('homepage.restore', layoutId);
    homepageDraft
      ..clear()
      ..addAll(publishedHomepage);
  }

  @override
  Future<CategoryDependents> fetchCategoryDependents(String categoryId) async {
    _record('category.dependents', categoryId);
    // Only the subcategories are modelled here, because they are the only
    // dependency this harness's seeded rows can actually express. A journey
    // needing a blocked delete for another reason should seed that count.
    return CategoryDependents(
      products: 0,
      templates: 0,
      subcategories: categories
          .where((row) => row['parent_id'] == categoryId)
          .length,
      homepageSections: 0,
    );
  }

  @override
  Future<void> saveCategoryTranslation(String categoryId, String? name) async {
    _record('category.translation', categoryId);
    final row = _row(categories, categoryId);
    if (row == null) return;
    final trimmed = name?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      row.remove('category_translations');
      return;
    }
    row['category_translations'] = <Object?>[
      <String, Object?>{'language_code': 'en', 'name': trimmed},
    ];
  }

  @override
  Future<void> reorderCategories(Map<String, int> sortOrders) async {
    _record('category.reorder', '${sortOrders.length}');
    for (final entry in sortOrders.entries) {
      _row(categories, entry.key)?['sort_order'] = entry.value;
    }
  }

  @override
  Future<List<CatalogTag>> fetchTags() async =>
      tags.map(CatalogTag.fromRow).toList(growable: false);

  @override
  Future<void> createTag({
    required String name,
    required String slug,
    Map<String, String> translations = const <String, String>{},
  }) async {
    _record('tag.create', slug);
    tags.add(<String, Object?>{
      'id': _uuid(tags.length + 200),
      'slug': slug,
      'default_name': name,
      'translations': translations,
    });
  }

  @override
  Future<void> updateTag(String tagId, Map<String, Object?> patch) async {
    _record('tag.update', tagId);
    _row(tags, tagId)?.addAll(patch);
  }

  @override
  Future<void> deleteTag(String tagId) async {
    _record('tag.delete', tagId);
    tags.removeWhere((row) => row['id'] == tagId);
  }

  @override
  Future<List<CatalogTemplate>> fetchTemplates() async =>
      templates.map(CatalogTemplate.fromRow).toList(growable: false);

  @override
  Future<void> createTemplate({
    required String categoryId,
    required String name,
  }) async {
    _record('template.create', name);
    templates.add(<String, Object?>{
      'id': _uuid(templates.length + 300),
      'category_id': categoryId,
      'categories': <String, Object?>{'default_name': 'Home'},
      'default_name': name,
      'version': 1,
      'is_active': false,
    });
  }

  @override
  Future<void> activateTemplate({
    required String templateId,
    required String categoryId,
  }) async {
    _record('template.activate', templateId);
    for (final row in templates) {
      if (row['category_id'] == categoryId) {
        row['is_active'] = row['id'] == templateId;
      }
    }
  }

  @override
  Future<void> archiveTemplate(String templateId) async {
    _record('template.archive', templateId);
    _row(templates, templateId)
      ?..['is_active'] = false
      ..['archived_at'] = DateTime.now().toUtc().toIso8601String();
  }

  @override
  Future<void> deleteTemplate(String templateId) async {
    _record('template.delete', templateId);
    templates.removeWhere((row) => row['id'] == templateId);
  }

  @override
  Future<List<CatalogTemplateField>> fetchTemplateFields(
    String templateId,
  ) async {
    return templateFields
        .where((row) => row['template_id'] == templateId)
        .map(CatalogTemplateField.fromRow)
        .toList(growable: false);
  }

  @override
  Future<String> saveTemplateField({
    String? fieldId,
    required String templateId,
    required Map<String, Object?> patch,
  }) async {
    _record('template_field.save', '${patch['field_key']}');
    final existing = fieldId == null ? null : _row(templateFields, fieldId);
    if (existing != null) {
      existing.addAll(patch);
      return fieldId!;
    }
    final id = fieldId ?? _uuid(templateFields.length + 400);
    templateFields.add(<String, Object?>{
      'id': id,
      'template_id': templateId,
      ...patch,
    });
    return id;
  }

  @override
  Future<void> saveTemplateFieldTranslation(
    String fieldId, {
    required String? label,
    String? placeholder,
  }) async {
    _record('template_field.translation', fieldId);
    final row = _row(templateFields, fieldId);
    if (row == null) return;
    final trimmedLabel = label?.trim();
    if (trimmedLabel == null || trimmedLabel.isEmpty) {
      row.remove('template_field_translations');
      return;
    }
    final trimmedPlaceholder = placeholder?.trim();
    row['template_field_translations'] = <Object?>[
      <String, Object?>{
        'language_code': 'en',
        'label': trimmedLabel,
        'placeholder': trimmedPlaceholder == null || trimmedPlaceholder.isEmpty
            ? null
            : trimmedPlaceholder,
      },
    ];
  }

  @override
  Future<void> reorderTemplateFields(Map<String, int> sortOrders) async {
    _record('template_field.reorder', '${sortOrders.length}');
    for (final entry in sortOrders.entries) {
      _row(templateFields, entry.key)?['sort_order'] = entry.value;
    }
  }

  @override
  Future<void> deleteTemplateField(String fieldId) async {
    _record('template_field.delete', fieldId);
    templateFields.removeWhere((row) => row['id'] == fieldId);
  }

  @override
  Future<List<CatalogCollection>> fetchCollections() async =>
      collections.map(CatalogCollection.fromRow).toList(growable: false);

  @override
  Future<void> createCollection({
    required String title,
    required String slug,
  }) async {
    _record('collection.create', slug);
    collections.add(<String, Object?>{
      'id': _uuid(collections.length + 500),
      'slug': slug,
      'default_title': title,
      'default_description': '',
      'is_active': false,
    });
  }

  @override
  Future<void> updateCollection(
    String collectionId,
    Map<String, Object?> patch,
  ) async {
    _record('collection.update', collectionId);
    _row(collections, collectionId)?.addAll(patch);
  }

  @override
  Future<void> deleteCollection(String collectionId) async {
    _record('collection.delete', collectionId);
    collections.removeWhere((row) => row['id'] == collectionId);
  }

  @override
  Future<List<CollectionMember>> fetchCollectionMembers(
    String collectionId,
  ) async {
    return const <CollectionMember>[];
  }

  @override
  Future<void> addCollectionMember({
    required String collectionId,
    required String productId,
    required int sortOrder,
  }) async {
    _record('collection.add_member', productId);
  }

  @override
  Future<void> removeCollectionMember({
    required String collectionId,
    required String productId,
  }) async {
    _record('collection.remove_member', productId);
  }

  @override
  Future<List<AdminProduct>> searchApprovedProducts(String query) async {
    return products
        .where(
          (row) =>
              row['status'] == 'approved' &&
              (row['title_ar']! as String).toLowerCase().contains(
                query.toLowerCase(),
              ),
        )
        .map(AdminProduct.fromRow)
        .toList(growable: false);
  }

  @override
  Future<List<HomepageSection>> fetchHomepageSections() async =>
      homepageSections.map(HomepageSection.fromRow).toList(growable: false);

  @override
  Future<void> createHomepageSection(Map<String, Object?> values) async {
    _record('homepage.create', '${values['section_type']}');
    homepageSections.add(<String, Object?>{
      'id': _uuid(homepageSections.length + 600),
      ...values,
    });
  }

  @override
  Future<void> updateHomepageSection(
    String sectionId,
    Map<String, Object?> patch,
  ) async {
    _record('homepage.update', sectionId);
    _row(homepageSections, sectionId)?.addAll(patch);
  }

  @override
  Future<void> deleteHomepageSection(String sectionId) async {
    _record('homepage.delete', sectionId);
    homepageSections.removeWhere((row) => row['id'] == sectionId);
  }

  @override
  Future<List<SourceCategoryMapping>> fetchSourceCategories() async =>
      sourceCategories
          .map(SourceCategoryMapping.fromRow)
          .toList(growable: false);

  @override
  Future<void> mapSourceCategory({
    required int id,
    required String? categoryId,
  }) async {
    _record('source_category.map', '$id');
    sourceCategories
            .where((row) => row['id'] == id)
            .firstOrNull?['category_id'] =
        categoryId;
  }

  @override
  Future<MediaHealthScan> scanMedia({int offset = 0, int limit = 20}) async {
    return MediaHealthScan.fromJson(<String, Object?>{
      'page': <String, Object?>{
        'offset': offset,
        'limit': limit,
        'has_more': false,
      },
      'summary': <String, Object?>{
        'checked': 0,
        'healthy': 0,
        'missing': 0,
        'needs_review': 0,
      },
      'items': const <Object?>[],
    });
  }

  @override
  Future<MediaHealthCleanup> cleanUpMedia(List<String> mediaIds) async {
    _record('media.cleanup', '${mediaIds.length}');
    return MediaHealthCleanup.fromJson(<String, Object?>{
      'requested': mediaIds.length,
      'recovered': mediaIds.length,
      'removed': 0,
      'product_ids': const <Object?>[],
      'unpublished_product_ids': const <Object?>[],
    });
  }

  @override
  Future<List<AdminUser>> fetchUsers() async =>
      users.map(AdminUser.fromRow).toList(growable: false);

  @override
  Future<void> administerUser({
    required String userId,
    required String action,
    Map<String, Object?> values = const <String, Object?>{},
  }) async {
    if (userId == actorId && (action == 'set_role' || action == 'set_active')) {
      throw const AppFailure(
        code: AppFailureCode.forbidden,
        message: 'An administrator cannot change their own authorization.',
      );
    }
    _record('user.$action', userId);
    _row(users, userId)?.addAll(values);
  }

  @override
  Future<String?> generateRecoveryLink(String userId) async {
    _record('user.recovery_link', userId);
    return 'https://lookta.test/reset-password';
  }

  @override
  Future<List<Broadcast>> fetchBroadcasts() async =>
      broadcasts.map(Broadcast.fromRow).toList(growable: false);

  @override
  Future<void> queueBroadcast({
    required String title,
    required String body,
    required BroadcastAudience audience,
    required BroadcastDelivery delivery,
    String? internalPath,
  }) async {
    _record('broadcast.queue', title);
    broadcasts.insert(0, <String, Object?>{
      'id': _uuid(broadcasts.length + 700),
      'title': title,
      'body': body,
      'internal_path': internalPath,
      'audience': audience.wireName,
      'delivery': delivery.wireName,
      'status': 'queued',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<InterfaceSettings> fetchSettings() async {
    return InterfaceSettings.fromRow(<String, Object?>{
      'supported_languages': <String>['ar', 'en'],
      'default_language': 'ar',
      'default_theme': 'system',
      'saved_search_default_digest_hours': 24,
    });
  }

  @override
  Future<void> saveSettings(InterfaceSettings settings) async {
    _record('settings.save', settings.defaultLanguage);
  }

  /// `provider_grant_status` rows, unconnected until a journey connects one.
  final List<Map<String, Object?>> providerGrants = <Map<String, Object?>>[
    <String, Object?>{
      'provider_kind': 'aliexpress_ds',
      'provider_name': 'AliExpress Dropshipping',
      'credential_kind': 'oauth',
      'is_connected': false,
    },
    <String, Object?>{
      'provider_kind': 'ai_text',
      'provider_name': 'AI text',
      'credential_kind': 'api_key',
      'is_connected': false,
    },
  ];

  @override
  Future<List<ProviderGrant>> fetchProviderGrants() async {
    return providerGrants.map(ProviderGrant.fromRow).toList(growable: false);
  }

  @override
  Future<String?> providerAuthorizationUrl() async {
    _record('provider.authorization_url', '');
    return 'https://api-sg.aliexpress.com/oauth/authorize?client_id=test';
  }

  @override
  Future<String?> connectProviderGrant(String code) async {
    _record('provider.connect', code);
    providerGrants[0] = <String, Object?>{
      ...providerGrants[0],
      'is_connected': true,
      'connected_account': 'operations@example.com',
      'refresh_expires_at': DateTime.now()
          .toUtc()
          .add(const Duration(days: 30))
          .toIso8601String(),
    };
    return 'operations@example.com';
  }

  @override
  Future<void> writeProviderKey({
    required String kind,
    String? apiKey,
    String? providerName,
    String? modelName,
    String? fallbackProviderName,
    String? fallbackModelName,
  }) async {
    // The key is recorded as present or absent, never as its value: a fake
    // that stored it would be the one place in this codebase a key can be
    // read back.
    _record('provider.key', '$kind:${apiKey == null ? 'kept' : 'replaced'}');
    final index = providerGrants.indexWhere(
      (row) => row['provider_kind'] == kind,
    );
    if (index < 0) return;
    providerGrants[index] = <String, Object?>{
      ...providerGrants[index],
      'is_connected':
          apiKey != null || providerGrants[index]['is_connected'] == true,
      'provider_name': providerName,
      'model_name': modelName,
      'fallback_provider_name': fallbackProviderName,
      'fallback_model_name': fallbackModelName,
    };
  }

  @override
  Future<void> clearProviderKey(String kind) async {
    _record('provider.key.clear', kind);
    final index = providerGrants.indexWhere(
      (row) => row['provider_kind'] == kind,
    );
    if (index < 0) return;
    providerGrants[index] = <String, Object?>{
      ...providerGrants[index],
      'is_connected': false,
    };
  }

  @override
  Future<List<CuratorMetrics>> fetchCuratorMetrics({int days = 30}) async {
    return CuratorMetrics.of(await fetchProducts());
  }

  @override
  Future<EngagementStats> fetchEngagementStats({int days = 30}) async {
    return EngagementStats.fromJson(<String, Object?>{
      'window_days': days,
      'product_event_counts': <String, Object?>{'view': 4, 'save': 1},
      'page_view_counts': <String, Object?>{'home': 2},
      'countries': <String, Object?>{'SA': 1},
      'placements': <String, Object?>{'home_trending': 1},
      'reach': 3,
      'signed_in_share': 0.5,
      'top_products': <Object?>[
        <String, Object?>{
          'product_id': products.first['id'],
          'title_ar': products.first['title_ar'],
          'owner_name': 'Nadia',
          'views': 4,
          'saves': 1,
          'clicks': 1,
        },
      ],
    });
  }

  /// `affiliate_earnings` rows, in the two currencies orders settle in.
  ///
  /// Amounts are strings here for the same reason they are strings on the
  /// wire: the server sends `numeric` as text, and a double would lose the
  /// cent before the page ever formats it.
  final List<Map<String, Object?>> affiliateEarningsRows =
      <Map<String, Object?>>[
        <String, Object?>{
          'month': '2026-08',
          'currency_code': 'USD',
          'orders': 2,
          'commission': '12.40',
        },
        <String, Object?>{
          'month': '2026-07',
          'currency_code': 'SAR',
          'orders': 1,
          'commission': '30.00',
        },
      ];

  @override
  Future<AffiliateEarnings> fetchAffiliateEarnings({int days = 365}) async {
    final commission = <Object?>[
      for (final row in affiliateEarningsRows)
        <String, Object?>{
          'currency_code': row['currency_code'],
          'amount': row['commission'],
        },
    ];
    return AffiliateEarnings.fromJson(<String, Object?>{
      'window_days': days,
      'totals': <String, Object?>{
        'orders': 3,
        'settled_orders': 1,
        'invalid_orders': 0,
        'paid_amount': <Object?>[
          <String, Object?>{'currency_code': 'USD', 'amount': '120.00'},
          <String, Object?>{'currency_code': 'SAR', 'amount': '300.00'},
        ],
        'estimated_commission': commission,
        'settled_commission': <Object?>[
          <String, Object?>{'currency_code': 'SAR', 'amount': '30.00'},
        ],
      },
      'monthly': <Object?>[
        for (final row in affiliateEarningsRows)
          <String, Object?>{
            'month': row['month'],
            'orders': row['orders'],
            'commission': <Object?>[
              <String, Object?>{
                'currency_code': row['currency_code'],
                'amount': row['commission'],
              },
            ],
          },
      ],
      'top_products': <Object?>[
        <String, Object?>{
          'id': products.first['id'],
          'name': products.first['title_ar'],
          'orders': 2,
          'commission': commission,
        },
      ],
      'top_curators': <Object?>[
        <String, Object?>{
          'id': 'user-curator',
          'name': 'Nadia',
          'orders': 2,
          'commission': commission,
        },
      ],
    });
  }

  @override
  Future<AffiliateFunnel> fetchAffiliateFunnel({int days = 365}) async {
    return AffiliateFunnel.fromJson(<String, Object?>{
      'window_days': days,
      'impressions': 40,
      'affiliate_clicks': 8,
      'click_through_rate': 0.2,
      'orders': 3,
      // Zero and unavailable together, exactly as the server reports it
      // while `affiliate-link` sends one static tracking id.
      'attributed_orders': 0,
      'attribution_available': false,
      'attributed_commission': <Object?>[],
      'settled_orders': 1,
      'invalid_orders': 0,
      'estimated_paid_commission': <Object?>[
        <String, Object?>{'currency_code': 'USD', 'amount': '12.40'},
      ],
      'estimated_finished_commission': <Object?>[
        <String, Object?>{'currency_code': 'SAR', 'amount': '30.00'},
      ],
    });
  }

  @override
  Future<JobRunResult> runAliOrdersSync() async {
    _record('job.ali-orders', 'ali-orders');
    return const JobRunResult(
      jobRunId: '00000000-0000-4000-8000-000000000900',
      status: JobRunStatus.succeeded,
      scannedCount: 3,
      changedCount: 1,
    );
  }

  @override
  Future<JobRunResult> runAliSync() async {
    _record('job.ali-sync', 'ali-sync');
    return const JobRunResult(
      jobRunId: '00000000-0000-4000-8000-000000000901',
      status: JobRunStatus.succeeded,
      scannedCount: 3,
      skippedCount: 2,
      changedCount: 1,
    );
  }

  @override
  Future<JobRunResult> recomputeScores() async {
    _record('job.recompute-scores', 'recompute_scores');
    return const JobRunResult(
      jobRunId: '00000000-0000-4000-8000-000000000902',
      status: JobRunStatus.succeeded,
      scannedCount: 3,
      skippedCount: 2,
      changedCount: 1,
    );
  }

  @override
  Future<List<AuditEvent>> fetchAuditEvents({String? entityType}) async {
    return auditEvents
        .where((row) => entityType == null || row['entity_type'] == entityType)
        .map(AuditEvent.fromRow)
        .toList(growable: false);
  }

  /// `products` rows flagged `snapshot_has_drift`, with their gallery.
  ///
  /// Seeded so the drift queue is exercised populated rather than empty, and
  /// with a price that fell so the price-drop treatment is reached.
  final List<Map<String, Object?>> driftedProducts = <Map<String, Object?>>[
    <String, Object?>{
      'id': _uuid(30),
      'slug': 'drifted-lamp',
      'title_ar': 'Drifted lamp',
      'price_currency': 'SAR',
      'snapshot_has_drift': true,
      'ali_change_diff': <String, Object?>{
        'price_amount': <String, Object?>{'from': 129.0, 'to': 99.0},
        'orders_30d': <String, Object?>{'from': 320, 'to': 410},
        'syncedAt': '2026-08-03T09:00:00Z',
      },
      'product_media': <Object?>[
        <String, Object?>{
          'source_url': 'https://images.lookta.test/drifted-lamp.jpg',
          'is_hero': true,
          'sort_order': 0,
        },
      ],
    },
  ];

  /// `affiliate_data_alerts` rows joined to their product, newest first.
  final List<Map<String, Object?>> alerts = <Map<String, Object?>>[
    <String, Object?>{
      'id': _uuid(40),
      'product_id': _uuid(30),
      'alert_type': 'price',
      'before_value': <String, Object?>{'price_amount': 129.0},
      'after_value': <String, Object?>{'price_amount': 99.0},
      'observed_at': '2026-08-03T09:00:00Z',
      'acknowledged_at': null,
      'products': <String, Object?>{
        'title_ar': 'Drifted lamp',
        'slug': 'drifted-lamp',
      },
    },
  ];

  @override
  Future<List<DriftedProduct>> fetchDriftedProducts() async {
    return driftedProducts.map(DriftedProduct.fromRow).toList(growable: false);
  }

  @override
  Future<void> acceptDrift(DriftedProduct product) async {
    _record('drift.accept', product.id);
    final row = _row(driftedProducts, product.id);
    if (row == null) return;
    for (final change in product.changes) {
      row[change.field.column] = change.to;
    }
    _clearDrift(row);
  }

  @override
  Future<void> dismissDrift(String productId) async {
    _record('drift.dismiss', productId);
    final row = _row(driftedProducts, productId);
    if (row == null) return;
    _clearDrift(row);
  }

  @override
  Future<List<AffiliateAlert>> fetchAffiliateAlerts() async {
    return alerts.map(AffiliateAlert.fromRow).toList(growable: false);
  }

  /// `job_runs` rows, newest first.
  ///
  /// One of each shape the three writers actually produce: a clean success, a
  /// success that still counted per-item failures, and an outright failure.
  /// The middle row is the one the screen exists for, and it is also the row
  /// that separates a correct attention filter from `status = failed`.
  final List<Map<String, Object?>> jobRuns = <Map<String, Object?>>[
    <String, Object?>{
      'id': _uuid(60),
      'job_name': 'ali-sync',
      'status': 'succeeded',
      'scanned_count': 40,
      'changed_count': 3,
      'skipped_count': 37,
      'failed_count': 0,
      'error_samples': <Object?>[],
      'cursor_state': null,
      'started_at': '2026-08-05T09:00:00Z',
      'finished_at': '2026-08-05T09:00:12Z',
      'created_at': '2026-08-05T09:00:00Z',
    },
    <String, Object?>{
      'id': _uuid(61),
      'job_name': 'ali-orders',
      'status': 'succeeded',
      'scanned_count': 8,
      'changed_count': 6,
      'skipped_count': 0,
      'failed_count': 2,
      // `ali-orders` keeps objects; `ali-sync` keeps plain strings.
      'error_samples': <Object?>[
        <String, Object?>{'message': 'Order 9001 had no matching product.'},
      ],
      'cursor_state': <String, Object?>{'next_offset': 24},
      'started_at': '2026-08-05T08:00:00Z',
      'finished_at': '2026-08-05T08:00:30Z',
      'created_at': '2026-08-05T08:00:00Z',
    },
    <String, Object?>{
      'id': _uuid(62),
      'job_name': 'recompute_scores',
      'status': 'failed',
      'scanned_count': 12,
      'changed_count': 0,
      'skipped_count': 0,
      'failed_count': 12,
      'error_samples': <Object?>['division by zero'],
      'cursor_state': <String, Object?>{'dropped': <String, Object?>{}},
      'started_at': '2026-08-05T07:00:00Z',
      'finished_at': '2026-08-05T07:00:02Z',
      'created_at': '2026-08-05T07:00:00Z',
    },
  ];

  @override
  Future<List<JobRun>> fetchJobRuns({
    String? jobName,
    JobRunStatus? status,
    bool attentionOnly = false,
    int limit = AdminRepository.jobRunLimit,
  }) async {
    // Applied here rather than over the parsed objects, because the live read
    // filters on the server and the journey should exercise the same order of
    // operations.
    final matching = jobRuns.where((row) {
      if (jobName != null && row['job_name'] != jobName) return false;
      if (status != null && row['status'] != status.wireName) return false;
      if (attentionOnly) {
        final failed = (row['failed_count'] as num?)?.toInt() ?? 0;
        if (row['status'] != 'failed' && failed == 0) return false;
      }
      return true;
    });
    return matching.take(limit).map(JobRun.fromRow).toList(growable: false);
  }

  /// Clears the flag and drops the row out of the queue's own filter.
  ///
  /// `editor_revision` is deliberately untouched, matching the live update.
  void _clearDrift(Map<String, Object?> row) {
    row['snapshot_has_drift'] = false;
    row['ali_change_diff'] = null;
    driftedProducts.remove(row);
  }

  Map<String, Object?> _product(String productId) =>
      products.firstWhere((row) => row['id'] == productId);

  Map<String, Object?>? _row(List<Map<String, Object?>> rows, String id) =>
      rows.where((row) => row['id'] == id).firstOrNull;

  void _record(String action, String identifier) {
    if (refuse.contains(identifier)) {
      throw AppFailure(
        code: AppFailureCode.forbidden,
        message: 'The server refused $action for $identifier.',
      );
    }
    mutations.add('$action:$identifier');
    auditEvents.insert(0, <String, Object?>{
      'id': auditEvents.length + 1,
      'action': action,
      'entity_type': action.split('.').first,
      'entity_id': identifier,
      'profiles': <String, Object?>{'display_name': 'Administrator'},
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// `promotion_expiry_calendar()` entry rows, soonest expiry first.
  ///
  /// Seeded with one campaign and no coupon, which is what the live database
  /// produces for this audience: the promotion API supports no Gulf market,
  /// so nothing is ever cached. A journey that walked a coupon-rich calendar
  /// would be walking a screen no operator here will see.
  final List<Map<String, Object?>> calendarEntries = <Map<String, Object?>>[
    <String, Object?>{
      'id': '00000000-0000-4000-8000-00000000c001',
      'kind': 'campaign',
      'product_id': null,
      'slug': 'ramadan-lanterns',
      'product_title': null,
      'title': 'Ramadan lanterns',
      'code': null,
      'starts_at': '2026-08-01T09:00:00Z',
      'ends_at': '2026-12-31T09:00:00Z',
      'country_code': null,
      'currency_code': null,
    },
  ];

  /// Which authorisation branch the fake server answers with.
  ///
  /// Set to [CalendarScope.own] to walk the curator route, which is the only
  /// difference between the two roles on this screen.
  CalendarScope calendarScope = CalendarScope.administrator;

  @override
  Future<PromotionCalendar> fetchPromotionCalendar() async {
    return PromotionCalendar.fromJson(<String, Object?>{
      'generated_at': DateTime.now().toUtc().toIso8601String(),
      'scope': calendarScope.wireName,
      'entry_limit': 500,
      'truncated': false,
      'coupon_total': calendarEntries
          .where((row) => row['kind'] == 'coupon')
          .length,
      'campaign_total': calendarEntries
          .where((row) => row['kind'] == 'campaign')
          .length,
      'entries': calendarEntries,
    });
  }

  // --- Product analytics (A4) -------------------------------------------

  /// `items` rows the analytics table answers with.
  final List<Map<String, Object?>> analyticsRows = <Map<String, Object?>>[];

  /// How many products the filters matched before the page was cut.
  int analyticsTotal = 0;

  /// Whether the fake server reports a growth figure it could measure.
  bool analyticsGrowthAvailable = false;

  /// `countries` rows, and whether any order exists to group at all.
  final List<Map<String, Object?>> analyticsCountries =
      <Map<String, Object?>>[];

  /// Whether the country breakdown has any order in its window.
  bool analyticsOrdersAvailable = false;

  /// `items` rows the opportunity leaderboard answers with.
  final List<Map<String, Object?>> leaderboardRows = <Map<String, Object?>>[];

  /// `points` rows one product's history answers with.
  final List<Map<String, Object?>> historyPoints = <Map<String, Object?>>[];

  /// The filters the last analytics read was made with.
  ///
  /// Recorded rather than acted on: the fake does not re-implement the RPC's
  /// filtering, so a journey asserts on what the screen asked the server for.
  Map<String, Object?> lastAnalyticsFilter = <String, Object?>{};

  @override
  Future<ProductAnalytics> fetchProductAnalytics({
    String status = 'all',
    String? categoryId,
    String? subcategoryId,
    ProductAnalyticsSort sort = ProductAnalyticsSort.orders30d,
    GrowthPeriod growthPeriod = GrowthPeriod.month,
    double? minPrice,
    double? maxPrice,
    int? minOrders,
    double? minGrowth,
    int days = 30,
    int limit = 50,
    int offset = 0,
  }) async {
    lastAnalyticsFilter = <String, Object?>{
      'status': status,
      'category_id': categoryId,
      'subcategory_id': subcategoryId,
      'sort': sort.code,
      'growth_period': growthPeriod.code,
      'min_price': minPrice,
      'max_price': maxPrice,
      'min_orders': minOrders,
      'min_growth': minGrowth,
      'days': days,
      'limit': limit,
      'offset': offset,
    };
    return ProductAnalytics.fromJson(<String, Object?>{
      'window_days': days,
      'since': DateTime.now().toUtc().toIso8601String(),
      'growth_period': growthPeriod.code,
      'sort': sort.code,
      'total': analyticsTotal == 0 ? analyticsRows.length : analyticsTotal,
      'summary': <String, Object?>{
        'tracked_products': analyticsRows.length,
        'orders_30d': 0,
        'products_with_orders': 0,
        'attributed_orders': 0,
        'attributed_units': 0,
        'attribution_available': false,
        'attributed_gmv': const <Object?>[],
        'estimated_value': const <Object?>[],
        'latest_observed_at': null,
        'observation_count': 0,
        'growth_available': analyticsGrowthAvailable,
        'growth_unavailable_reason': analyticsGrowthAvailable
            ? null
            : 'no_observations',
      },
      'items': analyticsRows,
    });
  }

  @override
  Future<CountryAnalytics> fetchCountryAnalytics({
    String? country,
    int days = 365,
    int limit = 50,
  }) async {
    return CountryAnalytics.fromJson(<String, Object?>{
      'window_days': days,
      'since': DateTime.now().toUtc().toIso8601String(),
      'selected_country': country,
      'orders_available': analyticsOrdersAvailable,
      'totals': <String, Object?>{
        'orders': 0,
        'units': 0,
        'product_count': 0,
        'gmv': const <Object?>[],
        'commission': const <Object?>[],
      },
      'countries': analyticsCountries,
      'top_products': const <Object?>[],
    });
  }

  @override
  Future<OpportunityLeaderboard> fetchOpportunityLeaderboard({
    String country = 'SA',
    String currency = 'SAR',
    int limit = 20,
  }) async {
    return OpportunityLeaderboard.fromJson(<String, Object?>{
      'country_code': country,
      'currency_code': currency,
      'total_components': 6,
      'items': leaderboardRows,
    });
  }

  @override
  Future<ProductHistory> fetchProductHistory(
    String productId, {
    int days = 30,
  }) async {
    final row = products.firstWhere(
      (product) => product['id'] == productId,
      orElse: () => <String, Object?>{'id': productId},
    );
    return ProductHistory.fromJson(<String, Object?>{
      'window_days': days,
      'product': <String, Object?>{
        'id': productId,
        'slug': row['slug'] ?? '',
        'title': row['title_ar'] ?? row['title'] ?? '',
        'status': row['status'] ?? 'approved',
        'category_name': null,
        'parent_category_name': null,
        'source_shop_name': null,
        'hero_image_url': null,
        'orders_30d': null,
        'price': const <Object?>[],
        'lowest_price': const <Object?>[],
        'highest_price': const <Object?>[],
        'latest_observed_orders_30d': null,
      },
      'points': historyPoints,
    });
  }

  @override
  Future<ProductConfidence> fetchProductConfidence(String productId) async {
    return ProductConfidence.fromJson(<String, Object?>{
      'product_id': productId,
      'snapshot_count': historyPoints.length,
      'history_days': 0,
      'first_observed_at': null,
      'last_observed_at': null,
      'score': 0,
      'level': historyPoints.isEmpty ? 'none' : 'low',
      'stale': true,
    });
  }

  // --- Scheduled reports (A10) ------------------------------------------

  /// The stored schedule, as the wire row the RPC would answer with.
  Map<String, Object?>? reportSubscription;

  @override
  Future<ReportSubscription?> fetchReportSubscription() async {
    return ReportSubscription.readReply(<String, Object?>{
      'subscription': reportSubscription,
    });
  }

  @override
  Future<ReportSubscription?> saveReportSubscription({
    required ReportFrequency frequency,
    required int hour,
    required String timezone,
    int? weekday,
    ReportDelivery delivery = ReportDelivery.inApp,
  }) async {
    reportSubscription = <String, Object?>{
      'id': _uuid(90),
      'frequency': frequency.code,
      // Discarded on a monthly schedule, exactly as the server discards it.
      'weekday': frequency == ReportFrequency.weekly ? weekday : null,
      'hour': hour,
      'timezone': timezone,
      'delivery': delivery.code,
      'is_active': true,
      'last_sent_at': (reportSubscription?['last_sent_at']),
      'next_send_at': DateTime.now()
          .add(const Duration(days: 1))
          .toUtc()
          .toIso8601String(),
    };
    return fetchReportSubscription();
  }

  @override
  Future<ReportSubscription?> cancelReportSubscription() async {
    reportSubscription?['is_active'] = false;
    return fetchReportSubscription();
  }

  // --- Shop analytics (A8) ----------------------------------------------

  /// `shops` rows the shop breakdown answers with.
  final List<Map<String, Object?>> shopRows = <Map<String, Object?>>[];

  /// Products the fake server reports no shop name for.
  int productsWithoutShop = 0;

  @override
  Future<ShopAnalytics> fetchShopAnalytics({
    int days = 30,
    int limit = 100,
  }) async {
    return ShopAnalytics.fromJson(<String, Object?>{
      'window_days': days,
      'since': DateTime.now().toUtc().toIso8601String(),
      'shop_count': shopRows.length,
      'truncated': false,
      'products_without_shop': productsWithoutShop,
      // Always refused, because no commission rate has a source in this
      // database at all — the fake would be lying if it filled one in.
      'commission': <String, Object?>{
        'available': false,
        'reason': 'not_stored',
        'rates': const <Object?>[
          {'name': 'commission_rate', 'value': null, 'reason': 'not_stored'},
          {
            'name': 'relevant_market_commission_rate',
            'value': null,
            'reason': 'not_stored',
          },
          {
            'name': 'hot_product_commission_rate',
            'value': null,
            'reason': 'not_stored',
          },
        ],
      },
      'shops': shopRows,
    });
  }

  // --- Operational health (phase 9) --------------------------------------

  /// The thirteen keys and groups the contract names, paired as the
  /// migration's own checks are: two authorization, four schema, three
  /// schedules, two data, two providers.
  static const _healthKeys = <(String, String)>[
    ('row_level_security', 'authorization'),
    ('policy_with_check', 'authorization'),
    ('function_search_path', 'schema'),
    ('function_execute_grants', 'schema'),
    ('migration_order', 'schema'),
    ('foreign_key_indexes', 'schema'),
    ('cron_schedules', 'schedules'),
    ('cron_execution', 'schedules'),
    ('job_failures', 'schedules'),
    ('fx_freshness', 'data'),
    ('market_cache_freshness', 'data'),
    ('provider_grant', 'providers'),
    ('provider_configuration', 'providers'),
  ];

  @override
  Future<SystemHealthReport> fetchSystemHealth() async {
    return SystemHealthReport.fromJson(<String, Object?>{
      'generated_at': DateTime.now().toUtc().toIso8601String(),
      'worst_status': 'ok',
      'ok_count': _healthKeys.length,
      'warning_count': 0,
      'failed_count': 0,
      'unmeasurable_count': 0,
      'checks': [
        for (final (key, group) in _healthKeys)
          <String, Object?>{
            'key': key,
            'group': group,
            'status': 'ok',
            'summary': 'No issues found.',
            'detail': <String, Object?>{
              'observed': 0,
              'failing': 0,
              'truncated': false,
              'items': const <Object?>[],
            },
          },
      ],
    });
  }

  /// A stable, syntactically valid UUID for [seed].
  static String _uuid(int seed) {
    final tail = seed.toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$tail';
  }
}
