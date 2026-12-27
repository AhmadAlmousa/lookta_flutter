/// The style vocabulary, as controls.
///
/// Every control here offers named choices and nothing else — no colour
/// picker, no slider, no number field. That is not a simplification of the
/// design; it *is* the design. An author picks roles and scales, so an
/// off-theme, low-contrast or RTL-broken Home is not reachable through this
/// surface. See decision 36.
library;

import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../catalog/domain/block_style.dart';

/// Every appearance control for one block.
class BlockStyleControls extends StatelessWidget {
  /// Creates the controls.
  const BlockStyleControls({
    required this.style,
    required this.onChanged,
    required this.showsArtwork,
    required this.showsProducts,
    super.key,
  });

  /// The style being edited.
  final BlockStyle style;

  /// Reports the whole style back, changed.
  final ValueChanged<BlockStyle> onChanged;

  /// Whether this presentation draws artwork at all.
  ///
  /// A rail has no image of its own, so offering it a focal point would be
  /// offering a setting with nowhere to apply.
  final bool showsArtwork;

  /// Whether this presentation draws product cards.
  final bool showsProducts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ChoiceRow<BlockAccent>(
          label: l10n.styleAccent,
          values: BlockAccent.values,
          selected: style.accent,
          labelOf: (value) => switch (value) {
            BlockAccent.none => l10n.accentNone,
            BlockAccent.coral => l10n.accentCoral,
            BlockAccent.lime => l10n.accentLime,
            BlockAccent.olive => l10n.accentOlive,
            BlockAccent.blue => l10n.accentBlue,
            BlockAccent.plum => l10n.accentPlum,
            BlockAccent.terracotta => l10n.accentTerracotta,
          },
          // A swatch beside the name, never instead of it: colour alone
          // names nothing to a reader who cannot distinguish these hues.
          swatchOf: (value) => value.resolve(context),
          onSelected: (value) => onChanged(style.copyWith(accent: value)),
        ),
        _ChoiceRow<BlockSurface>(
          label: l10n.styleSurface,
          values: BlockSurface.values,
          selected: style.surface,
          labelOf: (value) => switch (value) {
            BlockSurface.paper => l10n.surfacePaper,
            BlockSurface.card => l10n.surfaceCard,
            BlockSurface.sunk => l10n.surfaceSunk,
            BlockSurface.accentWash => l10n.surfaceAccentWash,
            BlockSurface.image => l10n.surfaceImage,
          },
          onSelected: (value) => onChanged(style.copyWith(surface: value)),
        ),
        if (showsArtwork) ...[
          _ChoiceRow<BlockImageSource>(
            label: l10n.styleImage,
            values: BlockImageSource.values,
            selected: style.imageSource,
            labelOf: (value) => switch (value) {
              BlockImageSource.artwork => l10n.imageArtwork,
              BlockImageSource.firstProduct => l10n.imageFirstProduct,
              BlockImageSource.uploaded => l10n.imageUploaded,
            },
            onSelected: (value) =>
                onChanged(style.copyWith(imageSource: value)),
          ),
          _ChoiceRow<BoxFit>(
            label: l10n.fitCover,
            values: const [BoxFit.cover, BoxFit.contain],
            selected: style.imageFit,
            labelOf: (value) =>
                value == BoxFit.cover ? l10n.fitCover : l10n.fitContain,
            onSelected: (value) => onChanged(style.copyWith(imageFit: value)),
          ),
          _FocalGrid(
            selected: style.focal,
            onSelected: (value) => onChanged(style.copyWith(focal: value)),
          ),
          _ChoiceRow<BlockOverlay>(
            label: l10n.styleOverlay,
            values: BlockOverlay.values,
            selected: style.effectiveOverlay,
            labelOf: (value) => switch (value) {
              BlockOverlay.none => l10n.overlayNone,
              BlockOverlay.scrim => l10n.overlayScrim,
              BlockOverlay.gradientBottom => l10n.overlayGradientBottom,
              BlockOverlay.gradientStart => l10n.overlayGradientStart,
            },
            // "None" is not offered under overlaid text. White type on a
            // photograph nobody chose for its contrast is the one failure the
            // theme cannot prevent, so the editor may not author it.
            disabled: style.textPlacement.isOverImage
                ? const {BlockOverlay.none}
                : const {},
            onSelected: (value) => onChanged(style.copyWith(overlay: value)),
          ),
          if (style.textPlacement.isOverImage)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(
                l10n.styleOverlayLocked,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          _ChoiceRow<BlockTextPlacement>(
            label: l10n.styleTextPlacement,
            values: BlockTextPlacement.values,
            selected: style.textPlacement,
            labelOf: (value) => switch (value) {
              BlockTextPlacement.below => l10n.placementBelow,
              BlockTextPlacement.overTop => l10n.placementOverTop,
              BlockTextPlacement.overBottom => l10n.placementOverBottom,
              BlockTextPlacement.overCenter => l10n.placementOverCenter,
            },
            onSelected: (value) =>
                onChanged(style.copyWith(textPlacement: value)),
          ),
          _ChoiceRow<BlockAspect>(
            label: l10n.styleAspect,
            values: BlockAspect.values,
            selected: style.aspect,
            labelOf: (value) => switch (value) {
              BlockAspect.auto => l10n.aspectAuto,
              BlockAspect.square => l10n.aspectSquare,
              BlockAspect.portrait => l10n.aspectPortrait,
              BlockAspect.landscape => l10n.aspectLandscape,
              BlockAspect.panorama => l10n.aspectPanorama,
            },
            onSelected: (value) => onChanged(style.copyWith(aspect: value)),
          ),
        ],
        _ChoiceRow<BlockTextScale>(
          label: l10n.styleTextScale,
          values: BlockTextScale.values,
          selected: style.textScale,
          labelOf: (value) => switch (value) {
            BlockTextScale.s => l10n.scaleSmall,
            BlockTextScale.m => l10n.scaleMedium,
            BlockTextScale.l => l10n.scaleLarge,
            BlockTextScale.xl => l10n.scaleExtraLarge,
          },
          onSelected: (value) => onChanged(style.copyWith(textScale: value)),
        ),
        _ChoiceRow<BlockCorner>(
          label: l10n.styleCorner,
          values: BlockCorner.values,
          selected: style.corner,
          labelOf: (value) => switch (value) {
            BlockCorner.theme => l10n.cornerTheme,
            BlockCorner.square => l10n.cornerSquare,
            BlockCorner.round => l10n.cornerRound,
          },
          onSelected: (value) => onChanged(style.copyWith(corner: value)),
        ),
        _ChoiceRow<BlockEmphasis>(
          label: l10n.styleEmphasis,
          values: BlockEmphasis.values,
          selected: style.emphasis,
          labelOf: (value) => value == BlockEmphasis.flat
              ? l10n.emphasisFlat
              : l10n.emphasisLifted,
          onSelected: (value) => onChanged(style.copyWith(emphasis: value)),
        ),
        if (showsProducts) ...[
          const SizedBox(height: 8),
          _Heading(l10n.styleContent),
          // Switches rather than chips: these are independent of each other,
          // and how much a tile says matters more at a small span than any
          // colour does.
          _Toggle(
            label: l10n.showPrice,
            value: style.showPrice,
            onChanged: (value) => onChanged(style.copyWith(showPrice: value)),
          ),
          _Toggle(
            label: l10n.showCurator,
            value: style.showCurator,
            onChanged: (value) => onChanged(style.copyWith(showCurator: value)),
          ),
          _Toggle(
            label: l10n.showCount,
            value: style.showCount,
            onChanged: (value) => onChanged(style.copyWith(showCount: value)),
          ),
          _Toggle(
            label: l10n.showViewAll,
            value: style.showViewAll,
            onChanged: (value) => onChanged(style.copyWith(showViewAll: value)),
          ),
        ],
      ],
    );
  }
}

/// One labelled row of mutually exclusive choices.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.swatchOf,
    this.disabled = const {},
  });

  final String label;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;
  final Color? Function(T)? swatchOf;
  final Set<T> disabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Heading(label),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in values)
                ChoiceChip(
                  avatar: switch (swatchOf?.call(value)) {
                    final colour? => CircleAvatar(
                      backgroundColor: colour,
                      radius: 8,
                    ),
                    _ => null,
                  },
                  label: Text(labelOf(value)),
                  selected: selected == value,
                  onSelected: disabled.contains(value)
                      ? null
                      : (_) => onSelected(value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The nine-point focal grid.
///
/// Drawn as a grid rather than listed as nine chips, because it *is* a
/// position: an author picking where a crop keeps the product should be
/// pointing at the place, not reading its name.
class _FocalGrid extends StatelessWidget {
  const _FocalGrid({required this.selected, required this.onSelected});

  final BlockFocal selected;
  final ValueChanged<BlockFocal> onSelected;

  static const _rows = <List<BlockFocal>>[
    [BlockFocal.topStart, BlockFocal.top, BlockFocal.topEnd],
    [BlockFocal.start, BlockFocal.center, BlockFocal.end],
    [BlockFocal.bottomStart, BlockFocal.bottom, BlockFocal.bottomEnd],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Heading(context.l10n.styleFocal),
          const SizedBox(height: 6),
          // Directional: the grid mirrors in Arabic along with everything it
          // describes, so "start" is the same edge the reader starts at.
          for (final row in _rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final focal in row)
                  Semantics(
                    selected: selected == focal,
                    label: focal.name,
                    child: InkWell(
                      onTap: () => onSelected(focal),
                      child: Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: selected == focal
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceContainer,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        letterSpacing: 1.1,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
