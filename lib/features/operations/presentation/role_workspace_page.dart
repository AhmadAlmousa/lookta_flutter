import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_expressive.dart';
import '../../account/application/account_providers.dart';
import '../../engagement/presentation/notification_bell.dart';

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
    final compact = MediaQuery.sizeOf(context).width < _railBreakpoint;
    return Scaffold(
      // On a phone the expressive boards replace the app bar with a header
      // block inside the page: a two-line title, the account's actions beside
      // it, and the three roles stated in full underneath rather than hidden
      // behind whichever one is already showing.
      appBar: compact
          ? null
          : AppBar(
              leading: BackButton(
                onPressed: () => handleWorkspaceBack(
                  context,
                  role: role,
                  activeDestination: activeDestination,
                ),
              ),
              title: _WorkspaceRoleSwitcher(role: role),
              actions: [
                IconButton(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home_outlined),
                  tooltip: context.l10n.backHome,
                ),
              ],
            ),
      // The drawer only exists where the rail cannot fit, and is opened from a
      // named control in the header rather than a hamburger.
      endDrawer: compact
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
            return SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WorkspaceHeader(
                    role: role,
                    activeDestination: activeDestination,
                  ),
                  Expanded(child: child),
                ],
              ),
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 12,
                  bottom: 12,
                ),
                child: SizedBox(
                  width: constraints.maxWidth >= _wideRailBreakpoint
                      ? _wideRailWidth
                      : _narrowRailWidth,
                  child: Material(
                    key: const ValueKey('workspace-expressive-rail'),
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    elevation: 1,
                    shadowColor: Theme.of(context).colorScheme.shadow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusDirectional.only(
                        topEnd: Radius.circular(context.shapes.extraLarge),
                        bottomEnd: Radius.circular(context.shapes.extraLarge),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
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

/// The phone workspace's own header: who is here, where, and as which role.
class _WorkspaceHeader extends ConsumerWidget {
  const _WorkspaceHeader({required this.role, required this.activeDestination});

  final WorkspaceRole role;
  final String activeDestination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(accountProfileProvider).asData?.value;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BackButton(
                onPressed: () => handleWorkspaceBack(
                  context,
                  role: role,
                  activeDestination: activeDestination,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile != null)
                      Text(
                        profile.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    Semantics(
                      header: true,
                      child: Text(
                        role == WorkspaceRole.curator
                            ? context.l10n.curatorStudio
                            : context.l10n.adminConsole,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
              ),
              const NotificationBell(),
              Builder(
                builder: (context) => IconButton(
                  onPressed: Scaffold.of(context).openEndDrawer,
                  icon: const Icon(Icons.dashboard_outlined),
                  tooltip: context.l10n.accountTools,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: LooktaSegmentedPill<_WorkspaceSeat>(
              key: const ValueKey('workspace-role-switcher'),
              selected: role == WorkspaceRole.curator
                  ? _WorkspaceSeat.curator
                  : _WorkspaceSeat.administrator,
              onSelected: (seat) => context.go(switch (seat) {
                _WorkspaceSeat.shopper => '/',
                _WorkspaceSeat.curator => '/curator',
                _WorkspaceSeat.administrator => '/admin',
              }),
              segments: [
                LooktaTab(
                  value: _WorkspaceSeat.shopper,
                  label: context.l10n.roleShopper,
                ),
                LooktaTab(
                  value: _WorkspaceSeat.curator,
                  label: context.l10n.roleCurator,
                ),
                LooktaTab(
                  value: _WorkspaceSeat.administrator,
                  label: context.l10n.roleAdministrator,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three seats the role control moves between, shopper included.
enum _WorkspaceSeat { shopper, curator, administrator }

class _WorkspaceRoleSwitcher extends StatelessWidget {
  const _WorkspaceRoleSwitcher({required this.role});

  final WorkspaceRole role;

  @override
  Widget build(BuildContext context) {
    final activeLabel = role == WorkspaceRole.curator
        ? context.l10n.curatorStudio
        : context.l10n.adminConsole;
    return MenuAnchor(
      builder: (context, controller, child) => TextButton.icon(
        key: const ValueKey('workspace-role-switcher'),
        onPressed: controller.isOpen ? controller.close : controller.open,
        icon: Icon(
          role == WorkspaceRole.curator
              ? Icons.edit_note_rounded
              : Icons.admin_panel_settings_rounded,
        ),
        label: Text(activeLabel),
        iconAlignment: IconAlignment.end,
      ),
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.shopping_bag_rounded),
          onPressed: () => context.go('/'),
          child: Text(context.l10n.shopperRole),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.edit_note_rounded),
          trailingIcon: role == WorkspaceRole.curator
              ? const Icon(Icons.check_rounded)
              : null,
          onPressed: () => context.go('/curator'),
          child: Text(context.l10n.curatorStudio),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.admin_panel_settings_rounded),
          trailingIcon: role == WorkspaceRole.administrator
              ? const Icon(Icons.check_rounded)
              : null,
          onPressed: () => context.go('/admin'),
          child: Text(context.l10n.adminConsole),
        ),
      ],
    );
  }
}

/// How prominently a [WorkspaceMetricCard] states its figure.
enum WorkspaceMetricEmphasis {
  /// One figure among several, in a neutral container.
  ordinary,

  /// The figure the panel is about, on the primary container.
  lead,

  /// A figure worth noticing beside the lead, on the tertiary container.
  accent,
}

/// Single workload figure shown on an operational dashboard.
///
/// The expressive boards state a panel's headline figure large and on a filled
/// container, with the supporting counts smaller beside it, so a glance lands
/// on the number the panel exists for rather than on a row of equals.
class WorkspaceMetricCard extends StatelessWidget {
  /// Creates a metric card.
  const WorkspaceMetricCard({
    required this.label,
    required this.value,
    this.emphasis = WorkspaceMetricEmphasis.ordinary,
    this.note,
    super.key,
  });

  /// What the figure counts.
  final String label;

  /// The figure itself.
  final String value;

  /// How prominently the figure is stated.
  final WorkspaceMetricEmphasis emphasis;

  /// Optional qualifier printed under a lead figure.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final lead = emphasis == WorkspaceMetricEmphasis.lead;
    final (background, foreground) = switch (emphasis) {
      WorkspaceMetricEmphasis.lead => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      WorkspaceMetricEmphasis.accent => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      WorkspaceMetricEmphasis.ordinary => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
      ),
    };
    return Semantics(
      container: true,
      label: '$label: $value',
      child: Container(
        padding: EdgeInsets.all(lead ? 18 : 16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(
            lead ? context.shapes.extraLarge : context.shapes.largeIncreased,
          ),
        ),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (lead) ...[
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(color: foreground),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: textTheme.displaySmall?.copyWith(color: foreground),
                ),
                if (note case final note?) ...[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: textTheme.labelLarge?.copyWith(color: foreground),
                  ),
                ],
              ] else ...[
                Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(color: foreground),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: emphasis == WorkspaceMetricEmphasis.accent
                        ? foreground
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Two-per-row board of workload figures, lead figure across the top.
class WorkspaceMetricBoard extends StatelessWidget {
  /// Creates a metric board.
  const WorkspaceMetricBoard({required this.cards, this.lead, super.key});

  /// The figure the panel is about, shown across the full measure.
  final Widget? lead;

  /// Supporting figures, laid two per row on a phone.
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 3 : 2;
        const spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (lead case final lead?) ...[lead, const SizedBox(height: 12)],
            Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final card in cards) SizedBox(width: width, child: card),
              ],
            ),
          ],
        );
      },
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
    // The administrator list is long and its destinations sound alike, so it
    // is grouped. The curator list carries no group names and renders as one
    // group. Either way each group is a single surface with hairlines between
    // its rows, as the boards draw the workspace's own tool list — twenty-six
    // separately outlined tiles was the console's loudest screen.
    final groups = <String, List<_WorkspaceDestination>>{};
    for (final destination in destinations) {
      groups.putIfAbsent(destination.group, () => []).add(destination);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final entry in groups.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: LooktaRowGroup(
              label: entry.key.isEmpty ? null : entry.key,
              children: [
                for (final destination in entry.value)
                  _DestinationRow(
                    role: role,
                    destination: destination,
                    selected: activeDestination == destination.path,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.role,
    required this.destination,
    required this.selected,
  });

  final WorkspaceRole role;
  final _WorkspaceDestination destination;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final prefix = role == WorkspaceRole.curator ? '/curator' : '/admin';
    // Selection is the row's own fill inside the group, so the container keeps
    // its shape and only the active row changes colour.
    return AnimatedContainer(
      duration: context.motion.effective(context, context.motion.short),
      curve: context.motion.standard,
      color: selected ? scheme.secondaryContainer : Colors.transparent,
      child: Semantics(
        selected: selected,
        child: InkWell(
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  destination.icon,
                  size: 22,
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    destination.label,
                    softWrap: true,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: selected
                          ? scheme.onSecondaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
