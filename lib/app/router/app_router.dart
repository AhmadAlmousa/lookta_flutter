import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/internal_destination.dart';
import '../../features/account/presentation/account_settings_page.dart';
import '../../features/account/presentation/profile_page.dart';
import '../../features/admin/presentation/admin_analytics_page.dart';
import '../../features/admin/presentation/admin_dashboard.dart';
import '../../features/admin/presentation/admin_earnings_page.dart';
import '../../features/admin/presentation/admin_health_page.dart';
import '../../features/admin/presentation/admin_jobs_page.dart';
import '../../features/admin/presentation/admin_product_analytics_page.dart';
import '../../features/admin/presentation/admin_products_page.dart';
import '../../features/admin/presentation/admin_reports_page.dart';
import '../../features/admin/presentation/admin_settings_page.dart';
import '../../features/admin/presentation/admin_shop_analytics_page.dart';
import '../../features/admin/presentation/admin_snapshots_page.dart';
import '../../features/admin/presentation/admin_translations_page.dart';
import '../../features/admin/presentation/admin_users_page.dart';
import '../../features/admin/presentation/affiliate_alerts_page.dart';
import '../../features/admin/presentation/ai_services_page.dart';
import '../../features/admin/presentation/audit_page.dart';
import '../../features/admin/presentation/broadcasts_page.dart';
import '../../features/admin/presentation/catalog_categories_page.dart';
import '../../features/admin/presentation/catalog_collections_page.dart';
import '../../features/admin/presentation/catalog_tags_page.dart';
import '../../features/admin/presentation/catalog_templates_page.dart';
import '../../features/admin/presentation/curator_metrics_page.dart';
import '../../features/admin/presentation/engagement_page.dart';
import '../../features/admin/presentation/homepage_sections_page.dart';
import '../../features/admin/presentation/media_health_page.dart';
import '../../features/admin/presentation/product_review_page.dart';
import '../../features/admin/presentation/review_queue_page.dart';
import '../../features/admin/presentation/source_categories_page.dart';
import '../../features/admin/presentation/template_fields_page.dart';
import '../../features/auth/presentation/auth_page.dart';
import '../../features/auth/presentation/role_gate.dart';
import '../../features/auth/presentation/set_password_page.dart';
import '../../features/catalog/domain/discovery_models.dart';
import '../../features/catalog/presentation/pages/browse_page.dart';
import '../../features/catalog/presentation/pages/editorial_page.dart';
import '../../features/catalog/presentation/pages/home_page.dart';
import '../../features/catalog/presentation/pages/likes_page.dart';
import '../../features/catalog/presentation/pages/product_detail_page.dart';
import '../../features/catalog/presentation/pages/search_page.dart';
import '../../features/curator/domain/curator_models.dart';
import '../../features/curator/presentation/campaign_editor_page.dart';
import '../../features/curator/presentation/campaigns_list_page.dart';
import '../../features/curator/presentation/curator_dashboard.dart';
import '../../features/curator/presentation/discover_page.dart';
import '../../features/curator/presentation/my_products_page.dart';
import '../../features/curator/presentation/product_editor_page.dart';
import '../../features/engagement/application/page_event_providers.dart';
import '../../features/engagement/presentation/notifications_page.dart';
import '../../features/engagement/presentation/saved_searches_page.dart';
import '../../features/engagement/presentation/watchlists_page.dart';
import '../../features/operations/presentation/new_product_page.dart';
import '../../features/operations/presentation/promotion_calendar_page.dart';
import '../../features/operations/presentation/role_workspace_page.dart';
import '../../features/scrapbook/presentation/board_page.dart';
import '../../features/scrapbook/presentation/surprise_page.dart';
import '../../features/shell/presentation/shopper_shell.dart';
import '../../l10n/l10n.dart';
import '../startup_destination.dart';
import '../theme/theme_controller.dart';

/// Provides the app-scoped declarative router.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.watch(initialAppLocationProvider),
    redirect: (context, state) => _canonicalRedirect(ref, state),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShopperShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/browse',
                name: 'browse',
                builder: (context, state) =>
                    BrowsePage(initialTag: state.uri.queryParameters['tag']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/likes',
                name: 'likes',
                builder: (context, state) => const LikesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => SearchPage(
          initialQuery: state.uri.queryParameters['q'] ?? '',
          initialFilters: CatalogFilters.fromQueryParameters(
            state.uri.queryParameters,
          ),
          openFilters: state.uri.queryParameters['filters'] == 'open',
        ),
      ),
      // Private pages. Neither address is one the page-visit log recognises.
      GoRoute(
        path: '/likes/board/:id',
        builder: (context, state) =>
            BoardPage(id: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/surprise',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: LooktaFades.reveal,
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          child: const SurprisePage(),
        ),
      ),
      GoRoute(
        path: '/product/:slug',
        name: 'product',
        builder: (context, state) => ProductDetailPage(
          slug: state.pathParameters['slug'] ?? '',
          placement: state.uri.queryParameters['placement'],
          campaignId: state.uri.queryParameters['campaign'],
        ),
      ),
      GoRoute(
        path: '/category/:slug',
        builder: (context, state) => EditorialPage(
          kind: EditorialKind.category,
          identifier: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/collection/:slug',
        builder: (context, state) => EditorialPage(
          kind: EditorialKind.collection,
          identifier: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/campaign/:slug',
        builder: (context, state) => EditorialPage(
          kind: EditorialKind.campaign,
          identifier: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/creator/:id',
        builder: (context, state) => EditorialPage(
          kind: EditorialKind.curator,
          identifier: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountSettingsPage(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/saved-searches',
        builder: (context, state) => const SavedSearchesPage(),
      ),
      GoRoute(
        path: '/watchlists',
        builder: (context, state) => const WatchlistsPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => AuthPage(
          mode: AuthPageMode.signIn,
          returnTo: _validReturnTo(state.uri.queryParameters['returnTo']),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => AuthPage(
          mode: AuthPageMode.register,
          returnTo: _validReturnTo(state.uri.queryParameters['returnTo']),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) =>
            const AuthPage(mode: AuthPageMode.forgotPassword),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const SetPasswordPage(),
      ),
      // Curator Studio. The shell is built once and only the module inside it
      // swaps, so the rail never leaves the screen and its scroll position
      // survives a destination change.
      ShellRoute(
        builder: (context, state, child) =>
            _workspace(state, WorkspaceRole.curator, child),
        routes: [
          _section('/curator', const CuratorDashboard()),
          _section('/curator/products', const MyProductsPage()),
          _section('/curator/discover', const DiscoverPage()),
          _section('/curator/campaigns', const CampaignsListPage()),
          _section(
            '/curator/promotion-calendar',
            const PromotionCalendarPage(),
          ),
        ],
      ),
      // Pages that drill into one record carry their own scaffold and back
      // button, so they are declared outside the shell. A `push` puts them on
      // the root navigator above the workspace and gives them a stack to pop
      // back to — but nothing guarantees they were pushed, so each declares
      // the parent it falls back to when they were not.
      _record(
        '/curator/new',
        RoleRequirement.curator,
        '/curator',
        (state) => NewProductPage(initialUrl: state.uri.queryParameters['url']),
      ),
      _record(
        '/curator/edit/:id',
        RoleRequirement.curator,
        '/curator/products',
        (state) =>
            ProductEditorPage(productId: state.pathParameters['id'] ?? ''),
      ),
      _record(
        '/curator/campaigns/:id',
        RoleRequirement.curator,
        '/curator/campaigns',
        (state) =>
            CampaignEditorPage(campaignId: state.pathParameters['id'] ?? ''),
      ),
      // The administrator console, on the same shape.
      ShellRoute(
        builder: (context, state, child) =>
            _workspace(state, WorkspaceRole.administrator, child),
        routes: [
          _section('/admin', const AdminDashboard()),
          _section('/admin/review', const ReviewQueuePage()),
          GoRoute(
            path: '/admin/products',
            pageBuilder: (context, state) => NoTransitionPage(
              child: AdminProductsPage(
                initialStatus: ProductWorkflowStatus.values
                    .where(
                      (status) =>
                          status.wireName ==
                          state.uri.queryParameters['status'],
                    )
                    .firstOrNull,
              ),
            ),
          ),
          _section('/admin/categories', const CatalogCategoriesPage()),
          _section('/admin/templates', const CatalogTemplatesPage()),
          _section('/admin/tags', const CatalogTagsPage()),
          _section('/admin/collections', const CatalogCollectionsPage()),
          _section('/admin/homepage', const HomepageSectionsPage()),
          _section('/admin/source-categories', const SourceCategoriesPage()),
          _section('/admin/media-health', const MediaHealthPage()),
          _section('/admin/curator-metrics', const CuratorMetricsPage()),
          _section('/admin/engagement', const EngagementPage()),
          _section('/admin/translations', const AdminTranslationsPage()),
          _section('/admin/promotion-calendar', const PromotionCalendarPage()),
          // The record route is declared before the list's own section so a
          // product identifier can never be read as a section name.
          GoRoute(
            path: '/admin/analytics/:id',
            pageBuilder: (context, state) => NoTransitionPage(
              child: AdminProductAnalyticsPage(
                productId: state.pathParameters['id'] ?? '',
              ),
            ),
          ),
          _section('/admin/analytics', const AdminAnalyticsPage()),
          _section('/admin/shop-analytics', const AdminShopAnalyticsPage()),
          _section('/admin/reports', const AdminReportsPage()),
          _section('/admin/users', const AdminUsersPage()),
          _section('/admin/broadcasts', const BroadcastsPage()),
          _section('/admin/audit', const AuditPage()),
          _section('/admin/earnings', const AdminEarningsPage()),
          _section('/admin/settings', const AdminSettingsPage()),
          _section('/admin/ai', const AiServicesPage()),
          _section('/admin/snapshots', const AdminSnapshotsPage()),
          _section('/admin/affiliate-alerts', const AffiliateAlertsPage()),
          _section('/admin/jobs', const AdminJobsPage()),
          _section('/admin/health', const AdminHealthPage()),
        ],
      ),
      _record(
        '/admin/review/:id',
        RoleRequirement.administrator,
        '/admin/review',
        (state) =>
            ProductReviewPage(productId: state.pathParameters['id'] ?? ''),
      ),
      _record(
        '/admin/templates/:id',
        RoleRequirement.administrator,
        '/admin/templates',
        (state) =>
            TemplateFieldsPage(templateId: state.pathParameters['id'] ?? ''),
      ),
      _record(
        '/admin/collections/:id',
        RoleRequirement.administrator,
        '/admin/collections',
        (state) => CollectionEditorPage(
          collectionId: state.pathParameters['id'] ?? '',
        ),
      ),
    ],
    errorBuilder: (context, state) =>
        _RouteErrorPage(location: state.uri.toString()),
  );
  ref.onDispose(router.dispose);
  _countPageViews(ref, router);
  return router;
});

/// Counts one page view for every public destination the shopper reaches.
///
/// The router is the only place that sees every arrival, including the first
/// one and a deep link, so the count lives here rather than in each page. The
/// recorder decides what is worth counting: workspace and console routes
/// resolve to nothing, and only the path is ever read, never the query.
void _countPageViews(Ref ref, GoRouter router) {
  final delegate = router.routerDelegate;
  void record() {
    final configuration = delegate.currentConfiguration;
    if (configuration.isEmpty) {
      return;
    }
    unawaited(
      ref
          .read(pageEventRecorderProvider)
          .recordLocation(configuration.uri.path),
    );
  }

  delegate.addListener(record);
  ref.onDispose(() => delegate.removeListener(record));
}

/// Declares one workspace module as a shell child that swaps without animating.
///
/// Moving between rail destinations is not a journey into a new place, so a
/// page transition would misdescribe it — and the shell chrome, which does not
/// change, would slide with it.
GoRoute _section(String path, Widget child) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage(child: child),
  );
}

/// Declares one out-of-shell workspace record page that back cannot strand.
///
/// [fallback] is the list this record belongs to, used only when there is no
/// stack to pop — which is the common case, not the exceptional one: the rail
/// navigates with `go`, and `go` replaces the root stack, so by the time a
/// curator reaches `/curator/new` from the rail there is nothing underneath it.
GoRoute _record(
  String path,
  RoleRequirement requirement,
  String fallback,
  Widget Function(GoRouterState state) build,
) {
  return GoRoute(
    path: path,
    builder: (context, state) => WorkspaceRecordScope(
      fallback: fallback,
      child: _guarded(state, requirement, build(state)),
    ),
  );
}

/// Wraps a workspace module in the shared shell, behind its role check.
///
/// The shell renders its own grouped navigation, so the active destination is
/// read from the location rather than each route naming itself.
Widget _workspace(GoRouterState state, WorkspaceRole role, Widget child) {
  final curator = role == WorkspaceRole.curator;
  final activeDestination = _workspaceSection(
    state.uri.path,
    curator ? '/curator' : '/admin',
  );
  // The back handler wraps the gate rather than sitting inside the workspace,
  // so it answers for the role check too. Rail navigation uses `go`, which
  // leaves the root stack a single entry, and a window with no `PopScope` at
  // all is one Android back press from closing Lookta.
  return Builder(
    builder: (context) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        handleWorkspaceBack(
          context,
          role: role,
          activeDestination: activeDestination,
        );
      },
      child: _guarded(
        state,
        curator ? RoleRequirement.curator : RoleRequirement.administrator,
        RoleWorkspacePage(
          role: role,
          activeDestination: activeDestination,
          child: child,
        ),
      ),
    ),
  );
}

/// Names the rail entry a workspace location belongs to.
///
/// A record page such as `/admin/analytics/<id>` keeps its own list
/// highlighted, so the answer is the first segment after the prefix, and the
/// workspace index answers to `dashboard`.
String _workspaceSection(String path, String prefix) {
  final remainder = path.startsWith(prefix)
      ? path.substring(prefix.length)
      : '';
  final segments = remainder.split('/').where((segment) => segment.isNotEmpty);
  return segments.isEmpty ? 'dashboard' : segments.first;
}

/// Wraps a protected destination so its role is checked before it renders.
///
/// The full requested location, query included, becomes the `returnTo`, so a
/// shared curator link survives the sign-in round trip.
Widget _guarded(
  GoRouterState state,
  RoleRequirement requirement,
  Widget child,
) {
  return RoleGate(
    requirement: requirement,
    returnTo: state.uri.toString(),
    child: child,
  );
}

String? _canonicalRedirect(Ref ref, GoRouterState state) {
  final path = state.uri.path;
  if (path == '/auth/callback') {
    return validInternalDestination(state.uri.queryParameters['next']) ?? '/';
  }
  // The AliExpress authorization redirect. It is not a page: it carries one
  // query parameter to the only screen that can spend it, and the settings
  // page prefills its code field from `ali_code` rather than exchanging it —
  // see `_ProviderRowState`, which explains why arriving cannot be consent.
  if (path == aliCallbackPath) {
    final code = state.uri.queryParameters['code']?.trim();
    return code == null || code.isEmpty
        ? '/admin/settings'
        : Uri(
            path: '/admin/settings',
            queryParameters: {'ali_code': code},
          ).toString();
  }
  if (path == '/Likes') {
    return '/likes';
  }
  final segments = state.uri.pathSegments;
  if (segments.isNotEmpty && {'ar', 'en'}.contains(segments.first)) {
    final languageCode = segments.first;
    if (ref.read(localeControllerProvider).languageCode != languageCode) {
      Future<void>.microtask(
        () => ref
            .read(localeControllerProvider.notifier)
            .select(Locale(languageCode)),
      );
    }
    final remainder = segments.skip(1).join('/');
    final canonical = remainder.isEmpty ? '/' : '/$remainder';
    return state.uri.hasQuery
        ? Uri(
            path: canonical,
            queryParameters: state.uri.queryParameters,
          ).toString()
        : canonical;
  }
  return null;
}

String? _validReturnTo(String? value) {
  return validInternalDestination(value);
}

class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off_outlined, size: 48),
              const SizedBox(height: 16),
              Text(
                context.l10n.unavailableTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(location, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/'),
                child: Text(context.l10n.backHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
