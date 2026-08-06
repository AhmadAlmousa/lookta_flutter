import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_breakpoints.dart';
import '../../../l10n/l10n.dart';
import 'wide_header.dart';

/// Persistent four-destination shopper navigation.
class ShopperShell extends StatelessWidget {
  /// Creates the shell around the active branch.
  const ShopperShell({required this.navigationShell, super.key});

  /// State-preserving branch navigator.
  final StatefulNavigationShell navigationShell;

  /// Answers the back gesture at the bottom of the app.
  ///
  /// Nothing above this handled it, so the only remaining moves are inside the
  /// shell: any destination other than Home falls back to Home, and Home
  /// itself asks before leaving rather than closing under the reader.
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
      _Destination(context.l10n.home, Icons.home_outlined, Icons.home_rounded),
      _Destination(
        context.l10n.explore,
        Icons.explore_outlined,
        Icons.explore_rounded,
      ),
      _Destination(
        context.l10n.likes,
        Icons.bookmark_border_rounded,
        Icons.bookmark_rounded,
      ),
      _Destination(
        context.l10n.profile,
        Icons.person_outline_rounded,
        Icons.person_rounded,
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
          if (constraints.maxWidth >= LooktaBreakpoints.wideNavigation &&
              textScale < 1.8) {
            return Scaffold(
              body: Column(
                children: [
                  WideHeader(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _select,
                  ),
                  const Divider(),
                  Expanded(child: navigationShell),
                ],
              ),
            );
          }
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              key: const ValueKey('compact-shopper-navigation'),
              height: (76 * textScale).clamp(76, 112),
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _select,
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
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
