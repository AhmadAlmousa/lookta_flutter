import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive motion tokens shared across the application.
@immutable
class LooktaMotion extends ThemeExtension<LooktaMotion> {
  /// Creates the complete expressive motion scheme.
  const LooktaMotion({
    this.short = const Duration(milliseconds: 200),
    this.medium = const Duration(milliseconds: 350),
    this.long = const Duration(milliseconds: 500),
    this.standard = const Cubic(0.2, 0, 0, 1),
    this.decelerate = const Cubic(0, 0, 0, 1),
    this.accelerate = const Cubic(0.3, 0, 1, 1),
    this.spatial = const Cubic(0.42, 1.67, 0.21, 0.9),
  });

  /// Short effect transition.
  final Duration short;

  /// Standard component transition.
  final Duration medium;

  /// Large spatial transition.
  final Duration long;

  /// Standard effects curve.
  final Curve standard;

  /// Entrance curve.
  final Curve decelerate;

  /// Exit curve.
  final Curve accelerate;

  /// Spring-like curve for shape and size changes.
  final Curve spatial;

  /// Returns [duration], or no duration when reduced motion is requested.
  Duration effective(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  @override
  LooktaMotion copyWith({
    Duration? short,
    Duration? medium,
    Duration? long,
    Curve? standard,
    Curve? decelerate,
    Curve? accelerate,
    Curve? spatial,
  }) {
    return LooktaMotion(
      short: short ?? this.short,
      medium: medium ?? this.medium,
      long: long ?? this.long,
      standard: standard ?? this.standard,
      decelerate: decelerate ?? this.decelerate,
      accelerate: accelerate ?? this.accelerate,
      spatial: spatial ?? this.spatial,
    );
  }

  @override
  LooktaMotion lerp(covariant LooktaMotion? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Semantic corner sizes from the Material 3 Expressive shape scale.
@immutable
class LooktaShapes extends ThemeExtension<LooktaShapes> {
  /// Creates the expressive shape scale.
  const LooktaShapes({
    this.extraSmall = 4,
    this.small = 8,
    this.medium = 12,
    this.large = 16,
    this.largeIncreased = 20,
    this.extraLarge = 28,
    this.extraLargeIncreased = 32,
    this.extraExtraLarge = 48,
  });

  /// Extra-small corner.
  final double extraSmall;

  /// Small corner used by chips.
  final double small;

  /// Medium corner used by cards.
  final double medium;

  /// Large corner used by selected controls.
  final double large;

  /// Increased large corner.
  final double largeIncreased;

  /// Extra-large corner used by sheets and dialogs.
  final double extraLarge;

  /// Increased extra-large corner.
  final double extraLargeIncreased;

  /// Hero corner.
  final double extraExtraLarge;

  /// Fully rounded stadium shape.
  RoundedRectangleBorder get full => const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(1000)),
  );

  /// Standard card shape.
  RoundedRectangleBorder get card =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(medium));

  /// Dialog and sheet shape.
  RoundedRectangleBorder get modal =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(extraLarge));

  @override
  LooktaShapes copyWith({
    double? extraSmall,
    double? small,
    double? medium,
    double? large,
    double? largeIncreased,
    double? extraLarge,
    double? extraLargeIncreased,
    double? extraExtraLarge,
  }) {
    return LooktaShapes(
      extraSmall: extraSmall ?? this.extraSmall,
      small: small ?? this.small,
      medium: medium ?? this.medium,
      large: large ?? this.large,
      largeIncreased: largeIncreased ?? this.largeIncreased,
      extraLarge: extraLarge ?? this.extraLarge,
      extraLargeIncreased: extraLargeIncreased ?? this.extraLargeIncreased,
      extraExtraLarge: extraExtraLarge ?? this.extraExtraLarge,
    );
  }

  @override
  LooktaShapes lerp(covariant LooktaShapes? other, double t) {
    if (other == null) return this;
    return LooktaShapes(
      extraSmall: _lerp(extraSmall, other.extraSmall, t),
      small: _lerp(small, other.small, t),
      medium: _lerp(medium, other.medium, t),
      large: _lerp(large, other.large, t),
      largeIncreased: _lerp(largeIncreased, other.largeIncreased, t),
      extraLarge: _lerp(extraLarge, other.extraLarge, t),
      extraLargeIncreased: _lerp(
        extraLargeIncreased,
        other.extraLargeIncreased,
        t,
      ),
      extraExtraLarge: _lerp(extraExtraLarge, other.extraExtraLarge, t),
    );
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// Application-specific semantic colors harmonized with the active palette.
@immutable
class LooktaSemanticColors extends ThemeExtension<LooktaSemanticColors> {
  /// Creates the complete semantic color set.
  const LooktaSemanticColors({
    required this.success,
    required this.warning,
    required this.positiveSignal,
    required this.orderSignal,
    required this.marketplaceRatingSignal,
    required this.curatorSignal,
  });

  /// Successful operation or healthy state.
  final Color success;

  /// Warning state requiring attention.
  final Color warning;

  /// Positive marketplace feedback.
  final Color positiveSignal;

  /// Recent order-volume signal.
  final Color orderSignal;

  /// Marketplace rating signal.
  final Color marketplaceRatingSignal;

  /// Lookta curator rating signal.
  final Color curatorSignal;

  @override
  LooktaSemanticColors copyWith({
    Color? success,
    Color? warning,
    Color? positiveSignal,
    Color? orderSignal,
    Color? marketplaceRatingSignal,
    Color? curatorSignal,
  }) {
    return LooktaSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      positiveSignal: positiveSignal ?? this.positiveSignal,
      orderSignal: orderSignal ?? this.orderSignal,
      marketplaceRatingSignal:
          marketplaceRatingSignal ?? this.marketplaceRatingSignal,
      curatorSignal: curatorSignal ?? this.curatorSignal,
    );
  }

  @override
  LooktaSemanticColors lerp(covariant LooktaSemanticColors? other, double t) {
    if (other == null) return this;
    return LooktaSemanticColors(
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      positiveSignal:
          Color.lerp(positiveSignal, other.positiveSignal, t) ?? positiveSignal,
      orderSignal: Color.lerp(orderSignal, other.orderSignal, t) ?? orderSignal,
      marketplaceRatingSignal:
          Color.lerp(
            marketplaceRatingSignal,
            other.marketplaceRatingSignal,
            t,
          ) ??
          marketplaceRatingSignal,
      curatorSignal:
          Color.lerp(curatorSignal, other.curatorSignal, t) ?? curatorSignal,
    );
  }

  // Value equality is what keeps a rebuilt theme *equal* to the one it
  // replaces. `ThemeData.==` compares its extensions by value, so an extension
  // that falls back to identity makes every freshly built `ThemeData` unequal
  // to the last one — which starts a `MaterialApp` theme animation on every
  // root rebuild and rebuilds every widget that reads the theme, for its whole
  // duration.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LooktaSemanticColors &&
          other.success == success &&
          other.warning == warning &&
          other.positiveSignal == positiveSignal &&
          other.orderSignal == orderSignal &&
          other.marketplaceRatingSignal == marketplaceRatingSignal &&
          other.curatorSignal == curatorSignal;

  @override
  int get hashCode => Object.hash(
    success,
    warning,
    positiveSignal,
    orderSignal,
    marketplaceRatingSignal,
    curatorSignal,
  );
}

/// Material elevation shadows matching the reference design boards.
@immutable
class LooktaElevation extends ThemeExtension<LooktaElevation> {
  /// Creates the six Material elevation levels.
  const LooktaElevation({
    required this.level1,
    required this.level2,
    required this.level3,
    required this.level4,
    required this.level5,
  });

  /// Raised card shadow.
  final List<BoxShadow> level1;

  /// Hovered card or app-bar shadow.
  final List<BoxShadow> level2;

  /// FAB, dialog, menu, and floating-toolbar shadow.
  final List<BoxShadow> level3;

  /// Hovered floating component shadow.
  final List<BoxShadow> level4;

  /// Reserved maximum elevation.
  final List<BoxShadow> level5;

  @override
  LooktaElevation copyWith({
    List<BoxShadow>? level1,
    List<BoxShadow>? level2,
    List<BoxShadow>? level3,
    List<BoxShadow>? level4,
    List<BoxShadow>? level5,
  }) {
    return LooktaElevation(
      level1: level1 ?? this.level1,
      level2: level2 ?? this.level2,
      level3: level3 ?? this.level3,
      level4: level4 ?? this.level4,
      level5: level5 ?? this.level5,
    );
  }

  @override
  LooktaElevation lerp(covariant LooktaElevation? other, double t) {
    if (other == null) return this;
    return LooktaElevation(
      level1: BoxShadow.lerpList(level1, other.level1, t) ?? level1,
      level2: BoxShadow.lerpList(level2, other.level2, t) ?? level2,
      level3: BoxShadow.lerpList(level3, other.level3, t) ?? level3,
      level4: BoxShadow.lerpList(level4, other.level4, t) ?? level4,
      level5: BoxShadow.lerpList(level5, other.level5, t) ?? level5,
    );
  }

  /// See the note on [LooktaSemanticColors.==].
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LooktaElevation &&
          listEquals(other.level1, level1) &&
          listEquals(other.level2, level2) &&
          listEquals(other.level3, level3) &&
          listEquals(other.level4, level4) &&
          listEquals(other.level5, level5);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(level1),
    Object.hashAll(level2),
    Object.hashAll(level3),
    Object.hashAll(level4),
    Object.hashAll(level5),
  );
}

/// Convenient access to Lookta's expressive theme extensions.
extension LooktaThemeContext on BuildContext {
  /// Expressive motion tokens.
  LooktaMotion get motion =>
      Theme.of(this).extension<LooktaMotion>() ?? const LooktaMotion();

  /// Expressive shape tokens.
  LooktaShapes get shapes =>
      Theme.of(this).extension<LooktaShapes>() ?? const LooktaShapes();

  /// Harmonized application semantic colors.
  LooktaSemanticColors get semantics =>
      Theme.of(this).extension<LooktaSemanticColors>() ??
      const LooktaSemanticColors(
        success: Color(0xFF386A20),
        warning: Color(0xFF7A5900),
        positiveSignal: Color(0xFF386A20),
        orderSignal: Color(0xFF3F608F),
        marketplaceRatingSignal: Color(0xFF6B5778),
        curatorSignal: Color(0xFF8C4A60),
      );

  /// Material elevation shadow pairs.
  LooktaElevation get elevation =>
      Theme.of(this).extension<LooktaElevation>() ??
      const LooktaElevation(
        level1: [],
        level2: [],
        level3: [],
        level4: [],
        level5: [],
      );

  /// Compact tabular style for operational metadata.
  TextStyle get operationalTextStyle => Theme.of(this).textTheme.bodySmall!
      .copyWith(fontFamily: 'monospace', fontFeatures: _tabularFigures);
}

const _tabularFigures = <FontFeature>[FontFeature.tabularFigures()];
