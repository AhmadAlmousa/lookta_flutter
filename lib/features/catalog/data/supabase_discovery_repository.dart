import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/retry_policy.dart';
import '../../../core/transport/contract_validation.dart';
import '../domain/block_style.dart';
import '../domain/catalog_item.dart';
import '../domain/discovery_models.dart';
import 'discovery_repository.dart';
import 'supabase_catalog_repository.dart';

/// Reads stable localized discovery RPCs from Supabase.
class SupabaseDiscoveryRepository implements DiscoveryRepository {
  /// Creates a repository for one active language and display currency.
  SupabaseDiscoveryRepository(
    this._client, {
    required this.languageCode,
    required this.displayCurrency,
    this.countryCode,
    RetryPolicy? retryPolicy,
  }) : _retryPolicy = retryPolicy ?? const RetryPolicy();

  final SupabaseClient _client;
  final RetryPolicy _retryPolicy;

  /// Active interface language.
  final String languageCode;

  /// Active ISO 4217 display currency.
  final String displayCurrency;

  /// Shipping country, which selects the composed Home for that market.
  ///
  /// Null asks for the default layout outright. A country nobody has composed
  /// a Home for resolves to that same default on the server, so this is never
  /// the difference between a Home and a blank screen.
  final String? countryCode;

  @override
  Future<HomeDiscovery> fetchHome() async {
    final response = await _rpc('home_sections_locale', <String, Object?>{
      'p_language_code': languageCode,
      'p_currency_code': displayCurrency,
      'p_country_code': countryCode,
    });
    final json = ContractValidation.object(response, 'home discovery');
    return HomeDiscovery(
      categories: _categories(json['categories']),
      sections: _sections(json['sections']),
      trending: SupabaseCatalogItemMapper.listFromResponse(json['trending']),
    );
  }

  @override
  Future<CatalogPage> search(CatalogSearchRequest request) async {
    final filters = request.filters;
    final response = await _rpc('catalog_search_locale', <String, Object?>{
      'p_query': request.query,
      'p_language_code': request.languageCode,
      'p_currency_code': request.displayCurrency,
      'p_category_slug': filters.categorySlug,
      'p_tag_slug': filters.tagSlug,
      'p_sort': filters.sort.name,
      'p_min_price': filters.minimumPrice,
      'p_max_price': filters.maximumPrice,
      'p_min_curator_rating': filters.minimumCuratorRating,
      'p_limit': request.limit,
      'p_offset': request.offset,
    });
    return _page(response);
  }

  @override
  Future<EditorialDestination?> fetchEditorial(
    EditorialKey key, {
    int offset = 0,
    int limit = 12,
  }) async {
    if (key.kind == EditorialKind.curator &&
        !ContractValidation.isUuid(key.identifier)) {
      return null;
    }
    final (functionName, identifierName) = switch (key.kind) {
      EditorialKind.category => ('category_facets_locale', 'p_category_slug'),
      EditorialKind.collection => (
        'collection_public_locale',
        'p_collection_slug',
      ),
      EditorialKind.campaign => ('campaign_public_locale', 'p_campaign_slug'),
      EditorialKind.curator => ('curator_public', 'p_curator_id'),
    };
    final response = await _rpc(functionName, <String, Object?>{
      identifierName: key.identifier,
      'p_language_code': languageCode,
      'p_currency_code': displayCurrency,
      'p_limit': limit,
      'p_offset': offset,
    });
    if (response == null) {
      return null;
    }
    final json = ContractValidation.object(response, 'editorial destination');
    final page = _page(json['page']);
    return EditorialDestination(
      key: key,
      id: ContractValidation.nullableString(json, 'id'),
      title: ContractValidation.requiredNonEmptyString(json, 'title'),
      description: ContractValidation.nullableString(json, 'description') ?? '',
      products: page.items,
      totalCount: page.totalCount,
      nextOffset: page.nextOffset,
      avatarUrl: ContractValidation.nullableString(json, 'avatar_url'),
      isFollowing: json['is_following'] == true,
    );
  }

  @override
  Future<void> setCuratorFollowed(
    String curatorId, {
    required bool followed,
  }) async {
    try {
      if (followed) {
        await _client.from('curator_follows').upsert(<String, Object?>{
          'user_id': _client.auth.currentUser?.id,
          'curator_id': curatorId,
        });
      } else {
        await _client
            .from('curator_follows')
            .delete()
            .eq('curator_id', curatorId);
      }
    } on PostgrestException catch (error) {
      throw _failure('The curator follow could not be synchronized.', error);
    }
  }

  @override
  Future<List<CatalogItem>> fetchFollowingFeed({int limit = 12}) async {
    final response = await _rpc('following_feed_locale', <String, Object?>{
      'p_language_code': languageCode,
      'p_currency_code': displayCurrency,
      'p_limit': limit,
    });
    return SupabaseCatalogItemMapper.listFromResponse(response);
  }

  Future<Object?> _rpc(
    String functionName,
    Map<String, Object?> parameters,
  ) async {
    try {
      return await _retryPolicy.execute(
        () => _client.rpc<Object?>(functionName, params: parameters),
        shouldRetry: (error) => error is PostgrestException,
      );
    } on PostgrestException catch (error) {
      throw _failure('Discovery content is temporarily unavailable.', error);
    } on FormatException catch (error) {
      throw _failure('Discovery content returned an invalid response.', error);
    }
  }

  CatalogPage _page(Object? response) {
    final json = ContractValidation.object(response, 'catalog page');
    final totalCount = _requiredNonNegativeInteger(json, 'total_count');
    final nextOffset = _nullableNonNegativeInteger(json, 'next_offset');
    return CatalogPage(
      items: SupabaseCatalogItemMapper.listFromResponse(json['items']),
      totalCount: totalCount,
      nextOffset: nextOffset,
    );
  }

  List<DiscoveryCategory> _categories(Object? response) {
    if (response is! List<Object?>) {
      throw const FormatException('Expected a category array.');
    }
    return List<DiscoveryCategory>.unmodifiable(
      response.map((value) {
        final json = ContractValidation.object(value, 'category');
        return DiscoveryCategory(
          id: ContractValidation.requiredUuid(json, 'id'),
          slug: ContractValidation.requiredNonEmptyString(json, 'slug'),
          name: ContractValidation.requiredNonEmptyString(json, 'name'),
          description:
              ContractValidation.nullableString(json, 'description') ?? '',
          emoji: ContractValidation.nullableString(json, 'emoji'),
          productCount: _requiredNonNegativeInteger(json, 'product_count'),
        );
      }),
    );
  }

  List<DiscoverySection> _sections(Object? response) {
    if (response is! List<Object?>) {
      throw const FormatException('Expected a homepage section array.');
    }
    return List<DiscoverySection>.unmodifiable(
      response.map((value) {
        final json = ContractValidation.object(value, 'homepage section');
        return DiscoverySection(
          id: ContractValidation.requiredUuid(json, 'id'),
          title: ContractValidation.requiredNonEmptyString(json, 'title'),
          kind: ContractValidation.requiredNonEmptyString(json, 'kind'),
          description:
              ContractValidation.nullableString(json, 'description') ?? '',
          products: SupabaseCatalogItemMapper.listFromResponse(
            json['products'],
          ),
          destination: ContractValidation.nullableString(json, 'destination'),
          // Absent rather than required, so this build reads a layout composed
          // before blocks existed as a column of full-width rails — which is
          // what such a layout is.
          presentation: BlockPresentation.fromName(
            ContractValidation.nullableString(json, 'presentation'),
          ),
          columnSpan: _nullableNonNegativeInteger(json, 'column_span') ?? 12,
          rowSpan: _nullableNonNegativeInteger(json, 'row_span') ?? 1,
          media: BlockMedia.fromJson(json['media']),
          style: BlockStyle.fromJson(json['style']),
        );
      }),
    );
  }

  int _requiredNonNegativeInteger(Map<String, Object?> json, String fieldName) {
    final value = _nullableNonNegativeInteger(json, fieldName);
    if (value == null) {
      throw FormatException('Expected "$fieldName" to be an integer.');
    }
    return value;
  }

  int? _nullableNonNegativeInteger(
    Map<String, Object?> json,
    String fieldName,
  ) {
    return switch (json[fieldName]) {
      null => null,
      final int value when value >= 0 => value,
      _ => throw FormatException(
        'Expected "$fieldName" to be a non-negative integer.',
      ),
    };
  }

  AppFailure _failure(String message, Object cause) => AppFailure(
    code: AppFailureCode.unavailable,
    message: message,
    retryable: true,
    cause: cause,
  );
}
