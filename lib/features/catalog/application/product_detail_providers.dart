import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/idempotency_key.dart';
import '../../../core/observability/performance_tracer.dart';
import '../../../core/transport/affiliate_link_contract.dart';
import '../../auth/application/auth_controller.dart';
import '../data/affiliate_link_repository.dart';
import '../data/demo_product_detail_repository.dart';
import '../data/fallback_product_detail_repository.dart';
import '../data/market_context_repository.dart';
import '../data/product_detail_repository.dart';
import '../data/product_event_repository.dart';
import '../data/supabase_product_detail_repository.dart';
import '../domain/catalog_item.dart';
import '../domain/market_context.dart';
import '../domain/product_detail.dart';
import '../domain/product_event.dart';

/// Local cache namespace holding one product's server-approved destinations.
String _affiliateCachePrefix(String slug) => 'affiliate.$slug.';

/// Provides the configured product-detail repository.
final productDetailRepositoryProvider = Provider<ProductDetailRepository>((
  ref,
) {
  final languageCode = ref.watch(localeControllerProvider).languageCode;
  final fixtures = DemoProductDetailRepository(languageCode: languageCode);
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return fixtures;
  }
  try {
    final database = ref.watch(appDatabaseProvider);
    return FallbackProductDetailRepository(
      liveRepository: SupabaseProductDetailRepository(
        Supabase.instance.client,
        languageCode: languageCode,
        displayCurrency: ref.watch(displayCurrencyControllerProvider),
      ),
      fixtureRepository: fixtures,
      onUnpublished: (slug) =>
          database.removeCachedModels(_affiliateCachePrefix(slug)),
    );
  } on StateError {
    return fixtures;
  }
});

/// Loads the complete approved product behind one canonical slug.
final productDetailProvider = FutureProvider.family<ProductDetail?, String>(
  (ref, slug) => ref.watch(productDetailRepositoryProvider).findBySlug(slug),
);

/// Loads the internal related-product rail for a product.
final relatedProductsProvider =
    FutureProvider.family<List<CatalogItem>, String>(
      (ref, productId) =>
          ref.watch(productDetailRepositoryProvider).fetchRelated(productId),
    );

/// Provides live market reads when a backend is configured.
final marketContextRepositoryProvider = Provider<MarketContextRepository?>((
  ref,
) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  try {
    return SupabaseMarketContextRepository(Supabase.instance.client);
  } on StateError {
    return null;
  }
});

/// Loads current price, shipping, and delivery for one product.
///
/// Deliberately separate from [productDetailProvider] so a provider outage
/// degrades this module alone and leaves the editorial page intact.
final liveMarketProvider = FutureProvider.family<LiveMarket?, String>((
  ref,
  productId,
) async {
  final repository = ref.watch(marketContextRepositoryProvider);
  if (repository == null) {
    return null;
  }
  return repository.fetchLiveMarket(
    productId: productId,
    countryCode: ref.watch(shippingCountryControllerProvider),
    currencyCode: ref.watch(displayCurrencyControllerProvider),
    languageCode: ref.watch(localeControllerProvider).languageCode,
  );
});

/// Loads shipping and delivery badges for a whole surface of cards at once.
///
/// The family key is the comma-joined product identifiers of one grid or rail,
/// so a screenful costs a single read rather than one per card. Nothing here
/// contacts the provider: it reports only what a product page already observed
/// for the shopper's current market.
final marketBadgesProvider =
    FutureProvider.family<Map<String, LiveMarket>, String>((ref, ids) async {
      final repository = ref.watch(marketContextRepositoryProvider);
      if (repository == null || ids.isEmpty) {
        return const <String, LiveMarket>{};
      }
      return repository.fetchMarketBadges(
        productIds: ids.split(','),
        countryCode: ref.watch(shippingCountryControllerProvider),
        currencyCode: ref.watch(displayCurrencyControllerProvider),
      );
    });

/// Loads current offers for one product in the selected country.
final productPromotionsProvider =
    FutureProvider.family<PromotionResult?, String>((ref, productId) async {
      final repository = ref.watch(marketContextRepositoryProvider);
      if (repository == null) {
        return null;
      }
      return repository.fetchPromotions(
        productIds: <String>[productId],
        countryCode: ref.watch(shippingCountryControllerProvider),
        currencyCode: ref.watch(displayCurrencyControllerProvider),
        languageCode: ref.watch(localeControllerProvider).languageCode,
      );
    });

/// Stable anonymous identity used to attribute signed-out interactions.
///
/// The affiliate boundary rejects a signed-out request without one, and it must
/// survive restarts so a guest's clicks stay a single attributable session.
final anonymousSessionProvider = FutureProvider<String>((ref) async {
  const key = 'session.anonymous_id';
  final database = ref.watch(appDatabaseProvider);
  final existing = await database.readPreference(key);
  if (existing != null && existing.isNotEmpty) {
    return existing;
  }
  final created = IdempotencyKey.create();
  await database.writePreference(key, created);
  return created;
});

/// Provides interaction recording backed by the local delivery queue.
final productEventRepositoryProvider = Provider<ProductEventRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return ProductEventRepository(database);
  }
  try {
    return ProductEventRepository.supabase(database, Supabase.instance.client);
  } on StateError {
    return ProductEventRepository(database);
  }
});

/// Product identifiers already counted as viewed during this app session.
final _viewedProductsProvider = Provider<Set<String>>((ref) => <String>{});

/// Records shopper interactions with the current market context attached.
final productEventRecorderProvider = Provider<ProductEventRecorder>((ref) {
  return ProductEventRecorder(
    repository: ref.watch(productEventRepositoryProvider),
    countryCode: ref.watch(shippingCountryControllerProvider),
    currencyCode: ref.watch(displayCurrencyControllerProvider),
    isSignedIn: ref.watch(authControllerProvider).asData?.value != null,
    readAnonymousSession: () => ref.read(anonymousSessionProvider.future),
    viewedProducts: ref.watch(_viewedProductsProvider),
  );
});

/// Attaches market context to interactions and never blocks the interface.
class ProductEventRecorder {
  /// Creates a recorder bound to the active shopper context.
  ProductEventRecorder({
    required this.repository,
    required this.countryCode,
    required this.currencyCode,
    required this.isSignedIn,
    required this.readAnonymousSession,
    required this.viewedProducts,
  });

  /// Delivery boundary for recorded interactions.
  final ProductEventRepository repository;

  /// Resolves the persisted anonymous identity for signed-out shoppers.
  final Future<String> Function() readAnonymousSession;

  /// Products already counted as viewed during this app session.
  final Set<String> viewedProducts;

  /// Shipping country in effect.
  final String countryCode;

  /// Display currency in effect.
  final String currencyCode;

  /// Whether an account session is active.
  final bool isSignedIn;

  /// Records one interaction.
  ///
  /// Pass [idempotencyKey] when the caller already minted one for the same
  /// action, so a retried outbound tap logs exactly once.
  Future<void> record(
    String productId,
    ProductEventType type, {
    required String placement,
    String? campaignId,
    String? idempotencyKey,
  }) async {
    // A product page revisited during one session is the same view, so it is
    // counted once rather than inflating the number on every back-navigation.
    if (type == ProductEventType.view && !viewedProducts.add(productId)) {
      return;
    }
    await repository.record(
      ProductEvent(
        idempotencyKey: idempotencyKey ?? IdempotencyKey.create(),
        productId: productId,
        type: type,
        placement: placement,
        countryCode: countryCode,
        currencyCode: currencyCode,
        anonymousSessionId: isSignedIn ? null : await readAnonymousSession(),
        campaignId: campaignId,
      ),
    );
  }
}

/// Resolves and opens the server-generated AliExpress destination.
final outboundActionProvider =
    AsyncNotifierProvider.family<OutboundController, void, String>(
      OutboundController.new,
    );

/// Coordinates one product's outbound purchase intent.
///
/// The loading state doubles as the duplicate-tap guard: a second tap while a
/// destination is resolving is ignored rather than creating a second click.
class OutboundController extends AsyncNotifier<void> {
  /// Creates a controller for [productId].
  OutboundController(this.productId);

  /// Product whose outbound action this controller owns.
  final String productId;

  @override
  Future<void> build() async {}

  /// Opens the approved AliExpress destination for [placement].
  ///
  /// [slug] scopes the cached destination to the canonical product, so an
  /// unpublished product's cache can be dropped by the same key.
  ///
  /// Returns whether an external destination was opened.
  Future<bool> open({
    required String slug,
    required String placement,
    String? campaignId,
  }) async {
    if (state.isLoading) {
      return false;
    }
    state = const AsyncLoading<void>();

    final country = ref.read(shippingCountryControllerProvider);
    final currency = ref.read(displayCurrencyControllerProvider);
    // Minted once per tap, not per attempt, so a network retry inside the
    // repository can never register a second click.
    final key = IdempotencyKey.create();

    unawaited(
      ref
          .read(productEventRecorderProvider)
          .record(
            productId,
            ProductEventType.outboundBuyTap,
            placement: placement,
            campaignId: campaignId,
            idempotencyKey: key,
          ),
    );

    try {
      final destination = await _resolve(
        slug: slug,
        idempotencyKey: key,
        placement: placement,
        campaignId: campaignId,
        countryCode: country,
        currencyCode: currency,
      );
      // `externalApplication` is what makes this leave Lookta: the shopper is
      // going to a seller's page to spend money, and doing that inside an
      // embedded view would hide the address bar they need to see.
      final opened = await launchUrl(
        destination,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        // A refusal without an exception is the platform saying it found
        // nothing to hand the link to. Reporting it as success left the button
        // looking dead — the tap was counted, the click was attributed, and no
        // browser ever opened. It is an error state so the page can say so.
        throw const AppFailure(
          code: AppFailureCode.unavailable,
          message: 'No application on this device could open the link.',
        );
      }
      state = const AsyncData<void>(null);
      return true;
    } on Object catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return false;
    }
  }

  Future<Uri> _resolve({
    required String slug,
    required String idempotencyKey,
    required String placement,
    required String? campaignId,
    required String countryCode,
    required String currencyCode,
  }) async {
    final config = ref.read(appConfigProvider);
    if (!config.hasSupabase) {
      throw const AppFailure(
        code: AppFailureCode.unavailable,
        message: 'Outbound links need a configured backend.',
      );
    }

    final repository = SupabaseAffiliateLinkRepository(
      Supabase.instance.client,
    );
    final cacheKey = '${_affiliateCachePrefix(slug)}$countryCode.$currencyCode';
    final database = ref.read(appDatabaseProvider);
    try {
      final anonymousSessionId =
          ref.read(authControllerProvider).asData?.value == null
          ? await ref.read(anonymousSessionProvider.future)
          : null;
      final request = AffiliateLinkRequest(
        productId: productId,
        idempotencyKey: idempotencyKey,
        placement: placement,
        countryCode: countryCode,
        currencyCode: currencyCode,
        campaignId: campaignId,
        anonymousSessionId: anonymousSessionId,
      );
      // The one path where a slow response costs an outbound tap rather than
      // only patience, so it is worth a measurement of its own.
      final response = await ref
          .read(performanceTracerProvider)
          .trace('outbound_affiliate_link', () => repository.generate(request));
      await database.cacheReadModel(
        key: cacheKey,
        payload: response.destinationUrl.toString(),
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 23)),
      );
      return response.destinationUrl;
    } on Object {
      // Only a destination the server previously generated and validated is
      // acceptable here. Nothing is ever constructed locally.
      final cached = await database.readCachedModel(cacheKey);
      final fallback = cached == null ? null : Uri.tryParse(cached);
      if (fallback != null && fallback.scheme == 'https') {
        return fallback;
      }
      rethrow;
    }
  }
}
