import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';

/// Role workspace shell used while secured operational modules are added.
class RoleWorkspacePage extends StatelessWidget {
  /// Creates a curator or administrator workspace.
  const RoleWorkspacePage({
    required this.role,
    this.activeDestination,
    this.child,
    super.key,
  });

  /// Workspace role.
  final WorkspaceRole role;

  /// Active nested module path.
  final String? activeDestination;

  /// Module content, or `null` while a destination is still a placeholder.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final destinations = role == WorkspaceRole.curator
        ? _curatorDestinations
        : _adminDestinations;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          role == WorkspaceRole.curator
              ? context.l10n.curatorStudio
              : context.l10n.adminConsole,
        ),
        // An action rather than the leading slot: on narrow windows the leading
        // slot is the drawer's hamburger, and the drawer is the only navigation
        // there. Without this the workspaces were a one-way door — they sit
        // outside the shopper shell, so they show no bottom navigation, and the
        // destination list's own `go` clears whatever stack got you in.
        actions: [
          IconButton(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home_outlined),
            tooltip: context.l10n.backHome,
          ),
        ],
      ),
      drawer: MediaQuery.sizeOf(context).width < 900
          ? Drawer(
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
          final wide = constraints.maxWidth >= 900;
          final content =
              child ??
              _WorkspaceContent(
                role: role,
                activeDestination: activeDestination,
              );
          if (!wide) {
            return content;
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 286,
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
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }
}

/// Available operational workspaces.
enum WorkspaceRole { curator, administrator }

class _WorkspaceContent extends StatelessWidget {
  const _WorkspaceContent({
    required this.role,
    required this.activeDestination,
  });

  final WorkspaceRole role;
  final String? activeDestination;

  @override
  Widget build(BuildContext context) {
    final label = activeDestination ?? 'dashboard';
    return SingleChildScrollView(
      child: LooktaPage(
        maxWidth: 920,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.replaceAll('-', ' '),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.comingInPhase,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
            ),
            const SizedBox(height: 28),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                WorkspaceMetricCard(
                  label: role == WorkspaceRole.curator
                      ? 'Editorial drafts'
                      : 'Catalog health',
                  value: '—',
                  accent: context.lookta.coral,
                ),
                WorkspaceMetricCard(
                  label: role == WorkspaceRole.curator
                      ? 'Awaiting review'
                      : 'Operational alerts',
                  value: '—',
                  accent: context.lookta.lime,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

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
              leading: Icon(destination.icon),
              // Labels stay visible at every width: the destinations are too
              // numerous and too similar for icons alone to identify them.
              title: Text(destination.label),
              onTap: () {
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
