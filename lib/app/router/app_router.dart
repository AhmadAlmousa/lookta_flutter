import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/internal_destination.dart';
import '../../features/account/presentation/profile_page.dart';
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
import '../../features/curator/presentation/campaign_editor_page.dart';
import '../../features/curator/presentation/campaigns_list_page.dart';
import '../../features/curator/presentation/curator_dashboard.dart';
import '../../features/curator/presentation/discover_page.dart';
import '../../features/curator/presentation/my_products_page.dart';
import '../../features/curator/presentation/product_editor_page.dart';
import '../../features/engagement/presentation/notifications_page.dart';
import '../../features/engagement/presentation/saved_searches_page.dart';
import '../../features/engagement/presentation/watchlists_page.dart';
import '../../features/operations/presentation/new_product_page.dart';
import '../../features/operations/presentation/role_workspace_page.dart';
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
      GoRoute(
        path: '/curator',
        builder: (context, state) => _guarded(
          state,
          RoleRequirement.curator,
          const RoleWorkspacePage(
            role: WorkspaceRole.curator,
            child: CuratorDashboard(),
          ),
        ),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              NewProductPage(initialUrl: state.uri.queryParameters['url']),
            ),
          ),
          GoRoute(
            path: 'products',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              const RoleWorkspacePage(
                role: WorkspaceRole.curator,
                activeDestination: 'products',
                child: MyProductsPage(),
              ),
            ),
          ),
          GoRoute(
            path: 'discover',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              const RoleWorkspacePage(
                role: WorkspaceRole.curator,
                activeDestination: 'discover',
                child: DiscoverPage(),
              ),
            ),
          ),
          GoRoute(
            path: 'edit/:id',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              ProductEditorPage(productId: state.pathParameters['id'] ?? ''),
            ),
          ),
          GoRoute(
            path: 'campaigns',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              const RoleWorkspacePage(
                role: WorkspaceRole.curator,
                activeDestination: 'campaigns',
                child: CampaignsListPage(),
              ),
            ),
          ),
          GoRoute(
            path: 'campaigns/:id',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              CampaignEditorPage(campaignId: state.pathParameters['id'] ?? ''),
            ),
          ),
          GoRoute(
            path: ':section',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.curator,
              RoleWorkspacePage(
                role: WorkspaceRole.curator,
                activeDestination: state.pathParameters['section'],
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => _guarded(
          state,
          RoleRequirement.administrator,
          const RoleWorkspacePage(role: WorkspaceRole.administrator),
        ),
        routes: [
          GoRoute(
            path: ':section',
            builder: (context, state) => _guarded(
              state,
              RoleRequirement.administrator,
              RoleWorkspacePage(
                role: WorkspaceRole.administrator,
                activeDestination: state.pathParameters['section'],
              ),
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        _RouteErrorPage(location: state.uri.toString()),
  );
  ref.onDispose(router.dispose);
  return router;
});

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
