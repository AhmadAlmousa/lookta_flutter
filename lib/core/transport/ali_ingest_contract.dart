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
  });

  /// Parses the closed `ali-ingest` response contract.
  factory AliIngestResponse.fromJson(Object? value) {
    const fields = <String>{
      'source',
      'content',
      'trust',
      'media',
      'variants',
      'completeness',
    };
    final json = ContractValidation.object(value, 'ali-ingest response');
    ContractValidation.requireFields(json, fields, 'ali-ingest response');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest response');
    return AliIngestResponse(
      source: AliIngestSource.fromJson(json['source']),
      content: AliIngestContent.fromJson(json['content']),
      trust: AliIngestTrust.fromJson(json['trust']),
      media: _httpsUriList(json['media'], 'media', maximumItems: 24),
      variants: _boundedList(json['variants'], 'variants', maximumItems: 100),
      completeness: AliIngestCompleteness.fromJson(json['completeness']),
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
  final List<Object?> variants;

  /// Explicit completeness flags for the safe editorial workflow.
  final AliIngestCompleteness completeness;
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
  });

  /// Parses the trust portion of the response.
  factory AliIngestTrust.fromJson(Object? value) {
    const fields = <String>{'positive_feedback_percent', 'orders_30d'};
    final json = ContractValidation.object(value, 'ali-ingest trust');
    ContractValidation.rejectUnknownFields(json, fields, 'ali-ingest trust');
    return AliIngestTrust(
      positiveFeedbackPercent: json['positive_feedback_percent'],
      thirtyDayOrders: json['orders_30d'],
    );
  }

  /// Provider feedback value, if supplied.
  final Object? positiveFeedbackPercent;

  /// Provider order-volume value, if supplied.
  final Object? thirtyDayOrders;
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
