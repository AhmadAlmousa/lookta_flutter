import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../auth/application/auth_controller.dart';
import '../../curator/domain/curator_models.dart';
import '../../operations/domain/promotion_calendar.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import '../domain/catalog_governance_models.dart';
import '../domain/drift_models.dart';
import '../domain/earnings_models.dart';
import '../domain/operations_models.dart';

/// Provides catalogue-wide access for the signed-in administrator.
///
/// Returns `null` for a guest or an unconfigured build. `RoleGate` already
/// keeps a shopper or curator out of these routes; this only decides whether
/// there is a backend to talk to.
final adminRepositoryProvider = Provider<AdminRepository?>((ref) {
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return null;
  }
  final user = ref.watch(authControllerProvider).asData?.value;
  if (user == null) {
    return null;
  }
  try {
    return AdminRepository(Supabase.instance.client, actorId: user.id);
  } on StateError {
    return null;
  }
});

/// Raised when an administrator surface is opened without a configured session.
AdminRepository _require(Ref ref) {
  final repository = ref.watch(adminRepositoryProvider);
  if (repository == null) {
    throw StateError(
      'The administrator console requires a configured session.',
    );
  }
  return repository;
}

/// Dashboard counts, from one round trip.
final adminOverviewProvider = FutureProvider<AdminOverview>((ref) async {
  return _require(ref).fetchOverview();
});

/// Submissions awaiting a decision, longest wait first.
final reviewQueueProvider = FutureProvider<List<AdminProduct>>((ref) async {
  return _require(ref).fetchReviewQueue();
});

/// Catalogue products filtered by workflow status, or all when null.
final adminProductsProvider =
    FutureProvider.family<List<AdminProduct>, ProductWorkflowStatus?>((
      ref,
      status,
    ) async {
      return _require(ref).fetchProducts(status: status);
    });

/// Everything one product review renders from.
typedef ProductReviewData = ({
  AdminProductDetail product,
  List<CuratorMedia> media,
  List<ReviewedSpec> specs,
});

/// One product with its gallery and specifications, for review.
final adminProductProvider = FutureProvider.family<ProductReviewData, String>((
  ref,
  productId,
) async {
  final repository = _require(ref);
  final (product, media, specs) = await (
    repository.fetchProductDetail(productId),
    repository.fetchMedia(productId),
    repository.fetchSpecs(productId),
  ).wait;
  return (product: product, media: media, specs: specs);
});

/// Days of engagement history the analytics surfaces report on.
final analyticsWindowProvider =
    NotifierProvider<AnalyticsWindowController, int>(
      AnalyticsWindowController.new,
    );

/// Controls the trailing window every analytics surface reports on.
///
/// One controller rather than one per surface, so the curator metrics page
/// and the engagement page can never disagree about the period they cover.
class AnalyticsWindowController extends Notifier<int> {
  /// Windows an administrator can choose between.
  ///
  /// A year is here for earnings: an affiliate order settles weeks after the
  /// click that produced it, so a 30-day window can show a commission whose
  /// order it has already scrolled past.
  static const options = <int>[7, 30, 90, 365];

  @override
  int build() => 30;

  /// Selects [days], ignoring a value outside [options].
  void select(int days) {
    if (options.contains(days)) {
      state = days;
    }
  }
}

/// Curator productivity and reach, aggregated by the server.
final curatorMetricsProvider = FutureProvider<List<CuratorMetrics>>((
  ref,
) async {
  return _require(
    ref,
  ).fetchCuratorMetrics(days: ref.watch(analyticsWindowProvider));
});

/// Catalogue-wide engagement over the selected window.
final engagementStatsProvider = FutureProvider<EngagementStats>((ref) async {
  return _require(
    ref,
  ).fetchEngagementStats(days: ref.watch(analyticsWindowProvider));
});

/// Affiliate order counts and commission over the selected window.
final affiliateEarningsProvider = FutureProvider<AffiliateEarnings>((
  ref,
) async {
  return _require(
    ref,
  ).fetchAffiliateEarnings(days: ref.watch(analyticsWindowProvider));
});

/// The affiliate funnel over the selected window.
final affiliateFunnelProvider = FutureProvider<AffiliateFunnel>((ref) async {
  return _require(
    ref,
  ).fetchAffiliateFunnel(days: ref.watch(analyticsWindowProvider));
});

/// Every category, including hidden ones.
final adminCategoriesProvider = FutureProvider<List<CatalogCategory>>((
  ref,
) async {
  return _require(ref).fetchCategories();
});

/// The tag vocabulary with per-tag assignment counts.
final adminTagsProvider = FutureProvider<List<CatalogTag>>((ref) async {
  return _require(ref).fetchTags();
});

/// Every template with its category and field count.
final adminTemplatesProvider = FutureProvider<List<CatalogTemplate>>((
  ref,
) async {
  return _require(ref).fetchTemplates();
});

/// One template's fields, in display order.
final adminTemplateFieldsProvider =
    FutureProvider.family<List<CatalogTemplateField>, String>((
      ref,
      templateId,
    ) async {
      return _require(ref).fetchTemplateFields(templateId);
    });

/// Every collection with its membership count.
final adminCollectionsProvider = FutureProvider<List<CatalogCollection>>((
  ref,
) async {
  return _require(ref).fetchCollections();
});

/// One collection's members, in display order.
final adminCollectionMembersProvider =
    FutureProvider.family<List<CollectionMember>, String>((
      ref,
      collectionId,
    ) async {
      return _require(ref).fetchCollectionMembers(collectionId);
    });

/// Every homepage section, in composition order.
final adminHomepageSectionsProvider = FutureProvider<List<HomepageSection>>((
  ref,
) async {
  return _require(ref).fetchHomepageSections();
});

/// AliExpress source categories, unmapped ones first.
final adminSourceCategoriesProvider =
    FutureProvider<List<SourceCategoryMapping>>((ref) async {
      return _require(ref).fetchSourceCategories();
    });

/// Products missing English copy, or whose Arabic title carries no Arabic.
final adminTranslationCandidatesProvider =
    FutureProvider<List<TranslationCandidate>>((ref) async {
      return _require(ref).fetchTranslationCandidates();
    });

/// Every account, administrators first.
final adminUsersProvider = FutureProvider<List<AdminUser>>((ref) async {
  return _require(ref).fetchUsers();
});

/// Broadcasts, most recently composed first.
final adminBroadcastsProvider = FutureProvider<List<Broadcast>>((ref) async {
  return _require(ref).fetchBroadcasts();
});

/// Interface and localization settings.
final adminSettingsProvider = FutureProvider<InterfaceSettings>((ref) async {
  return _require(ref).fetchSettings();
});

/// Which provider applications are authorized, and until when.
final adminProviderGrantsProvider = FutureProvider<List<ProviderGrant>>((
  ref,
) async {
  return _require(ref).fetchProviderGrants();
});

/// Recent administrator actions, most recent first.
final adminAuditProvider = FutureProvider<List<AuditEvent>>((ref) async {
  return _require(ref).fetchAuditEvents();
});

/// Products whose frozen snapshot no longer matches the live listing.
final driftedProductsProvider = FutureProvider<List<DriftedProduct>>((
  ref,
) async {
  return _require(ref).fetchDriftedProducts();
});

/// Material changes the catalogue sync detected, newest first.
final affiliateAlertsProvider = FutureProvider<List<AffiliateAlert>>((
  ref,
) async {
  return _require(ref).fetchAffiliateAlerts();
});

/// Coupon and campaign expiries the caller is entitled to, soonest first.
///
/// Watched by one screen mounted at both `/admin/promotion-calendar` and
/// `/curator/promotion-calendar`, so this deliberately does not go through
/// [_require]: a curator has a repository too, and the RPC narrows them to
/// their own rows itself. An unconfigured build returns
/// [PromotionCalendar.empty] rather than throwing, so a demo session renders
/// the screen's own empty state instead of an error a curator cannot act on.
final promotionCalendarProvider = FutureProvider<PromotionCalendar>((
  ref,
) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository == null
      ? PromotionCalendar.empty
      : repository.fetchPromotionCalendar();
});
