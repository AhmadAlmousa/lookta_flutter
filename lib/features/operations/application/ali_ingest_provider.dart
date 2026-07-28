import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/transport/ali_ingest_contract.dart';
import '../data/ali_ingest_repository.dart';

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
