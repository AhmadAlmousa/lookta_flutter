import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/lookta_tokens.dart';

/// One destination in Lookta's expressive navigation components.
@immutable
class LooktaNavigationDestination {
  /// Creates a destination with optional selected icon artwork.
  const LooktaNavigationDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  /// Localized destination label.
  final String label;

  /// Icon shown while not selected.
  final IconData icon;

  /// Optional filled icon shown while selected.
  final IconData? selectedIcon;
}

/// Four-destination navigation bar with a morphing selection indicator.
class LooktaExpressiveNavigationBar extends StatelessWidget {
  /// Creates the expressive compact navigation bar.
  const LooktaExpressiveNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.height = 80,
    super.key,
  });

  /// Ordered navigation destinations.
  final List<LooktaNavigationDestination> destinations;

  /// Index of the selected destination.
  final int selectedIndex;

  /// Selects a destination by index.
  final ValueChanged<int> onDestinationSelected;

  /// Bar height before the device bottom inset.
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                for (final (index, destination) in destinations.indexed)
                  Expanded(
                    child: _NavigationItem(
                      destination: destination,
                      selected: selectedIndex == index,
                      onPressed: () => onDestinationSelected(index),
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

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.onPressed,
  });

  final LooktaNavigationDestination destination;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = context.motion;
    final foreground = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      child: InkWell(
        onTap: onPressed,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.focused)) {
            return foreground.withValues(alpha: 0.10);
          }
          if (states.contains(WidgetState.hovered)) {
            return foreground.withValues(alpha: 0.08);
          }
          return null;
        }),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: motion.effective(context, motion.medium),
                curve: motion.spatial,
                width: selected ? 56 : 32,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? scheme.secondaryContainer : null,
                  borderRadius: BorderRadius.circular(selected ? 16 : 1000),
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: motion.effective(context, motion.short),
                  child: Icon(
                    selected
                        ? destination.selectedIcon ?? destination.icon
                        : destination.icon,
                    key: ValueKey(selected),
                    size: 24,
                    color: foreground,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: motion.effective(context, motion.short),
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Outlined chip whose selected state morphs from a stadium into a soft square.
///
/// The expressive boards use this shape for every horizontal choice band —
/// home's categories, Explore's condition filter — so the morph reads as one
/// gesture across the app rather than as a per-screen flourish.
class LooktaExpressiveChip extends StatelessWidget {
  /// Creates a morphing choice chip.
  const LooktaExpressiveChip({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.height = 36,
    super.key,
  });

  /// Localized chip label.
  final String label;

  /// Whether this choice is the active one.
  final bool selected;

  /// Handles activation.
  final VoidCallback onPressed;

  /// Chip height before text scaling.
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = context.motion;
    final radius = BorderRadius.circular(selected ? 12 : 1000);
    final scaled = MediaQuery.textScalerOf(context).scale(height);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: motion.effective(context, motion.medium),
        curve: motion.spatial,
        height: scaled.clamp(height, height * 1.9),
        decoration: BoxDecoration(
          color: selected ? scheme.secondaryContainer : null,
          borderRadius: radius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small heading that names the group of rows or tiles beneath it.
///
/// The boards label a group with a quiet `titleSmall` line *above* its
/// container rather than a heading inside it, which is what lets several
/// groups follow each other without each one reading as a new page.
class LooktaGroupLabel extends StatelessWidget {
  /// Creates a group label.
  const LooktaGroupLabel(this.label, {super.key});

  /// Localized group name.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Related rows in one container, separated by hairlines.
///
/// One surface with dividers rather than a stack of separate cards: the boards
/// use this for every list of settings, destinations, and figures, and a card
/// per row turns a list of five things into five things to look at.
class LooktaRowGroup extends StatelessWidget {
  /// Creates a grouped list.
  const LooktaRowGroup({required this.children, this.label, super.key});

  /// Optional group name, rendered above the container.
  final String? label;

  /// Rows in reading order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label case final label?) LooktaGroupLabel(label),
        Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(context.shapes.extraLarge),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) Divider(height: 1, color: scheme.outlineVariant),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One row of a [LooktaRowGroup].
class LooktaRow extends StatelessWidget {
  /// Creates a grouped row.
  const LooktaRow({
    required this.title,
    this.icon,
    this.subtitle,
    this.trailing,
    this.onTap,
    super.key,
  });

  /// Row label.
  final String title;

  /// Optional leading icon.
  final IconData? icon;

  /// Optional second line.
  final String? subtitle;

  /// Optional trailing control, badge, or figure.
  final Widget? trailing;

  /// Opens whatever the row stands for.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (icon case final icon?) ...[
              Icon(icon, size: 22, color: scheme.onSurfaceVariant),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyLarge),
                  if (subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: 12),
              trailing,
            ] else if (onTap != null) ...[
              const SizedBox(width: 8),
              // The plain glyph the consoles already use for "opens a record",
              // so one list of rows does not disagree with the next.
              Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact status badge, the shape the boards give a count beside a row.
class LooktaBadge extends StatelessWidget {
  /// Creates a badge.
  const LooktaBadge({
    required this.label,
    this.background,
    this.foreground,
    super.key,
  });

  /// Badge text.
  final String label;

  /// Fill, defaulting to the secondary container.
  final Color? background;

  /// Text colour, defaulting to the secondary container's own.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(context.shapes.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: foreground ?? scheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

/// Enclosed choice band whose selected segment morphs into a soft square.
///
/// The boards use this for a choice that is always visible and always small —
/// the workspace's three roles — where a menu would hide two of the three
/// answers behind the one already showing.
class LooktaSegmentedPill<T> extends StatelessWidget {
  /// Creates an enclosed segmented control.
  const LooktaSegmentedPill({
    required this.segments,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Ordered choices, each a value and its localized label.
  final List<LooktaTab<T>> segments;

  /// Currently selected value.
  final T selected;

  /// Selects a value.
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final height = MediaQuery.textScalerOf(context).scale(44).clamp(44.0, 76.0);
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(1000),
      ),
      child: Row(
        children: [
          for (final (index, segment) in segments.indexed) ...[
            if (index > 0) const SizedBox(width: 4),
            Expanded(
              child: _PillSegment<T>(
                segment: segment,
                selected: segment.value == selected,
                onPressed: () => onSelected(segment.value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PillSegment<T> extends StatelessWidget {
  const _PillSegment({
    required this.segment,
    required this.selected,
    required this.onPressed,
  });

  final LooktaTab<T> segment;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = context.motion;
    final radius = BorderRadius.circular(selected ? 12 : 1000);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: motion.effective(context, motion.medium),
        curve: motion.spatial,
        decoration: BoxDecoration(
          color: selected ? scheme.secondaryContainer : null,
          borderRadius: radius,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                segment.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width pill that opens Search, carrying account actions on its trail.
///
/// The expressive boards fold the app bar into this one control: it is both the
/// way into Search and where the account sits, which is what lets a feed start
/// at its content instead of at a row of icons.
class LooktaSearchPill extends StatelessWidget {
  /// Creates a search entry pill.
  const LooktaSearchPill({
    required this.hintText,
    required this.onTap,
    this.trailing = const <Widget>[],
    super.key,
  });

  /// Placeholder describing what the field searches.
  final String hintText;

  /// Opens the search surface.
  final VoidCallback onTap;

  /// Controls shown at the trailing edge, account last.
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: hintText,
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 6, 0),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                ...trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Round monogram standing in for the signed-in account.
class LooktaAccountAvatar extends StatelessWidget {
  /// Creates an account monogram that opens [onPressed].
  const LooktaAccountAvatar({
    required this.label,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  /// Display name the monogram is taken from, empty for a guest.
  final String label;

  /// Accessible tooltip.
  final String tooltip;

  /// Opens the account destination.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = label.trim().isEmpty
        ? null
        : String.fromCharCodes(label.trim().runes.take(1));
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 20,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(40),
        padding: EdgeInsets.zero,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      icon: initial == null
          ? const Icon(Icons.account_circle_outlined)
          : Text(
              initial,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
    );
  }
}

/// Icon control whose selected state morphs from a circle into a soft square.
class LooktaMorphingIconButton extends StatelessWidget {
  /// Creates a shape-morphing icon toggle.
  const LooktaMorphingIconButton({
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.tooltip,
    required this.onPressed,
    this.size = 48,
    super.key,
  });

  /// Icon shown while not selected.
  final IconData icon;

  /// Icon shown while selected.
  final IconData selectedIcon;

  /// Whether the toggle is selected.
  final bool selected;

  /// Accessible tooltip and button label.
  final String tooltip;

  /// Handles activation.
  final VoidCallback? onPressed;

  /// Square control size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      isSelected: selected,
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      selectedIcon: Icon(selectedIcon),
      style: ButtonStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(size)),
        animationDuration: context.motion.medium,
        shape: WidgetStateProperty.resolveWith((states) {
          final squared = selected || states.contains(WidgetState.pressed);
          return RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(squared ? 16 : 1000),
          );
        }),
        backgroundColor: WidgetStatePropertyAll(
          selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        ),
        foregroundColor: WidgetStatePropertyAll(
          selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// One tab in [LooktaExpressiveTabs].
@immutable
class LooktaTab<T> {
  /// Creates a typed tab.
  const LooktaTab({required this.value, required this.label, this.icon});

  /// Value selected by this tab.
  final T value;

  /// Localized label.
  final String label;

  /// Optional supporting icon.
  final IconData? icon;
}

/// Connected expressive tabs whose selected shape squares off.
class LooktaExpressiveTabs<T> extends StatelessWidget {
  /// Creates a typed tab group.
  const LooktaExpressiveTabs({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Ordered tab choices.
  final List<LooktaTab<T>> tabs;

  /// Currently selected value.
  final T selected;

  /// Selects a tab value.
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final tab in tabs)
          Expanded(
            child: _ExpressiveTab<T>(
              tab: tab,
              selected: tab.value == selected,
              onPressed: () => onSelected(tab.value),
            ),
          ),
      ],
    );
  }
}

class _ExpressiveTab<T> extends StatelessWidget {
  const _ExpressiveTab({
    required this.tab,
    required this.selected,
    required this.onPressed,
  });

  final LooktaTab<T> tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        selected: selected,
        button: true,
        child: AnimatedContainer(
          duration: context.motion.effective(context, context.motion.medium),
          curve: context.motion.spatial,
          height: 48,
          decoration: BoxDecoration(
            color: selected
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(selected ? 12 : 1000),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(selected ? 12 : 1000),
            onTap: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (tab.icon case final icon?) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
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

/// Purposeful one-shot entrance animation with reduced-motion support.
class LooktaEntrance extends StatelessWidget {
  /// Creates a fade-and-rise entrance.
  const LooktaEntrance({
    required this.child,
    this.delay = Duration.zero,
    super.key,
  });

  /// Content entering the composition.
  final Widget child;

  /// Optional stagger delay.
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final motion = context.motion;
    return child
        .animate(delay: delay)
        .fadeIn(duration: motion.long, curve: motion.decelerate)
        .slideY(
          begin: 0.04,
          end: 0,
          duration: motion.long,
          curve: motion.spatial,
        );
  }
}

/// One entry in a [LooktaFloatingToolbar].
@immutable
class LooktaToolbarAction {
  /// Creates a labelled toolbar action, or an icon-only one when [label] is null.
  const LooktaToolbarAction({
    required this.tooltip,
    required this.onPressed,
    this.label,
    this.icon,
  });

  /// Accessible label, also the tooltip on an icon-only action.
  final String tooltip;

  /// Handles activation.
  final VoidCallback onPressed;

  /// Visible label, omitted for an icon-only action.
  final String? label;

  /// Icon shown instead of, or before, the label.
  final IconData? icon;
}

/// Floating inverse-surface toolbar for the controls that follow a result list.
///
/// The expressive boards lift sort and filter off the top of Explore and float
/// them over the results in an inverse pill, so scrolling never puts the two
/// controls that change the list out of reach.
class LooktaFloatingToolbar extends StatelessWidget {
  /// Creates a floating toolbar.
  const LooktaFloatingToolbar({required this.actions, super.key});

  /// Actions in reading order, separated by hairlines.
  final List<LooktaToolbarAction> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final children = <Widget>[];
    for (final (index, action) in actions.indexed) {
      if (index > 0) {
        children.add(
          Container(
            width: 1,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: scheme.onInverseSurface.withValues(alpha: 0.3),
          ),
        );
      }
      children.add(_ToolbarAction(action: action));
    }
    return Material(
      color: scheme.inverseSurface,
      elevation: 3,
      shadowColor: scheme.shadow,
      surfaceTintColor: Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _ToolbarAction extends StatelessWidget {
  const _ToolbarAction({required this.action});

  final LooktaToolbarAction action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (action.label case final label?) {
      return TextButton.icon(
        onPressed: action.onPressed,
        icon: action.icon == null ? null : Icon(action.icon, size: 20),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: scheme.onInverseSurface,
          shape: const StadiumBorder(),
          minimumSize: const Size(0, 44),
        ),
      );
    }
    return IconButton(
      tooltip: action.tooltip,
      onPressed: action.onPressed,
      icon: Icon(action.icon ?? Icons.more_horiz_rounded),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        backgroundColor: scheme.inversePrimary,
        foregroundColor: scheme.onPrimaryContainer,
      ),
    );
  }
}

/// One action revealed by [LooktaFabMenu].
@immutable
class LooktaFabAction {
  /// Creates an expandable FAB action.
  const LooktaFabAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  /// Localized action label.
  final String label;

  /// Supporting action icon.
  final IconData icon;

  /// Handles activation.
  final VoidCallback onPressed;
}

/// Material 3 Expressive FAB that reveals a vertical action menu.
class LooktaFabMenu extends StatefulWidget {
  /// Creates an expandable FAB menu.
  const LooktaFabMenu({
    required this.actions,
    required this.tooltip,
    this.alignment = CrossAxisAlignment.start,
    super.key,
  });

  /// Actions shown above the primary FAB.
  final List<LooktaFabAction> actions;

  /// Accessible label for the control that opens the menu.
  final String tooltip;

  /// Edge the revealed actions line up with, matching the FAB's own placement.
  final CrossAxisAlignment alignment;

  @override
  State<LooktaFabMenu> createState() => _LooktaFabMenuState();
}

class _LooktaFabMenuState extends State<LooktaFabMenu> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.alignment,
      children: [
        AnimatedSwitcher(
          duration: motion.effective(context, motion.medium),
          switchInCurve: motion.decelerate,
          switchOutCurve: motion.accelerate,
          child: _expanded
              ? Column(
                  key: const ValueKey('fab-actions'),
                  crossAxisAlignment: widget.alignment,
                  children: [
                    for (final (index, action) in widget.actions.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LooktaEntrance(
                          delay: Duration(milliseconds: index * 40),
                          child: FloatingActionButton.extended(
                            heroTag: null,
                            elevation: 2,
                            highlightElevation: 2,
                            extendedPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            backgroundColor: scheme.surfaceContainerHigh,
                            foregroundColor: scheme.onSurface,
                            shape: const StadiumBorder(),
                            onPressed: () {
                              setState(() => _expanded = false);
                              action.onPressed();
                            },
                            icon: Icon(action.icon, size: 20),
                            label: Text(action.label),
                          ),
                        ),
                      ),
                  ],
                )
              : const SizedBox.shrink(key: ValueKey('fab-actions-hidden')),
        ),
        FloatingActionButton(
          heroTag: null,
          tooltip: widget.tooltip,
          onPressed: () => setState(() => _expanded = !_expanded),
          child: AnimatedRotation(
            turns: _expanded ? 0.375 : 0,
            duration: motion.effective(context, motion.long),
            curve: motion.spatial,
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        ),
      ],
    );
  }
}
