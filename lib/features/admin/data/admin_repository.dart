import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/transport/media_health_contract.dart';
import '../../curator/data/curator_repository.dart';
import '../../curator/domain/curator_models.dart';
import '../../operations/data/ai_repository.dart';
import '../../operations/domain/promotion_calendar.dart';
import '../domain/admin_models.dart';
import '../domain/catalog_governance_models.dart';
import '../domain/drift_models.dart';
import '../domain/earnings_models.dart';
import '../domain/homepage_layout_models.dart';
import '../domain/job_run.dart';
import '../domain/operations_models.dart';
import '../domain/product_analytics.dart';
import '../domain/report_subscription.dart';
import '../domain/shop_analytics.dart';
import '../domain/system_health.dart';

/// Reads and mutates the whole catalogue on behalf of an administrator.
///
/// Every administrator table already carries an `*_admin_all` row-level policy
/// and `authenticated` already holds table grants, so ordinary governance is
/// PostgREST against row-level security — the same shape the engagement
/// feature uses for its owner-scoped tables. Only the five things row-level
/// security cannot express go through a `security definer` RPC: a status
/// transition, an audited rating override, a guarded delete, the dashboard
/// round trip, and the media cleanup that must follow a server recheck.
class AdminRepository {
  /// Creates a repository over the authenticated public client.
  const AdminRepository(this._client, {required this.actorId});

  /// Most products one workspace list loads at once.
  static const productLimit = 300;

  /// Most audit entries one page shows.
  static const auditLimit = 100;

  /// Products a single bulk action may touch.
  ///
  /// The same cap the curator's bulk import uses: a batch a person can still
  /// read back before confirming it.
  static const bulkLimit = 25;

  final SupabaseClient _client;

  /// Signed-in administrator, used to refuse self-authorization changes early.
  final String actorId;

  static const _productColumns =
      'id, slug, status, title_ar, owner_id, category_id, curator_rating, '
      'admin_rating_override, price_amount, price_currency, '
      'is_discovery_pinned, snapshot_has_drift, submitted_at, updated_at, '
      'profiles!products_owner_id_fkey(display_name), '
      'categories(default_name)';

  // --- Moderation -----------------------------------------------------------

  /// Loads the dashboard counts in one round trip.
  Future<AdminOverview> fetchOverview() {
    return _guard(() async {
      final json = await _client.rpc<Map<String, Object?>>(
        'admin_catalog_overview',
      );
      return AdminOverview.fromJson(json);
    });
  }

  /// Loads catalogue products, most recently changed first.
  Future<List<AdminProduct>> fetchProducts({ProductWorkflowStatus? status}) {
    return _guard(() async {
      var query = _client.from('products').select(_productColumns);
      if (status != null && status != ProductWorkflowStatus.unknown) {
        query = query.eq('status', status.wireName);
      }
      final rows = await query
          .order('updated_at', ascending: false)
          .limit(productLimit);
      return rows.map(AdminProduct.fromRow).toList(growable: false);
    });
  }

  /// Loads submissions awaiting a decision, longest wait first.
  Future<List<AdminProduct>> fetchReviewQueue() {
    return _guard(() async {
      final rows = await _client
          .from('products')
          .select(_productColumns)
          .eq('status', 'pending')
          .order('submitted_at', ascending: true)
          .limit(productLimit);
      return rows.map(AdminProduct.fromRow).toList(growable: false);
    });
  }

  /// Loads one product for review.
  Future<AdminProduct> fetchProduct(String productId) {
    return _guard(() async {
      final row = await _client
          .from('products')
          .select(_productColumns)
          .eq('id', productId)
          .single();
      return AdminProduct.fromRow(row);
    });
  }

  /// Loads one product with every field a review decision rests on.
  Future<AdminProductDetail> fetchProductDetail(String productId) {
    return _guard(() async {
      final row = await _client
          .from('products')
          .select(
            '*, profiles!products_owner_id_fkey(display_name), '
            'categories(default_name)',
          )
          .eq('id', productId)
          .single();
      return AdminProductDetail.fromRow(row);
    });
  }

  /// Loads a product's answered specifications with their template labels.
  Future<List<ReviewedSpec>> fetchSpecs(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_specs')
          .select(
            'canonical_value, '
            'template_fields(default_label, unit, is_critical, sort_order)',
          )
          .eq('product_id', productId);
      return rows.map(ReviewedSpec.fromRow).toList(growable: false);
    });
  }

  /// Loads a product's gallery in display order, hero first.
  Future<List<CuratorMedia>> fetchMedia(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_media')
          .select('id, source_url, sort_order, is_hero, crop_metadata')
          .eq('product_id', productId)
          .order('is_hero', ascending: false)
          .order('sort_order', ascending: true);
      return rows.map(CuratorMedia.fromRow).toList(growable: false);
    });
  }

  /// Approves or rejects a pending submission.
  Future<AdminProduct> reviewProduct({
    required String productId,
    required bool approve,
    String? rejectionNote,
  }) {
    return _guard(() async {
      await _client.rpc<Object?>(
        'review_product',
        params: <String, Object?>{
          'p_product_id': productId,
          'p_decision': approve ? 'approve' : 'reject',
          'p_rejection_note': rejectionNote,
        },
      );
      return fetchProduct(productId);
    });
  }

  /// Withdraws, republishes, or returns an already-published product.
  Future<AdminProduct> setPublication({
    required String productId,
    required ProductWorkflowStatus status,
    String? note,
  }) {
    return _guard(() async {
      await _client.rpc<Object?>(
        'set_product_publication',
        params: <String, Object?>{
          'p_product_id': productId,
          'p_status': status.wireName,
          'p_note': note,
        },
      );
      return fetchProduct(productId);
    });
  }

  /// Records an administrator's own evaluation, with the rationale behind it.
  ///
  /// Passing a null [rating] clears the override; the rationale is still
  /// required, because the audit trail is the point of the field.
  Future<AdminProduct> overrideRating({
    required String productId,
    required double? rating,
    required String rationale,
  }) {
    return _guard(() async {
      await _client.rpc<Object?>(
        'override_curator_rating',
        params: <String, Object?>{
          'p_product_id': productId,
          'p_rating': rating,
          'p_rationale': rationale,
        },
      );
      return fetchProduct(productId);
    });
  }

  /// Pins or unpins a product in discovery.
  Future<void> setPinned({required String productId, required bool pinned}) {
    return _guard(() async {
      await _client
          .from('products')
          .update(<String, Object?>{'is_discovery_pinned': pinned})
          .eq('id', productId);
    });
  }

  /// Deletes a product, which the server refuses once it carries history.
  Future<void> deleteProduct(String productId) {
    return _guard(() async {
      await _client.rpc<Object?>(
        'delete_product',
        params: <String, Object?>{'p_product_id': productId},
      );
    });
  }

  /// Applies one moderation action across [products], reporting each outcome.
  ///
  /// Deliberately sequential and per-product rather than one transaction: a
  /// batch where four succeed and one is refused should keep the four, and the
  /// administrator needs to see which one failed and why.
  Future<List<BulkOutcome>> applyBulk(
    List<AdminProduct> products,
    Future<void> Function(AdminProduct product) action,
  ) async {
    final outcomes = <BulkOutcome>[];
    for (final product in products.take(bulkLimit)) {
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
    return List.unmodifiable(outcomes);
  }

  // --- Translation ----------------------------------------------------------

  /// Loads products missing English copy, or missing Arabic copy.
  ///
  /// One read answers both buckets: the absent `en` row is a plain join, and
  /// the missing Arabic is decided in Dart by [hasArabicScript] because the
  /// Arabic column is never empty — see [TranslationCandidate].
  Future<List<TranslationCandidate>> fetchTranslationCandidates() {
    return _guard(() async {
      final rows = await _client
          .from('products')
          .select(
            'id, status, title_ar, description_ar, editorial_reason_ar, '
            'pros, cons, use_cases, editor_revision, '
            'product_translations(language_code)',
          )
          .order('updated_at', ascending: false)
          .limit(productLimit);
      return rows
          .map(TranslationCandidate.fromRow)
          .where((candidate) => candidate.needsEnglish || candidate.needsArabic)
          .toList(growable: false);
    });
  }

  /// Saves one product's copy through the RPC that carries both languages.
  ///
  /// The same call the editor makes, so Arabic reaches the product's own
  /// columns and English reaches a `product_translations` row from one patch.
  /// [expectedRevision] is the revision the product was read at, so a product
  /// edited meanwhile fails as `40001` rather than being overwritten.
  Future<void> saveProductDraft({
    required String productId,
    required int expectedRevision,
    required Map<String, Object?> patch,
  }) {
    return _guard(() async {
      await _client.rpc<Map<String, Object?>>(
        'save_product_draft',
        params: <String, Object?>{
          'p_product_id': productId,
          'p_expected_revision': expectedRevision,
          'p_patch': patch,
        },
      );
    });
  }

  // --- Catalogue governance -------------------------------------------------

  /// Loads every category, including hidden ones, with its English name.
  Future<List<CatalogCategory>> fetchCategories() {
    return _guard(() async {
      final rows = await _client
          .from('categories')
          .select(
            'id, parent_id, slug, default_name, emoji, sort_order, '
            'is_visible, category_translations(language_code, name)',
          )
          .order('sort_order', ascending: true)
          .order('default_name', ascending: true);
      return rows.map(CatalogCategory.fromRow).toList(growable: false);
    });
  }

  /// Creates a category and returns its identifier.
  Future<String> createCategory({
    required String name,
    required String slug,
    String? parentId,
    String? emoji,
    int sortOrder = 0,
  }) {
    return _guard(() async {
      final row = await _client
          .from('categories')
          .insert(<String, Object?>{
            'default_name': name,
            'slug': slug,
            'parent_id': parentId,
            'emoji': emoji,
            'sort_order': sortOrder,
          })
          .select('id')
          .single();
      return row['id']! as String;
    });
  }

  /// Saves a category's editable fields.
  Future<void> updateCategory(String categoryId, Map<String, Object?> patch) {
    return _guard(() async {
      await _client.from('categories').update(patch).eq('id', categoryId);
    });
  }

  /// Deletes a category, which the server refuses while anything depends on it.
  Future<void> deleteCategory(String categoryId) {
    return _guard(() async {
      await _client.from('categories').delete().eq('id', categoryId);
    });
  }

  /// Counts what still references a category, so a refusal can be explained.
  ///
  /// Four head requests rather than one join: PostgREST counts a filtered
  /// table without transferring its rows, and a category with ten thousand
  /// products should cost the same to explain as one with three.
  Future<CategoryDependents> fetchCategoryDependents(String categoryId) {
    return _guard(() async {
      Future<int> countIn(String table, String column) async {
        final response = await _client
            .from(table)
            .select(column)
            .eq(column, categoryId)
            .count(CountOption.exact);
        return response.count;
      }

      final counts = await Future.wait([
        countIn('products', 'category_id'),
        countIn('templates', 'category_id'),
        countIn('categories', 'parent_id'),
        countIn('homepage_sections', 'category_id'),
      ]);
      return CategoryDependents(
        products: counts[0],
        templates: counts[1],
        subcategories: counts[2],
        homepageSections: counts[3],
      );
    });
  }

  /// Saves or clears a category's English name.
  ///
  /// Arabic lives on `categories.default_name` itself; English is the only
  /// other language `app_settings` lists, so this is the one row this build
  /// ever writes to `category_translations`. A blank [name] deletes the row
  /// rather than leaving a stale translation behind.
  Future<void> saveCategoryTranslation(String categoryId, String? name) {
    return _guard(() async {
      final trimmed = name?.trim();
      if (trimmed == null || trimmed.isEmpty) {
        await _client
            .from('category_translations')
            .delete()
            .eq('category_id', categoryId)
            .eq('language_code', 'en');
        return;
      }
      await _client.from('category_translations').upsert(<String, Object?>{
        'category_id': categoryId,
        'language_code': 'en',
        'name': trimmed,
      }, onConflict: 'category_id,language_code');
    });
  }

  /// Applies a full reordering within one set of category siblings.
  ///
  /// Sequential rather than one batch write: PostgREST has no endpoint that
  /// updates many rows with different values at once, and a partial failure
  /// here should leave whichever rows did save saved, the reasoning
  /// [applyBulk] documents for the same shape of loop.
  Future<void> reorderCategories(Map<String, int> sortOrders) {
    return _guard(() async {
      for (final entry in sortOrders.entries) {
        await _client
            .from('categories')
            .update(<String, Object?>{'sort_order': entry.value})
            .eq('id', entry.key);
      }
    });
  }

  /// Loads the tag vocabulary with the number of products carrying each tag.
  Future<List<CatalogTag>> fetchTags() {
    return _guard(() async {
      final rows = await _client
          .from('tags')
          .select(
            'id, slug, default_name, translations, '
            'product_tags(count)',
          )
          .order('slug', ascending: true);
      return rows.map(CatalogTag.fromRow).toList(growable: false);
    });
  }

  /// Creates a tag.
  Future<void> createTag({
    required String name,
    required String slug,
    Map<String, String> translations = const {},
  }) {
    return _guard(() async {
      await _client.from('tags').insert(<String, Object?>{
        'default_name': name,
        'slug': slug,
        'translations': translations,
      });
    });
  }

  /// Saves a tag's name, slug, or translations.
  Future<void> updateTag(String tagId, Map<String, Object?> patch) {
    return _guard(() async {
      await _client.from('tags').update(patch).eq('id', tagId);
    });
  }

  /// Deletes a tag, cascading its product assignments.
  Future<void> deleteTag(String tagId) {
    return _guard(() async {
      await _client.from('tags').delete().eq('id', tagId);
    });
  }

  /// Loads every template with its category and field count.
  Future<List<CatalogTemplate>> fetchTemplates() {
    return _guard(() async {
      final rows = await _client
          .from('templates')
          .select(
            'id, category_id, default_name, version, is_active, '
            'archived_at, categories(default_name), template_fields(count)',
          )
          .order('default_name', ascending: true);
      return rows.map(CatalogTemplate.fromRow).toList(growable: false);
    });
  }

  /// Creates a template for a category at the next free version.
  ///
  /// `templates_one_active_per_category_idx` allows exactly one live template
  /// per category, so a new template starts inactive and is activated
  /// deliberately once its fields exist.
  Future<void> createTemplate({
    required String categoryId,
    required String name,
  }) {
    return _guard(() async {
      final existing = await _client
          .from('templates')
          .select('version')
          .eq('category_id', categoryId)
          .order('version', ascending: false)
          .limit(1);
      final nextVersion = existing.isEmpty
          ? 1
          : ((existing.first['version'] as num?)?.toInt() ?? 0) + 1;
      await _client.from('templates').insert(<String, Object?>{
        'category_id': categoryId,
        'default_name': name,
        'version': nextVersion,
        'is_active': false,
      });
    });
  }

  /// Makes one template the live template for its category.
  ///
  /// The previous live template is stood down first, because the partial
  /// unique index refuses two active templates on one category.
  Future<void> activateTemplate({
    required String templateId,
    required String categoryId,
  }) {
    return _guard(() async {
      await _client
          .from('templates')
          .update(<String, Object?>{'is_active': false})
          .eq('category_id', categoryId)
          .neq('id', templateId);
      await _client
          .from('templates')
          .update(<String, Object?>{'is_active': true, 'archived_at': null})
          .eq('id', templateId);
    });
  }

  /// Archives a template so no new draft adopts it.
  Future<void> archiveTemplate(String templateId) {
    return _guard(() async {
      await _client
          .from('templates')
          .update(<String, Object?>{
            'is_active': false,
            'archived_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', templateId);
    });
  }

  /// Deletes a template, cascading its fields.
  Future<void> deleteTemplate(String templateId) {
    return _guard(() async {
      await _client.from('templates').delete().eq('id', templateId);
    });
  }

  /// Loads one template's fields in display order, with their English label.
  Future<List<CatalogTemplateField>> fetchTemplateFields(String templateId) {
    return _guard(() async {
      final rows = await _client
          .from('template_fields')
          .select(
            'id, template_id, field_key, default_label, '
            'default_placeholder, field_type, canonical_options, unit, '
            'is_required, is_filterable, is_critical, sort_order, '
            'template_field_translations(language_code, label, placeholder)',
          )
          .eq('template_id', templateId)
          .order('sort_order', ascending: true);
      return rows.map(CatalogTemplateField.fromRow).toList(growable: false);
    });
  }

  /// Creates or replaces one template field, and returns its identifier.
  Future<String> saveTemplateField({
    String? fieldId,
    required String templateId,
    required Map<String, Object?> patch,
  }) {
    return _guard(() async {
      if (fieldId == null) {
        final row = await _client
            .from('template_fields')
            .insert(<String, Object?>{'template_id': templateId, ...patch})
            .select('id')
            .single();
        return row['id']! as String;
      }
      await _client.from('template_fields').update(patch).eq('id', fieldId);
      return fieldId;
    });
  }

  /// Saves or clears one field's English label and placeholder.
  ///
  /// Arabic lives on `template_fields.default_label`/`default_placeholder`;
  /// English is the only other language `app_settings` lists, so this is the
  /// one row this build ever writes to `template_field_translations`. A
  /// blank [label] deletes the row rather than leaving a stale translation.
  Future<void> saveTemplateFieldTranslation(
    String fieldId, {
    required String? label,
    String? placeholder,
  }) {
    return _guard(() async {
      final trimmedLabel = label?.trim();
      if (trimmedLabel == null || trimmedLabel.isEmpty) {
        await _client
            .from('template_field_translations')
            .delete()
            .eq('field_id', fieldId)
            .eq('language_code', 'en');
        return;
      }
      final trimmedPlaceholder = placeholder?.trim();
      await _client
          .from('template_field_translations')
          .upsert(<String, Object?>{
            'field_id': fieldId,
            'language_code': 'en',
            'label': trimmedLabel,
            'placeholder':
                trimmedPlaceholder == null || trimmedPlaceholder.isEmpty
                ? null
                : trimmedPlaceholder,
          }, onConflict: 'field_id,language_code');
    });
  }

  /// Deletes one template field.
  ///
  /// `product_specs.field_id` references it with `on delete restrict`, so the
  /// server refuses while any product still answers the field.
  Future<void> deleteTemplateField(String fieldId) {
    return _guard(() async {
      await _client.from('template_fields').delete().eq('id', fieldId);
    });
  }

  /// Applies a full reordering within one template's fields.
  ///
  /// Sequential for the same reason [reorderCategories] is: PostgREST batches
  /// one value per write, and a partial failure should leave whatever did
  /// save saved.
  Future<void> reorderTemplateFields(Map<String, int> sortOrders) {
    return _guard(() async {
      for (final entry in sortOrders.entries) {
        await _client
            .from('template_fields')
            .update(<String, Object?>{'sort_order': entry.value})
            .eq('id', entry.key);
      }
    });
  }

  /// Loads every collection with its membership count.
  Future<List<CatalogCollection>> fetchCollections() {
    return _guard(() async {
      final rows = await _client
          .from('collections')
          .select(
            'id, slug, default_title, default_description, is_active, '
            'starts_at, ends_at, collection_products(count)',
          )
          .order('default_title', ascending: true);
      return rows.map(CatalogCollection.fromRow).toList(growable: false);
    });
  }

  /// Creates a collection owned by the acting administrator.
  Future<void> createCollection({required String title, required String slug}) {
    return _guard(() async {
      await _client.from('collections').insert(<String, Object?>{
        'default_title': title,
        'slug': slug,
        'created_by': actorId,
      });
    });
  }

  /// Saves a collection's editable fields.
  Future<void> updateCollection(
    String collectionId,
    Map<String, Object?> patch,
  ) {
    return _guard(() async {
      await _client.from('collections').update(patch).eq('id', collectionId);
    });
  }

  /// Deletes a collection, cascading its membership rows.
  Future<void> deleteCollection(String collectionId) {
    return _guard(() async {
      await _client.from('collections').delete().eq('id', collectionId);
    });
  }

  /// Loads a collection's members in display order.
  Future<List<CollectionMember>> fetchCollectionMembers(String collectionId) {
    return _guard(() async {
      final rows = await _client
          .from('collection_products')
          .select('product_id, sort_order, products(title_ar, status)')
          .eq('collection_id', collectionId)
          .order('sort_order', ascending: true);
      return rows.map(CollectionMember.fromRow).toList(growable: false);
    });
  }

  /// Adds one product to a collection.
  Future<void> addCollectionMember({
    required String collectionId,
    required String productId,
    required int sortOrder,
  }) {
    return _guard(() async {
      await _client.from('collection_products').insert(<String, Object?>{
        'collection_id': collectionId,
        'product_id': productId,
        'sort_order': sortOrder,
      });
    });
  }

  /// Removes one product from a collection.
  Future<void> removeCollectionMember({
    required String collectionId,
    required String productId,
  }) {
    return _guard(() async {
      await _client
          .from('collection_products')
          .delete()
          .eq('collection_id', collectionId)
          .eq('product_id', productId);
    });
  }

  /// Searches approved products by Arabic title, for collection membership.
  Future<List<AdminProduct>> searchApprovedProducts(String query) {
    return _guard(() async {
      final needle = query.trim();
      if (needle.isEmpty) return const <AdminProduct>[];
      final rows = await _client
          .from('products')
          .select(_productColumns)
          .eq('status', 'approved')
          .ilike('title_ar', '%$needle%')
          .limit(20);
      return rows.map(AdminProduct.fromRow).toList(growable: false);
    });
  }

  /// Loads every homepage section in composition order.
  Future<List<HomepageSection>> fetchHomepageSections() {
    return _guard(() async {
      final rows = await _client
          .from('homepage_sections')
          .select(
            'id, section_type, default_title, category_id, '
            'collection_id, product_limit, sort_order, is_active',
          )
          .order('sort_order', ascending: true);
      return rows.map(HomepageSection.fromRow).toList(growable: false);
    });
  }

  /// Creates a homepage section.
  Future<void> createHomepageSection(Map<String, Object?> values) {
    return _guard(() async {
      await _client.from('homepage_sections').insert(values);
    });
  }

  /// Saves a homepage section's editable fields.
  Future<void> updateHomepageSection(
    String sectionId,
    Map<String, Object?> patch,
  ) {
    return _guard(() async {
      await _client.from('homepage_sections').update(patch).eq('id', sectionId);
    });
  }

  /// Deletes a homepage section.
  Future<void> deleteHomepageSection(String sectionId) {
    return _guard(() async {
      await _client.from('homepage_sections').delete().eq('id', sectionId);
    });
  }

  // --- Composed Home (decision 36) ------------------------------------------

  /// Loads the draft blocks an administrator is editing for one market.
  ///
  /// Reads the tables rather than `home_sections_locale`, because the two
  /// answer different questions. The public read composes a layout — resolved
  /// titles, resolved products, no `category_id` anywhere — and an editor
  /// needs the row as authored: which category, which sort order, which
  /// English title. Row-level security is what makes this safe to read
  /// directly; a shopper selects no draft row at all.
  ///
  /// Returns an empty list when no draft exists yet, which is a Home nobody
  /// has composed rather than a failure.
  Future<List<HomepageDraftBlock>> fetchHomepageDraft({String? countryCode}) {
    return _guard(() async {
      final layout = await _client
          .from('homepage_layouts')
          .select('id')
          .isFilter('owner_id', null)
          // Null country is the default layout, which PostgREST expresses as
          // `is null` rather than `eq`; the two are different queries and
          // `eq.null` matches nothing at all.
          .filter(
            'country_code',
            countryCode == null ? 'is' : 'eq',
            countryCode,
          )
          .eq('status', 'draft')
          .maybeSingle();
      if (layout == null) return const <HomepageDraftBlock>[];
      final rows = await _client
          .from('homepage_blocks')
          .select(
            'id, source_kind, presentation, column_span, row_span, '
            'category_id, collection_id, campaign_id, product_id, '
            'curator_id, tag_id, query_key, static_media, default_title, '
            'translations, product_limit, is_visible, style, '
            'starts_at, ends_at',
          )
          .eq('layout_id', layout['id'] as Object)
          .order('sort_order', ascending: true);
      return rows.map(HomepageDraftBlock.fromRow).toList(growable: false);
    });
  }

  /// Replaces the whole draft for one market.
  ///
  /// The whole canvas in one call, never a block at a time: a layout written
  /// in pieces exists half-finished between two requests, and a preview taken
  /// then would show a Home nobody authored.
  Future<void> saveHomepageDraft(
    List<HomepageDraftBlock> blocks, {
    String? countryCode,
  }) {
    return _guard(() async {
      await _client.rpc<Object?>(
        'save_homepage_draft',
        params: <String, Object?>{
          'p_blocks': [for (final block in blocks) block.toJson()],
          'p_country_code': countryCode,
        },
      );
    });
  }

  /// Publishes the draft and reports what changed.
  Future<LayoutChangeSummary> publishHomepageLayout({
    String? countryCode,
    String? label,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'publish_homepage_layout',
        params: <String, Object?>{
          'p_country_code': countryCode,
          'p_label': label,
        },
      );
      return LayoutChangeSummary.fromJson(response);
    });
  }

  /// Past published layouts for one market, newest first.
  ///
  /// Archived only: the draft and the live layout are what the editor is
  /// already showing, and offering to "restore" either of them would be
  /// offering to do nothing.
  Future<List<HomepageRevision>> fetchHomepageRevisions({String? countryCode}) {
    return _guard(() async {
      final rows = await _client
          .from('homepage_layouts')
          .select('id, label, published_at, country_code')
          .isFilter('owner_id', null)
          .filter(
            'country_code',
            countryCode == null ? 'is' : 'eq',
            countryCode,
          )
          .eq('status', 'archived')
          .order('published_at', ascending: false)
          .limit(20);
      return rows.map(HomepageRevision.fromRow).toList(growable: false);
    });
  }

  /// Things a block of [source] may point at, as identifier and label.
  ///
  /// One method rather than six typed reads, because the picker needs exactly
  /// two strings from each of six unrelated tables and six domain models would
  /// be six shapes to convert back into the same chip.
  Future<List<BlockTargetOption>> fetchBlockTargets(BlockSource source) {
    return _guard(() async {
      final (table, columns, order) = switch (source) {
        BlockSource.category => (
          'categories',
          'id, default_name, slug',
          'sort_order',
        ),
        BlockSource.collection => (
          'collections',
          'id, default_title, slug',
          'default_title',
        ),
        BlockSource.campaign => (
          'product_campaigns',
          'id, default_title, slug',
          'default_title',
        ),
        BlockSource.product => ('products', 'id, title_ar, slug', 'title_ar'),
        BlockSource.curator => (
          'profiles',
          'id, display_name, role',
          'display_name',
        ),
        BlockSource.tag => ('tags', 'id, default_name, slug', 'slug'),
        // A query names a sort order and a static block names nothing: both
        // are chosen from constants rather than from a table.
        BlockSource.query ||
        BlockSource.static ||
        BlockSource.unknown => ('', '', ''),
      };
      if (table.isEmpty) return const <BlockTargetOption>[];

      var query = _client.from(table).select(columns);
      // Only an approved product and an active curator may be featured: a
      // block pointing at a draft would compose a page a shopper cannot open.
      if (source == BlockSource.product) {
        query = query.eq('status', 'approved');
      }
      if (source == BlockSource.curator) {
        query = query.inFilter('role', ['curator', 'administrator']);
      }
      final rows = await query.order(order, ascending: true).limit(200);
      return rows
          .map((row) => BlockTargetOption.fromRow(source, row))
          .toList(growable: false);
    });
  }

  /// Copies an archived revision over the draft, without publishing it.
  Future<void> restoreHomepageLayout(String layoutId) {
    return _guard(() async {
      await _client.rpc<Object?>(
        'restore_homepage_layout',
        params: <String, Object?>{'p_layout_id': layoutId},
      );
    });
  }

  /// Loads AliExpress source categories, unmapped ones first.
  Future<List<SourceCategoryMapping>> fetchSourceCategories() {
    return _guard(() async {
      final rows = await _client
          .from('ali_source_categories')
          .select(
            'id, source_category_id, source_name, category_id, '
            'last_seen_at',
          )
          .order('category_id', nullsFirst: true, ascending: true)
          .order('source_name', ascending: true);
      return rows.map(SourceCategoryMapping.fromRow).toList(growable: false);
    });
  }

  /// Maps one source category to a Lookta category, or clears the mapping.
  ///
  /// A mapping only suggests a destination during import; it never changes the
  /// editorial category a curator already chose.
  Future<void> mapSourceCategory({
    required int id,
    required String? categoryId,
  }) {
    return _guard(() async {
      await _client
          .from('ali_source_categories')
          .update(<String, Object?>{'category_id': categoryId})
          .eq('id', id);
    });
  }

  // --- Media health ---------------------------------------------------------

  /// Probes one page of approved-product gallery references.
  Future<MediaHealthScan> scanMedia({int offset = 0, int limit = 20}) {
    return _invokeMediaHealth(<String, Object?>{
      'action': 'scan',
      'offset': offset,
      'limit': limit,
    }, MediaHealthScan.fromJson);
  }

  /// Re-probes [mediaIds] and removes only those still definitively missing.
  Future<MediaHealthCleanup> cleanUpMedia(List<String> mediaIds) {
    return _invokeMediaHealth(<String, Object?>{
      'action': 'cleanup',
      'media_ids': mediaIds,
    }, MediaHealthCleanup.fromJson);
  }

  // --- People and operations ------------------------------------------------

  /// Loads every account, administrators first.
  Future<List<AdminUser>> fetchUsers() {
    return _guard(() async {
      final rows = await _client
          .from('profiles')
          .select('id, display_name, role, is_active, bio, created_at')
          .order('role', ascending: true)
          .order('display_name', ascending: true);
      return rows.map(AdminUser.fromRow).toList(growable: false);
    });
  }

  /// Changes an account's role, status, or profile through `admin-users`.
  ///
  /// Role and status are never written from the client: the Edge Function
  /// holds the service role, refuses a self-authorization change, and records
  /// an audit event. This check only avoids sending a request the server would
  /// refuse anyway.
  Future<void> administerUser({
    required String userId,
    required String action,
    Map<String, Object?> values = const {},
  }) {
    if (userId == actorId && (action == 'set_role' || action == 'set_active')) {
      throw const AppFailure(
        code: AppFailureCode.forbidden,
        message: 'An administrator cannot change their own authorization.',
      );
    }
    return _invokeFunction('admin-users', <String, Object?>{
      'action': action,
      'user_id': userId,
      ...values,
    });
  }

  /// Generates a one-time password-recovery link for an account.
  Future<String?> generateRecoveryLink(String userId) async {
    final data = await _invokeFunction('admin-users', <String, Object?>{
      'action': 'recovery_link',
      'user_id': userId,
    });
    final result = data['result'];
    return result is Map<Object?, Object?>
        ? result['recovery_link'] as String?
        : null;
  }

  /// Loads broadcasts, most recently composed first.
  Future<List<Broadcast>> fetchBroadcasts() {
    return _guard(() async {
      final rows = await _client
          .from('notification_campaigns')
          .select(
            'id, title, body, internal_path, audience, delivery, '
            'status, recipient_count, created_at, sent_at',
          )
          .order('created_at', ascending: false)
          .limit(50);
      return rows.map(Broadcast.fromRow).toList(growable: false);
    });
  }

  /// Queues a broadcast for the backend dispatcher.
  Future<void> queueBroadcast({
    required String title,
    required String body,
    required BroadcastAudience audience,
    required BroadcastDelivery delivery,
    String? internalPath,
  }) {
    return _guard(() async {
      await _client.from('notification_campaigns').insert(<String, Object?>{
        'title': title,
        'body': body,
        'internal_path': internalPath,
        'audience': audience.wireName,
        'delivery': delivery.wireName,
        'created_by': actorId,
      });
    });
  }

  /// Loads the interface and localization settings row.
  Future<InterfaceSettings> fetchSettings() {
    return _guard(() async {
      final row = await _client
          .from('app_settings')
          .select(
            'supported_languages, default_language, default_theme, '
            'saved_search_default_digest_hours, updated_at',
          )
          .eq('singleton', true)
          .maybeSingle();
      return row == null
          ? const InterfaceSettings(
              supportedLanguages: ['ar', 'en'],
              defaultLanguage: 'ar',
              defaultTheme: 'system',
              savedSearchDigestHours: 24,
            )
          : InterfaceSettings.fromRow(row);
    });
  }

  /// Saves the interface and localization settings row.
  Future<void> saveSettings(InterfaceSettings settings) {
    return _guard(() async {
      await _client.from('app_settings').upsert(<String, Object?>{
        'singleton': true,
        ...settings.toPatch(),
        'updated_by': actorId,
      });
    });
  }

  /// Loads which provider applications are authorized, and until when.
  ///
  /// `provider_grant_status` checks the administrator role itself and returns
  /// no token, so this is a plain read rather than an Edge Function call.
  Future<List<ProviderGrant>> fetchProviderGrants() {
    return _guard(() async {
      final rows = await _client.rpc<List<Object?>>('provider_grant_status');
      return rows
          .whereType<Map<String, Object?>>()
          .map(ProviderGrant.fromRow)
          .toList(growable: false);
    });
  }

  /// Asks the provider client where this deployment's authorization page is.
  ///
  /// Built server-side because that is where the application key lives. The
  /// key is a public client identifier that travels in the query string of a
  /// page the operator is about to open anyway — the secret never leaves.
  Future<String?> providerAuthorizationUrl() async {
    final data = await _invokeFunction('ali-ds-grant', <String, Object?>{
      'action': 'authorization_url',
    });
    return data['authorization_url'] as String?;
  }

  /// Exchanges a pasted AliExpress authorization code for the stored grant.
  ///
  /// The code goes to the server and the token never comes back: only the
  /// account it belongs to, so the administrator can confirm they authorized
  /// the operations account and not their own.
  Future<String?> connectProviderGrant(String code) async {
    final data = await _invokeFunction('ali-ds-grant', <String, Object?>{
      'code': code,
    });
    return data['connected_account'] as String?;
  }

  /// Replaces an AI provider's key and model routing.
  ///
  /// `write_provider_key` checks the administrator role and puts the key
  /// straight into Vault, so this is a plain RPC rather than an Edge Function:
  /// there is no exchange to make, and nothing comes back. A blank key leaves
  /// the stored one alone, which is the only way to change a model without
  /// re-pasting a secret nobody can read.
  Future<void> writeProviderKey({
    required String kind,
    String? apiKey,
    String? providerName,
    String? modelName,
  }) {
    return _guard(() async {
      await _client.rpc<void>(
        'write_provider_key',
        params: <String, Object?>{
          'p_provider_kind': kind,
          'p_api_key': apiKey,
          'p_provider_name': providerName,
          'p_model_name': modelName,
        },
      );
    });
  }

  /// Removes a stored AI provider key and reverts to the deployment secret.
  ///
  /// The only way back from a mistyped key, since a stored one cannot be read
  /// to check it and replacing it needs a key that works.
  Future<void> clearProviderKey(String kind) {
    return _guard(() async {
      await _client.rpc<void>(
        'clear_provider_key',
        params: <String, Object?>{'p_provider_kind': kind},
      );
    });
  }

  /// Loads per-curator productivity and reach over a trailing window.
  ///
  /// The reach figures cannot be counted from the product list: `product_events`
  /// is readable only by the account that generated the event, so the server
  /// aggregates them and checks the administrator role itself.
  Future<List<CuratorMetrics>> fetchCuratorMetrics({int days = 30}) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'curator_metrics',
        params: <String, Object?>{'p_days': days},
      );
      if (response is! List<Object?>) {
        return const <CuratorMetrics>[];
      }
      return response
          .whereType<Map<String, Object?>>()
          .map(CuratorMetrics.fromRow)
          .toList(growable: false);
    });
  }

  /// Loads catalogue-wide engagement totals over a trailing window.
  Future<EngagementStats> fetchEngagementStats({int days = 30}) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'admin_stats',
        params: <String, Object?>{'p_days': days},
      );
      return EngagementStats.fromJson(response);
    });
  }

  /// Loads affiliate order counts and commission over a trailing window.
  Future<AffiliateEarnings> fetchAffiliateEarnings({int days = 365}) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'affiliate_earnings',
        params: <String, Object?>{'p_days': days},
      );
      return AffiliateEarnings.fromJson(response);
    });
  }

  /// Loads the affiliate funnel over a trailing window.
  Future<AffiliateFunnel> fetchAffiliateFunnel({int days = 365}) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'affiliate_funnel',
        params: <String, Object?>{'p_days': days},
      );
      return AffiliateFunnel.fromJson(response);
    });
  }

  /// Loads recent administrator actions, most recent first.
  Future<List<AuditEvent>> fetchAuditEvents({String? entityType}) {
    return _guard(() async {
      var query = _client
          .from('audit_events')
          .select(
            'id, action, entity_type, entity_id, created_at, '
            'profiles(display_name)',
          );
      if (entityType != null) {
        query = query.eq('entity_type', entityType);
      }
      final rows = await query
          .order('created_at', ascending: false)
          .limit(auditLimit);
      return rows.map(AuditEvent.fromRow).toList(growable: false);
    });
  }

  // --- Jobs -------------------------------------------------------------

  /// Runs the `ali-orders` affiliate order ingestion job once.
  ///
  /// The interim answer to scheduling, per decision 22: neither job can move
  /// into SQL, since both need the AliExpress app secret, so a dashboard
  /// button is the only caller until Vault-backed scheduling is built.
  Future<JobRunResult> runAliOrdersSync() {
    return _invokeJob('ali-orders');
  }

  /// Runs the `ali-sync` catalogue refresh and drift-detection job once.
  Future<JobRunResult> runAliSync() {
    return _invokeJob('ali-sync');
  }

  /// Recomputes `products.discovery_score` for every approved product.
  ///
  /// An RPC rather than an Edge Function, unlike the two jobs above: this one
  /// reads nothing outside Postgres, so it needs no provider secret and
  /// decision 22's reason for a function does not apply. It answers with the
  /// same completion payload, so one reader serves all three.
  Future<JobRunResult> recomputeScores() {
    return _guard(() async {
      final json = await _client.rpc<Map<String, Object?>>('recompute_scores');
      return JobRunResult.fromJson(json);
    });
  }

  Future<JobRunResult> _invokeJob(String name) async {
    final data = await _invokeFunction(name, const <String, Object?>{});
    return JobRunResult.fromJson(data);
  }

  /// Most run records one triage page loads at once.
  static const jobRunLimit = 100;

  static const _jobRunColumns =
      'id, job_name, status, idempotency_key, scanned_count, changed_count, '
      'skipped_count, failed_count, error_samples, cursor_state, '
      'started_at, finished_at, created_at';

  /// Loads recorded job runs, newest first.
  ///
  /// A plain PostgREST read: `job_runs_admin_all` already covers the table and
  /// nothing on this screen aggregates, so no RPC and no migration is
  /// involved. Every filter is applied by the server rather than over a loaded
  /// page, because the failure being triaged is often not among the newest
  /// hundred rows.
  Future<List<JobRun>> fetchJobRuns({
    String? jobName,
    JobRunStatus? status,
    bool attentionOnly = false,
    int limit = jobRunLimit,
  }) {
    return _guard(() async {
      var query = _client.from('job_runs').select(_jobRunColumns);
      if (jobName != null && jobName.isNotEmpty) {
        query = query.eq('job_name', jobName);
      }
      if (status != null && status != JobRunStatus.unknown) {
        query = query.eq('status', status.wireName);
      }
      if (attentionOnly) {
        // A succeeded run carrying a `failed_count` is the case that matters
        // most here, so this cannot narrow to `status = failed` alone.
        query = query.or('status.eq.failed,failed_count.gt.0');
      }
      final rows = await query
          .order('created_at', ascending: false)
          .limit(limit);
      return rows.map(JobRun.fromRow).toList(growable: false);
    });
  }

  // --- Snapshot drift and alerts --------------------------------------------

  /// Most alerts the feed shows at once.
  ///
  /// Declared beside its only reader rather than with the catalogue limits:
  /// the feed is an operational tail, not a list anyone pages through.
  static const alertLimit = 40;

  static const _driftColumns =
      'id, slug, title_ar, price_currency, ali_change_diff, '
      'product_media(source_url, is_hero, sort_order)';

  /// Loads products whose frozen snapshot no longer matches the live listing.
  Future<List<DriftedProduct>> fetchDriftedProducts() {
    return _guard(() async {
      final rows = await _client
          .from('products')
          .select(_driftColumns)
          .eq('snapshot_has_drift', true)
          .order('updated_at', ascending: false)
          .limit(productLimit);
      return rows.map(DriftedProduct.fromRow).toList(growable: false);
    });
  }

  /// Copies each drifted value into its frozen column and clears the flag.
  ///
  /// The patch itself is [DriftedProduct.acceptPatch], which documents why
  /// `editor_revision` is not in it.
  Future<void> acceptDrift(DriftedProduct product) {
    return _guard(() async {
      await _client
          .from('products')
          .update(product.acceptPatch)
          .eq('id', product.id);
    });
  }

  /// Keeps the editorial snapshot as it stands and clears the flag.
  Future<void> dismissDrift(String productId) {
    return _guard(() async {
      await _client
          .from('products')
          .update(DriftedProduct.dismissPatch)
          .eq('id', productId);
    });
  }

  /// Loads the newest affiliate alerts with the product each one names.
  ///
  /// The same events `ali-sync` also files as administrator notifications, so
  /// this feed and the inbox describe one set of changes rather than two.
  Future<List<AffiliateAlert>> fetchAffiliateAlerts() {
    return _guard(() async {
      final rows = await _client
          .from('affiliate_data_alerts')
          .select(
            'id, product_id, alert_type, before_value, after_value, '
            'observed_at, acknowledged_at, products(title_ar, slug)',
          )
          .order('observed_at', ascending: false)
          .limit(alertLimit);
      return rows.map(AffiliateAlert.fromRow).toList(growable: false);
    });
  }

  // --- Transport ------------------------------------------------------------

  Future<T> _invokeMediaHealth<T>(
    Map<String, Object?> body,
    T Function(Object? json) parse,
  ) async {
    final data = await _invokeFunction('media-health', body);
    try {
      return parse(data);
    } on FormatException catch (error) {
      throw AppFailure(
        code: AppFailureCode.unavailable,
        message: 'The backend returned an invalid media-health result.',
        cause: error,
      );
    }
  }

  Future<Map<String, Object?>> _invokeFunction(
    String name,
    Map<String, Object?> body,
  ) async {
    final FunctionResponse response;
    try {
      response = await _client.functions.invoke(name, body: body);
    } on FunctionException catch (error) {
      throw _functionFailure(error.status, error.details);
    }
    final data = response.data;
    if (data is Map<Object?, Object?> &&
        data['error'] is Map<Object?, Object?>) {
      throw _functionFailure(response.status, data);
    }
    return data is Map<Object?, Object?>
        ? <String, Object?>{
            for (final entry in data.entries)
              if (entry.key is String) entry.key! as String: entry.value,
          }
        : const <String, Object?>{};
  }

  AppFailure _functionFailure(int status, Object? details) {
    final error = details is Map<Object?, Object?> ? details['error'] : null;
    final message = error is Map<Object?, Object?> && error['message'] is String
        ? error['message']! as String
        : 'The request could not be completed.';
    return AppFailure(
      code: switch (status) {
        401 => AppFailureCode.unauthorized,
        403 => AppFailureCode.forbidden,
        404 => AppFailureCode.notFound,
        400 || 409 || 413 || 415 || 422 => AppFailureCode.validation,
        _ => AppFailureCode.unavailable,
      },
      message: message,
      retryable: status >= 500,
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (error) {
      throw AppFailure(
        // The same mapping the curator workspace uses; the administrator RPCs
        // raise the same deliberate codes.
        code: curatorFailureCode(error.code),
        message: error.message,
        retryable: error.code == '40001',
        cause: error,
      );
    }
  }

  /// Loads coupon and campaign expiries, soonest first.
  ///
  /// The one read on this repository that is not administrator-only. The RPC
  /// is granted to every signed-in account and decides scope in its own body,
  /// so the same call answers with the whole catalogue for an administrator
  /// and with the caller's own rows for a curator. That is why the promotion
  /// calendar can be one screen at two routes rather than two screens.
  ///
  /// It lives here rather than on the curator repository because this class
  /// is already the seam every workspace journey fakes, and duplicating the
  /// call on both repositories would give one server function two clients
  /// that could drift apart.
  Future<PromotionCalendar> fetchPromotionCalendar() {
    return _guard(() async {
      final response = await _client.rpc<Object?>('promotion_expiry_calendar');
      return PromotionCalendar.fromJson(response);
    });
  }

  // --- Product analytics (A4) -------------------------------------------

  /// Loads the filtered product analytics table.
  ///
  /// Every filter is optional and every one is passed through, including the
  /// nulls: the RPC reads a null as "no filter", so omitting a key and
  /// sending it null mean the same thing, and sending them all keeps this
  /// call's shape identical whichever filters the screen has set.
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
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'admin_analytics_products',
        params: <String, Object?>{
          'p_status': status,
          'p_category_id': categoryId,
          'p_subcategory_id': subcategoryId,
          'p_sort': sort.code,
          'p_growth_period': growthPeriod.code,
          'p_min_price': minPrice,
          'p_max_price': maxPrice,
          'p_min_orders': minOrders,
          'p_min_growth': minGrowth,
          'p_days': days,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      return ProductAnalytics.fromJson(response);
    });
  }

  /// Loads attributed orders grouped by the country they shipped to.
  Future<CountryAnalytics> fetchCountryAnalytics({
    String? country,
    int days = 365,
    int limit = 50,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'admin_analytics_countries',
        params: <String, Object?>{
          'p_country': country,
          'p_days': days,
          'p_limit': limit,
        },
      );
      return CountryAnalytics.fromJson(response);
    });
  }

  /// Loads products ranked by their opportunity score in one market.
  Future<OpportunityLeaderboard> fetchOpportunityLeaderboard({
    String country = 'SA',
    String currency = 'SAR',
    int limit = 20,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'opportunity_leaderboard',
        params: <String, Object?>{
          'p_country': country,
          'p_currency': currency,
          'p_limit': limit,
        },
      );
      return OpportunityLeaderboard.fromJson(response);
    });
  }

  /// Loads one product's recorded observations over a window.
  Future<ProductHistory> fetchProductHistory(
    String productId, {
    int days = 30,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'admin_product_history',
        params: <String, Object?>{'p_product_id': productId, 'p_days': days},
      );
      return ProductHistory.fromJson(response);
    });
  }

  /// Loads how much history exists for one product.
  Future<ProductConfidence> fetchProductConfidence(String productId) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'admin_product_confidence',
        params: <String, Object?>{'p_product_id': productId},
      );
      return ProductConfidence.fromJson(response);
    });
  }

  // --- Scheduled reports (A10) ------------------------------------------

  /// Loads the calling administrator's own schedule, if they have one.
  Future<ReportSubscription?> fetchReportSubscription() {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'analytics_report_subscription',
      );
      return ReportSubscription.readReply(response);
    });
  }

  /// Creates or replaces the calling administrator's schedule.
  ///
  /// [weekday] is ignored by the server on a monthly schedule, and required
  /// on a weekly one.
  Future<ReportSubscription?> saveReportSubscription({
    required ReportFrequency frequency,
    required int hour,
    required String timezone,
    int? weekday,
    ReportDelivery delivery = ReportDelivery.inApp,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'save_analytics_report_subscription',
        params: <String, Object?>{
          'p_frequency': frequency.code,
          'p_hour': hour,
          'p_timezone': timezone,
          'p_weekday': weekday,
          'p_delivery': delivery.code,
        },
      );
      return ReportSubscription.readReply(response);
    });
  }

  /// Stops the calling administrator's schedule without forgetting it.
  Future<ReportSubscription?> cancelReportSubscription() {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'cancel_analytics_report_subscription',
      );
      return ReportSubscription.readReply(response);
    });
  }

  // --- Shop analytics (A8) ----------------------------------------------

  /// Loads the catalogue grouped by the shop each product was sourced from.
  Future<ShopAnalytics> fetchShopAnalytics({int days = 30, int limit = 100}) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'shop_analytics',
        params: <String, Object?>{'p_days': days, 'p_limit': limit},
      );
      return ShopAnalytics.fromJson(response);
    });
  }

  // --- Operational health (phase 9) ---------------------------------------

  /// Runs the thirteen operational checks against the live catalogue.
  ///
  /// `system_health` is administrator-gated on the server and raises `42501`
  /// for anyone else, the same refusal every other governance RPC raises —
  /// `_guard` already maps it to [AppFailureCode.forbidden].
  Future<SystemHealthReport> fetchSystemHealth() {
    return _guard(() async {
      final response = await _client.rpc<Object?>('system_health');
      return SystemHealthReport.fromJson(response);
    });
  }
}

/// Translates [candidates] one at a time and saves each result on its own.
///
/// A client-side loop is the design rather than a shortcut: `backfill_catalog`
/// is an accepted action name on the `translation` function with no machinery
/// behind it — the function relays to the gateway and returns the reply, and
/// nothing server-side iterates the catalogue or writes a translation row.
///
/// Sequential and per-product for the same reason [AdminRepository.applyBulk]
/// is: a run where four products land and one is refused keeps the four, and
/// the administrator has to see which one failed and why. A stale revision
/// arrives as that product's `40001`, so it fails alone rather than aborting
/// the run.
///
/// ponytail: bounded by [AdminRepository.bulkLimit] and interruptible only by
/// leaving the surface. A resumable job needs a queue and a server, which is
/// the upgrade path once a run is longer than a person will sit through.
Future<List<BulkOutcome>> runTranslationBatch({
  required AdminRepository admin,
  required AiRepository ai,
  required List<TranslationCandidate> candidates,
  required TranslationDirection direction,
  void Function(int completed)? onProgress,
}) async {
  final outcomes = <BulkOutcome>[];
  for (final candidate in candidates.take(AdminRepository.bulkLimit)) {
    try {
      final reply = await ai.translate(
        action: 'translate_product',
        targetLanguage: direction.languageCode,
        sourceLanguage: direction.sourceLanguage,
        content: candidate.sourceContent,
      );
      await admin.saveProductDraft(
        productId: candidate.id,
        expectedRevision: candidate.editorRevision,
        patch: candidate.patchFor(direction, reply.content),
      );
      outcomes.add(
        BulkOutcome(
          productId: candidate.id,
          title: candidate.titleAr,
          succeeded: true,
        ),
      );
    } on AppFailure catch (failure) {
      outcomes.add(
        BulkOutcome(
          productId: candidate.id,
          title: candidate.titleAr,
          succeeded: false,
          reason: failure.message,
        ),
      );
    } on AiException catch (error) {
      outcomes.add(
        BulkOutcome(
          productId: candidate.id,
          title: candidate.titleAr,
          succeeded: false,
          reason: error.message,
        ),
      );
    }
    onProgress?.call(outcomes.length);
  }
  return List.unmodifiable(outcomes);
}
