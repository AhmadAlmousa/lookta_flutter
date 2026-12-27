import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_breakpoints.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_expressive.dart';

/// Persistent four-destination shopper navigation.
class ShopperShell extends StatelessWidget {
  /// Creates the shell around the active branch.
  const ShopperShell({required this.navigationShell, super.key});

  /// State-preserving branch navigator.
  final StatefulNavigationShell navigationShell;

  /// Answers the back gesture at the bottom of the app.
  Future<void> _handleBack(BuildContext context) async {
    if (navigationShell.currentIndex != 0) {
      navigationShell.goBranch(0);
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.exitAppTitle),
        content: Text(context.l10n.exitAppBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.exitAppConfirm),
          ),
        ],
      ),
    );
    if (leave ?? false) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = [
      _Destination(
        context.l10n.home,
        Icons.auto_awesome_outlined,
        Icons.auto_awesome_rounded,
      ),
      _Destination(
        context.l10n.explore,
        Icons.search_rounded,
        Icons.search_rounded,
      ),
      _Destination(
        context.l10n.likes,
        Icons.favorite_border_rounded,
        Icons.favorite_rounded,
      ),
      _Destination(
        context.l10n.profile,
        Icons.account_circle_outlined,
        Icons.account_circle_rounded,
      ),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack(context);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final useRail =
              constraints.maxWidth >= LooktaBreakpoints.navigationRail &&
              textScale < 1.8;
          if (useRail) {
            final extended =
                constraints.maxWidth >= LooktaBreakpoints.expandedNavigation &&
                textScale < 1.35;
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    key: const ValueKey('adaptive-shopper-navigation-rail'),
                    extended: extended,
                    minWidth: 96,
                    minExtendedWidth: 220,
                    groupAlignment: -0.72,
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _select,
                    labelType: extended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    destinations: [
                      for (final destination in destinations)
                        NavigationRailDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: Text(destination.label),
                        ),
                    ],
                  ),
                  const VerticalDivider(),
                  Expanded(child: navigationShell),
                ],
              ),
            );
          }
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: LooktaExpressiveNavigationBar(
              key: const ValueKey('compact-shopper-navigation'),
              height: (80 * textScale).clamp(80, 112),
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _select,
              destinations: [
                for (final destination in destinations)
                  LooktaNavigationDestination(
                    icon: destination.icon,
                    selectedIcon: destination.selectedIcon,
                    label: destination.label,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _select(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
