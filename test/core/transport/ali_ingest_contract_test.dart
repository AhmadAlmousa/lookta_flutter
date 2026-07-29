import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/transport/ali_ingest_contract.dart';

void main() {
  group('AliIngestResponse', () {
    test('parses the bounded curator source preview', () {
      final response = AliIngestResponse.fromJson(_responseJson());

      check(response.source.productId).equals('1005008801200123');
      check(response.source.canonicalUrl.host).equals('www.aliexpress.com');
      check(response.content.sourceTitle).equals('Desk lamp');
      check(response.media).length.equals(1);
      check(response.variants).length.equals(1);
      check(response.completeness.requiresEditorReview).isTrue();
    });

    test('rejects a preview that claims human review is unnecessary', () {
      final json = _responseJson();
      final completeness = json['completeness']! as Map<String, Object?>;
      completeness['requires_editor_review'] = false;

      expect(() => AliIngestResponse.fromJson(json), throwsFormatException);
    });

    test('reads the mapped category, and tolerates its absence', () {
      final json = _responseJson();
      final source = json['source']! as Map<String, Object?>;
      source['mapped_category_id'] = 'd1f3b1e2-0f2a-4c8b-9a1e-5f7c2b8d4a60';

      check(
        AliIngestResponse.fromJson(json).source.mappedCategoryId,
      ).equals('d1f3b1e2-0f2a-4c8b-9a1e-5f7c2b8d4a60');
      // An older deployment answers without the field at all, and the
      // curator's own choice stands.
      check(
        AliIngestResponse.fromJson(_responseJson()).source.mappedCategoryId,
      ).isNull();
    });

    test('refuses a mapped category that is not an identifier', () {
      final json = _responseJson();
      final source = json['source']! as Map<String, Object?>;
      source['mapped_category_id'] = 'lighting';

      expect(() => AliIngestResponse.fromJson(json), throwsFormatException);
    });

    test('rejects non-HTTPS media candidates', () {
      final json = _responseJson();
      json['media'] = <Object?>['http://images.example.com/lamp.jpg'];

      expect(() => AliIngestResponse.fromJson(json), throwsFormatException);
    });

    test('an affiliate-only preview still parses', () {
      // Every Dropshipping field is absent when no grant answered, which is
      // also what a deployment whose function is older than its client sends.
      // None of them may turn a good import into a parse failure.
      final response = AliIngestResponse.fromJson(_responseJson());

      check(response.properties).isEmpty();
      check(response.store).isNull();
      check(response.video).isNull();
      check(response.sourcePayload).isEmpty();
      check(response.price).isNull();
    });

    test('reads the Dropshipping preview a live grant produces', () {
      final json = _responseJson();
      json['properties'] = <Object?>[
        <String, Object?>{'name': 'Material', 'value': 'Brass'},
      ];
      json['store'] = <String, Object?>{
        'name': 'Example Lighting',
        'country_code': 'CN',
      };
      json['video'] = 'https://video.example.com/clip.mp4';
      json['source_payload'] = <String, Object?>{'subject': 'Desk lamp'};
      json['price'] = <String, Object?>{'amount': 18.42, 'currency': 'USD'};

      final response = AliIngestResponse.fromJson(json);
      check(response.properties).length.equals(1);
      check(response.properties.first.value).equals('Brass');
      check(response.store!.countryCode).equals('CN');
      check(response.video!.host).equals('video.example.com');
      check(response.sourcePayload).length.equals(1);
      check(response.price!.amount).equals(18.42);
      check(response.price!.currency).equals('USD');
    });

    test('refuses source evidence that is not an object', () {
      // A bare string or an array here would reach `create_product_draft`,
      // which refuses it — better to fail where the message names the field.
      final json = _responseJson();
      json['source_payload'] = <Object?>['subject'];

      expect(() => AliIngestResponse.fromJson(json), throwsFormatException);
    });

    test('refuses a store country that is not a country', () {
      final json = _responseJson();
      json['store'] = <String, Object?>{'name': 'X', 'country_code': 'China'};

      expect(() => AliIngestResponse.fromJson(json), throwsFormatException);
    });
  });
}

Map<String, Object?> _responseJson() => <String, Object?>{
  'source': <String, Object?>{
    'product_id': '1005008801200123',
    'canonical_url': 'https://www.aliexpress.com/item/1005008801200123.html',
  },
  'content': <String, Object?>{
    'source_title': 'Desk lamp',
    'source_description': null,
  },
  'trust': <String, Object?>{
    'positive_feedback_percent': '97.5',
    'orders_30d': 104,
  },
  'media': <Object?>['https://images.example.com/lamp.jpg'],
  'variants': <Object?>[
    <String, Object?>{'color': 'cream'},
  ],
  'completeness': <String, Object?>{
    'has_title': true,
    'has_media': true,
    'requires_editor_review': true,
  },
};
