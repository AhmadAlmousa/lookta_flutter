import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Paints Lookta's mark: four corner brackets, like a viewfinder.
///
/// The frame appears in five places and nowhere as decoration: the wordmark,
/// saving, navigation, Surprise Me, and the detail that matters.
class FramePainter extends CustomPainter {
  /// Creates a painter for the brackets around [rect].
  const FramePainter({
    required this.color,
    this.rect,
    this.inset = 0,
    this.arm,
    this.stroke = 2,
  });

  /// Bracket colour, including any fade.
  final Color color;

  /// What the brackets enclose. Defaults to the whole canvas.
  final Rect? rect;

  /// How far inside [rect] the brackets sit.
  final double inset;

  /// Length of each arm. Defaults to a fifth of the short side.
  final double? arm;

  /// Line thickness.
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final box = (rect ?? Offset.zero & size).deflate(inset + stroke / 2);
    if (box.width <= 0 || box.height <= 0) return;
    final length = math.min(
      arm ?? (box.shortestSide * 0.2).clamp(5.0, 26.0),
      box.shortestSide / 2,
    );
    final path = Path();
    for (final (corner, dx, dy) in [
      (box.topLeft, 1, 1),
      (box.topRight, -1, 1),
      (box.bottomRight, -1, -1),
      (box.bottomLeft, 1, -1),
    ]) {
      path
        ..moveTo(corner.dx + length * dx, corner.dy)
        ..lineTo(corner.dx, corner.dy)
        ..lineTo(corner.dx, corner.dy + length * dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(FramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.rect != rect ||
      oldDelegate.inset != inset ||
      oldDelegate.arm != arm ||
      oldDelegate.stroke != stroke;
}

/// Places the frame over [child].
class Frame extends StatelessWidget {
  /// Creates a frame around [child].
  const Frame({
    required this.child,
    this.inset = 0,
    this.arm,
    this.stroke = 2,
    this.color,
    super.key,
  });

  /// What is framed.
  final Widget child;

  /// How far inside the child's bounds the brackets sit.
  final double inset;

  /// Length of each arm.
  final double? arm;

  /// Line thickness.
  final double stroke;

  /// Bracket colour. Defaults to the tangerine mark.
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: FramePainter(
      color: color ?? context.palette.mark,
      inset: inset,
      arm: arm,
      stroke: stroke,
    ),
    child: child,
  );
}
