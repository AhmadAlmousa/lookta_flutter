import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/transport/ali_discover_contract.dart';
import 'ali_ingest_repository.dart';

/// Thresholds a curator applies to the discovery feed.
///
/// Every one is enforced server-side inside `ali-discover`, because the
/// provider itself cannot sort by commission and a client filter would only
/// hide rows the server already paid to fetch.
class DiscoveryQuery {
  /// Creates a discovery query.
  const DiscoveryQuery({
    required this.countryCode,
    required this.currencyCode,
    required this.languageCode,
    this.keywords,
    this.page = 1,
    this.minimumOrders,
    this.minimumCommissionPercent,
    this.minimumDiscountPercent,
    this.includeZeroCommission = false,
  });

  /// Shipping destination candidates must be sendable to.
  final String countryCode;

  /// Currency the workspace would like prices in.
  final String currencyCode;

  /// Interface language, used for the provider's own titles.
  final String languageCode;

  /// Free-text search, or null for the provider's default feed.
  final String? keywords;

  /// One-based page number.
  final int page;

  /// Minimum sales volume over 30 days.
  final int? minimumOrders;

  /// Minimum commission percentage.
  final double? minimumCommissionPercent;

  /// Minimum discount percentage.
  final double? minimumDiscountPercent;

  /// Whether products paying no commission are listed.
  final bool includeZeroCommission;

  /// Copies this query with individual fields replaced.
  DiscoveryQuery copyWith({
    String? keywords,
    int? page,
    int? minimumOrders,
    double? minimumCommissionPercent,
    double? minimumDiscountPercent,
    bool? includeZeroCommission,
  }) => DiscoveryQuery(
    countryCode: countryCode,
    currencyCode: currencyCode,
    languageCode: languageCode,
    keywords: keywords ?? this.keywords,
    page: page ?? this.page,
    minimumOrders: minimumOrders ?? this.minimumOrders,
    minimumCommissionPercent:
        minimumCommissionPercent ?? this.minimumCommissionPercent,
    minimumDiscountPercent:
        minimumDiscountPercent ?? this.minimumDiscountPercent,
    includeZeroCommission: includeZeroCommission ?? this.includeZeroCommission,
  );

  /// The request body `ali-discover` accepts.
  Map<String, Object?> toJson() => <String, Object?>{
    'country_code': countryCode,
    'currency_code': currencyCode,
    'language_code': languageCode,
    if (keywords case final value? when value.trim().isNotEmpty)
      'keywords': value.trim(),
    'page': page,
    'min_orders_30d': ?minimumOrders,
    'min_commission_percent': ?minimumCommissionPercent,
    'min_discount_percent': ?minimumDiscountPercent,
    'include_zero_commission': includeZeroCommission,
  };

  @override
  bool operator ==(Object other) =>
      other is DiscoveryQuery &&
      other.countryCode == countryCode &&
      other.currencyCode == currencyCode &&
      other.languageCode == languageCode &&
      other.keywords == keywords &&
      other.page == page &&
      other.minimumOrders == minimumOrders &&
      other.minimumCommissionPercent == minimumCommissionPercent &&
      other.minimumDiscountPercent == minimumDiscountPercent &&
      other.includeZeroCommission == includeZeroCommission;

  @override
  int get hashCode => Object.hash(
    countryCode,
    currencyCode,
    languageCode,
    keywords,
    page,
    minimumOrders,
    minimumCommissionPercent,
    minimumDiscountPercent,
    includeZeroCommission,
  );
}

/// Reads AliExpress discovery candidates without exposing transport to the UI.
abstract interface class AliDiscoverRepository {
  /// Returns one page of candidates matching [query].
  Future<AliDiscoverResponse> search(DiscoveryQuery query);
}

/// Supabase implementation of the curator discovery boundary.
class SupabaseAliDiscoverRepository implements AliDiscoverRepository {
  /// Creates a repository using the initialized Supabase client.
  const SupabaseAliDiscoverRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AliDiscoverResponse> search(DiscoveryQuery query) async {
    final response = await _client.functions.invoke(
      'ali-discover',
      body: query.toJson(),
    );
    final data = response.data;
    if (data is Map<Object?, Object?> &&
        data['error'] is Map<Object?, Object?>) {
      final error = data['error'] as Map<Object?, Object?>;
      throw AliIngestException(
        error['message'] is String
            ? error['message'] as String
            : 'Discovery failed.',
      );
    }
    try {
      return AliDiscoverResponse.fromJson(data);
    } on FormatException {
      throw const AliIngestException(
        'The backend returned an invalid discovery result.',
      );
    }
  }
}
