import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';

/// Lookta's touch response: a small compression that springs back.
///
/// Everything tappable goes through here, which is what gives the app one
/// feel, one focus ring and one semantics shape.
class Pressable extends StatefulWidget {
  /// Creates a pressable area.
  const Pressable({
    required this.onTap,
    required this.child,
    this.label,
    this.hint,
    this.selected,
    this.toggled,
    this.onLongPress,
    this.pressedScale = 0.985,
    super.key,
  });

  /// What a tap does. Null disables the control.
  final VoidCallback? onTap;

  /// What a long press does. Always offer the same thing on a button too.
  final VoidCallback? onLongPress;

  /// The visible control.
  final Widget child;

  /// Spoken label. Exclude the visible text it repeats from semantics.
  final String? label;

  /// Spoken hint.
  final String? hint;

  /// Whether this is the chosen one of several.
  final bool? selected;

  /// Whether this is switched on.
  final bool? toggled;

  /// How far the control compresses while held.
  final double pressedScale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: LooktaFades.press,
  );
  bool _focused = false;

  void _down([_]) {
    if (!context.reduceMotion) _press.forward();
  }

  void _up([_]) {
    if (_press.value > 0) springTo(_press, 0, LooktaSprings.press, velocity: 0);
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      hint: widget.hint,
      selected: widget.selected,
      toggled: widget.toggled,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? _down : null,
          onTapUp: enabled ? _up : null,
          onTapCancel: enabled ? _up : null,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: AnimatedBuilder(
            animation: _press,
            builder: (context, child) => Transform.scale(
              scale: 1 - (1 - widget.pressedScale) * _press.value,
              child: child,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Corner.photo),
                border: _focused
                    ? Border.all(color: context.palette.ink, width: 2)
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
