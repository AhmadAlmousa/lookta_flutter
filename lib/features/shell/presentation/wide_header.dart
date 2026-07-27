import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_wordmark.dart';
import '../../engagement/presentation/notification_bell.dart';

/// Wide shopper menu header with state-preserving branch navigation.
class WideHeader extends StatelessWidget {
  /// Creates a wide navigation header.
  const WideHeader({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  /// Selected shopper destination.
  final int selectedIndex;

  /// Selects a shopper destination.
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final destinations = [
      _HeaderDestination(context.l10n.home, Icons.home_outlined),
      _HeaderDestination(context.l10n.explore, Icons.explore_outlined),
      _HeaderDestination(context.l10n.likes, Icons.bookmark_border_rounded),
      _HeaderDestination(context.l10n.profile, Icons.person_outline_rounded),
    ];
    return Semantics(
      container: true,
      label: context.l10n.navigationMenu,
      child: Material(
        key: const ValueKey('wide-shopper-header'),
        color: context.lookta.surface,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const LooktaWordmark(compact: true),
                    const SizedBox(width: 28),
                    Expanded(
                      child: FocusTraversalGroup(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final (index, destination)
                                in destinations.indexed)
                              Semantics(
                                selected: selectedIndex == index,
                                button: true,
                                child: TextButton.icon(
                                  onPressed: () => onDestinationSelected(index),
                                  icon: Icon(
                                    selectedIndex == index
                                        ? Icons.circle
                                        : destination.icon,
                                    size: selectedIndex == index ? 9 : 19,
                                  ),
                                  label: Text(
                                    destination.label,
                                    style: TextStyle(
                                      fontWeight: selectedIndex == index
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      tooltip: context.l10n.search,
                      onPressed: () => context.push('/search'),
                      icon: const Icon(Icons.search_rounded),
                    ),
                    const NotificationBell(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderDestination {
  const _HeaderDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}
