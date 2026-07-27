import 'contract_validation.dart';

/// Typed result of the curator-only `ali-discover` candidate feed.
final class AliDiscoverResponse {
  /// Creates a parsed discovery page.
  const AliDiscoverResponse({
    required this.market,
    required this.page,
    required this.items,
  });

  /// Parses the closed `ali-discover` response contract.
  factory AliDiscoverResponse.fromJson(Object? value) {
    const fields = <String>{'market', 'page', 'items'};
    final json = ContractValidation.object(value, 'ali-discover response');
    ContractValidation.requireFields(json, fields, 'ali-discover response');
    ContractValidation.rejectUnknownFields(
      json,
      fields,
      'ali-discover response',
    );
    final items = json['items'];
    if (items is! List<Object?> || items.length > 50) {
      throw const FormatException('Expected "items" to be a bounded array.');
    }
    return AliDiscoverResponse(
      market: AliDiscoverMarket.fromJson(json['market']),
      page: AliDiscoverPage.fromJson(json['page']),
      items: List.unmodifiable(items.map(AliDiscoverCandidate.fromJson)),
    );
  }

  /// Market the provider actually quoted for.
  final AliDiscoverMarket market;

  /// Position of this page within the provider's own result set.
  final AliDiscoverPage page;

  /// Candidates that passed the curator's thresholds, best commission first.
  final List<AliDiscoverCandidate> items;
}

/// Market context a discovery page was resolved in.
final class AliDiscoverMarket {
  /// Creates a parsed market context.
  const AliDiscoverMarket({
    required this.countryCode,
    required this.currencyCode,
    required this.requestedCurrencyCode,
  });

  /// Parses the market object.
  factory AliDiscoverMarket.fromJson(Object? value) {
    const fields = <String>{
      'country_code',
      'currency_code',
      'requested_currency_code',
    };
    final json = ContractValidation.object(value, 'ali-discover market');
    ContractValidation.requireFields(json, fields, 'ali-discover market');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-discover market');
    return AliDiscoverMarket(
      countryCode: ContractValidation.countryCode(
        ContractValidation.requiredNonEmptyString(json, 'country_code'),
        'country_code',
      ),
      currencyCode: ContractValidation.currencyCode(
        ContractValidation.requiredNonEmptyString(json, 'currency_code'),
        'currency_code',
      ),
      requestedCurrencyCode: ContractValidation.currencyCode(
        ContractValidation.requiredNonEmptyString(
          json,
          'requested_currency_code',
        ),
        'requested_currency_code',
      ),
    );
  }

  /// Shipping destination the candidates were filtered for.
  final String countryCode;

  /// Currency the provider quoted in.
  final String currencyCode;

  /// Currency the workspace asked for.
  final String requestedCurrencyCode;

  /// Whether the provider could not quote in the requested currency.
  ///
  /// No GCC currency is on the provider's list, so this is normally true for
  /// the primary market; the surface says so rather than relabelling a USD
  /// price as riyals.
  bool get isCurrencySubstituted => currencyCode != requestedCurrencyCode;
}

/// Paging state of one discovery request.
final class AliDiscoverPage {
  /// Creates a parsed page position.
  const AliDiscoverPage({
    required this.number,
    required this.hasMore,
    required this.totalRecords,
  });

  /// Parses the page object.
  factory AliDiscoverPage.fromJson(Object? value) {
    const fields = <String>{'number', 'total_records', 'has_more'};
    final json = ContractValidation.object(value, 'ali-discover page');
    ContractValidation.requireFields(json, const {
      'number',
      'has_more',
    }, 'ali-discover page');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-discover page');
    final number = json['number'];
    if (number is! int || number < 1) {
      throw const FormatException('Expected "number" to be a page number.');
    }
    return AliDiscoverPage(
      number: number,
      hasMore: ContractValidation.requiredBoolean(json, 'has_more'),
      totalRecords: ContractValidation.nullableNumber(json, 'total_records'),
    );
  }

  /// One-based page number.
  final int number;

  /// Whether the provider reports a further page.
  final bool hasMore;

  /// Records the provider matched before the curator's thresholds applied.
  final double? totalRecords;
}

/// One AliExpress product a curator could import.
final class AliDiscoverCandidate {
  /// Creates a parsed candidate.
  const AliDiscoverCandidate({
    required this.productId,
    required this.productUrl,
    required this.title,
    required this.imageUrl,
    required this.shopName,
    required this.categoryName,
    required this.priceAmount,
    required this.priceCurrency,
    required this.originalPriceAmount,
    required this.discountPercent,
    required this.commissionPercent,
    required this.hotProductCommissionPercent,
    required this.orders30d,
    required this.positiveFeedbackPercent,
  });

  /// Parses one candidate object.
  factory AliDiscoverCandidate.fromJson(Object? value) {
    const fields = <String>{
      'product_id',
      'product_url',
      'title',
      'image_url',
      'shop_name',
      'category_name',
      'price_amount',
      'price_currency',
      'original_price_amount',
      'discount_percent',
      'commission_percent',
      'hot_product_commission_percent',
      'orders_30d',
      'positive_feedback_percent',
    };
    final json = ContractValidation.object(value, 'ali-discover candidate');
    ContractValidation.requireFields(json, const {
      'product_id',
      'product_url',
    }, 'ali-discover candidate');
    ContractValidation.rejectUnknownFields(
      json,
      fields,
      'ali-discover candidate',
    );
    final imageUrl = ContractValidation.nullableString(json, 'image_url');
    return AliDiscoverCandidate(
      productId: ContractValidation.requiredNonEmptyString(
        json,
        'product_id',
        maximumLength: 20,
      ),
      productUrl: ContractValidation.requiredHttpsUri(json, 'product_url'),
      title: ContractValidation.nullableString(json, 'title'),
      // A non-HTTPS thumbnail is dropped rather than refused: the candidate is
      // still importable without a picture.
      imageUrl: imageUrl == null ? null : _httpsOrNull(imageUrl),
      shopName: ContractValidation.nullableString(json, 'shop_name'),
      categoryName: ContractValidation.nullableString(json, 'category_name'),
      priceAmount: ContractValidation.nullableNumber(json, 'price_amount'),
      priceCurrency: ContractValidation.nullableString(json, 'price_currency'),
      originalPriceAmount: ContractValidation.nullableNumber(
        json,
        'original_price_amount',
      ),
      discountPercent: ContractValidation.nullableNumber(
        json,
        'discount_percent',
      ),
      commissionPercent: ContractValidation.nullableNumber(
        json,
        'commission_percent',
      ),
      hotProductCommissionPercent: ContractValidation.nullableNumber(
        json,
        'hot_product_commission_percent',
      ),
      orders30d: ContractValidation.nullableNumber(json, 'orders_30d'),
      positiveFeedbackPercent: ContractValidation.nullableNumber(
        json,
        'positive_feedback_percent',
      ),
    );
  }

  /// AliExpress product identifier.
  final String productId;

  /// Canonical AliExpress product address the import re-fetches.
  final Uri productUrl;

  /// Provider title in the requested language.
  final String? title;

  /// Provider thumbnail, when one is available over HTTPS.
  final Uri? imageUrl;

  /// Provider shop name.
  final String? shopName;

  /// Provider category name, which is source data, not a Lookta category.
  final String? categoryName;

  /// Current price in [priceCurrency].
  final double? priceAmount;

  /// Currency of the quoted prices.
  final String? priceCurrency;

  /// Price before the provider's discount.
  final double? originalPriceAmount;

  /// Discount the provider states, or one derived from the two prices.
  final double? discountPercent;

  /// Commission that applies in the requested country.
  final double? commissionPercent;

  /// Hot-product commission, reported separately because the payload never
  /// says whether this record is a hot product.
  final double? hotProductCommissionPercent;

  /// Provider sales volume over the last 30 days.
  final double? orders30d;

  /// Provider positive-feedback percentage.
  final double? positiveFeedbackPercent;
}

Uri? _httpsOrNull(String value) {
  final uri = Uri.tryParse(value);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? uri
      : null;
}
