import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';

/// Width below which the rail collapses into a drawer.
///
/// Only a phone in portrait falls under this: everything wider keeps the rail
/// on screen, because a console whose navigation is hidden behind a hamburger
/// reads as a stack of separate screens rather than one workspace.
const _railBreakpoint = 600.0;

/// Width below which the visible rail uses its narrow measure.
const _wideRailBreakpoint = 900.0;

/// Rail measure once there is room for it.
///
/// Sized for the longest destination in either language rather than for the
/// shortest: "Promotion calendar", "Homepage sections" and their Arabic
/// equivalents wrapped or ellipsed at the old 286, which left a column of
/// half-read labels down the side of every console screen. The rail carries
/// labels at every width by design, so the width has to be the one that fits
/// them.
const _wideRailWidth = 340.0;

/// Rail measure between the two breakpoints.
const _narrowRailWidth = 272.0;

/// Sends a workspace back gesture somewhere useful instead of out of the app.
///
/// Rail navigation replaces its sibling rather than stacking, so at a module
/// there is nothing below to pop to and the honest answer is the workspace
/// index. At the index itself the stack may still hold whatever pushed the
/// workspace open; when a `go` has since cleared it, Profile is where both
/// workspaces are entered from.
///
/// This is a function rather than a method so the router can wrap the *role
/// gate* in it. The gate renders its own scaffold while the server decides
/// what someone may see, and a `PopScope` living inside [RoleWorkspacePage]
/// does not exist during that window — which is one of the two ways back used
/// to close Lookta outright.
void handleWorkspaceBack(
  BuildContext context, {
  required WorkspaceRole role,
  required String activeDestination,
}) {
  final prefix = role == WorkspaceRole.curator ? '/curator' : '/admin';
  if (activeDestination != 'dashboard') {
    context.go(prefix);
    return;
  }
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/profile');
  }
}

/// Answers the back gesture on a page that may have nothing beneath it.
///
/// `GoRouterDelegate.popRoute` walks the navigators and returns `false` when
/// none will handle the gesture; Android reads that `false` as "there is
/// nowhere to go" and closes the app. A workspace record page declared outside
/// the shell has no stack of its own unless it was pushed — and the rail
/// navigates with `go`, which replaces the root stack — so relying on having
/// been pushed is how back came to close Lookta.
///
/// Wrap this *outside* any role check. The gate renders its own scaffold while
/// the server decides what someone may see, and a scope living inside it does
/// not exist during that window.
class WorkspaceRecordScope extends StatelessWidget {
  /// Guarantees [child] answers back, falling back to [fallback].
  const WorkspaceRecordScope({
    required this.fallback,
    required this.child,
    super.key,
  });

  /// Location to return to when there is no stack to pop.
  final String fallback;

  /// The page this stands in front of.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(fallback);
        }
      },
      child: child,
    );
  }
}

/// Role workspace shell hosting the curator and administrator modules.
///
/// Built once by a `ShellRoute`, so moving between destinations swaps only
/// [child] and leaves the rail — including its scroll position — alone.
class RoleWorkspacePage extends StatelessWidget {
  /// Creates a curator or administrator workspace.
  const RoleWorkspacePage({
    required this.role,
    required this.activeDestination,
    required this.child,
    super.key,
  });

  /// Workspace role.
  final WorkspaceRole role;

  /// Rail entry to highlight, `dashboard` for the workspace index.
  final String activeDestination;

  /// Module content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final destinations = role == WorkspaceRole.curator
        ? _curatorDestinations
        : _adminDestinations;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => handleWorkspaceBack(
            context,
            role: role,
            activeDestination: activeDestination,
          ),
        ),
        title: Text(
          role == WorkspaceRole.curator
              ? context.l10n.curatorStudio
              : context.l10n.adminConsole,
        ),
        actions: [
          IconButton(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home_outlined),
            tooltip: context.l10n.backHome,
          ),
          if (MediaQuery.sizeOf(context).width < _railBreakpoint)
            Builder(
              builder: (context) => IconButton(
                onPressed: Scaffold.of(context).openEndDrawer,
                icon: const Icon(Icons.menu_rounded),
                tooltip: MaterialLocalizations.of(context).showMenuTooltip,
              ),
            ),
        ],
      ),
      // The drawer only exists where the rail cannot fit: the app bar's
      // leading slot is the back button at every width, so the opener is an
      // action beside Home rather than the usual hamburger.
      endDrawer: MediaQuery.sizeOf(context).width < _railBreakpoint
          ? Drawer(
              width: _narrowRailWidth,
              child: SafeArea(
                child: _DestinationList(
                  role: role,
                  destinations: destinations,
                  activeDestination: activeDestination,
                ),
              ),
            )
          : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _railBreakpoint) {
            return child;
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: constraints.maxWidth >= _wideRailBreakpoint
                    ? _wideRailWidth
                    : _narrowRailWidth,
                child: Material(
                  color: Theme.of(context).cardTheme.color,
                  child: SafeArea(
                    top: false,
                    child: _DestinationList(
                      role: role,
                      destinations: destinations,
                      activeDestination: activeDestination,
                    ),
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          );
        },
      ),
    );
  }
}

/// Available operational workspaces.
enum WorkspaceRole { curator, administrator }

/// Single workload figure shown on an operational dashboard.
class WorkspaceMetricCard extends StatelessWidget {
  /// Creates a metric card.
  const WorkspaceMetricCard({
    required this.label,
    required this.value,
    required this.accent,
    super.key,
  });

  /// What the figure counts.
  final String label;

  /// The figure itself.
  final String value;

  /// Accent stripe colour, always paired with [label].
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(26),
        boxShadow: context.lookta.deepShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 5,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 20),
          Text(value, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 6),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _DestinationList extends StatelessWidget {
  const _DestinationList({
    required this.role,
    required this.destinations,
    required this.activeDestination,
  });

  final WorkspaceRole role;
  final List<_WorkspaceDestination> destinations;
  final String? activeDestination;

  @override
  Widget build(BuildContext context) {
    final prefix = role == WorkspaceRole.curator ? '/curator' : '/admin';
    // The administrator list is long and its destinations sound alike, so it
    // is grouped. The curator list carries no group names and renders flat.
    final headings = <int>{};
    var lastGroup = '';
    for (final (index, destination) in destinations.indexed) {
      if (destination.group.isNotEmpty && destination.group != lastGroup) {
        headings.add(index);
        lastGroup = destination.group;
      }
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final (index, destination) in destinations.indexed) ...[
          if (headings.contains(index))
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
              child: Text(
                destination.group.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: context.lookta.mutedInk,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: ListTile(
              selected: activeDestination == destination.path,
              selectedTileColor: context.lookta.coral.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              // Tightened so the label gets the width instead of the gutters.
              horizontalTitleGap: 12,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: Icon(destination.icon),
              // Labels stay visible at every width: the destinations are too
              // numerous and too similar for icons alone to identify them. A
              // long one wraps rather than ellipsing, because half a
              // destination name is not a destination name.
              title: Text(destination.label, softWrap: true),
              onTap: () {
                // In the drawer the list sits above the content it is about to
                // change, so it has to get out of the way itself.
                if (Scaffold.maybeOf(context)?.isEndDrawerOpen ?? false) {
                  Navigator.of(context).pop();
                }
                final path = destination.path == 'dashboard'
                    ? prefix
                    : '$prefix/${destination.path}';
                context.go(path);
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _WorkspaceDestination {
  const _WorkspaceDestination(
    this.path,
    this.label,
    this.icon, {
    this.group = '',
  });

  final String path;
  final String label;
  final IconData icon;

  /// Navigation group heading, or empty for an ungrouped list.
  final String group;
}

const _curatorDestinations = [
  _WorkspaceDestination(
    'dashboard',
    'Dashboard',
    Icons.space_dashboard_outlined,
  ),
  _WorkspaceDestination('new', 'New product', Icons.add_box_outlined),
  _WorkspaceDestination('products', 'My products', Icons.inventory_2_outlined),
  _WorkspaceDestination('discover', 'Discover', Icons.travel_explore_outlined),
  _WorkspaceDestination('campaigns', 'Campaigns', Icons.campaign_outlined),
  _WorkspaceDestination(
    'promotion-calendar',
    'Promotion calendar',
    Icons.calendar_month_outlined,
  ),
];

const _adminDestinations = [
  _WorkspaceDestination(
    'dashboard',
    'Dashboard',
    Icons.space_dashboard_outlined,
    group: 'Overview',
  ),
  _WorkspaceDestination(
    'review',
    'Review queue',
    Icons.fact_check_outlined,
    group: 'Overview',
  ),
  _WorkspaceDestination(
    'products',
    'Products',
    Icons.inventory_2_outlined,
    group: 'Catalog',
  ),
  _WorkspaceDestination(
    'categories',
    'Categories',
    Icons.category_outlined,
    group: 'Catalog',
  ),
  _WorkspaceDestination(
    'templates',
    'Templates',
    Icons.view_quilt_outlined,
    group: 'Catalog',
  ),
  _WorkspaceDestination('tags', 'Tags', Icons.sell_outlined, group: 'Catalog'),
  _WorkspaceDestination(
    'collections',
    'Collections',
    Icons.collections_outlined,
    group: 'Catalog',
  ),
  _WorkspaceDestination(
    'homepage',
    'Homepage sections',
    Icons.dashboard_customize_outlined,
    group: 'Catalog',
  ),
  _WorkspaceDestination(
    'source-categories',
    'Source mapping',
    Icons.alt_route_outlined,
    group: 'Catalog',
  ),
  _WorkspaceDestination(
    'media-health',
    'Media health',
    Icons.image_search,
    group: 'Catalog',
  ),
  _WorkspaceDestination(
    'curator-metrics',
    'Curator metrics',
    Icons.insights_outlined,
    group: 'Intelligence',
  ),
  _WorkspaceDestination(
    'engagement',
    'Engagement',
    Icons.query_stats_outlined,
    group: 'Intelligence',
  ),
  _WorkspaceDestination(
    'translations',
    'Translations',
    Icons.translate_outlined,
    group: 'Intelligence',
  ),
  _WorkspaceDestination(
    'users',
    'Users',
    Icons.group_outlined,
    group: 'People',
  ),
  _WorkspaceDestination(
    'broadcasts',
    'Broadcasts',
    Icons.notifications_active,
    group: 'People',
  ),
  _WorkspaceDestination(
    'earnings',
    'Earnings',
    Icons.payments_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'snapshots',
    'Snapshot drift',
    Icons.compare_arrows_rounded,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'affiliate-alerts',
    'Affiliate alerts',
    Icons.notifications_none_rounded,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'promotion-calendar',
    'Promotion calendar',
    Icons.calendar_month_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'analytics',
    'Product analytics',
    Icons.query_stats_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'shop-analytics',
    'Shop analytics',
    Icons.storefront_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'reports',
    'Scheduled reports',
    Icons.schedule_send_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'jobs',
    'Jobs and runs',
    Icons.run_circle_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'health',
    'System health',
    Icons.monitor_heart_outlined,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'audit',
    'Audit history',
    Icons.history_toggle_off,
    group: 'Money and moderation',
  ),
  _WorkspaceDestination(
    'settings',
    'Settings',
    Icons.tune_rounded,
    group: 'App global settings',
  ),
  _WorkspaceDestination(
    'ai',
    'AI services',
    Icons.auto_awesome_outlined,
    group: 'App global settings',
  ),
];

/// Route name of each administrator destination, in navigation order.
///
/// Exposed for the same reason the group sequence is: the console walk asserts
/// every destination loads, and its list of routes is written by hand. Without
/// something holding the two together, adding a destination and forgetting the
/// walk leaves the new screen unwalked while every test still passes — which
/// is precisely what adding `jobs` did before this getter existed.
@visibleForTesting
List<String> get adminDestinationNames => _adminDestinations
    .map((destination) => destination.path)
    .toList(growable: false);

/// Group name of each administrator destination, in navigation order.
///
/// A heading is emitted wherever the group changes, so a group interrupted by
/// another one renders its heading twice. Exposed so a test can hold that
/// rule: appending a destination to the end of the list is the natural way to
/// add one, and the natural way to break this.
@visibleForTesting
List<String> get adminDestinationGroups => _adminDestinations
    .map((destination) => destination.group)
    .toList(growable: false);
