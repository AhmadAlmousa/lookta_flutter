import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/app_logger.dart';
import '../../../core/foundation/retry_policy.dart';
import '../domain/catalog_item.dart';
import '../domain/product_detail.dart';
import 'product_detail_repository.dart';
import 'supabase_catalog_repository.dart';

/// Reads localized product detail through the public Supabase RPCs.
class SupabaseProductDetailRepository implements ProductDetailRepository {
  /// Creates a detail repository for one language and display currency.
  SupabaseProductDetailRepository(
    this._client, {
    required this.languageCode,
    required this.displayCurrency,
    RetryPolicy? retryPolicy,
  }) : _retryPolicy = retryPolicy ?? const RetryPolicy();

  static const _mediaBucket = 'product-media';
  static const _signedUrlLifetimeSeconds = 60 * 60;

  final SupabaseClient _client;
  final RetryPolicy _retryPolicy;

  /// Language passed to the server's localized read models.
  final String languageCode;

  /// Currency the server converts editorial prices into.
  final String displayCurrency;

  @override
  Future<ProductDetail?> findBySlug(String slug) async {
    try {
      final Object? response = await _retryPolicy.execute(
        () => _client.rpc(
          'product_detail_locale',
          params: <String, Object?>{
            'p_slug': slug,
            'p_language_code': languageCode,
            'p_currency_code': displayCurrency,
          },
        ),
        shouldRetry: (error) => error is PostgrestException,
      );
      if (response == null) {
        return null;
      }
      final detail = ProductDetail.fromJson(response);
      return detail.withMedia(await _resolveMedia(detail.media));
    } on PostgrestException catch (error) {
      throw _failure('The product is temporarily unavailable.', error);
    } on FormatException catch (error) {
      throw _failure('The product response was invalid.', error);
    }
  }

  @override
  Future<List<CatalogItem>> fetchRelated(String productId) async {
    try {
      final Object? response = await _retryPolicy.execute(
        () => _client.rpc(
          'related_products_locale',
          params: <String, Object?>{
            'p_product_id': productId,
            'p_language_code': languageCode,
            'p_currency_code': displayCurrency,
            'p_limit': 8,
          },
        ),
        shouldRetry: (error) => error is PostgrestException,
      );
      return SupabaseCatalogItemMapper.listFromResponse(response);
    } on PostgrestException catch (error) {
      throw _failure('Related products are unavailable.', error);
    } on FormatException catch (error) {
      throw _failure('The related-product response was invalid.', error);
    }
  }

  /// Signs curator-uploaded media so the private bucket can be displayed.
  ///
  /// Signing failure drops only the affected entries: a gallery missing one
  /// uploaded image is still useful, and the storage policy already limits
  /// reads to media belonging to approved products.
  Future<List<ProductMedia>> _resolveMedia(List<ProductMedia> media) async {
    final paths = media
        .where((item) => item.url == null && item.storagePath != null)
        .map((item) => item.storagePath!)
        .toList(growable: false);
    if (paths.isEmpty) {
      return media;
    }

    final signed = <String, String>{};
    try {
      final results = await _client.storage
          .from(_mediaBucket)
          .createSignedUrlsResult(paths, _signedUrlLifetimeSeconds);
      for (final result in results) {
        if (result case SignedUrlSuccess(:final path, :final signedUrl)) {
          signed[path] = signedUrl;
        }
      }
    } on StorageException catch (error, stackTrace) {
      AppLogger.error(
        name: 'lookta.catalog.media',
        message: 'Product media could not be signed',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return List.unmodifiable(
      media.map((item) {
        if (item.url != null || item.storagePath == null) {
          return item;
        }
        return item.withUrl(signed[item.storagePath]);
      }),
    );
  }

  AppFailure _failure(String message, Object cause) => AppFailure(
    code: AppFailureCode.unavailable,
    message: message,
    retryable: true,
    cause: cause,
  );
}
