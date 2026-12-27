import 'dart:ui' as ui;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
          color: Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.045),
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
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

/// Leading control that leaves a page it cannot assume it can pop.
///
/// Every page outside the shopper shell carries no bottom navigation, and some
/// are reached with `go` — which replaces the stack and leaves nothing to pop.
/// This pops when there is a stack and falls back to [fallback] when there is
/// not, so such a page is never a dead end, whether it was pushed from a list
/// or opened straight from a shared link.
class WorkspaceBackButton extends StatelessWidget {
  /// Creates a back control that returns to [fallback] as a last resort.
  const WorkspaceBackButton({required this.fallback, super.key});

  /// Internal location to fall back to when there is nothing to pop.
  final String fallback;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
      icon: const Icon(Icons.arrow_back),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
  }
}

/// Spacing of the paper dot grid, in logical pixels.
const double _paperSpacing = 23;

/// Side of the smallest square that tiles the paper grid seamlessly.
///
/// Rows alternate their horizontal phase, so the pattern comes back into step
/// only every second row.
const double _paperTileSide = _paperSpacing * 2;

/// Dot radius, in logical pixels.
const double _paperDotRadius = 0.7;

/// Dot centres within one tile.
const List<Offset> _paperTileDots = [
  Offset(8, 11),
  Offset(8 + _paperSpacing, 11),
  Offset(17, 11 + _paperSpacing),
  Offset(17 + _paperSpacing, 11 + _paperSpacing),
];

/// The paper grid as a repeating fill, cached across every page that draws it.
///
/// A page draws this behind its whole scroll extent, not just the viewport, so
/// a dot-at-a-time loop costs thousands of `drawCircle` calls that are
/// re-recorded on every scroll frame. Rasterising one tile once and letting the
/// GPU repeat it leaves a single `drawRect` on that path. Only the theme colour
/// and the pixel ratio change what the tile contains, and both change rarely,
/// so one cached entry serves the whole app.
abstract final class _PaperFill {
  static Color? _color;
  static double? _devicePixelRatio;
  static ui.Image? _tile;
  static Paint? _paint;

  /// Paint that fills any rect with the paper grid in [color].
  static Paint of(Color color, double devicePixelRatio) {
    if (_paint case final paint?
        when _color == color && _devicePixelRatio == devicePixelRatio) {
      return paint;
    }
    final tile = _rasterizeTile(color, devicePixelRatio);
    final scale = _paperTileSide / tile.width;
    final paint = Paint()
      ..shader = ui.ImageShader(
        tile,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.diagonal3Values(scale, scale, 1).storage,
        filterQuality: FilterQuality.low,
      );
    _paint?.shader?.dispose();
    _tile?.dispose();
    _color = color;
    _devicePixelRatio = devicePixelRatio;
    _tile = tile;
    _paint = paint;
    return paint;
  }

  static ui.Image _rasterizeTile(Color color, double devicePixelRatio) {
    final side = (_paperTileSide * devicePixelRatio).round().clamp(1, 4096);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(side / _paperTileSide);
    final dot = Paint()..color = color;
    for (final centre in _paperTileDots) {
      canvas.drawCircle(centre, _paperDotRadius, dot);
    }
    final picture = recorder.endRecording();
    final tile = picture.toImageSync(side, side);
    picture.dispose();
    return tile;
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter({required this.color, required this.devicePixelRatio});

  final Color color;

  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, _PaperFill.of(color, devicePixelRatio));
  }

  @override
  bool shouldRepaint(covariant _PaperPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
