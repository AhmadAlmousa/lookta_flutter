import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/transport/affiliate_link_contract.dart';

void main() {
  group('AffiliateLinkRequest', () {
    test('serializes the bounded Edge Function request', () {
      final request = AffiliateLinkRequest(
        productId: _uuid,
        idempotencyKey: _secondUuid,
        anonymousSessionId: _thirdUuid,
        campaignId: _fourthUuid,
        placement: 'product_detail',
        countryCode: 'SA',
        currencyCode: 'SAR',
      );

      check(request.toJson()).deepEquals(<String, Object?>{
        'product_id': _uuid,
        'idempotency_key': _secondUuid,
        'anonymous_session_id': _thirdUuid,
        'campaign_id': _fourthUuid,
        'placement': 'product_detail',
        'country_code': 'SA',
        'currency_code': 'SAR',
      });
    });

    test('rejects invalid market context before a request is sent', () {
      expect(
        () => AffiliateLinkRequest(
          productId: _uuid,
          idempotencyKey: _secondUuid,
          placement: 'product_detail',
          countryCode: 'sa',
          currencyCode: 'SAR',
        ),
        throwsFormatException,
      );
    });
  });

  group('AffiliateLinkResponse', () {
    test('parses an approved server destination', () {
      final response = AffiliateLinkResponse.fromJson(<String, Object?>{
        'destination_url': 'https://s.click.aliexpress.com/e/example',
        'click_id': _secondUuid,
        'generated_at': '2026-07-24T09:30:00.000Z',
      });

      check(response.destinationUrl.host).equals('s.click.aliexpress.com');
      check(response.clickId).equals(_secondUuid);
      check(response.generatedAt.isUtc).isTrue();
    });

    test('rejects unknown fields and non-HTTPS destinations', () {
      expect(
        () => AffiliateLinkResponse.fromJson(<String, Object?>{
          'destination_url': 'http://example.com',
          'click_id': _secondUuid,
          'generated_at': '2026-07-24T09:30:00.000Z',
        }),
        throwsFormatException,
      );
      expect(
        () => AffiliateLinkResponse.fromJson(<String, Object?>{
          'destination_url': 'https://example.com',
          'click_id': _secondUuid,
          'generated_at': '2026-07-24T09:30:00.000Z',
          'debug': true,
        }),
        throwsFormatException,
      );
    });
  });
}

const _uuid = '1d7df0ed-ec9d-4bd1-8cb0-58f8f7ed08df';
const _secondUuid = '0b22c8af-3429-4e70-9d17-5ba4c5c19f90';
const _thirdUuid = '6d7db5f4-83f7-4bca-9cf7-2e2c18b3c4bd';
const _fourthUuid = '8ee9f9de-4073-4cb2-9304-44dd5a06d9c2';
