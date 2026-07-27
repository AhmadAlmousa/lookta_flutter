import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/domain/media_crop.dart';
import '../../../core/foundation/retry_policy.dart';
import '../../../core/transport/contract_validation.dart';
import '../../../core/transport/public_product_contract.dart';
import '../domain/catalog_item.dart';
import 'catalog_repository.dart';

/// Reads localized approved catalog products through public Supabase RPCs.
class SupabaseCatalogRepository implements CatalogRepository {
  /// Creates a catalog repository for one active catalog language.
  SupabaseCatalogRepository(
    this._client, {
    required this.languageCode,
    RetryPolicy? retryPolicy,
  }) : _retryPolicy = retryPolicy ?? const RetryPolicy();

  final SupabaseClient _client;
  final RetryPolicy _retryPolicy;

  /// Language passed to the server's localized read model.
  final String languageCode;

  @override
  Future<List<CatalogItem>> fetchApprovedProducts() async {
    try {
      final Object? response = await _retryPolicy.execute(
        () => _client.rpc(
          'search_products_locale',
          params: <String, Object?>{
            'p_language_code': languageCode,
            'p_limit': 48,
          },
        ),
        shouldRetry: (error) => error is PostgrestException,
      );
      return SupabaseCatalogItemMapper.listFromResponse(response);
    } on PostgrestException catch (error) {
      throw _failure('The catalog is temporarily unavailable.', error);
    } on FormatException catch (error) {
      throw _failure('The catalog response was invalid.', error);
    }
  }

  AppFailure _failure(String message, Object cause) => AppFailure(
    code: AppFailureCode.unavailable,
    message: message,
    retryable: true,
    cause: cause,
  );
}

/// Maps the bounded `search_products_locale` payload into catalog domain data.
class SupabaseCatalogItemMapper {
  /// Converts an RPC response into immutable catalog products.
  static List<CatalogItem> listFromResponse(Object? response) {
    if (response is! List<Object?>) {
      throw const FormatException('Expected a product array.');
    }
    return List.unmodifiable(
      response.map((value) {
        if (value is! Map<Object?, Object?>) {
          throw const FormatException('Expected a product object.');
        }
        return fromJson(value);
      }),
    );
  }

  /// Converts one localized public-product payload.
  static CatalogItem fromJson(Map<Object?, Object?> json) {
    final product = PublicProduct.fromJson(json);
    final rpcJson = ContractValidation.object(json, 'public catalog product');
    final category = ContractValidation.requiredNonEmptyString(
      rpcJson,
      'category_name',
    );
    return CatalogItem(
      id: product.id,
      slug: product.slug,
      titleAr: product.title,
      titleEn: product.title,
      noteAr: product.description,
      noteEn: product.description,
      categoryAr: category,
      categoryEn: category,
      categoryId:
          ContractValidation.nullableString(rpcJson, 'category_id') ?? '',
      priceMinorUnits: product.priceAmount?.multiplyBy(100).round(),
      positiveFeedback: product.positiveFeedbackPercent?.round(),
      thirtyDayOrders: product.thirtyDayOrders,
      curatorRating: product.curatorRating,
      imageUrl: ContractValidation.nullableString(rpcJson, 'hero_image_url'),
      imageStoragePath: ContractValidation.nullableString(
        rpcJson,
        'hero_storage_path',
      ),
      imageCrop: MediaCrop.fromJson(rpcJson['hero_crop']),
      discoveryScore:
          ContractValidation.nullableNumber(
            rpcJson,
            'discovery_score',
            minimum: 0,
          ) ??
          0,
      tags: _stringList(rpcJson['tags']),
      currency: product.priceCurrency ?? 'SAR',
    );
  }

  static List<String> _stringList(Object? value) {
    if (value == null) {
      return const <String>[];
    }
    if (value is! List<Object?> || value.any((item) => item is! String)) {
      throw const FormatException('Expected tags to be a string array.');
    }
    return value.cast<String>();
  }
}

extension on double {
  double multiplyBy(int factor) => this * factor;
}
