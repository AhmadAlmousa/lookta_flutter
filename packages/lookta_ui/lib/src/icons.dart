import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Lookta's icon set: one stroke, a 24-point grid, square-cut like the frame.
enum LooktaGlyph {
  /// An open magazine.
  discover,

  /// A magnifier.
  explore,

  /// A stack of shots.
  saved,

  /// A person.
  you,

  /// Two sliders.
  filter,

  /// An arrow leaving a tray.
  share,

  /// A cross.
  close,

  /// Back, towards the start of the line.
  back(directional: true),

  /// Forward, towards the end of the line.
  forward(directional: true),

  /// A tick.
  check,

  /// A plus.
  add,

  /// Return to the previous state.
  undo(directional: true),

  /// Five draws: the five face of a die.
  draw,

  /// Leaves Lookta.
  outbound(directional: true),

  /// A pencil.
  note,

  /// An eye.
  look,

  /// A magnifier over a detail.
  detail,

  /// Four tiles.
  board,

  /// A bin.
  remove;

  const LooktaGlyph({this.directional = false});

  /// Whether the drawing mirrors in right-to-left text.
  final bool directional;

  Path _path() {
    final path = Path();
    void line(List<double> points) {
      path.moveTo(points[0], points[1]);
      for (var i = 2; i < points.length; i += 2) {
        path.lineTo(points[i], points[i + 1]);
      }
    }

    void circle(double x, double y, double radius) =>
        path.addOval(Rect.fromCircle(center: Offset(x, y), radius: radius));

    switch (this) {
      case discover:
        path
          ..moveTo(12, 6.75)
          ..cubicTo(9.75, 5.1, 6.75, 4.6, 3.25, 5)
          ..lineTo(3.25, 18)
          ..cubicTo(6.75, 17.6, 9.75, 18.1, 12, 19.75)
          ..cubicTo(14.25, 18.1, 17.25, 17.6, 20.75, 18)
          ..lineTo(20.75, 5)
          ..cubicTo(17.25, 4.6, 14.25, 5.1, 12, 6.75)
          ..close();
        line([12, 6.75, 12, 19.75]);
      case explore:
        circle(10.75, 10.75, 6.5);
        line([15.5, 15.5, 20.5, 20.5]);
      case saved:
        path.addRect(const Rect.fromLTRB(3.75, 8.25, 16, 20.25));
        line([7.75, 4.25, 20.25, 4.25, 20.25, 16.25]);
      case you:
        circle(12, 8.25, 4);
        path
          ..moveTo(4.25, 20.25)
          ..cubicTo(5.25, 16.5, 8.25, 15, 12, 15)
          ..cubicTo(15.75, 15, 18.75, 16.5, 19.75, 20.25);
      case filter:
        line([3.75, 8, 12.5, 8]);
        line([17.5, 8, 20.25, 8]);
        circle(15, 8, 2.5);
        line([3.75, 16, 6.5, 16]);
        line([11.5, 16, 20.25, 16]);
        circle(9, 16, 2.5);
      case share:
        line([12, 15, 12, 3.75]);
        line([7.75, 8, 12, 3.75, 16.25, 8]);
        line([4.75, 12.5, 4.75, 20.25, 19.25, 20.25, 19.25, 12.5]);
      case close:
        line([5.75, 5.75, 18.25, 18.25]);
        line([18.25, 5.75, 5.75, 18.25]);
      case back:
        line([20.25, 12, 4, 12]);
        line([10.25, 5.75, 4, 12, 10.25, 18.25]);
      case forward:
        line([9, 5.75, 15.25, 12, 9, 18.25]);
      case check:
        line([4.75, 12.5, 9.75, 17.5, 19.5, 7]);
      case add:
        line([12, 4.75, 12, 19.25]);
        line([4.75, 12, 19.25, 12]);
      case undo:
        line([8.25, 4.75, 4, 9, 8.25, 13.25]);
        path
          ..moveTo(4, 9)
          ..lineTo(14.5, 9)
          ..arcToPoint(
            const Offset(14.5, 19.25),
            radius: const Radius.circular(5.125),
          )
          ..lineTo(9, 19.25);
      case draw:
        path.addRect(const Rect.fromLTRB(3.75, 3.75, 20.25, 20.25));
        for (final (x, y) in [
          (8.0, 8.0),
          (16.0, 8.0),
          (12.0, 12.0),
          (8.0, 16.0),
          (16.0, 16.0),
        ]) {
          circle(x, y, 0.6);
        }
      case outbound:
        line([6.25, 17.75, 17.75, 6.25]);
        line([8.75, 6.25, 17.75, 6.25, 17.75, 15.25]);
      case note:
        path
          ..moveTo(4, 20)
          ..lineTo(5, 15.5)
          ..lineTo(16, 4.5)
          ..lineTo(19.5, 8)
          ..lineTo(8.5, 19)
          ..close();
      case look:
        path
          ..moveTo(2.5, 12)
          ..cubicTo(5, 7.7, 8.25, 5.5, 12, 5.5)
          ..cubicTo(15.75, 5.5, 19, 7.7, 21.5, 12)
          ..cubicTo(19, 16.3, 15.75, 18.5, 12, 18.5)
          ..cubicTo(8.25, 18.5, 5, 16.3, 2.5, 12)
          ..close();
        circle(12, 12, 2.75);
      case detail:
        circle(10.75, 10.75, 6.5);
        line([15.5, 15.5, 20.5, 20.5]);
        line([10.75, 8, 10.75, 13.5]);
        line([8, 10.75, 13.5, 10.75]);
      case board:
        path
          ..addRect(const Rect.fromLTRB(3.75, 3.75, 10.5, 13))
          ..addRect(const Rect.fromLTRB(13.5, 3.75, 20.25, 8.5))
          ..addRect(const Rect.fromLTRB(3.75, 16, 10.5, 20.25))
          ..addRect(const Rect.fromLTRB(13.5, 11.5, 20.25, 20.25));
      case remove:
        line([4.75, 7, 19.25, 7]);
        line([9, 7, 9, 4, 15, 4, 15, 7]);
        line([6.75, 7, 7.75, 20.25, 16.25, 20.25, 17.25, 7]);
    }
    return path;
  }
}

/// Draws one [LooktaGlyph] in the ambient icon colour.
///
/// Decorative by default: the control around it carries the label.
class LooktaIcon extends StatelessWidget {
  /// Creates an icon.
  const LooktaIcon(this.glyph, {this.size = 24, this.color, super.key});

  /// The drawing.
  final LooktaGlyph glyph;

  /// Side length.
  final double size;

  /// Stroke colour. Falls back to the ambient text colour.
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(
        glyph,
        color ??
            DefaultTextStyle.of(context).style.color ??
            const Color(0xFF201E1A),
        mirrored:
            glyph.directional &&
            Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color, {required this.mirrored});

  static final _paths = <LooktaGlyph, Path>{};

  final LooktaGlyph glyph;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 24;
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..scale(scale)
      ..drawPath(
        _paths[glyph] ??= glyph._path(),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, 1.25 / scale)
          ..strokeCap = StrokeCap.butt
          ..strokeJoin = StrokeJoin.miter,
      );
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.mirrored != mirrored;
}
