import 'package:flutter/widgets.dart';

import '../components/pressable.dart';
import '../components/vellum.dart';
import '../icons.dart';
import '../motion/spring_builder.dart';
import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import 'frame.dart';

/// One place in the navigation bar.
@immutable
class FrameNavItem {
  /// Creates a destination.
  const FrameNavItem({required this.glyph, required this.label, this.pulse});

  /// The drawing.
  final LooktaGlyph glyph;

  /// The written name, which is always shown.
  final String label;

  /// Nudges the icon whenever this value rises, such as a count of saves.
  final int? pulse;
}

/// Bottom navigation, where the frame marks the current place.
///
/// The frame slides between places on a spring instead of blinking from one to
/// the next, so the eye can follow where it went. The page shows faintly
/// through the bar, so give its `Scaffold` `extendBody`.
class FrameNavBar extends StatelessWidget {
  /// Creates the bar.
  const FrameNavBar({
    required this.items,
    required this.index,
    required this.onSelect,
    super.key,
  });

  /// Destinations, in reading order.
  final List<FrameNavItem> items;

  /// The current destination.
  final int index;

  /// Called with the tapped destination, including the current one.
  final ValueChanged<int> onSelect;

  static const _iconBand = 44.0;
  static const _frame = Size(44, 34);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Vellum(
      thick: true,
      border: Border(top: BorderSide(color: palette.hairline)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xs, Gap.xxs, Gap.xs, Gap.xs),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slot = constraints.maxWidth / items.length;
              return Stack(
                children: [
                  SpringBuilder(
                    value: index.toDouble(),
                    spring: LooktaSprings.select,
                    builder: (context, at, child) => PositionedDirectional(
                      start: slot * (at + 0.5) - _frame.width / 2,
                      top: (_iconBand - _frame.height) / 2,
                      child: child!,
                    ),
                    child: Frame(
                      arm: 8,
                      child: SizedBox.fromSize(size: _frame),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (position, item) in items.indexed)
                        Expanded(
                          child: _NavPlace(
                            item: item,
                            selected: position == index,
                            onTap: () => onSelect(position),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavPlace extends StatelessWidget {
  const _NavPlace({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FrameNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.ink : palette.quiet;
    return Pressable(
      label: item.label,
      selected: selected,
      pressedScale: 0.94,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: FrameNavBar._iconBand,
              child: Center(
                child: _Nudge(
                  count: item.pulse ?? 0,
                  child: LooktaIcon(item.glyph, size: 22, color: color),
                ),
              ),
            ),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              // Four labels share a row, so growth stops where they'd collide.
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.35),
              style: context.type.caption.copyWith(
                color: color,
                fontWeight: FontWeight(selected ? 600 : 450),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Nudge extends StatefulWidget {
  const _Nudge({required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<_Nudge> createState() => _NudgeState();
}

class _NudgeState extends State<_Nudge> with SingleTickerProviderStateMixin {
  late final AnimationController _lift = AnimationController.unbounded(
    vsync: this,
  );

  @override
  void didUpdateWidget(_Nudge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count <= oldWidget.count || context.reduceMotion) return;
    springTo(_lift, 0, LooktaSprings.catching, velocity: 14);
  }

  @override
  void dispose() {
    _lift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _lift,
    builder: (context, child) =>
        Transform.scale(scale: 1 + _lift.value, child: child),
    child: widget.child,
  );
}
