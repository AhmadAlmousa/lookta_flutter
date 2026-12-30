import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens/motion.dart';
import '../tokens/palette.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'buttons.dart';
import 'find_image.dart';
import 'vellum.dart';

/// Shows photographs on their own, whole and zoomable.
///
/// Each one lights the space around it with its own colours, out of focus.
class PhotoViewer extends StatefulWidget {
  /// Creates a viewer.
  const PhotoViewer({
    required this.photos,
    required this.closeLabel,
    this.initial = 0,
    super.key,
  });

  /// The photographs.
  final List<FindPhoto> photos;

  /// The one to start on.
  final int initial;

  /// Spoken name of the close control.
  final String closeLabel;

  /// Opens the viewer. Returns the photograph the reader left on.
  static Future<int?> open(
    BuildContext context, {
    required List<FindPhoto> photos,
    required String closeLabel,
    int initial = 0,
  }) => Navigator.of(context).push<int>(
    PageRouteBuilder(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, _) => FadeTransition(
        opacity: animation,
        child: PhotoViewer(
          photos: photos,
          initial: initial,
          closeLabel: closeLabel,
        ),
      ),
    ),
  );

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const night = LooktaPalette.dark;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: LooktaUiTheme.of(
          Brightness.dark,
          Localizations.localeOf(context).languageCode,
        ),
        child: ColoredBox(
          color: night.paper,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: LooktaFades.reveal,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                child: _Glow(widget.photos[_index], key: ValueKey(_index)),
              ),
              SafeArea(
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _pages,
                      physics: _zoomed
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),
                      itemCount: widget.photos.length,
                      onPageChanged: (index) => setState(() => _index = index),
                      itemBuilder: (context, index) => _ZoomablePhoto(
                        photo: widget.photos[index],
                        onZoom: (zoomed) => setState(() => _zoomed = zoomed),
                      ),
                    ),
                    PositionedDirectional(
                      top: Gap.xs,
                      start: Gap.xs,
                      child: IconAction(
                        plate: true,
                        glyph: LooktaGlyph.close,
                        label: widget.closeLabel,
                        onTap: () => Navigator.of(context).pop(_index),
                      ),
                    ),
                    if (widget.photos.length > 1)
                      Positioned(
                        bottom: Gap.lg,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Vellum(
                            radius: Corner.photo,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Gap.sm,
                                vertical: Gap.xxs,
                              ),
                              child: Builder(
                                builder: (context) => Text(
                                  '${_index + 1} / ${widget.photos.length}',
                                  textDirection: TextDirection.ltr,
                                  style: context.type.label.tabular,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A photograph's colours, far out of focus and dimmed.
class _Glow extends StatelessWidget {
  const _Glow(this.photo, {super.key});

  final FindPhoto photo;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: ClipRect(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: 32,
            sigmaY: 32,
            tileMode: TileMode.mirror,
          ),
          // Nothing sharp survives the blur, so a tiny copy is enough.
          child: Image(
            image: ResizeImage(photo.image, width: 48),
            fit: BoxFit.cover,
            color: LooktaPalette.dark.paper.withValues(alpha: 0.68),
            colorBlendMode: BlendMode.srcOver,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({required this.photo, required this.onZoom});

  final FindPhoto photo;
  final ValueChanged<bool> onZoom;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _view = TransformationController();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: _view,
    maxScale: 4,
    onInteractionEnd: (_) =>
        widget.onZoom(_view.value.getMaxScaleOnAxis() > 1.05),
    child: Center(
      child: AspectRatio(
        aspectRatio: widget.photo.aspectRatio,
        child: FindImage(widget.photo),
      ),
    ),
  );
}
