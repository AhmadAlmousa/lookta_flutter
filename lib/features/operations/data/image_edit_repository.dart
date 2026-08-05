import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/image_edit_contract.dart';
import 'ai_repository.dart';

/// Stages an AI-edited product image without exposing transport to the UI.
///
/// Deliberately not a method on [AiRepository], whose documented promise is
/// that neither of its methods writes anything. This one does: `image-edit`
/// uploads an object to the `product-media` bucket before it answers. What it
/// does *not* do is change the product — the object is staged, and joins the
/// gallery only through the `save_product_draft` the curator was going to make
/// anyway, which is what keeps validation, ownership and audit in one place.
abstract interface class ImageEditRepository {
  /// Edits [sourceUrl] for [productId] according to [instruction].
  ///
  /// [sourceUrl] names an image the product already displays; the function
  /// downloads it server-side, so a client never sends pixels and cannot
  /// substitute an unrelated photograph.
  ///
  /// Throws [AiException] with the server's own explanation when no provider
  /// is configured, when the provider refuses, when the product is not
  /// editable, or when staging fails.
  Future<GeneratedImage> edit({
    required String productId,
    required String sourceUrl,
    required String instruction,
  });

  /// Returns a temporary address the editor can display [storagePath] from.
  ///
  /// `product-media` is a private bucket, so a stored object has no public
  /// address; reading one is authorized by `product_media_owner_storage_read`,
  /// which is scoped by ownership rather than by editability so a submitted
  /// product still previews in the read-only editor.
  Future<String> displayUrl(String storagePath);
}

/// Supabase implementation of the image-edit boundary.
class SupabaseImageEditRepository implements ImageEditRepository {
  /// Creates a repository using the initialized Supabase client.
  const SupabaseImageEditRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<GeneratedImage> edit({
    required String productId,
    required String sourceUrl,
    required String instruction,
  }) async {
    final data = await invokeAssistedFunction(_client, 'image-edit', {
      'product_id': productId,
      'source_url': sourceUrl,
      'instruction': instruction,
    });
    try {
      return GeneratedImage.fromJson(data);
    } on FormatException {
      throw const AiException('The image service returned an unusable reply.');
    }
  }

  @override
  Future<String> displayUrl(String storagePath) async {
    try {
      return await _client.storage
          .from('product-media')
          .createSignedUrl(storagePath, _signedUrlSeconds);
    } on StorageException catch (error) {
      throw AiException(error.message);
    }
  }

  /// How long a preview address stays valid.
  ///
  /// An editing session, not a cache lifetime: the address is resolved when
  /// the gallery loads and after each generation, so a short life costs
  /// nothing and keeps a copied link from outliving the visit.
  static const _signedUrlSeconds = 3600;
}
