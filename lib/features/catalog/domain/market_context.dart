import '../../../core/domain/money.dart';
import '../../../core/transport/contract_validation.dart';

/// Current market conditions for one product in one country and currency.
///
/// This is the parsed `ali-live` response. It is requested independently of
/// the editorial product record so a provider failure degrades one module of
/// the product page rather than the whole page.
class LiveMarket {
  /// Creates a live market observation.
  const LiveMarket({
    required this.countryCode,
    required this.currencyCode,
    required this.isAvailable,
    required this.observedAt,
    this.price,
    this.shipping,
    this.snapshotPrice,
    this.taxRate,
    this.deliveryMinDays,
    this.deliveryMaxDays,
    this.shipFromCountry,
  });

  /// Parses the `ali-live` Edge Function response.
  factory LiveMarket.fromJson(Object? value) {
    const requiredFields = <String>{
      'country_code',
      'currency_code',
      'is_available',
      'observed_at',
    };
    final json = ContractValidation.object(value, 'ali-live response');
    ContractValidation.requireFields(json, requiredFields, 'ali-live response');
    final currency = ContractValidation.requiredNonEmptyString(
      json,
      'currency_code',
    );
    ContractValidation.currencyCode(currency, 'currency_code');
    return LiveMarket(
      countryCode: ContractValidation.countryCode(
        ContractValidation.requiredNonEmptyString(json, 'country_code'),
        'country_code',
      ),
      currencyCode: currency,
      isAvailable: ContractValidation.requiredBoolean(json, 'is_available'),
      observedAt: ContractValidation.requiredDateTime(json, 'observed_at'),
      price: _money(json, 'price_amount', currency),
      shipping: _money(json, 'shipping_amount', currency),
      snapshotPrice: _money(json, 'snapshot_price_amount', currency),
      taxRate: ContractValidation.nullableNumber(json, 'tax_rate', minimum: 0),
      deliveryMinDays: ContractValidation.nullableNonNegativeInteger(
        json,
        'delivery_min_days',
      ),
      deliveryMaxDays: ContractValidation.nullableNonNegativeInteger(
        json,
        'delivery_max_days',
      ),
      shipFromCountry: ContractValidation.nullableString(
        json,
        'ship_from_country',
      ),
    );
  }

  /// Destination country this observation was quoted for.
  final String countryCode;

  /// Currency the amounts are denominated in.
  final String currencyCode;

  /// Whether the source still lists the product for this destination.
  final bool isAvailable;

  /// When the provider quote was taken, so the UI can judge freshness.
  final DateTime observedAt;

  /// Current source price including tax, when quoted.
  final Money? price;

  /// Shipping cost, where zero means free shipping.
  final Money? shipping;

  /// Price recorded on the curator's accepted snapshot, for comparison.
  final Money? snapshotPrice;

  /// Tax rate applied by the source, when returned.
  final double? taxRate;

  /// Fastest estimated delivery in days.
  final int? deliveryMinDays;

  /// Slowest estimated delivery in days.
  final int? deliveryMaxDays;

  /// Country the item ships from, when returned.
  final String? shipFromCountry;

  /// Whether shipping is quoted and free.
  bool get hasFreeShipping => shipping?.minorUnits == 0;

  /// Whether this observation carries anything worth badging on a card.
  ///
  /// An unavailable product has no delivery to promise, and an observation with
  /// neither a shipping cost nor an estimate would badge only its own age.
  bool get hasMarketBadge =>
      isAvailable && (shipping != null || deliveryMinDays != null);

  /// Whether the current price is at least five percent below the snapshot.
  ///
  /// The threshold keeps the price-drop pill factual — a one-riyal movement is
  /// not news, and showing it would manufacture urgency.
  bool get hasMeaningfulPriceDrop {
    final current = price?.minorUnits;
    final previous = snapshotPrice?.minorUnits;
    if (current == null || previous == null || previous <= 0) {
      return false;
    }
    return current <= previous * 0.95;
  }
}

/// One promotion or coupon applicable to a product in the selected country.
class PromotionOffer {
  /// Creates a promotion offer.
  const PromotionOffer({
    required this.productId,
    required this.benefit,
    this.code,
    this.title,
    this.minimumPurchase,
    this.endsAt,
  });

  /// Parses one `offers[]` entry of the `ali-promotion` response.
  factory PromotionOffer.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'promotion offer');
    final endsAt = ContractValidation.nullableString(json, 'ends_at');
    return PromotionOffer(
      productId: ContractValidation.requiredUuid(json, 'product_id'),
      benefit: ContractValidation.requiredNonEmptyString(json, 'benefit'),
      code: ContractValidation.nullableString(json, 'code'),
      title: ContractValidation.nullableString(json, 'title'),
      minimumPurchase: ContractValidation.nullableString(
        json,
        'minimum_purchase',
      ),
      endsAt: endsAt == null ? null : DateTime.tryParse(endsAt),
    );
  }

  /// Product the offer applies to.
  final String productId;

  /// Human-readable benefit, such as a money-off amount.
  final String benefit;

  /// Coupon code the shopper enters at checkout, when one is required.
  final String? code;

  /// Localized promotion description.
  final String? title;

  /// Minimum spend required, when the source states one.
  final String? minimumPurchase;

  /// Expiry, when known.
  final DateTime? endsAt;
}

/// The promotion result for a country, including unsupported destinations.
class PromotionResult {
  /// Creates a promotion result.
  const PromotionResult({
    required this.offers,
    required this.isSupportedCountry,
  });

  /// Parses the `ali-promotion` Edge Function response.
  factory PromotionResult.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'ali-promotion response');
    final offers = json['offers'];
    if (offers is! List<Object?>) {
      throw const FormatException('Expected "offers" to be an array.');
    }
    return PromotionResult(
      offers: List.unmodifiable(offers.map(PromotionOffer.fromJson)),
      isSupportedCountry: json['is_supported_country'] == true,
    );
  }

  /// Current, unexpired offers.
  final List<PromotionOffer> offers;

  /// Whether the source quotes promotions for the selected country at all.
  ///
  /// Distinguishing "no offers" from "this destination is not supported" keeps
  /// the empty state honest instead of implying the product has no deals.
  final bool isSupportedCountry;
}

Money? _money(Map<String, Object?> json, String amountField, String currency) {
  final amount = ContractValidation.nullableNumber(
    json,
    amountField,
    minimum: 0,
  );
  return amount == null
      ? null
      : Money(minorUnits: (amount * 100).round(), currency: currency);
}
