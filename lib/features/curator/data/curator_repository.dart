import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../operations/data/ai_repository.dart';
import '../domain/campaign_models.dart';
import '../domain/curator_models.dart';

/// Reads and mutates the products the signed-in curator owns.
///
/// Every write goes through a `security definer` workflow RPC so the database
/// stays the single authority on who may edit what and on when a revision
/// conflicts. The client never updates `public.products` directly, which is
/// also why there is no demo variant: without a session these surfaces have
/// nothing to show.
class CuratorRepository {
  /// Creates a repository over the authenticated public client.
  const CuratorRepository(
    this._client, {
    required this.ownerId,
    required this.languageCode,
  });

  /// Most owned products a workspace list loads at once.
  static const productLimit = 200;

  final SupabaseClient _client;

  /// Interface language used to pick template field labels.
  final String languageCode;

  /// Signed-in curator identifier.
  ///
  /// Row-level security lets an administrator read every product, so the owner
  /// filter is what makes "My products" mean the caller's own work.
  final String ownerId;

  /// Loads the curator's own products, most recently changed first.
  Future<List<CuratorProduct>> fetchOwnedProducts() {
    return _guard(() async {
      final rows = await _client
          .from('products')
          .select()
          .eq('owner_id', ownerId)
          .order('updated_at', ascending: false)
          .limit(productLimit);
      return rows.map(CuratorProduct.fromRow).toList(growable: false);
    });
  }

  /// Loads one owned product.
  Future<CuratorProduct> fetchProduct(String productId) {
    return _guard(() async {
      final row = await _client
          .from('products')
          .select()
          .eq('id', productId)
          .single();
      return CuratorProduct.fromRow(row);
    });
  }

  /// Loads the product's source evidence and curated images, in gallery order.
  ///
  /// The hero leads the gallery regardless of its stored `sort_order`, which
  /// matches how every public read model orders the same rows.
  Future<List<CuratorMedia>> fetchMedia(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_media')
          .select(
            'id, source_url, storage_path, sort_order, is_hero, is_hidden, '
            'crop_metadata, provenance',
          )
          .eq('product_id', productId)
          .order('is_hero', ascending: false)
          .order('sort_order', ascending: true);
      return rows.map(CuratorMedia.fromRow).toList(growable: false);
    });
  }

  /// Loads the product's imported options, in the order they are shown.
  ///
  /// The direction is stated rather than left to the client default: the
  /// editor renumbers positions from the order it receives, so a descending
  /// read would silently reverse the options on every load.
  Future<List<CuratorVariant>> fetchVariants(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_variants')
          .select(
            'id, default_label, sort_order, image_url, price_amount, '
            'price_currency, is_available',
          )
          .eq('product_id', productId)
          .order('sort_order', ascending: true)
          .order('id', ascending: true);
      return rows.map(CuratorVariant.fromRow).toList(growable: false);
    });
  }

  /// Fields of the category's active specification template, in display order.
  ///
  /// The template is read by category rather than by `products.template_id`
  /// because a category has at most one active template and the server
  /// re-adopts it on every save. Reading the same way the server writes keeps
  /// the editor from offering fields the review will not check.
  Future<List<TemplateField>> fetchTemplateFields(String categoryId) {
    return _guard(() async {
      final rows = await _client
          .from('template_fields')
          .select(
            'id, field_key, default_label, default_placeholder, field_type, '
            'canonical_options, unit, is_required, sort_order, '
            'templates!inner(category_id, is_active, archived_at), '
            'template_field_translations(language_code, label, placeholder, '
            'option_labels)',
          )
          .eq('templates.category_id', categoryId)
          .eq('templates.is_active', true)
          .isFilter('templates.archived_at', null)
          .order('sort_order', ascending: true);
      return rows
          .map((row) => TemplateField.fromRow(row, languageCode: languageCode))
          .toList(growable: false);
    });
  }

  /// Stored specification values for one product, keyed by template field.
  Future<Map<String, Object?>> fetchSpecs(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_specs')
          .select('field_id, canonical_value')
          .eq('product_id', productId);
      return <String, Object?>{
        for (final row in rows)
          row['field_id']! as String: row['canonical_value'],
      };
    });
  }

  /// Re-reads this product's options from the provider and stores what it says.
  ///
  /// The only way a product can gain options it was imported without — which
  /// is every product imported while the Dropshipping grant was lapsed, since
  /// `create_product_draft` writes `product_variants` once and never returns.
  /// Nothing is sent but the product: `ali-refresh-variants` reads the
  /// provider itself, so the labels, prices and per-option photographs that
  /// arrive are the provider's own and never a client's.
  ///
  /// Answers what changed, so "refreshed" can be told apart from "the seller
  /// still publishes no photographs for these options".
  Future<VariantRefresh> refreshVariants(String productId) async {
    final data = await invokeAssistedFunction(
      _client,
      'ali-refresh-variants',
      <String, Object?>{'product_id': productId},
    );
    return VariantRefresh.fromJson(data);
  }

  /// The provider's own attributes, from the snapshot frozen at import.
  ///
  /// Read for the assistant rather than for display: answering a template
  /// field is a claim about what a shopper will receive, so the model has to
  /// be given what the seller actually published instead of inferring
  /// specifications from a product title. The source evidence panel shows the
  /// identifier and the address; this is the rest of it.
  ///
  /// An empty list is an ordinary answer, not a failure: a product imported
  /// while the Dropshipping grant was lapsed has no snapshot at all.
  Future<List<SourceProperty>> fetchSourceProperties(String productId) {
    return _guard(() async {
      final row = await _client
          .from('ali_product_snapshots')
          .select('source_payload')
          .eq('product_id', productId)
          .order('accepted_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return row == null
          ? const <SourceProperty>[]
          : sourcePropertiesFrom(row['source_payload']);
    });
  }

  /// AliExpress identifiers among [aliProductIds] the catalogue already holds.
  ///
  /// Row-level security limits this to the caller's own products and approved
  /// ones, which is exactly what "already in the catalogue" means from a
  /// curator's seat. A bulk import skips these instead of failing on the
  /// unique constraint after paying for a provider fetch.
  Future<Set<String>> fetchKnownSourceIds(Iterable<String> aliProductIds) {
    final wanted = aliProductIds.toList(growable: false);
    if (wanted.isEmpty) {
      return Future.value(const <String>{});
    }
    return _guard(() async {
      final rows = await _client
          .from('products')
          .select('ali_product_id')
          .inFilter('ali_product_id', wanted);
      return {
        for (final row in rows)
          if (row['ali_product_id'] case final String value) value,
      };
    });
  }

  /// The whole tag vocabulary a curator may assign, alphabetically.
  ///
  /// Tags are created by an administrator, so this is a fixed list to choose
  /// from rather than anything the editor can add to.
  Future<List<ProductTag>> fetchTags() {
    return _guard(() async {
      final rows = await _client
          .from('tags')
          .select('id, slug, default_name, translations')
          .order('slug', ascending: true);
      return rows
          .map((row) => ProductTag.fromRow(row, languageCode: languageCode))
          .toList(growable: false);
    });
  }

  /// Identifiers of the tags currently assigned to one product.
  Future<Set<String>> fetchProductTagIds(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_tags')
          .select('tag_id')
          .eq('product_id', productId);
      return {for (final row in rows) row['tag_id']! as String};
    });
  }

  /// Stored catalogue copy for one product, keyed by language.
  ///
  /// An `ar` row is excluded: the product's own columns are the Arabic source,
  /// and `save_product_draft` refuses to write one.
  Future<Map<String, ProductTranslation>> fetchTranslations(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_translations')
          .select(
            'language_code, title, description, editorial_reason, pros, cons, '
            'use_cases',
          )
          .eq('product_id', productId)
          .neq('language_code', 'ar');
      return <String, ProductTranslation>{
        for (final row in rows.map(ProductTranslation.fromRow))
          row.languageCode: row,
      };
    });
  }

  /// Recorded snapshots of the product, most recent revision first.
  Future<List<ProductRevision>> fetchRevisions(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_revisions')
          .select('revision, created_at, snapshot')
          .eq('product_id', productId)
          .order('revision', ascending: false);
      return rows.map(ProductRevision.fromRow).toList(growable: false);
    });
  }

  /// Creates a draft from validated source facts and returns the saved row.
  ///
  /// The insert of the product, its media, and its variants happens inside one
  /// `create_product_draft` transaction, so a partial draft is never stored.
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
  }) {
    return _guard(() async {
      final row = await _client.rpc<Map<String, Object?>>(
        'create_product_draft',
        params: <String, Object?>{
          'p_slug': slug,
          'p_category_id': categoryId,
          'p_template_id': null,
          'p_title_ar': titleAr,
          'p_ali_product_id': aliProductId,
          'p_source_url': sourceUrl,
          // Passed explicitly even though the function defaults it: PostgREST
          // resolves an overload from the parameter names it is given.
          'p_description_ar': '',
          'p_media': <Map<String, Object?>>[
            for (final (index, image) in media.indexed)
              <String, Object?>{
                'source_url': image.toString(),
                'storage_path': null,
                'sort_order': index,
                // The first candidate becomes the hero so a fresh draft already
                // satisfies the submission rule; the curator can restage it.
                'is_hero': index == 0,
                'crop_metadata': <String, Object?>{},
                'provenance': <String, Object?>{
                  'origin': 'ali-ingest',
                  'source_url': image.toString(),
                },
              },
          ],
          // Relayed exactly as `ali-ingest` produced them: the RPC owns their
          // shape and refuses anything else, so nothing here reshapes them.
          'p_variants': variants,
          // Null rather than an empty object when the provider said nothing,
          // so the RPC skips the snapshot instead of freezing a baseline of
          // nothing that the drift comparison would then read as real.
          'p_source_payload': sourcePayload.isEmpty ? null : sourcePayload,
          'p_price_amount': priceAmount,
          'p_price_currency': priceCurrency,
          'p_positive_feedback_percent': positiveFeedbackPercent,
          'p_orders_30d': orders30d,
          'p_avg_evaluation_rating': marketplaceRating,
          'p_evaluation_count': marketplaceReviewCount,
        },
      );
      return CuratorProduct.fromRow(row);
    });
  }

  /// Saves editorial changes, failing loudly when the draft moved elsewhere.
  ///
  /// [expectedRevision] is the revision the editor was opened with. The RPC
  /// raises `40001` when it no longer matches, which surfaces as
  /// [AppFailureCode.conflict] rather than a silent overwrite.
  Future<CuratorProduct> saveDraft({
    required String productId,
    required int expectedRevision,
    required Map<String, Object?> patch,
  }) {
    return _guard(() async {
      final row = await _client.rpc<Map<String, Object?>>(
        'save_product_draft',
        params: <String, Object?>{
          'p_product_id': productId,
          'p_expected_revision': expectedRevision,
          'p_patch': patch,
        },
      );
      return CuratorProduct.fromRow(row);
    });
  }

  /// Moves the product to [categoryId], carrying its specification structure.
  ///
  /// Sent on its own rather than folded into the editor's ordinary save. The
  /// server resolves the active template from the category the product is
  /// moving *to* and drops every stored value belonging to the old one, so a
  /// patch carrying both a new category and the answers written against the
  /// old template would be refused as specifications that match no field.
  ///
  /// The caller reloads afterwards: the fields the editor is showing are the
  /// previous category's, and the revision this returns has already moved.
  Future<CuratorProduct> reclassifyProduct({
    required String productId,
    required int expectedRevision,
    required String categoryId,
  }) {
    return saveDraft(
      productId: productId,
      expectedRevision: expectedRevision,
      patch: <String, Object?>{'category_id': categoryId},
    );
  }

  /// Submits the draft for administrator review.
  Future<CuratorProduct> submitProduct({
    required String productId,
    required int expectedRevision,
  }) {
    return _guard(() async {
      final row = await _client.rpc<Map<String, Object?>>(
        'submit_product',
        params: <String, Object?>{
          'p_product_id': productId,
          'p_expected_revision': expectedRevision,
        },
      );
      return CuratorProduct.fromRow(row);
    });
  }

  /// Loads the curator's own campaigns, most recently changed first.
  Future<List<CuratorCampaign>> fetchCampaigns() {
    return _guard(() async {
      final rows = await _client
          .from('product_campaigns')
          .select()
          .eq('owner_id', ownerId)
          .order('updated_at', ascending: false);
      return rows.map(CuratorCampaign.fromRow).toList(growable: false);
    });
  }

  /// Loads one owned campaign.
  Future<CuratorCampaign> fetchCampaign(String campaignId) {
    return _guard(() async {
      final row = await _client
          .from('product_campaigns')
          .select()
          .eq('id', campaignId)
          .single();
      return CuratorCampaign.fromRow(row);
    });
  }

  /// Loads the products already placed in a campaign, in display order.
  Future<List<CuratorCampaignItem>> fetchCampaignItems(String campaignId) {
    return _guard(() async {
      final rows = await _client
          .from('product_campaign_items')
          .select('product_id, sort_order, products(title_ar)')
          .eq('campaign_id', campaignId)
          .order('sort_order', ascending: true);
      return rows.map(CuratorCampaignItem.fromRow).toList(growable: false);
    });
  }

  /// Creates a draft campaign with no schedule and no products yet.
  Future<CuratorCampaign> createCampaign({required String title}) {
    return _guard(() async {
      final row = await _client
          .from('product_campaigns')
          .insert(<String, Object?>{
            'owner_id': ownerId,
            'slug': campaignSlug(title),
            'default_title': title,
          })
          .select()
          .single();
      return CuratorCampaign.fromRow(row);
    });
  }

  /// Saves editorial and schedule changes to a still-draft campaign.
  ///
  /// `product_campaigns_owner_draft_all` only allows this while the row is
  /// still `draft`; once scheduled the update is refused by row-level
  /// security rather than silently ignored.
  Future<CuratorCampaign> updateCampaign({
    required String campaignId,
    required String title,
    required String description,
    DateTime? startsAt,
    DateTime? endsAt,
  }) {
    return _guard(() async {
      final row = await _client
          .from('product_campaigns')
          .update(<String, Object?>{
            'default_title': title,
            'default_description': description,
            'starts_at': startsAt?.toUtc().toIso8601String(),
            'ends_at': endsAt?.toUtc().toIso8601String(),
          })
          .eq('id', campaignId)
          .select()
          .single();
      return CuratorCampaign.fromRow(row);
    });
  }

  /// Adds one already-approved product to a still-draft campaign.
  Future<void> addCampaignItem({
    required String campaignId,
    required String productId,
    required int sortOrder,
  }) {
    return _guard(() async {
      await _client.from('product_campaign_items').insert(<String, Object?>{
        'campaign_id': campaignId,
        'product_id': productId,
        'sort_order': sortOrder,
      });
    });
  }

  /// Removes one product from a still-draft campaign.
  Future<void> removeCampaignItem({
    required String campaignId,
    required String productId,
  }) {
    return _guard(() async {
      await _client
          .from('product_campaign_items')
          .delete()
          .eq('campaign_id', campaignId)
          .eq('product_id', productId);
    });
  }

  /// Moves a campaign to a status the curator is allowed to set directly.
  ///
  /// Publishing and archiving-by-schedule are not offered here: only
  /// `process_product_campaign_schedule` makes those, strictly by
  /// `starts_at`/`ends_at`.
  Future<CuratorCampaign> setCampaignStatus({
    required String campaignId,
    required CampaignStatus status,
  }) {
    return _guard(() async {
      final row = await _client.rpc<Map<String, Object?>>(
        'set_campaign_status',
        params: <String, Object?>{
          'p_campaign_id': campaignId,
          'p_status': status.wireName,
        },
      );
      return CuratorCampaign.fromRow(row);
    });
  }

  /// Deletes one of the curator's own unpublished drafts.
  ///
  /// Row-level security answers a forbidden delete by removing nothing rather
  /// than by raising, so the deleted rows are read back: without that check a
  /// refusal would look exactly like a success. Outbound attribution no longer
  /// blocks this: a click detaches and keeps its own record of the provider
  /// product it was for, so a draft the curator tapped once while testing is
  /// theirs to remove.
  Future<void> deleteDraft(String productId) {
    return _guard(() async {
      final removed = await _client
          .from('products')
          .delete()
          .eq('id', productId)
          .eq('owner_id', ownerId)
          .select('id');
      if (removed.isEmpty) {
        throw const AppFailure(
          code: AppFailureCode.forbidden,
          message: 'Only your own draft or returned product can be deleted.',
        );
      }
    });
  }

  /// Loads engagement totals for the curator's own products.
  ///
  /// `product_events` is readable only by the account that generated the
  /// event, so this cannot be a table read: the server aggregates and checks
  /// ownership itself, counting a view, a save, and a click exactly as the
  /// administrator's catalogue-wide statistics do.
  Future<CuratorReach> fetchOwnReach({int days = 30}) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'curator_product_stats',
        params: <String, Object?>{'p_days': days},
      );
      return CuratorReach.fromJson(response);
    });
  }

  /// Loads what the curator's work earned over a trailing window.
  ///
  /// [curatorId] is left null for the caller's own figures. Naming somebody
  /// else is an administrator's privilege, and the server decides that: the
  /// check lives inside the function, so a curator who asked for another
  /// curator's earnings is refused rather than quietly given their own.
  Future<CuratorPerformance> fetchOwnPerformance({
    int days = 30,
    String? curatorId,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'curator_performance',
        params: <String, Object?>{'p_days': days, 'p_curator_id': curatorId},
      );
      return CuratorPerformance.fromJson(response);
    });
  }

  /// Loads clicks, attributed orders, and commission for one campaign.
  ///
  /// Scoped on the server to the campaign's owner and to an administrator.
  Future<CampaignPerformance> fetchCampaignPerformance(
    String campaignId, {
    int days = 30,
  }) {
    return _guard(() async {
      final response = await _client.rpc<Object?>(
        'campaign_performance',
        params: <String, Object?>{'p_campaign_id': campaignId, 'p_days': days},
      );
      return CampaignPerformance.fromJson(response);
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (error) {
      throw AppFailure(
        code: curatorFailureCode(error.code),
        // The workflow functions raise deliberate, curator-facing messages, so
        // the server text is kept as the detail the interface can quote.
        message: error.message,
        // Only a lost race is worth repeating: a refusal or a rule violation
        // returns the same answer however many times it is asked.
        retryable: error.code == '40001',
        cause: error,
      );
    }
  }
}

/// Maps a Postgres error code raised by a workflow RPC to a stable category.
AppFailureCode curatorFailureCode(String? sqlState) => switch (sqlState) {
  '42501' => AppFailureCode.forbidden,
  '40001' => AppFailureCode.conflict,
  // Told apart from the other rule violations because each one needs different
  // advice: a taken slug is fixed by renaming, a restricted delete by clearing
  // whatever still points at the row, and neither is a malformed value.
  '23505' => AppFailureCode.duplicate,
  '23503' => AppFailureCode.inUse,
  '22023' || '23514' => AppFailureCode.validation,
  'P0002' || 'PGRST116' => AppFailureCode.notFound,
  _ => AppFailureCode.unavailable,
};
