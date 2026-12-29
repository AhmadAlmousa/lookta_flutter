import 'package:flutter/widgets.dart';

import '../components/pressable.dart';
import '../motion/haptics.dart';
import '../motion/spring_builder.dart';
import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import 'frame.dart';

/// The save control: an open frame that closes around its find.
class FrameSave extends StatelessWidget {
  /// Creates a save control.
  const FrameSave({
    required this.saved,
    required this.label,
    required this.onChanged,
    super.key,
  });

  /// Whether the find is saved.
  final bool saved;

  /// Spoken label, which names the find.
  final String label;

  /// Called with the state the reader asked for.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      label: label,
      toggled: saved,
      pressedScale: 0.9,
      onTap: () {
        LooktaHaptics.caught();
        onChanged(!saved);
      },
      child: SizedBox.square(
        dimension: Gap.touch,
        child: SpringBuilder(
          value: saved ? 1 : 0,
          spring: LooktaSprings.catching,
          builder: (context, t, _) => CustomPaint(
            painter: _SavePainter(
              t: t,
              open: palette.ink,
              closed: palette.mark,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavePainter extends CustomPainter {
  const _SavePainter({
    required this.t,
    required this.open,
    required this.closed,
  });

  final double t;
  final Color open;
  final Color closed;

  @override
  void paint(Canvas canvas, Size size) {
    final amount = t.clamp(0.0, 1.0);
    final center = size.center(Offset.zero);
    FramePainter(
      color: Color.lerp(open, closed, amount)!,
      rect: Rect.fromCenter(
        center: center,
        width: 21 - 1.5 * t,
        height: 21 - 1.5 * t,
      ),
      arm: 6 + 0.5 * t,
      stroke: 1.5 + 0.75 * amount,
    ).paint(canvas, size);
    if (amount == 0) return;
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 8 * t, height: 8 * t),
      Paint()..color = closed.withValues(alpha: amount),
    );
  }

  @override
  bool shouldRepaint(_SavePainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.open != open ||
      oldDelegate.closed != closed;
}
