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
