import 'package:lookta/core/transport/ali_ingest_contract.dart';
import 'package:lookta/features/operations/data/ali_ingest_repository.dart';

/// The `ali-ingest` Edge Function, answering from memory.
///
/// Responses are held in the function's own wire shape and parsed by the same
/// `AliIngestResponse.fromJson` the live repository uses, so a journey
/// exercises the real closed-contract validation rather than hand-built domain
/// objects that can drift from what the function actually returns.
class FakeAliIngestRepository implements AliIngestRepository {
  /// Creates a fake that knows about no source yet.
  FakeAliIngestRepository();

  /// Prepared responses, keyed by the AliExpress product identifier.
  final Map<String, Map<String, Object?>> responses =
      <String, Map<String, Object?>>{};

  /// Every URL this run asked the function about, in order.
  final List<String> requests = <String>[];

  /// Teaches the fake one source, and returns the identifier it answers to.
  ///
  /// The values mirror a real preview: a canonical URL the function
  /// revalidated, provider media on an approved host, one imported option, and
  /// the frozen `source_payload` that becomes the drift baseline.
  String addSource({
    required String productId,
    String? sourceTitle = 'Brass desk lamp',
    int mediaCount = 3,
    int variantCount = 2,
  }) {
    responses[productId] = <String, Object?>{
      'source': <String, Object?>{
        'product_id': productId,
        'canonical_url': 'https://www.aliexpress.com/item/$productId.html',
      },
      'content': <String, Object?>{
        'source_title': sourceTitle,
        'source_description': 'Provider copy nobody publishes as it stands.',
      },
      'trust': <String, Object?>{
        'positive_feedback_percent': '97.4',
        'orders_30d': 412,
      },
      'media': <String>[
        for (var index = 1; index <= mediaCount; index++)
          'https://ae01.alicdn.com/kf/$productId-$index.jpg',
      ],
      'variants': <Map<String, Object?>>[
        for (var index = 1; index <= variantCount; index++)
          <String, Object?>{
            'source_variant_id': '$productId-sku-$index',
            'default_label': 'Option $index',
            'image_url': 'https://ae01.alicdn.com/kf/$productId-$index.jpg',
            'price_amount': 18.5 + index,
            'price_currency': 'USD',
            'sort_order': index - 1,
            'is_available': true,
          },
      ],
      'completeness': <String, Object?>{
        'has_title': sourceTitle != null,
        'has_media': mediaCount > 0,
        // The contract refuses anything else, and so does the function: no
        // import may ever claim it needs no human review.
        'requires_editor_review': true,
      },
      'properties': <Map<String, Object?>>[
        <String, Object?>{'name': 'Material', 'value': 'Brass'},
      ],
      'store': <String, Object?>{'name': 'Lantern Works', 'country_code': 'CN'},
      'source_payload': <String, Object?>{
        'product_id': productId,
        'price': 18.5,
      },
      'price': <String, Object?>{'amount': 18.5, 'currency': 'USD'},
    };
    return productId;
  }

  @override
  Future<AliIngestResponse> preview(String sourceUrl) async {
    requests.add(sourceUrl);
    final response = responses.entries
        .where((entry) => sourceUrl.contains(entry.key))
        .firstOrNull
        ?.value;
    if (response == null) {
      // What the function answers for a URL it cannot resolve: an error
      // envelope the repository turns into this exception. A fake that
      // invented a product for every address would prove nothing about the
      // page's failure state.
      throw const AliIngestException('That source could not be read.');
    }
    return AliIngestResponse.fromJson(response);
  }
}
