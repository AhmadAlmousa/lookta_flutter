import 'contract_validation.dart';

/// Shape `image-edit` writes into the `product-media` bucket.
///
/// Matched here as well as in `save_product_draft` so a reply that could never
/// be saved is refused at the boundary that received it, rather than surviving
/// as far as a save the server will reject.
final _generatedPathPattern = RegExp(
  r'^[0-9a-f-]{36}/generated/[0-9a-f-]{36}\.(jpg|jpeg|png|webp)$',
);

/// Types a generated image is allowed to be.
const _allowedMimeTypes = <String>{'image/jpeg', 'image/png', 'image/webp'};

/// A staged, AI-generated product image.
///
/// The object exists in storage by the time this is parsed, but is not part of
/// the gallery: it becomes one only through the `save_product_draft` the
/// curator was going to make anyway, which is what keeps validation,
/// ownership and audit in one place.
final class GeneratedImage {
  /// Creates a staged generated image.
  const GeneratedImage({
    required this.storagePath,
    required this.mimeType,
    this.provider,
    this.model,
  });

  /// Parses the closed `image-edit` response contract.
  factory GeneratedImage.fromJson(Object? value) {
    const name = 'image-edit';
    const fields = <String>{'storage_path', 'mime_type', 'provenance'};
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);

    final storagePath = ContractValidation.requiredNonEmptyString(
      json,
      'storage_path',
    );
    if (!_generatedPathPattern.hasMatch(storagePath)) {
      throw FormatException('$name returned an unusable storage path.');
    }
    final mimeType = ContractValidation.requiredNonEmptyString(
      json,
      'mime_type',
    );
    if (!_allowedMimeTypes.contains(mimeType)) {
      throw FormatException('$name returned $mimeType.');
    }

    final provenance = ContractValidation.object(
      json['provenance'],
      '$name provenance',
    );
    // Both are `const true` in the contract. Checking them rather than reading
    // them keeps a reply that quietly dropped the caution from being treated
    // as an image needing no review.
    if (provenance['generated'] != true ||
        provenance['human_fidelity_review_required'] != true) {
      throw FormatException('$name did not mark the image as generated.');
    }

    return GeneratedImage(
      storagePath: storagePath,
      mimeType: mimeType,
      provider: ContractValidation.nullableString(provenance, 'provider'),
      model: ContractValidation.nullableString(provenance, 'model'),
    );
  }

  /// Object key inside the `product-media` bucket.
  final String storagePath;

  /// Type of the generated image.
  final String mimeType;

  /// Provider that answered, when it named itself.
  final String? provider;

  /// Model that produced the image, when the provider named one.
  final String? model;

  /// Product this image was generated for, read from its own path.
  ///
  /// The folder is the product identifier, and `save_product_draft` will only
  /// accept the path under that product, so this is the authoritative owner
  /// rather than whatever the caller believed it asked for.
  String get productId => storagePath.split('/').first;
}
