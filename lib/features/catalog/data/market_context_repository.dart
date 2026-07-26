import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/edge_function_error.dart';
import '../domain/market_context.dart';

/// Requests live market context for a product.
///
/// Delivery and offers are separate calls so one provider failure degrades one
/// module of the product page instead of both.
abstract interface class MarketContextRepository {
  /// Returns current price, shipping, delivery and availability.
  Future<LiveMarket> fetchLiveMarket({
    required String productId,
    required String countryCode,
    required String currencyCode,
    required String languageCode,
  });

  /// Returns current promotions and coupons for the destination.
  Future<PromotionResult> fetchPromotions({
    required List<String> productIds,
    required String countryCode,
    required String currencyCode,
    required String languageCode,
  });
}

/// Calls the bounded public market Edge Functions.
class SupabaseMarketContextRepository implements MarketContextRepository {
  /// Creates a market repository over an initialized Supabase client.
  const SupabaseMarketContextRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<LiveMarket> fetchLiveMarket({
    required String productId,
    required String countryCode,
    required String currencyCode,
    required String languageCode,
  }) async {
    final response = await _invoke('ali-live', <String, Object?>{
      'product_id': productId,
      'country_code': countryCode,
      'currency_code': currencyCode,
      'language_code': languageCode,
    });
    return LiveMarket.fromJson(response);
  }

  @override
  Future<PromotionResult> fetchPromotions({
    required List<String> productIds,
    required String countryCode,
    required String currencyCode,
    required String languageCode,
  }) async {
    final response = await _invoke('ali-promotion', <String, Object?>{
      'product_ids': productIds,
      'country_code': countryCode,
      'currency_code': currencyCode,
      'language_code': languageCode,
    });
    return PromotionResult.fromJson(response);
  }

  Future<Object?> _invoke(String name, Map<String, Object?> body) async {
    try {
      final response = await _client.functions.invoke(name, body: body);
      return response.data;
    } on FunctionException catch (error) {
      throw edgeFunctionFailure(error, 'Live market data is unavailable.');
    }
  }
}
