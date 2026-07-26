import '../../../core/transport/contract_validation.dart';

/// Shopper interactions the backend records against a product.
///
/// The names match the server's `product_event_type` enum exactly, because the
/// value is passed straight to `log_product_event_context`.
enum ProductEventType {
  /// The product page was opened.
  view,

  /// The product was added to the shortlist.
  save,

  /// The product was removed from the shortlist.
  unsave,

  /// The shopper tapped through to AliExpress.
  outboundBuyTap,

  /// The product was shared.
  share;

  /// Server enum value for this event.
  String get wireName => switch (this) {
    ProductEventType.view => 'view',
    ProductEventType.save => 'save',
    ProductEventType.unsave => 'unsave',
    ProductEventType.outboundBuyTap => 'outbound_buy_tap',
    ProductEventType.share => 'share',
  };

  static ProductEventType? _fromWire(String? value) => switch (value) {
    'view' => ProductEventType.view,
    'save' => ProductEventType.save,
    'unsave' => ProductEventType.unsave,
    'outbound_buy_tap' => ProductEventType.outboundBuyTap,
    'share' => ProductEventType.share,
    _ => null,
  };
}

/// One recorded interaction with its full attribution context.
class ProductEvent {
  /// Creates an interaction record.
  const ProductEvent({
    required this.idempotencyKey,
    required this.productId,
    required this.type,
    required this.placement,
    required this.countryCode,
    required this.currencyCode,
    this.anonymousSessionId,
    this.campaignId,
  });

  /// Restores a queued event from its stored JSON.
  factory ProductEvent.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'product event');
    final type = ProductEventType._fromWire(
      ContractValidation.nullableString(json, 'p_event_type'),
    );
    if (type == null) {
      throw const FormatException('Unknown product event type.');
    }
    return ProductEvent(
      idempotencyKey: ContractValidation.requiredUuid(
        json,
        'p_idempotency_key',
      ),
      productId: ContractValidation.requiredUuid(json, 'p_product_id'),
      type: type,
      placement: ContractValidation.requiredNonEmptyString(json, 'p_placement'),
      countryCode: ContractValidation.requiredNonEmptyString(
        json,
        'p_country_code',
      ),
      currencyCode: ContractValidation.requiredNonEmptyString(
        json,
        'p_currency_code',
      ),
      anonymousSessionId: ContractValidation.nullableString(
        json,
        'p_anonymous_session_id',
      ),
      campaignId: ContractValidation.nullableString(json, 'p_campaign_id'),
    );
  }

  /// Key that makes replaying this event safe.
  final String idempotencyKey;

  /// Product the interaction belongs to.
  final String productId;

  /// What the shopper did.
  final ProductEventType type;

  /// Where in the product experience the interaction started.
  final String placement;

  /// Shipping country in effect at the time.
  final String countryCode;

  /// Display currency in effect at the time.
  final String currencyCode;

  /// Anonymous session, when the shopper is signed out.
  final String? anonymousSessionId;

  /// Campaign attribution, when the entry point carried one.
  final String? campaignId;

  /// Serializes to the `log_product_event_context` parameter names.
  Map<String, Object?> toJson() => <String, Object?>{
    'p_idempotency_key': idempotencyKey,
    'p_product_id': productId,
    'p_event_type': type.wireName,
    'p_anonymous_session_id': anonymousSessionId,
    'p_placement': placement,
    'p_campaign_id': campaignId,
    'p_country_code': countryCode,
    'p_currency_code': currencyCode,
  };
}
