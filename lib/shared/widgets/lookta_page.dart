import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

/// Leading control that leaves a workspace page it cannot assume it can pop.
///
/// The operational surfaces live outside the shopper shell, so they carry no
/// bottom navigation, and their own links use `go` — which replaces the stack
/// and leaves nothing to pop. This pops when there is a stack and falls back to
/// [fallback] when there is not, so a detail page is never a dead end whether it
/// was pushed from a list or opened straight from a link.
class WorkspaceBackButton extends StatelessWidget {
  /// Creates a back control that returns to [fallback] as a last resort.
  const WorkspaceBackButton({required this.fallback, super.key});

  /// Internal location to fall back to when there is nothing to pop.
  final String fallback;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () =>
          context.canPop() ? context.pop() : context.go(fallback),
      icon: const Icon(Icons.arrow_back),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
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
