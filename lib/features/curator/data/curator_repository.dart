import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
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
  const CuratorRepository(this._client, {required this.ownerId});

  /// Most owned products a workspace list loads at once.
  static const productLimit = 200;

  final SupabaseClient _client;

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
  Future<List<CuratorMedia>> fetchMedia(String productId) {
    return _guard(() async {
      final rows = await _client
          .from('product_media')
          .select('id, source_url, storage_path, sort_order, is_hero')
          .eq('product_id', productId)
          .order('is_hero', ascending: false)
          .order('sort_order');
      return rows.map(CuratorMedia.fromRow).toList(growable: false);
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
          // `ali-ingest` does not yet return provider variants; the draft is
          // created without them rather than inventing placeholders.
          'p_variants': const <Object?>[],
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
  '22023' || '23514' || '23505' => AppFailureCode.validation,
  'P0002' || 'PGRST116' => AppFailureCode.notFound,
  _ => AppFailureCode.unavailable,
};
