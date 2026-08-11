import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../app/theme/theme_controller.dart';
import '../../auth/application/auth_controller.dart';
import '../data/curator_repository.dart';
import '../domain/campaign_models.dart';
import '../domain/curator_models.dart';

/// Provides editorial workflow access for the signed-in curator.
///
/// Returns `null` for a guest or an unconfigured build. `RoleGate` already
/// keeps a shopper out of these routes; this only decides whether there is a
/// backend to talk to.
final curatorRepositoryProvider = Provider<CuratorRepository?>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  final user = ref.watch(authControllerProvider).asData?.value;
  if (user == null) {
    return null;
  }
  try {
    return CuratorRepository(
      Supabase.instance.client,
      ownerId: user.id,
      languageCode: ref.watch(localeControllerProvider).languageCode,
    );
  } on StateError {
    return null;
  }
});

/// Every product the curator owns, most recently changed first.
final ownedProductsProvider = FutureProvider<List<CuratorProduct>>((ref) async {
  final repository = ref.watch(curatorRepositoryProvider);
  return repository == null
      ? const <CuratorProduct>[]
      : repository.fetchOwnedProducts();
});

/// The curator's own engagement totals over the last 30 days.
///
/// Returns an empty reach rather than failing when there is no backend, so a
/// demo build renders the dashboard without the panel instead of an error.
final curatorReachProvider = FutureProvider<CuratorReach>((ref) async {
  final repository = ref.watch(curatorRepositoryProvider);
  return repository == null
      ? const CuratorReach(
          windowDays: 30,
          views: 0,
          saves: 0,
          clicks: 0,
          products: <CuratorProductReach>[],
        )
      : repository.fetchOwnReach();
});

/// What the curator's own work earned over the last 30 days.
///
/// Falls back to an empty window rather than failing when there is no
/// backend, so a demo build renders the panel's own empty state instead of
/// an error. The curator id is left null on purpose: the server reads it
/// from the session, and only an administrator may name somebody else.
final curatorPerformanceProvider = FutureProvider<CuratorPerformance>((
  ref,
) async {
  final repository = ref.watch(curatorRepositoryProvider);
  return repository == null
      ? const CuratorPerformance(
          windowDays: 30,
          clicks: 0,
          attributedOrders: 0,
          conversionRate: null,
          attributedGmv: <CuratorMoney>[],
          estimatedCommission: <CuratorMoney>[],
          settledCommission: <CuratorMoney>[],
          topCategories: <CuratorCategoryClicks>[],
        )
      : repository.fetchOwnPerformance();
});

/// One campaign's clicks, attributed orders, and commission.
final campaignPerformanceProvider =
    FutureProvider.family<CampaignPerformance, String>((ref, campaignId) async {
      final repository = ref.watch(curatorRepositoryProvider);
      return repository == null
          ? const CampaignPerformance(
              days: 30,
              clicks: 0,
              attributedOrders: 0,
              conversionRate: null,
              attributedGmv: <CuratorMoney>[],
              estimatedCommission: <CuratorMoney>[],
              settledCommission: <CuratorMoney>[],
            )
          : repository.fetchCampaignPerformance(campaignId);
    });

/// Workload counts derived from the already-loaded product list.
final curatorWorkloadProvider = FutureProvider<CuratorWorkload>((ref) async {
  return CuratorWorkload.of(await ref.watch(ownedProductsProvider.future));
});

/// Everything the product editor seeds one form from.
///
/// The editor form is keyed on the loaded revision, so the specification
/// values and the template that describes them have to arrive with the
/// product rather than stream in beside it.
typedef ProductEditorData = ({
  CuratorProduct product,
  List<TemplateField> templateFields,
  Map<String, Object?> specs,
  List<CuratorMedia> media,
  List<ProductTag> tags,
  Set<String> selectedTagIds,
  Map<String, ProductTranslation> translations,
  List<CuratorVariant> variants,
  List<SourceProperty> sourceProperties,
});

/// One owned product with its template, specifications, gallery, tags,
/// non-Arabic copy, and imported options.
final ownedProductProvider = FutureProvider.family<ProductEditorData, String>((
  ref,
  productId,
) async {
  final repository = ref.watch(curatorRepositoryProvider);
  if (repository == null) {
    throw StateError('Curator Studio requires a configured session.');
  }
  final product = await repository.fetchProduct(productId);
  final (
    templateFields,
    specs,
    media,
    tags,
    selectedTagIds,
    translations,
    variants,
    sourceProperties,
  ) = await (
    repository.fetchTemplateFields(product.categoryId),
    repository.fetchSpecs(productId),
    repository.fetchMedia(productId),
    repository.fetchTags(),
    repository.fetchProductTagIds(productId),
    repository.fetchTranslations(productId),
    repository.fetchVariants(productId),
    repository.fetchSourceProperties(productId),
  ).wait;
  return (
    product: product,
    templateFields: templateFields,
    specs: specs,
    media: media,
    tags: tags,
    selectedTagIds: selectedTagIds,
    translations: translations,
    variants: variants,
    sourceProperties: sourceProperties,
  );
});

/// Recorded revision history for one owned product, most recent first.
final ownedProductRevisionsProvider =
    FutureProvider.family<List<ProductRevision>, String>((
      ref,
      productId,
    ) async {
      final repository = ref.watch(curatorRepositoryProvider);
      return repository == null
          ? const <ProductRevision>[]
          : repository.fetchRevisions(productId);
    });

/// Every campaign the curator owns, most recently changed first.
final ownedCampaignsProvider = FutureProvider<List<CuratorCampaign>>((
  ref,
) async {
  final repository = ref.watch(curatorRepositoryProvider);
  return repository == null
      ? const <CuratorCampaign>[]
      : repository.fetchCampaigns();
});

/// One owned campaign with its placed products.
typedef CampaignEditorData = ({
  CuratorCampaign campaign,
  List<CuratorCampaignItem> items,
});

final ownedCampaignProvider = FutureProvider.family<CampaignEditorData, String>(
  (ref, campaignId) async {
    final repository = ref.watch(curatorRepositoryProvider);
    if (repository == null) {
      throw StateError('Curator Studio requires a configured session.');
    }
    final (campaign, items) = await (
      repository.fetchCampaign(campaignId),
      repository.fetchCampaignItems(campaignId),
    ).wait;
    return (campaign: campaign, items: items);
  },
);
