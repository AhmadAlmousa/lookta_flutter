import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/internal_destination.dart';
import '../../features/account/presentation/profile_page.dart';
import '../../features/auth/presentation/auth_page.dart';
import '../../features/auth/presentation/set_password_page.dart';
import '../../features/catalog/presentation/pages/browse_page.dart';
import '../../features/catalog/presentation/pages/editorial_page.dart';
import '../../features/catalog/presentation/pages/home_page.dart';
import '../../features/catalog/presentation/pages/likes_page.dart';
import '../../features/catalog/presentation/pages/product_detail_page.dart';
import '../../features/catalog/presentation/pages/search_page.dart';
import '../../features/operations/presentation/new_product_page.dart';
import '../../features/operations/presentation/role_workspace_page.dart';
import '../../features/shell/presentation/shopper_shell.dart';
import '../../l10n/l10n.dart';
import '../startup_destination.dart';

/// Provides the app-scoped declarative router.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.watch(initialAppLocationProvider),
    redirect: _canonicalRedirect,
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
                builder: (context, state) => const BrowsePage(),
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
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: '/product/:slug',
        name: 'product',
        builder: (context, state) =>
            ProductDetailPage(slug: state.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: '/category/:slug',
        builder: (context, state) => EditorialPage(
          kind: 'Category',
          identifier: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/collection/:slug',
        builder: (context, state) => EditorialPage(
          kind: 'Collection',
          identifier: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/campaign/:slug',
        builder: (context, state) => EditorialPage(
          kind: 'Campaign',
          identifier: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/creator/:id',
        builder: (context, state) => EditorialPage(
          kind: 'Creator',
          identifier: state.pathParameters['id'] ?? '',
        ),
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
        builder: (context, state) =>
            const RoleWorkspacePage(role: WorkspaceRole.curator),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) =>
                NewProductPage(initialUrl: state.uri.queryParameters['url']),
          ),
          GoRoute(
            path: ':section',
            builder: (context, state) => RoleWorkspacePage(
              role: WorkspaceRole.curator,
              activeDestination: state.pathParameters['section'],
            ),
          ),
          GoRoute(
            path: 'edit/:id',
            builder: (context, state) => const RoleWorkspacePage(
              role: WorkspaceRole.curator,
              activeDestination: 'edit',
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) =>
            const RoleWorkspacePage(role: WorkspaceRole.administrator),
        routes: [
          GoRoute(
            path: ':section',
            builder: (context, state) => RoleWorkspacePage(
              role: WorkspaceRole.administrator,
              activeDestination: state.pathParameters['section'],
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

String? _canonicalRedirect(BuildContext context, GoRouterState state) {
  final path = state.uri.path;
  if (path == '/auth/callback') {
    return validInternalDestination(state.uri.queryParameters['next']) ?? '/';
  }
  if (path == '/Likes') {
    return '/likes';
  }
  final segments = state.uri.pathSegments;
  if (segments.isNotEmpty && {'ar', 'en'}.contains(segments.first)) {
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
