import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens/palette.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'buttons.dart';
import 'find_image.dart';

/// Shows photographs on their own, whole and zoomable.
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
          child: SafeArea(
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
                    child: Builder(
                      builder: (context) => Text(
                        '${_index + 1} / ${widget.photos.length}',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: context.type.label.tabular,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
