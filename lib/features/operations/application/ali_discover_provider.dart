import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/transport/ali_discover_contract.dart';
import '../data/ali_discover_repository.dart';
import '../data/ali_ingest_repository.dart';

export '../data/ali_discover_repository.dart'
    show AliDiscoverRepository, DiscoveryQuery;

/// Provides the configured AliExpress discovery repository.
final aliDiscoverRepositoryProvider = Provider<AliDiscoverRepository>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    throw const AliIngestException('Backend configuration is unavailable.');
  }
  return SupabaseAliDiscoverRepository(Supabase.instance.client);
});

/// The market and language a discovery search starts from.
///
/// Country and currency are the curator's own preferences, so a curator
/// working the Saudi market discovers products that can actually ship there
/// without setting anything twice.
final defaultDiscoveryQueryProvider = Provider<DiscoveryQuery>((ref) {
  return DiscoveryQuery(
    countryCode: ref.watch(shippingCountryControllerProvider),
    currencyCode: ref.watch(displayCurrencyControllerProvider),
    languageCode: ref.watch(localeControllerProvider).languageCode,
  );
});

/// One page of discovery candidates for [query].
final aliDiscoverProvider = FutureProvider.autoDispose
    .family<AliDiscoverResponse, DiscoveryQuery>(
      (ref, query) => ref.read(aliDiscoverRepositoryProvider).search(query),
    );
