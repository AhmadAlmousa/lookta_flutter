import 'package:flutter/material.dart';

/// Lookta-specific visual values that are not represented by Material tokens.
@immutable
class LooktaTokens extends ThemeExtension<LooktaTokens> {
  /// Creates a complete set of Lookta visual tokens.
  const LooktaTokens({
    required this.paper,
    required this.surface,
    required this.mutedSurface,
    required this.ink,
    required this.coral,
    required this.lime,
    required this.positiveSignal,
    required this.orderSignal,
    required this.marketplaceRatingSignal,
    required this.curatorSignal,
    required this.success,
    required this.warning,
    required this.danger,
    required this.mutedInk,
    required this.border,
    required this.focusRing,
    required this.deepShadow,
    required this.softShadow,
    required this.cardRadius,
    required this.controlRadius,
    required this.minimumTargetSize,
    required this.operationalTextStyle,
  });

  /// Warm editorial background.
  final Color paper;

  /// Primary raised surface.
  final Color surface;

  /// Secondary neutral surface.
  final Color mutedSurface;

  /// Primary high-contrast foreground.
  final Color ink;

  /// Main action accent.
  final Color coral;

  /// Small highlight accent.
  final Color lime;

  /// Foreground for AliExpress positive-feedback signals.
  final Color positiveSignal;

  /// Foreground for recent order-volume signals.
  final Color orderSignal;

  /// Foreground for the AliExpress shopper rating and its review count.
  ///
  /// A fourth hue rather than a reuse of [curatorSignal]: the two are both
  /// zero-to-five ratings and share a page, so sharing a colour is what would
  /// make them read as one measurement.
  final Color marketplaceRatingSignal;

  /// Foreground for Lookta Curator-rating signals.
  final Color curatorSignal;

  /// Foreground for successful states.
  final Color success;

  /// Foreground for warning states.
  final Color warning;

  /// Foreground for dangerous or failed states.
  final Color danger;

  /// Secondary foreground.
  final Color mutedInk;

  /// Low-contrast border used to structure surfaces.
  final Color border;

  /// Visible keyboard-focus indicator.
  final Color focusRing;

  /// Layered shadow for raised editorial cards.
  final List<BoxShadow> deepShadow;

  /// Subtle shadow for controls and sticky surfaces.
  final List<BoxShadow> softShadow;

  /// Shared rounded corner radius.
  final double cardRadius;

  /// Shared control corner radius.
  final double controlRadius;

  /// Minimum interactive target in logical pixels.
  final double minimumTargetSize;

  /// Compact tabular style for codes and operational metadata.
  final TextStyle operationalTextStyle;

  @override
  LooktaTokens copyWith({
    Color? paper,
    Color? surface,
    Color? mutedSurface,
    Color? ink,
    Color? coral,
    Color? lime,
    Color? positiveSignal,
    Color? orderSignal,
    Color? marketplaceRatingSignal,
    Color? curatorSignal,
    Color? success,
    Color? warning,
    Color? danger,
    Color? mutedInk,
    Color? border,
    Color? focusRing,
    List<BoxShadow>? deepShadow,
    List<BoxShadow>? softShadow,
    double? cardRadius,
    double? controlRadius,
    double? minimumTargetSize,
    TextStyle? operationalTextStyle,
  }) {
    return LooktaTokens(
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      mutedSurface: mutedSurface ?? this.mutedSurface,
      ink: ink ?? this.ink,
      coral: coral ?? this.coral,
      lime: lime ?? this.lime,
      positiveSignal: positiveSignal ?? this.positiveSignal,
      orderSignal: orderSignal ?? this.orderSignal,
      marketplaceRatingSignal:
          marketplaceRatingSignal ?? this.marketplaceRatingSignal,
      curatorSignal: curatorSignal ?? this.curatorSignal,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      mutedInk: mutedInk ?? this.mutedInk,
      border: border ?? this.border,
      focusRing: focusRing ?? this.focusRing,
      deepShadow: deepShadow ?? this.deepShadow,
      softShadow: softShadow ?? this.softShadow,
      cardRadius: cardRadius ?? this.cardRadius,
      controlRadius: controlRadius ?? this.controlRadius,
      minimumTargetSize: minimumTargetSize ?? this.minimumTargetSize,
      operationalTextStyle: operationalTextStyle ?? this.operationalTextStyle,
    );
  }

  @override
  LooktaTokens lerp(covariant ThemeExtension<LooktaTokens>? other, double t) {
    if (other is! LooktaTokens) {
      return this;
    }
    return LooktaTokens(
      paper: Color.lerp(paper, other.paper, t) ?? paper,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      mutedSurface:
          Color.lerp(mutedSurface, other.mutedSurface, t) ?? mutedSurface,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      coral: Color.lerp(coral, other.coral, t) ?? coral,
      lime: Color.lerp(lime, other.lime, t) ?? lime,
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
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t) ?? mutedInk,
      border: Color.lerp(border, other.border, t) ?? border,
      focusRing: Color.lerp(focusRing, other.focusRing, t) ?? focusRing,
      deepShadow: BoxShadow.lerpList(deepShadow, other.deepShadow, t) ?? [],
      softShadow: BoxShadow.lerpList(softShadow, other.softShadow, t) ?? [],
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      controlRadius: controlRadius + (other.controlRadius - controlRadius) * t,
      minimumTargetSize:
          minimumTargetSize + (other.minimumTargetSize - minimumTargetSize) * t,
      operationalTextStyle:
          TextStyle.lerp(operationalTextStyle, other.operationalTextStyle, t) ??
          operationalTextStyle,
    );
  }
}

/// Convenient access to required Lookta visual tokens.
extension LooktaThemeContext on BuildContext {
  /// Returns the Lookta theme extension registered on the current theme.
  LooktaTokens get lookta =>
      Theme.of(this).extension<LooktaTokens>() ??
      const LooktaTokens(
        paper: Color(0xFFF5EFE4),
        surface: Color(0xFFFFFBF4),
        mutedSurface: Color(0xFFEDE4D7),
        ink: Color(0xFF24221E),
        coral: Color(0xFFE86E55),
        lime: Color(0xFFBEDB63),
        positiveSignal: Color(0xFF4E6428),
        orderSignal: Color(0xFF2D618C),
        marketplaceRatingSignal: Color(0xFF6A4A86),
        curatorSignal: Color(0xFF9C4934),
        success: Color(0xFF2D6A4F),
        warning: Color(0xFF815600),
        danger: Color(0xFFA33434),
        mutedInk: Color(0xFF706A61),
        border: Color(0x33706A61),
        focusRing: Color(0xFF2D618C),
        deepShadow: [],
        softShadow: [],
        cardRadius: 28,
        controlRadius: 18,
        minimumTargetSize: 48,
        operationalTextStyle: TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      );
}
