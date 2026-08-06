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
import '../domain/job_run.dart';
import '../domain/operations_models.dart';
import '../domain/product_analytics.dart';
import '../domain/report_subscription.dart';
import '../domain/shop_analytics.dart';
import '../domain/system_health.dart';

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

// --- Product analytics (A4) ---------------------------------------------

/// Every filter the product analytics table can be narrowed by.
///
/// One immutable value rather than a provider per filter, so a change to two
/// filters at once issues one request instead of two, and so the page offset
/// can be reset alongside the filter that invalidated it.
class ProductAnalyticsFilter {
  /// Creates a filter set.
  const ProductAnalyticsFilter({
    this.status = 'all',
    this.categoryId,
    this.subcategoryId,
    this.sort = ProductAnalyticsSort.orders30d,
    this.growthPeriod = GrowthPeriod.month,
    this.minPrice,
    this.maxPrice,
    this.minOrders,
    this.minGrowth,
    this.offset = 0,
  });

  /// Lifecycle status, or `all`.
  final String status;

  /// The category to narrow to, including its children.
  final String? categoryId;

  /// A single subcategory to narrow to.
  final String? subcategoryId;

  /// The key rows are ordered by.
  final ProductAnalyticsSort sort;

  /// The period growth is compared across.
  final GrowthPeriod growthPeriod;

  /// The lowest price to include.
  final double? minPrice;

  /// The highest price to include.
  final double? maxPrice;

  /// The lowest provider order count to include.
  final int? minOrders;

  /// The lowest growth percentage to include.
  ///
  /// Setting this excludes every unmeasured row rather than treating a null
  /// as zero: asking for "at least 5% growth" is asking for a measurement.
  final double? minGrowth;

  /// How many rows to skip.
  final int offset;

  /// How many rows one page holds.
  static const pageSize = 50;

  /// Returns a copy with the given changes, resetting the page.
  ///
  /// Any change to what is being filtered invalidates the offset — page three
  /// of the old result is not page three of the new one — so every caller
  /// except [atOffset] starts again at the first page.
  ProductAnalyticsFilter copyWith({
    String? status,
    Object? categoryId = _unset,
    Object? subcategoryId = _unset,
    ProductAnalyticsSort? sort,
    GrowthPeriod? growthPeriod,
    Object? minPrice = _unset,
    Object? maxPrice = _unset,
    Object? minOrders = _unset,
    Object? minGrowth = _unset,
  }) {
    return ProductAnalyticsFilter(
      status: status ?? this.status,
      categoryId: categoryId == _unset
          ? this.categoryId
          : categoryId as String?,
      subcategoryId: subcategoryId == _unset
          ? this.subcategoryId
          : subcategoryId as String?,
      sort: sort ?? this.sort,
      growthPeriod: growthPeriod ?? this.growthPeriod,
      minPrice: minPrice == _unset ? this.minPrice : minPrice as double?,
      maxPrice: maxPrice == _unset ? this.maxPrice : maxPrice as double?,
      minOrders: minOrders == _unset ? this.minOrders : minOrders as int?,
      minGrowth: minGrowth == _unset ? this.minGrowth : minGrowth as double?,
    );
  }

  /// Returns a copy showing the page starting at [offset].
  ProductAnalyticsFilter atOffset(int offset) {
    return ProductAnalyticsFilter(
      status: status,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      sort: sort,
      growthPeriod: growthPeriod,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minOrders: minOrders,
      minGrowth: minGrowth,
      offset: offset < 0 ? 0 : offset,
    );
  }

  /// Whether anything has been narrowed at all.
  bool get isNarrowed =>
      status != 'all' ||
      categoryId != null ||
      subcategoryId != null ||
      minPrice != null ||
      maxPrice != null ||
      minOrders != null ||
      minGrowth != null;

  @override
  bool operator ==(Object other) {
    return other is ProductAnalyticsFilter &&
        other.status == status &&
        other.categoryId == categoryId &&
        other.subcategoryId == subcategoryId &&
        other.sort == sort &&
        other.growthPeriod == growthPeriod &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice &&
        other.minOrders == minOrders &&
        other.minGrowth == minGrowth &&
        other.offset == offset;
  }

  @override
  int get hashCode => Object.hash(
    status,
    categoryId,
    subcategoryId,
    sort,
    growthPeriod,
    minPrice,
    maxPrice,
    minOrders,
    minGrowth,
    offset,
  );
}

const _unset = Object();

/// Holds the filters the product analytics table is reading through.
class ProductAnalyticsFilterController
    extends Notifier<ProductAnalyticsFilter> {
  @override
  ProductAnalyticsFilter build() => const ProductAnalyticsFilter();

  /// Replaces the whole filter set.
  void replace(ProductAnalyticsFilter filter) => state = filter;

  /// Moves to the page starting at [offset].
  void showPage(int offset) => state = state.atOffset(offset);

  /// Clears every filter, keeping the sort and period the reader chose.
  void clear() {
    state = ProductAnalyticsFilter(
      sort: state.sort,
      growthPeriod: state.growthPeriod,
    );
  }
}

/// The filters the product analytics table is reading through.
final productAnalyticsFilterProvider =
    NotifierProvider<ProductAnalyticsFilterController, ProductAnalyticsFilter>(
      ProductAnalyticsFilterController.new,
    );

/// The filtered product table, over the selected window.
final productAnalyticsProvider = FutureProvider<ProductAnalytics>((ref) async {
  final filter = ref.watch(productAnalyticsFilterProvider);
  return _require(ref).fetchProductAnalytics(
    status: filter.status,
    categoryId: filter.categoryId,
    subcategoryId: filter.subcategoryId,
    sort: filter.sort,
    growthPeriod: filter.growthPeriod,
    minPrice: filter.minPrice,
    maxPrice: filter.maxPrice,
    minOrders: filter.minOrders,
    minGrowth: filter.minGrowth,
    days: ref.watch(analyticsWindowProvider),
    limit: ProductAnalyticsFilter.pageSize,
    offset: filter.offset,
  );
});

/// Attributed orders grouped by ship-to country.
///
/// A year rather than the shared window, for the reason earnings uses one: an
/// affiliate order settles weeks after the click that produced it.
final countryAnalyticsProvider = FutureProvider<CountryAnalytics>((ref) async {
  return _require(ref).fetchCountryAnalytics(days: 365);
});

/// Products ranked by their opportunity score in the default market.
final opportunityLeaderboardProvider = FutureProvider<OpportunityLeaderboard>((
  ref,
) async {
  return _require(ref).fetchOpportunityLeaderboard();
});

/// One product's recorded observations over the selected window.
final productHistoryProvider = FutureProvider.family<ProductHistory, String>((
  ref,
  productId,
) async {
  return _require(
    ref,
  ).fetchProductHistory(productId, days: ref.watch(analyticsWindowProvider));
});

/// How much history exists for one product.
final productConfidenceProvider =
    FutureProvider.family<ProductConfidence, String>((ref, productId) async {
      return _require(ref).fetchProductConfidence(productId);
    });

// --- Shop analytics (A8) ------------------------------------------------

/// The catalogue grouped by sourcing shop, over the selected window.
final shopAnalyticsProvider = FutureProvider<ShopAnalytics>((ref) async {
  return _require(
    ref,
  ).fetchShopAnalytics(days: ref.watch(analyticsWindowProvider));
});

// --- Scheduled reports (A10) --------------------------------------------

/// The calling administrator's own scheduled report, or null for none.
final reportSubscriptionProvider = FutureProvider<ReportSubscription?>((
  ref,
) async {
  return _require(ref).fetchReportSubscription();
});

// --- Job visibility -----------------------------------------------------

/// What the job run list is scoped to.
final jobRunFilterProvider =
    NotifierProvider<JobRunFilterController, JobRunFilter>(
      JobRunFilterController.new,
    );

/// Holds the run list's filters.
///
/// A controller rather than a family argument so the filter survives the read
/// being invalidated: re-running a job refreshes the list without silently
/// widening it back to every run.
class JobRunFilterController extends Notifier<JobRunFilter> {
  @override
  JobRunFilter build() => const JobRunFilter();

  /// Narrows to one job, or to every job when [jobName] is null.
  void selectJob(String? jobName) =>
      state = state.copyWith(jobName: jobName, clearJobName: jobName == null);

  /// Narrows to one status, or to every status when [status] is null.
  void selectStatus(JobRunStatus? status) =>
      state = state.copyWith(status: status, clearStatus: status == null);

  /// Keeps only the runs that reported trouble, or stops doing so.
  void showAttentionOnly(bool value) =>
      state = state.copyWith(attentionOnly: value);
}

/// Recorded job runs matching the current filter, newest first.
final jobRunsProvider = FutureProvider<List<JobRun>>((ref) async {
  final filter = ref.watch(jobRunFilterProvider);
  return _require(ref).fetchJobRuns(
    jobName: filter.jobName,
    status: filter.status,
    attentionOnly: filter.attentionOnly,
  );
});

/// Whether `job_runs` holds any row at all, ignoring every filter.
///
/// The list opens narrowed to failures, so an empty result is ambiguous: it
/// means either "nothing has ever run" or "nothing failed". Those deserve
/// opposite sentences, and against this project the first is the true one —
/// the table has never held a row. One bounded read settles it rather than
/// letting the screen guess, and it is only ever watched when the list came
/// back empty.
final anyJobRunProvider = FutureProvider<bool>((ref) async {
  final runs = await _require(ref).fetchJobRuns(limit: 1);
  return runs.isNotEmpty;
});

// --- Operational health (phase 9) ---------------------------------------

/// The thirteen operational checks, from the last completed run.
final systemHealthProvider = FutureProvider<SystemHealthReport>((ref) async {
  return _require(ref).fetchSystemHealth();
});
