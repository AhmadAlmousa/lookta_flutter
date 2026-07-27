import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../auth/application/auth_controller.dart';
import '../../curator/domain/curator_models.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import '../domain/catalog_governance_models.dart';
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

/// Curator productivity, derived from the products already loaded.
final curatorMetricsProvider = FutureProvider<List<CuratorMetrics>>((
  ref,
) async {
  return CuratorMetrics.of(await ref.watch(adminProductsProvider(null).future));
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

/// Recent administrator actions, most recent first.
final adminAuditProvider = FutureProvider<List<AuditEvent>>((ref) async {
  return _require(ref).fetchAuditEvents();
});
