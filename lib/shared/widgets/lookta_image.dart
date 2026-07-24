import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/lookta_tokens.dart';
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
  }) : _sourceKind = _LooktaImageSource.asset;

  /// Creates a cached network image.
  const LooktaImage.network(
    this.source, {
    required this.semanticLabel,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius = BorderRadius.zero,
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
        child: ClipRRect(borderRadius: borderRadius, child: image),
      ),
    );
  }
}

enum _LooktaImageSource { asset, network }

class _ImageUnavailable extends StatelessWidget {
  const _ImageUnavailable();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.lookta.mutedSurface,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: context.lookta.mutedInk,
          semanticLabel: context.l10n.imageUnavailable,
        ),
      ),
    );
  }
}
