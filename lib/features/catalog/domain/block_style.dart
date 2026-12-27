/// The style vocabulary a composed block may be authored with.
///
/// **Every value here is an enum that resolves through the theme — never a
/// raw colour, never a raw length.** That single rule is what makes it safe to
/// expose the whole vocabulary: because no author can enter a colour, contrast
/// cannot be authored wrong, and because no author can enter a length, nothing
/// breaks in Arabic, in dark mode, at a large text scale, or on a narrow
/// phone. The constraint is on what can be *typed*, not on what can be
/// expressed. See decision 36.
///
/// `private.homepage_style_is_valid` is the authority and refuses anything
/// outside these sets at the boundary that stores the row. This is the reading
/// half: an unknown value falls back to the default rather than throwing,
/// because a client older than the vocabulary must still draw the page.
library;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';

/// Which theme role a block's accent takes.
enum BlockAccent {
  coral,
  lime,
  olive,
  blue,
  plum,
  terracotta,
  none;

  /// Reads a stored value.
  static BlockAccent fromName(Object? value) => BlockAccent.values.firstWhere(
    (accent) => accent.name == value,
    orElse: () => none,
  );

  /// Resolves to the theme colour, which already clears 4.5:1 on both grounds.
  Color? resolve(BuildContext context) => switch (this) {
    coral => Theme.of(context).colorScheme.primary,
    lime => Theme.of(context).colorScheme.tertiary,
    olive => context.semantics.positiveSignal,
    blue => context.semantics.orderSignal,
    plum => context.semantics.marketplaceRatingSignal,
    terracotta => context.semantics.curatorSignal,
    none => null,
  };
}

/// What a block sits on.
enum BlockSurface {
  paper,
  card,
  sunk,
  accentWash,
  image;

  static BlockSurface fromName(Object? value) => switch (value) {
    'paper' => paper,
    'card' => card,
    'accent_wash' => accentWash,
    'image' => image,
    _ => sunk,
  };

  /// The wire value, which is snake_case where the Dart name is not.
  String get wireName => switch (this) {
    accentWash => 'accent_wash',
    _ => name,
  };
}

/// Where a block's artwork comes from.
enum BlockImageSource {
  artwork,
  firstProduct,
  uploaded;

  static BlockImageSource fromName(Object? value) => switch (value) {
    'artwork' => artwork,
    'uploaded' => uploaded,
    _ => firstProduct,
  };

  String get wireName => switch (this) {
    firstProduct => 'first_product',
    _ => name,
  };
}

/// Which part of a photograph survives a crop.
///
/// Nine named points rather than a percentage, because a percentage is a
/// length. A square crop of a wide photograph has to keep the product in it.
enum BlockFocal {
  topStart,
  top,
  topEnd,
  start,
  center,
  end,
  bottomStart,
  bottom,
  bottomEnd;

  static BlockFocal fromName(Object? value) => switch (value) {
    'top_start' => topStart,
    'top' => top,
    'top_end' => topEnd,
    'start' => start,
    'end' => end,
    'bottom_start' => bottomStart,
    'bottom' => bottom,
    'bottom_end' => bottomEnd,
    _ => center,
  };

  String get wireName => switch (this) {
    topStart => 'top_start',
    topEnd => 'top_end',
    bottomStart => 'bottom_start',
    bottomEnd => 'bottom_end',
    _ => name,
  };

  /// Directional, so a focal point chosen in English mirrors in Arabic.
  ///
  /// Resolved against the ambient direction by [alignmentIn], because the
  /// image widget takes a concrete `Alignment`: a directional value passed
  /// there would silently mean "left" in both languages.
  AlignmentDirectional get alignment => switch (this) {
    topStart => AlignmentDirectional.topStart,
    top => AlignmentDirectional.topCenter,
    topEnd => AlignmentDirectional.topEnd,
    start => AlignmentDirectional.centerStart,
    center => AlignmentDirectional.center,
    end => AlignmentDirectional.centerEnd,
    bottomStart => AlignmentDirectional.bottomStart,
    bottom => AlignmentDirectional.bottomCenter,
    bottomEnd => AlignmentDirectional.bottomEnd,
  };

  /// The focal point as a concrete alignment for [context]'s direction.
  Alignment alignmentIn(BuildContext context) =>
      alignment.resolve(Directionality.of(context));
}

/// What keeps overlaid text legible on an unknown photograph.
enum BlockOverlay {
  none,
  scrim,
  gradientBottom,
  gradientStart;

  static BlockOverlay fromName(Object? value) => switch (value) {
    'none' => none,
    'scrim' => scrim,
    'gradient_bottom' => gradientBottom,
    _ => gradientStart,
  };

  String get wireName => switch (this) {
    gradientBottom => 'gradient_bottom',
    gradientStart => 'gradient_start',
    _ => name,
  };

  /// The decoration this overlay paints, or null for none.
  ///
  /// Directions are logical, so the gradient mirrors along with the text it
  /// protects rather than ending up behind the wrong corner in Arabic.
  Decoration? decoration() => switch (this) {
    none => null,
    scrim => BoxDecoration(color: Colors.black.withValues(alpha: 0.42)),
    gradientBottom => BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.bottomCenter,
        end: AlignmentDirectional.topCenter,
        colors: [
          Colors.black.withValues(alpha: 0.78),
          Colors.black.withValues(alpha: 0.05),
        ],
      ),
    ),
    gradientStart => BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.bottomStart,
        end: AlignmentDirectional.topEnd,
        colors: [
          Colors.black.withValues(alpha: 0.74),
          Colors.black.withValues(alpha: 0.10),
        ],
      ),
    ),
  };
}

/// Where a block's title sits.
enum BlockTextPlacement {
  below,
  overTop,
  overBottom,
  overCenter;

  static BlockTextPlacement fromName(Object? value) => switch (value) {
    'below' => below,
    'over_top' => overTop,
    'over_center' => overCenter,
    _ => overBottom,
  };

  String get wireName => switch (this) {
    overTop => 'over_top',
    overBottom => 'over_bottom',
    overCenter => 'over_center',
    _ => name,
  };

  /// Whether the title sits on the artwork and therefore needs an overlay.
  bool get isOverImage => this != below;

  AlignmentDirectional get alignment => switch (this) {
    overTop => AlignmentDirectional.topStart,
    overCenter => AlignmentDirectional.center,
    _ => AlignmentDirectional.bottomStart,
  };
}

/// How large a block's title is, on the type scale rather than in points.
enum BlockTextScale {
  s,
  m,
  l,
  xl;

  static BlockTextScale fromName(Object? value) => BlockTextScale.values
      .firstWhere((scale) => scale.name == value, orElse: () => m);

  /// The theme style this scale names.
  ///
  /// Read from `textTheme` rather than sized here, so a reader who enlarged
  /// their text keeps the hierarchy an editor chose instead of losing it to a
  /// constant.
  TextStyle? resolve(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return switch (this) {
      s => theme.titleSmall,
      m => theme.titleMedium,
      l => theme.headlineSmall,
      xl => theme.headlineMedium,
    };
  }
}

/// The shape a block's artwork is cut to.
enum BlockAspect {
  auto,
  square,
  portrait,
  landscape,
  panorama;

  static BlockAspect fromName(Object? value) => BlockAspect.values.firstWhere(
    (aspect) => aspect.name == value,
    orElse: () => auto,
  );

  /// Width over height, or null to keep the block's own height.
  double? get ratio => switch (this) {
    auto => null,
    square => 1,
    portrait => 4 / 5,
    landscape => 16 / 9,
    panorama => 3,
  };
}

/// How a block's corners are cut.
enum BlockCorner {
  theme,
  square,
  round;

  static BlockCorner fromName(Object? value) => BlockCorner.values.firstWhere(
    (corner) => corner.name == value,
    orElse: () => theme,
  );

  /// Resolved against the theme's own radius rather than a constant.
  BorderRadius resolve(BuildContext context) => switch (this) {
    theme => BorderRadius.circular(context.shapes.medium),
    square => BorderRadius.zero,
    round => BorderRadius.circular(999),
  };
}

/// Whether a block is lifted off the page.
enum BlockEmphasis {
  flat,
  lifted;

  static BlockEmphasis fromName(Object? value) => BlockEmphasis.values
      .firstWhere((emphasis) => emphasis.name == value, orElse: () => flat);

  List<BoxShadow> resolve(BuildContext context) =>
      this == lifted ? context.elevation.level1 : const <BoxShadow>[];
}

/// One block's authored style.
@immutable
class BlockStyle {
  /// Creates a style.
  const BlockStyle({
    this.accent = BlockAccent.none,
    this.surface = BlockSurface.sunk,
    this.imageSource = BlockImageSource.firstProduct,
    this.imageFit = BoxFit.cover,
    this.focal = BlockFocal.center,
    this.overlay = BlockOverlay.gradientStart,
    this.textPlacement = BlockTextPlacement.overBottom,
    this.textScale = BlockTextScale.m,
    this.aspect = BlockAspect.auto,
    this.corner = BlockCorner.theme,
    this.emphasis = BlockEmphasis.flat,
    this.showPrice = true,
    this.showCurator = false,
    this.showCount = false,
    this.showViewAll = true,
  });

  /// Reads a stored `style` object, defaulting anything absent or unknown.
  factory BlockStyle.fromJson(Object? value) {
    final json = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    const defaults = BlockStyle();
    return BlockStyle(
      accent: json.containsKey('accent')
          ? BlockAccent.fromName(json['accent'])
          : defaults.accent,
      surface: json.containsKey('surface')
          ? BlockSurface.fromName(json['surface'])
          : defaults.surface,
      imageSource: json.containsKey('image_source')
          ? BlockImageSource.fromName(json['image_source'])
          : defaults.imageSource,
      imageFit: json['image_fit'] == 'contain' ? BoxFit.contain : BoxFit.cover,
      focal: json.containsKey('image_focal')
          ? BlockFocal.fromName(json['image_focal'])
          : defaults.focal,
      overlay: json.containsKey('overlay')
          ? BlockOverlay.fromName(json['overlay'])
          : defaults.overlay,
      textPlacement: json.containsKey('text_placement')
          ? BlockTextPlacement.fromName(json['text_placement'])
          : defaults.textPlacement,
      textScale: json.containsKey('text_scale')
          ? BlockTextScale.fromName(json['text_scale'])
          : defaults.textScale,
      aspect: json.containsKey('aspect')
          ? BlockAspect.fromName(json['aspect'])
          : defaults.aspect,
      corner: json.containsKey('corner')
          ? BlockCorner.fromName(json['corner'])
          : defaults.corner,
      emphasis: json.containsKey('emphasis')
          ? BlockEmphasis.fromName(json['emphasis'])
          : defaults.emphasis,
      showPrice: json['show_price'] as bool? ?? defaults.showPrice,
      showCurator: json['show_curator'] as bool? ?? defaults.showCurator,
      showCount: json['show_count'] as bool? ?? defaults.showCount,
      showViewAll: json['show_view_all'] as bool? ?? defaults.showViewAll,
    );
  }

  final BlockAccent accent;
  final BlockSurface surface;
  final BlockImageSource imageSource;

  /// Cover or contain; nothing else is expressible.
  final BoxFit imageFit;

  final BlockFocal focal;
  final BlockOverlay overlay;
  final BlockTextPlacement textPlacement;
  final BlockTextScale textScale;
  final BlockAspect aspect;
  final BlockCorner corner;
  final BlockEmphasis emphasis;
  final bool showPrice;
  final bool showCurator;
  final bool showCount;
  final bool showViewAll;

  /// The overlay actually painted, which is never `none` behind overlaid text.
  ///
  /// White type on a photograph nobody chose for its contrast is the one
  /// failure the theme cannot prevent, so the editor may not turn the scrim
  /// off underneath a title that sits on the image.
  BlockOverlay get effectiveOverlay =>
      textPlacement.isOverImage && overlay == BlockOverlay.none
      ? BlockOverlay.gradientStart
      : overlay;

  /// Copies the style, changing only what is named.
  BlockStyle copyWith({
    BlockAccent? accent,
    BlockSurface? surface,
    BlockImageSource? imageSource,
    BoxFit? imageFit,
    BlockFocal? focal,
    BlockOverlay? overlay,
    BlockTextPlacement? textPlacement,
    BlockTextScale? textScale,
    BlockAspect? aspect,
    BlockCorner? corner,
    BlockEmphasis? emphasis,
    bool? showPrice,
    bool? showCurator,
    bool? showCount,
    bool? showViewAll,
  }) {
    return BlockStyle(
      accent: accent ?? this.accent,
      surface: surface ?? this.surface,
      imageSource: imageSource ?? this.imageSource,
      imageFit: imageFit ?? this.imageFit,
      focal: focal ?? this.focal,
      overlay: overlay ?? this.overlay,
      textPlacement: textPlacement ?? this.textPlacement,
      textScale: textScale ?? this.textScale,
      aspect: aspect ?? this.aspect,
      corner: corner ?? this.corner,
      emphasis: emphasis ?? this.emphasis,
      showPrice: showPrice ?? this.showPrice,
      showCurator: showCurator ?? this.showCurator,
      showCount: showCount ?? this.showCount,
      showViewAll: showViewAll ?? this.showViewAll,
    );
  }

  /// The style as the column stores it.
  ///
  /// Only what differs from the default is written. A style object listing
  /// every key would make the column a record of the editor's defaults rather
  /// than of the editor's decisions, and changing a default later would then
  /// change nothing.
  Map<String, Object?> toJson() {
    const defaults = BlockStyle();
    return <String, Object?>{
      if (accent != defaults.accent) 'accent': accent.name,
      if (surface != defaults.surface) 'surface': surface.wireName,
      if (imageSource != defaults.imageSource)
        'image_source': imageSource.wireName,
      if (imageFit != defaults.imageFit) 'image_fit': 'contain',
      if (focal != defaults.focal) 'image_focal': focal.wireName,
      if (overlay != defaults.overlay) 'overlay': overlay.wireName,
      if (textPlacement != defaults.textPlacement)
        'text_placement': textPlacement.wireName,
      if (textScale != defaults.textScale) 'text_scale': textScale.name,
      if (aspect != defaults.aspect) 'aspect': aspect.name,
      if (corner != defaults.corner) 'corner': corner.name,
      if (emphasis != defaults.emphasis) 'emphasis': emphasis.name,
      if (showPrice != defaults.showPrice) 'show_price': showPrice,
      if (showCurator != defaults.showCurator) 'show_curator': showCurator,
      if (showCount != defaults.showCount) 'show_count': showCount,
      if (showViewAll != defaults.showViewAll) 'show_view_all': showViewAll,
    };
  }
}
