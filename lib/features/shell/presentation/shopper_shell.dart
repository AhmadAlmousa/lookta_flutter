import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_breakpoints.dart';
import '../../../l10n/l10n.dart';
import '../../catalog/application/catalog_providers.dart';

/// Persistent four-destination shopper navigation.
class ShopperShell extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final destinations = [
      FrameNavItem(glyph: LooktaGlyph.discover, label: context.l10n.home),
      FrameNavItem(glyph: LooktaGlyph.explore, label: context.l10n.explore),
      FrameNavItem(
        glyph: LooktaGlyph.saved,
        label: context.l10n.likes,
        pulse: ref.watch(guestLikesProvider).asData?.value.length,
      ),
      FrameNavItem(glyph: LooktaGlyph.you, label: context.l10n.profile),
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
                          icon: LooktaIcon(
                            destination.glyph,
                            color: context.palette.quiet,
                          ),
                          selectedIcon: LooktaIcon(
                            destination.glyph,
                            color: context.palette.ink,
                          ),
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
            // The page runs on beneath the bar, which is frosted.
            extendBody: true,
            body: navigationShell,
            bottomNavigationBar: FrameNavBar(
              key: const ValueKey('compact-shopper-navigation'),
              index: navigationShell.currentIndex,
              onSelect: _select,
              items: destinations,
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
