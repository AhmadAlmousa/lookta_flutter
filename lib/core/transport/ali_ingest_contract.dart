import 'contract_validation.dart';

/// Typed result of the curator-only `ali-ingest` source preview.
final class AliIngestResponse {
  /// Creates a parsed source preview.
  const AliIngestResponse({
    required this.source,
    required this.content,
    required this.trust,
    required this.media,
    required this.variants,
    required this.completeness,
    this.properties = const <AliIngestProperty>[],
    this.store,
    this.video,
    this.sourcePayload = const <String, Object?>{},
    this.price,
  });

  /// Parses the closed `ali-ingest` response contract.
  factory AliIngestResponse.fromJson(Object? value) {
    const required = <String>{
      'source',
      'content',
      'trust',
      'media',
      'variants',
      'completeness',
    };
    // The Dropshipping fields are optional so a deployment whose function is
    // older than its client still parses: every one of them degrades to the
    // affiliate-only preview this contract described before decision 25.
    const fields = <String>{
      ...required,
      'properties',
      'store',
      'video',
      'source_payload',
      'price',
    };
    final json = ContractValidation.object(value, 'ali-ingest response');
    ContractValidation.requireFields(json, required, 'ali-ingest response');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest response');
    final video = json['video'];
    return AliIngestResponse(
      source: AliIngestSource.fromJson(json['source']),
      content: AliIngestContent.fromJson(json['content']),
      trust: AliIngestTrust.fromJson(json['trust']),
      media: _httpsUriList(json['media'], 'media', maximumItems: 24),
      variants: _boundedList(json['variants'], 'variants', maximumItems: 100),
      completeness: AliIngestCompleteness.fromJson(json['completeness']),
      properties: _properties(json['properties']),
      store: json['store'] == null
          ? null
          : AliIngestStore.fromJson(json['store']),
      video: video == null
          ? null
          : ContractValidation.requiredHttpsUri(<String, Object?>{
              'video': video,
            }, 'video'),
      sourcePayload: json['source_payload'] == null
          ? const <String, Object?>{}
          : ContractValidation.object(
              json['source_payload'],
              'ali-ingest source_payload',
            ),
      price: json['price'] == null
          ? null
          : AliIngestPrice.fromJson(json['price']),
    );
  }

  /// AliExpress source identity after server-side URL validation.
  final AliIngestSource source;

  /// Raw source-language content, which a curator must review.
  final AliIngestContent content;

  /// Provider trust metrics, kept opaque because their provider types vary.
  final AliIngestTrust trust;

  /// Bounded HTTPS source-media candidates.
  final List<Uri> media;

  /// Bounded provider variant payloads.
  ///
  /// Relayed verbatim into `create_product_draft`, which owns their shape and
  /// refuses anything else, so nothing here re-describes it.
  final List<Object?> variants;

  /// Explicit completeness flags for the safe editorial workflow.
  final AliIngestCompleteness completeness;

  /// Provider attributes, as read-only source evidence.
  ///
  /// Never written into `product_specs`: a spec's `field_id` points at a
  /// governed template field, and a provider attribute name is not one.
  final List<AliIngestProperty> properties;

  /// The selling store, when the Dropshipping application answered.
  final AliIngestStore? store;

  /// Provider video, when one was returned.
  final Uri? video;

  /// What the provider said at import, frozen for the drift comparison.
  ///
  /// Empty when no Dropshipping grant answered, which is the state every
  /// import was in before decision 25.
  final Map<String, Object?> sourcePayload;

  /// Provider price at import, frozen as the drift baseline.
  final AliIngestPrice? price;
}

/// The price a curator accepts as this product's baseline.
final class AliIngestPrice {
  /// Creates a parsed price.
  const AliIngestPrice({this.amount, this.currency});

  /// Parses the price portion of the response.
  factory AliIngestPrice.fromJson(Object? value) {
    const fields = <String>{'amount', 'currency'};
    final json = ContractValidation.object(value, 'ali-ingest price');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest price');
    final currency = ContractValidation.nullableString(json, 'currency');
    return AliIngestPrice(
      amount: ContractValidation.nullableNumber(json, 'amount'),
      currency: currency == null
          ? null
          : ContractValidation.currencyCode(currency, 'currency'),
    );
  }

  /// Provider amount, when one was returned.
  final double? amount;

  /// ISO 4217 code the amount is quoted in.
  final String? currency;
}

/// One provider attribute, shown beside the editor rather than written into it.
final class AliIngestProperty {
  /// Creates a source property.
  const AliIngestProperty({required this.name, required this.value});

  /// Provider attribute name.
  final String name;

  /// Provider attribute value.
  final String value;
}

/// The store a product is sold by, as the Dropshipping application reports it.
final class AliIngestStore {
  /// Creates a parsed store.
  const AliIngestStore({this.name, this.countryCode});

  /// Parses the store portion of the response.
  factory AliIngestStore.fromJson(Object? value) {
    const fields = <String>{'name', 'country_code'};
    final json = ContractValidation.object(value, 'ali-ingest store');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest store');
    final countryCode = ContractValidation.nullableString(json, 'country_code');
    return AliIngestStore(
      name: ContractValidation.nullableString(json, 'name'),
      countryCode: countryCode == null
          ? null
          : ContractValidation.countryCode(countryCode, 'country_code'),
    );
  }

  /// Store name, when the provider gave one.
  final String? name;

  /// Country the store dispatches from.
  final String? countryCode;
}

List<AliIngestProperty> _properties(Object? value) {
  if (value == null) return const <AliIngestProperty>[];
  if (value is! List<Object?> || value.length > 60) {
    throw const FormatException('Expected "properties" to be a bounded array.');
  }
  return List.unmodifiable(
    value.map((item) {
      final json = ContractValidation.object(item, 'ali-ingest property');
      return AliIngestProperty(
        name: ContractValidation.requiredNonEmptyString(
          json,
          'name',
          maximumLength: 120,
        ),
        value: ContractValidation.requiredNonEmptyString(
          json,
          'value',
          maximumLength: 400,
        ),
      );
    }),
  );
}

/// Source identity returned by `ali-ingest`.
final class AliIngestSource {
  /// Creates a parsed source identity.
  const AliIngestSource({
    required this.productId,
    required this.canonicalUrl,
    this.mappedCategoryId,
  });

  /// Parses the source portion of the response.
  factory AliIngestSource.fromJson(Object? value) {
    const required = <String>{'product_id', 'canonical_url'};
    const fields = <String>{...required, 'mapped_category_id'};
    final json = ContractValidation.object(value, 'ali-ingest source');
    ContractValidation.requireFields(json, required, 'ali-ingest source');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest source');
    final mappedCategoryId = ContractValidation.nullableString(
      json,
      'mapped_category_id',
    );
    if (mappedCategoryId != null &&
        !ContractValidation.isUuid(mappedCategoryId)) {
      throw const FormatException(
        'Expected "mapped_category_id" to be a category identifier.',
      );
    }
    return AliIngestSource(
      productId: ContractValidation.requiredNonEmptyString(
        json,
        'product_id',
        maximumLength: 100,
      ),
      canonicalUrl: ContractValidation.requiredHttpsUri(json, 'canonical_url'),
      mappedCategoryId: mappedCategoryId,
    );
  }

  /// Provider product identifier.
  final String productId;

  /// Revalidated canonical AliExpress URL.
  final Uri canonicalUrl;

  /// Lookta category an administrator mapped this source category to.
  ///
  /// Null when the provider gave no category, when that category has not been
  /// mapped yet, or when an older deployment answered without the field. In
  /// every one of those cases the importing curator's own choice stands.
  final String? mappedCategoryId;
}

/// Optional source-language fields returned by the provider.
final class AliIngestContent {
  /// Creates parsed source content.
  const AliIngestContent({
    required this.sourceTitle,
    required this.sourceDescription,
  });

  /// Parses the content portion of the response.
  factory AliIngestContent.fromJson(Object? value) {
    const fields = <String>{'source_title', 'source_description'};
    final json = ContractValidation.object(value, 'ali-ingest content');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest content');
    return AliIngestContent(
      sourceTitle: ContractValidation.nullableString(json, 'source_title'),
      sourceDescription: ContractValidation.nullableString(
        json,
        'source_description',
      ),
    );
  }

  /// Provider title, when present.
  final String? sourceTitle;

  /// Provider description, when present.
  final String? sourceDescription;
}

/// Opaque provider trust values retained without inventing their semantics.
final class AliIngestTrust {
  /// Creates parsed provider trust values.
  const AliIngestTrust({
    required this.positiveFeedbackPercent,
    required this.thirtyDayOrders,
    required this.marketplaceRating,
    required this.marketplaceReviewCount,
  });

  /// Parses the trust portion of the response.
  factory AliIngestTrust.fromJson(Object? value) {
    const fields = <String>{
      'positive_feedback_percent',
      'orders_30d',
      'avg_evaluation_rating',
      'evaluation_count',
    };
    final json = ContractValidation.object(value, 'ali-ingest trust');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest trust');
    return AliIngestTrust(
      positiveFeedbackPercent: json['positive_feedback_percent'],
      thirtyDayOrders: json['orders_30d'],
      marketplaceRating: json['avg_evaluation_rating'],
      marketplaceReviewCount: json['evaluation_count'],
    );
  }

  /// Provider feedback value, if supplied.
  final Object? positiveFeedbackPercent;

  /// Provider order-volume value, if supplied.
  final Object? thirtyDayOrders;

  /// Provider shopper rating on its own zero-to-five scale, if supplied.
  ///
  /// Dropshipping-only: the affiliate reply carries no such field, so this is
  /// null whenever the provider grant is absent or lapsed.
  final Object? marketplaceRating;

  /// How many provider buyers rated the product, if supplied.
  final Object? marketplaceReviewCount;
}

/// Completeness information required before a curator can continue.
final class AliIngestCompleteness {
  /// Creates validated completeness flags.
  const AliIngestCompleteness({
    required this.hasTitle,
    required this.hasMedia,
    required this.requiresEditorReview,
  });

  /// Parses the completeness portion of the response.
  factory AliIngestCompleteness.fromJson(Object? value) {
    const fields = <String>{'has_title', 'has_media', 'requires_editor_review'};
    final json = ContractValidation.object(value, 'ali-ingest completeness');
    ContractValidation.requireFields(json, fields, 'ali-ingest completeness');
    ContractValidation.rejectUnknownFields(
      json,
      fields,
      'ali-ingest completeness',
    );
    final requiresEditorReview = ContractValidation.requiredBoolean(
      json,
      'requires_editor_review',
    );
    if (!requiresEditorReview) {
      throw const FormatException(
        'Expected "requires_editor_review" to be true.',
      );
    }
    return AliIngestCompleteness(
      hasTitle: ContractValidation.requiredBoolean(json, 'has_title'),
      hasMedia: ContractValidation.requiredBoolean(json, 'has_media'),
      requiresEditorReview: requiresEditorReview,
    );
  }

  /// Whether the source has a usable title.
  final bool hasTitle;

  /// Whether the source has at least one media candidate.
  final bool hasMedia;

  /// Whether a human curator must review the result.
  final bool requiresEditorReview;
}

List<Uri> _httpsUriList(
  Object? value,
  String fieldName, {
  required int maximumItems,
}) {
  if (value is! List<Object?> || value.length > maximumItems) {
    throw FormatException('Expected "$fieldName" to be a bounded array.');
  }
  return List.unmodifiable(
    value.map(
      (item) => ContractValidation.requiredHttpsUri(<String, Object?>{
        'value': item,
      }, 'value'),
    ),
  );
}

List<Object?> _boundedList(
  Object? value,
  String fieldName, {
  required int maximumItems,
}) {
  if (value is! List<Object?> || value.length > maximumItems) {
    throw FormatException('Expected "$fieldName" to be a bounded array.');
  }
  return List.unmodifiable(value);
}
