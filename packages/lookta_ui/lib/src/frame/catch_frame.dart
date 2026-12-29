import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens/motion.dart';
import 'frame.dart';

/// Closes the frame on [child] at the moment it is caught.
///
/// The brackets start at the photograph's edge, snap inwards on the one spring
/// that overshoots, then fade. The saved mark beside the title is what stays.
class CatchFrame extends StatefulWidget {
  /// Creates a frame that reacts when [caught] becomes true.
  const CatchFrame({required this.caught, required this.child, super.key});

  /// Whether the find is saved.
  final bool caught;

  /// The photograph.
  final Widget child;

  @override
  State<CatchFrame> createState() => _CatchFrameState();
}

class _CatchFrameState extends State<CatchFrame> with TickerProviderStateMixin {
  late final AnimationController _close = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    value: 1,
  );

  @override
  void didUpdateWidget(CatchFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.caught || oldWidget.caught || context.reduceMotion) return;
    _close.value = 0;
    springTo(_close, 1, LooktaSprings.catching, velocity: 0);
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _close.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_close, _fade]),
    builder: (context, child) {
      final gone = const Interval(
        0.62,
        1,
        curve: LooktaFades.curve,
      ).transform(_fade.value);
      return CustomPaint(
        foregroundPainter: FramePainter(
          color: context.palette.mark.withValues(alpha: 1 - gone),
          inset: 2 + 22 * _close.value,
          stroke: 3,
        ),
        child: child,
      );
    },
    child: widget.child,
  );
}
