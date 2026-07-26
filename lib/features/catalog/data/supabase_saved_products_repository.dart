import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../domain/catalog_item.dart';
import 'saved_products_repository.dart';
import 'supabase_catalog_repository.dart';

/// RLS-protected account save synchronization.
class SupabaseSavedProductsRepository implements SavedProductsRepository {
  /// Creates a repository using the initialized public client.
  const SupabaseSavedProductsRepository(
    this._client, {
    required this.languageCode,
    required this.displayCurrency,
  });

  final SupabaseClient _client;

  /// Active interface language.
  final String languageCode;

  /// Active ISO 4217 display currency.
  final String displayCurrency;

  @override
  Future<Set<String>> fetchSavedProductIds() async {
    try {
      final response = await _client
          .from('saved_products')
          .select('product_id');
      return response.map((row) {
        final id = row['product_id'];
        if (id is! String || id.isEmpty) {
          throw const FormatException('Expected a saved product identifier.');
        }
        return id;
      }).toSet();
    } on PostgrestException catch (error) {
      throw _failure('Saved products could not be synchronized.', error);
    }
  }

  @override
  Future<List<CatalogItem>> fetchSavedProducts() async {
    try {
      final response = await _client.rpc<Object?>(
        'saved_products_locale',
        params: <String, Object?>{
          'p_language_code': languageCode,
          'p_currency_code': displayCurrency,
        },
      );
      return SupabaseCatalogItemMapper.listFromResponse(response);
    } on PostgrestException catch (error) {
      throw _failure('Saved products could not be loaded.', error);
    } on FormatException catch (error) {
      throw _failure('Saved product data was invalid.', error);
    }
  }

  @override
  Future<void> mergeGuestSavedProducts(Set<String> productIds) async {
    if (productIds.isEmpty) {
      return;
    }
    try {
      await _client.rpc<int>(
        'merge_guest_saved_products',
        params: <String, Object?>{'p_product_ids': productIds.toList()},
      );
    } on PostgrestException catch (error) {
      throw _failure('Guest saves could not be merged.', error);
    }
  }

  @override
  Future<void> setSaved(String productId, {required bool saved}) async {
    try {
      await _client.rpc<bool>(
        'set_product_saved',
        params: <String, Object?>{'p_product_id': productId, 'p_saved': saved},
      );
    } on PostgrestException catch (error) {
      throw _failure('The saved product could not be synchronized.', error);
    }
  }

  AppFailure _failure(String message, Object cause) => AppFailure(
    code: AppFailureCode.unavailable,
    message: message,
    retryable: true,
    cause: cause,
  );
}
