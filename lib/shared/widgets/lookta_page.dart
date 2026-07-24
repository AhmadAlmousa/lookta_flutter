import 'package:flutter/material.dart';

import '../../app/theme/lookta_tokens.dart';

/// Applies Lookta's tactile paper background and readable width constraints.
class LooktaPage extends StatelessWidget {
  /// Creates an editorial page surface.
  const LooktaPage({
    required this.child,
    this.maxWidth = 1180,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 120),
    super.key,
  });

  /// Page content.
  final Widget child;

  /// Largest content width on wide windows.
  final double maxWidth;

  /// Padding within the readable content area.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomPaint(
        painter: _PaperPainter(
          color: context.lookta.mutedInk.withValues(alpha: 0.045),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 23.0;
    for (double y = 11; y < size.height; y += spacing) {
      final row = (y / spacing).round();
      for (double x = row.isEven ? 8 : 17; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PaperPainter oldDelegate) =>
      oldDelegate.color != color;
}
