import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/foundation/app_logger.dart';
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

  /// Returns already-observed market context for the products on one surface.
  ///
  /// This never contacts the provider. It reads observations a product page
  /// already caused, keyed by product identifier, so a grid can badge what is
  /// known without making one external call per card.
  Future<Map<String, LiveMarket>> fetchMarketBadges({
    required List<String> productIds,
    required String countryCode,
    required String currencyCode,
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

  @override
  Future<Map<String, LiveMarket>> fetchMarketBadges({
    required List<String> productIds,
    required String countryCode,
    required String currencyCode,
  }) async {
    if (productIds.isEmpty) {
      return const <String, LiveMarket>{};
    }
    // No RPC: `product_live_cache_public_read` already restricts this table to
    // unexpired rows for approved products, which is exactly the "only when
    // there is current market data" rule. Aggregation would justify a
    // migration; a filtered read does not.
    final rows = await _client
        .from('product_live_cache')
        .select('product_id,payload,observed_at')
        .inFilter('product_id', productIds)
        .eq('country_code', countryCode)
        .eq('currency_code', currencyCode);

    final badges = <String, LiveMarket>{};
    for (final row in rows) {
      final productId = row['product_id'];
      final payload = row['payload'];
      if (productId is! String || payload is! Map<String, Object?>) {
        continue;
      }
      try {
        // `observed_at` is the row's own column rather than part of the stored
        // payload, and a badge may never be shown without it.
        badges[productId] = LiveMarket.fromJson(<String, Object?>{
          ...payload,
          'observed_at': row['observed_at'],
        });
      } on Object catch (error, stackTrace) {
        // One unreadable cache row must not blank every other card's badge.
        AppLogger.error(
          name: 'lookta.market',
          message: 'Skipped an unreadable live market row for $productId.',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return badges;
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
