import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/domain/media_crop.dart';
import '../../l10n/l10n.dart';
import 'lookta_state_widgets.dart';

/// Image surface with consistent loading, failure, and accessibility states.
class LooktaImage extends StatelessWidget {
  /// Creates an asset-backed image.
  const LooktaImage.asset(
    this.source, {
    required this.semanticLabel,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius = BorderRadius.zero,
    super.key,
  }) : _sourceKind = _LooktaImageSource.asset,
       crop = null;

  /// Creates a cached network image.
  const LooktaImage.network(
    this.source, {
    required this.semanticLabel,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius = BorderRadius.zero,
    this.crop,
    super.key,
  }) : _sourceKind = _LooktaImageSource.network;

  /// Asset path or network URL.
  final String source;

  /// Useful spoken description of the image.
  final String semanticLabel;

  /// How the image fits its bounds.
  final BoxFit fit;

  /// Alignment within its bounds.
  final Alignment alignment;

  /// Image clipping radius.
  final BorderRadiusGeometry borderRadius;

  /// Curator framing applied at render time, when one was recorded.
  ///
  /// The provider image is never re-encoded, so the crop is a clip over the
  /// original pixels rather than a different file.
  final MediaCrop? crop;

  final _LooktaImageSource _sourceKind;

  @override
  Widget build(BuildContext context) {
    final image = switch (_sourceKind) {
      _LooktaImageSource.asset => Image.asset(
        source,
        fit: fit,
        alignment: alignment,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => const _ImageUnavailable(),
      ),
      _LooktaImageSource.network => CachedNetworkImage(
        imageUrl: source,
        fit: fit,
        alignment: alignment,
        fadeInDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        placeholder: (context, url) => const LooktaSkeleton(expand: true),
        errorWidget: (context, url, error) => const _ImageUnavailable(),
      ),
    };
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: borderRadius,
          child: crop == null ? image : _Cropped(crop: crop!, child: image),
        ),
      ),
    );
  }
}

/// Shows only [crop] of its child, scaled to fill the available box.
///
/// The child is laid out larger than the box in inverse proportion to the
/// crop, then positioned so the requested region lands inside it. Nothing is
/// re-encoded; this is a clip over the original image.
class _Cropped extends StatelessWidget {
  const _Cropped({required this.crop, required this.child});

  final MediaCrop crop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // An unbounded axis has no window to crop against, so the image is
        // shown whole rather than sized from infinity.
        if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
          return child;
        }
        final width = constraints.maxWidth / crop.width;
        final height = constraints.maxHeight / crop.height;
        return ClipRect(
          child: OverflowBox(
            maxWidth: width,
            maxHeight: height,
            alignment: crop.alignment,
            child: SizedBox(width: width, height: height, child: child),
          ),
        );
      },
    );
  }
}

enum _LooktaImageSource { asset, network }

class _ImageUnavailable extends StatelessWidget {
  const _ImageUnavailable();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          semanticLabel: context.l10n.imageUnavailable,
        ),
      ),
    );
  }
}
