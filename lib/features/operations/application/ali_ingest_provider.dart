import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/transport/ali_ingest_contract.dart';
import '../data/ali_ingest_repository.dart';

export '../data/ali_ingest_repository.dart' show AliIngestException;

/// A bounded AliExpress source preview returned by the backend.
class AliIngestPreview {
  /// Creates a normalized ingest preview.
  const AliIngestPreview({
    required this.productId,
    required this.canonicalUrl,
    required this.sourceTitle,
    required this.mediaCount,
    required this.hasTitle,
    required this.hasMedia,
  });

  /// Creates a presentation preview from the validated transport contract.
  factory AliIngestPreview.fromResponse(AliIngestResponse response) {
    return AliIngestPreview(
      productId: response.source.productId,
      canonicalUrl: response.source.canonicalUrl.toString(),
      sourceTitle: response.content.sourceTitle,
      mediaCount: response.media.length,
      hasTitle: response.completeness.hasTitle,
      hasMedia: response.completeness.hasMedia,
    );
  }

  /// AliExpress product identity extracted by the backend.
  final String productId;

  /// Resolved and revalidated AliExpress source URL.
  final String canonicalUrl;

  /// Source-language title, when the provider returned one.
  final String? sourceTitle;

  /// Number of bounded source media candidates.
  final int mediaCount;

  /// Whether a usable source title was returned.
  final bool hasTitle;

  /// Whether at least one media candidate was returned.
  final bool hasMedia;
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
