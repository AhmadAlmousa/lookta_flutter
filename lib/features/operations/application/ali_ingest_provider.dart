import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/transport/ali_ingest_contract.dart';
import '../data/ali_ingest_repository.dart';

export '../../../core/transport/ali_ingest_contract.dart'
    show AliIngestProperty, AliIngestStore;
export '../data/ali_ingest_repository.dart'
    show AliIngestException, AliIngestRepository;

/// A bounded AliExpress source preview returned by the backend.
class AliIngestPreview {
  /// Creates a normalized ingest preview.
  const AliIngestPreview({
    required this.productId,
    required this.canonicalUrl,
    required this.sourceTitle,
    required this.media,
    required this.hasTitle,
    required this.hasMedia,
    this.mappedCategoryId,
    this.variants = const <Object?>[],
    this.properties = const <AliIngestProperty>[],
    this.store,
    this.video,
    this.sourcePayload = const <String, Object?>{},
    this.priceAmount,
    this.priceCurrency,
    this.positiveFeedbackPercent,
    this.orders30d,
    this.marketplaceRating,
    this.marketplaceReviewCount,
  });

  /// Creates a presentation preview from the validated transport contract.
  factory AliIngestPreview.fromResponse(AliIngestResponse response) {
    return AliIngestPreview(
      productId: response.source.productId,
      canonicalUrl: response.source.canonicalUrl.toString(),
      sourceTitle: response.content.sourceTitle,
      media: response.media,
      hasTitle: response.completeness.hasTitle,
      hasMedia: response.completeness.hasMedia,
      mappedCategoryId: response.source.mappedCategoryId,
      variants: response.variants,
      properties: response.properties,
      store: response.store,
      video: response.video,
      sourcePayload: response.sourcePayload,
      priceAmount: response.price?.amount,
      priceCurrency: response.price?.currency,
      // `trust` is deliberately opaque in the contract because the provider's
      // own types vary, so the numbers are recovered here rather than there.
      positiveFeedbackPercent: _percent(response.trust.positiveFeedbackPercent),
      orders30d: _count(response.trust.thirtyDayOrders),
      marketplaceRating: _rating(response.trust.marketplaceRating),
      marketplaceReviewCount: _count(response.trust.marketplaceReviewCount),
    );
  }

  /// AliExpress product identity extracted by the backend.
  final String productId;

  /// Resolved and revalidated AliExpress source URL.
  final String canonicalUrl;

  /// Source-language title, when the provider returned one.
  final String? sourceTitle;

  /// Bounded HTTPS source-media candidates, in provider order.
  final List<Uri> media;

  /// Number of bounded source media candidates.
  int get mediaCount => media.length;

  /// Whether a usable source title was returned.
  final bool hasTitle;

  /// Whether at least one media candidate was returned.
  final bool hasMedia;

  /// Lookta category mapped to this product's own AliExpress category.
  ///
  /// Null unless an administrator has mapped that source category, so a caller
  /// falls back to whichever category the curator chose.
  final String? mappedCategoryId;

  /// Provider options, relayed into `create_product_draft` untouched.
  ///
  /// Empty when no Dropshipping grant answered, which is what the affiliate
  /// endpoint alone could ever say.
  final List<Object?> variants;

  /// Provider attributes, shown as evidence and never written as specs.
  final List<AliIngestProperty> properties;

  /// The selling store, when the provider named one.
  final AliIngestStore? store;

  /// Provider video, when one was returned.
  final Uri? video;

  /// What the provider said at import, stored as the drift baseline.
  final Map<String, Object?> sourcePayload;

  /// Provider price at import, frozen as the drift baseline.
  final double? priceAmount;

  /// Currency [priceAmount] is quoted in.
  final String? priceCurrency;

  /// Store feedback score at import.
  final double? positiveFeedbackPercent;

  /// Store order volume at import.
  final int? orders30d;

  /// AliExpress shopper rating at import, on the provider's zero-to-five scale.
  ///
  /// Dropshipping-only, so null whenever that grant is absent or lapsed even
  /// though the affiliate reply beside it was complete.
  final double? marketplaceRating;

  /// How many provider buyers had rated the product at import.
  final int? marketplaceReviewCount;

  /// Number of provider options this import would create.
  int get variantCount => variants.length;
}

/// Reads a percentage the provider may have sent as a number or a string.
///
/// Out of range reads as absent: the snapshot column refuses it anyway, and a
/// clamped guess is a claim about a store nobody made.
double? _percent(Object? value) {
  final parsed = _number(value);
  return parsed != null && parsed >= 0 && parsed <= 100 ? parsed : null;
}

/// Reads a zero-to-five rating the provider may have sent as a string.
///
/// Out of range reads as absent for the same reason [_percent] does: a value
/// above five means the field was misread, and rounding it down to five would
/// publish a perfect score nobody gave.
double? _rating(Object? value) {
  final parsed = _number(value);
  return parsed != null && parsed >= 0 && parsed <= 5 ? parsed : null;
}

/// Reads an order count the provider may have sent as a number or a string.
int? _count(Object? value) {
  final parsed = _number(value);
  return parsed != null && parsed >= 0 ? parsed.round() : null;
}

double? _number(Object? value) {
  if (value is num) return value.isFinite ? value.toDouble() : null;
  if (value is! String) return null;
  return double.tryParse(value.replaceAll(RegExp(r'[^0-9.\-]'), ''));
}

/// Provides the configured AliExpress source-preview repository.
final aliIngestRepositoryProvider = Provider<AliIngestRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasSupabase) {
    throw const AliIngestException('Backend configuration is unavailable.');
  }
  return SupabaseAliIngestRepository(Supabase.instance.client);
});

/// Fetches a secure source preview through the AliExpress backend boundary.
final aliIngestProvider = FutureProvider.autoDispose
    .family<AliIngestPreview, String>(
      (ref, sourceUrl) async => AliIngestPreview.fromResponse(
        await ref.read(aliIngestRepositoryProvider).preview(sourceUrl),
      ),
    );
