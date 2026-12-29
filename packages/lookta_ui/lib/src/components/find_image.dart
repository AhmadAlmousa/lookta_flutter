import 'package:material_ui/material_ui.dart';

import '../frame/frame.dart';
import '../icons.dart';
import '../motion/spring_builder.dart';
import '../theme.dart';
import '../tokens/motion.dart';

/// A photograph and what is known about it before it loads.
@immutable
class FindPhoto {
  /// Creates a photograph.
  const FindPhoto({
    required this.image,
    required this.plate,
    required this.size,
    this.focal = Alignment.center,
    this.description,
  });

  /// Where the pixels come from.
  final ImageProvider image;

  /// The photograph's own average colour, shown until it arrives.
  final Color plate;

  /// Pixel size, needed to place a detail before the image has decoded.
  final Size size;

  /// The point that must survive cropping.
  final Alignment focal;

  /// Spoken description. Null marks the photograph as decorative.
  final String? description;

  /// Width over height.
  double get aspectRatio => size.width / size.height;

  /// Where [detail], in fractions of the photograph, lands inside [box] once
  /// the photograph has been cropped to cover it.
  Rect locate(Rect detail, Size box) {
    final fitted = applyBoxFit(BoxFit.cover, size, box);
    final source = focal.inscribe(fitted.source, Offset.zero & size);
    final scale = box.width / source.width;
    return Rect.fromLTRB(
      (detail.left * size.width - source.left) * scale,
      (detail.top * size.height - source.top) * scale,
      (detail.right * size.width - source.left) * scale,
      (detail.bottom * size.height - source.top) * scale,
    );
  }
}

/// Paints a [FindPhoto] to cover its box, decoded no larger than it is shown.
class FindImage extends StatefulWidget {
  /// Creates the image.
  const FindImage(this.photo, {super.key});

  /// What to paint.
  final FindPhoto photo;

  @override
  State<FindImage> createState() => _FindImageState();
}

class _FindImageState extends State<FindImage> {
  int _decode = 0;

  /// Rounds up to a step, and only moves when the box has clearly outgrown it.
  ///
  /// A photograph in flight changes size on every frame. Decoding again for
  /// each one would be slower than the flight itself.
  int _decodeWidth(BoxConstraints constraints) {
    final box = constraints.biggest;
    final photo = widget.photo.size;
    final cover = box.isFinite
        ? (box.width / photo.width > box.height / photo.height
              ? box.width
              : box.height * widget.photo.aspectRatio)
        : photo.width;
    final wanted = cover * MediaQuery.devicePixelRatioOf(context);
    if (wanted > _decode * 1.5) {
      _decode = ((wanted / 200).ceil() * 200).clamp(200, photo.width.ceil());
    }
    return _decode;
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    return ColoredBox(
      color: photo.plate,
      child: LayoutBuilder(
        builder: (context, constraints) => Image(
          image: ResizeImage.resizeIfNeeded(
            _decodeWidth(constraints),
            null,
            photo.image,
          ),
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          fit: BoxFit.cover,
          alignment: photo.focal,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          semanticLabel: photo.description,
          excludeFromSemantics: photo.description == null,
          frameBuilder: (context, child, frame, synchronous) => synchronous
              ? child
              : AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: LooktaFades.reveal,
                  curve: LooktaFades.curve,
                  child: child,
                ),
          errorBuilder: (context, error, stackTrace) => Center(
            child: LooktaIcon(
              LooktaGlyph.saved,
              color: context.palette.paper.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves the frame to the part of a photograph worth seeing.
///
/// While [open], the photograph leans in and the brackets close on [detail].
/// Closing reverses it, from wherever it had got to.
class DetailLens extends StatelessWidget {
  /// Creates a lens over [photo].
  const DetailLens({
    required this.photo,
    required this.detail,
    required this.open,
    this.maxZoom = 2.4,
    this.child,
    super.key,
  });

  /// The photograph.
  final FindPhoto photo;

  /// The part that matters, in fractions of the photograph.
  final Rect detail;

  /// Whether the frame is on the detail.
  final bool open;

  /// The closest the photograph may lean in. 1 moves only the frame.
  final double maxZoom;

  /// Replaces the plain image, for instance with one that can fly.
  final Widget? child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final box = constraints.biggest;
      final target = photo.locate(detail, box);
      final zoom = [
        box.width * 0.62 / target.width,
        box.height * 0.5 / target.height,
        maxZoom,
      ].reduce((a, b) => a < b ? a : b).clamp(1.0, maxZoom);
      // Never lean so far to one side that the photograph's edge shows.
      final shift = Offset(
        (box.width / 2 - target.center.dx * zoom).clamp(
          box.width * (1 - zoom),
          0,
        ),
        (box.height / 2 - target.center.dy * zoom).clamp(
          box.height * (1 - zoom),
          0,
        ),
      );
      final framed = Rect.fromLTRB(
        target.left * zoom + shift.dx,
        target.top * zoom + shift.dy,
        target.right * zoom + shift.dx,
        target.bottom * zoom + shift.dy,
      ).intersect((Offset.zero & box).deflate(8));
      return SpringBuilder(
        value: open ? 1 : 0,
        spring: LooktaSprings.travel,
        builder: (context, t, image) {
          final scale = 1 + (zoom - 1) * t;
          return ClipRect(
            child: CustomPaint(
              foregroundPainter: FramePainter(
                color: context.palette.mark.withValues(
                  alpha: (t * 3).clamp(0, 1),
                ),
                rect: Rect.lerp((Offset.zero & box).deflate(8), framed, t),
                stroke: 3,
              ),
              child: Transform(
                transform: Matrix4.translationValues(
                  shift.dx * t,
                  shift.dy * t,
                  0,
                )..scaleByDouble(scale, scale, 1, 1),
                child: image,
              ),
            ),
          );
        },
        child: SizedBox.expand(child: child ?? FindImage(photo)),
      );
    },
  );
}
