import 'contract_validation.dart';

/// Schema-aligned payload used to request a server-generated affiliate link.
final class AffiliateLinkRequest {
  /// Creates a valid affiliate-link request.
  AffiliateLinkRequest({
    required this.productId,
    required this.idempotencyKey,
    required this.placement,
    required this.countryCode,
    required this.currencyCode,
    this.anonymousSessionId,
    this.campaignId,
  }) {
    ContractValidation.requiredUuid(<String, Object?>{
      'value': productId,
    }, 'value');
    ContractValidation.requiredUuid(<String, Object?>{
      'value': idempotencyKey,
    }, 'value');
    if (anonymousSessionId case final value?) {
      ContractValidation.requiredUuid(<String, Object?>{
        'value': value,
      }, 'value');
    }
    if (campaignId case final value?) {
      ContractValidation.requiredUuid(<String, Object?>{
        'value': value,
      }, 'value');
    }
    if (placement.isEmpty || placement.length > 80) {
      throw ArgumentError.value(
        placement,
        'placement',
        'must be 1–80 characters',
      );
    }
    ContractValidation.countryCode(countryCode, 'countryCode');
    ContractValidation.currencyCode(currencyCode, 'currencyCode');
  }

  /// Approved product identifier.
  final String productId;

  /// Per-action idempotency key.
  final String idempotencyKey;

  /// Anonymous session identifier, when the shopper is signed out.
  final String? anonymousSessionId;

  /// Active campaign attribution, when applicable.
  final String? campaignId;

  /// Product-page placement that initiated the action.
  final String placement;

  /// Current shipping-country context.
  final String countryCode;

  /// Current display-currency context.
  final String currencyCode;

  /// Serializes this request using the Edge Function's snake-case contract.
  Map<String, Object?> toJson() => <String, Object?>{
    'product_id': productId,
    'idempotency_key': idempotencyKey,
    'anonymous_session_id': ?anonymousSessionId,
    'campaign_id': ?campaignId,
    'placement': placement,
    'country_code': countryCode,
    'currency_code': currencyCode,
  };
}

/// Validated response returned by the `affiliate-link` Edge Function.
final class AffiliateLinkResponse {
  /// Creates a parsed affiliate-link response.
  const AffiliateLinkResponse({
    required this.destinationUrl,
    required this.clickId,
    required this.generatedAt,
  });

  /// Parses the closed Edge Function response contract.
  factory AffiliateLinkResponse.fromJson(Object? value) {
    const fields = <String>{'destination_url', 'click_id', 'generated_at'};
    final json = ContractValidation.object(value, 'affiliate-link response');
    ContractValidation.requireFields(json, fields, 'affiliate-link response');
    ContractValidation.rejectUnknownFields(
      json,
      fields,
      'affiliate-link response',
    );
    return AffiliateLinkResponse(
      destinationUrl: ContractValidation.requiredHttpsUri(
        json,
        'destination_url',
      ),
      clickId: ContractValidation.requiredUuid(json, 'click_id'),
      generatedAt: ContractValidation.requiredDateTime(json, 'generated_at'),
    );
  }

  /// Server-approved outbound destination.
  final Uri destinationUrl;

  /// Idempotent affiliate-click identifier.
  final String clickId;

  /// Server generation timestamp.
  final DateTime generatedAt;
}
