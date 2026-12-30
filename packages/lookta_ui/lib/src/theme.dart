import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder, CupertinoThemeData;
import 'package:material_ui/material_ui.dart';

import 'tokens/palette.dart';
import 'tokens/space.dart';
import 'tokens/type.dart';

/// Builds the theme that carries Lookta's tokens.
///
/// Material keeps supplying focus, selection, scrolling, semantics and platform
/// back behaviour. It no longer supplies the look, so ripples and tints are off
/// and every slot is mapped to a Lookta token.
abstract final class LooktaUiTheme {
  static final _cache = <(Brightness, String), ThemeData>{};

  /// The theme for one [brightness] and language.
  ///
  /// Cached, because `MaterialApp` animates between unequal themes and a fresh
  /// `ThemeData` is never equal to the last one.
  static ThemeData of(Brightness brightness, String languageCode) =>
      _cache[(brightness, languageCode)] ??= _build(brightness, languageCode);

  static ThemeData _build(Brightness brightness, String languageCode) {
    final dark = brightness == Brightness.dark;
    final palette = dark ? LooktaPalette.dark : LooktaPalette.light;
    final type = LooktaType.forLanguage(languageCode, ink: palette.ink);
    return ThemeData(
      brightness: brightness,
      fontFamily: LooktaType.family,
      scaffoldBackgroundColor: palette.paper,
      canvasColor: palette.paper,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: palette.ink.withValues(alpha: 0.04),
      focusColor: palette.ink.withValues(alpha: 0.08),
      dividerColor: palette.hairline,
      colorScheme: _scheme(brightness, palette),
      textTheme: _textTheme(type),
      cupertinoOverrideTheme: CupertinoThemeData(primaryColor: palette.ink),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.action,
        selectionColor: palette.mark.withValues(alpha: 0.28),
        selectionHandleColor: palette.action,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.raised,
        modalBarrierColor: const Color(0x73151513),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Corner.sheet),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.ink,
        contentTextStyle: type.label.copyWith(color: palette.paper),
        actionTextColor: palette.paper,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Corner.control),
        ),
      ),
      extensions: [palette, type],
    );
  }

  static ColorScheme _scheme(Brightness brightness, LooktaPalette palette) =>
      ColorScheme(
        brightness: brightness,
        primary: palette.ink,
        onPrimary: palette.paper,
        primaryContainer: palette.band,
        onPrimaryContainer: palette.ink,
        secondary: palette.action,
        onSecondary: palette.onAction,
        secondaryContainer: palette.hairline,
        onSecondaryContainer: palette.ink,
        tertiary: palette.curator,
        onTertiary: palette.paper,
        tertiaryContainer: palette.band,
        onTertiaryContainer: palette.ink,
        error: palette.error,
        onError: palette.paper,
        errorContainer: Color.lerp(palette.paper, palette.error, 0.12),
        onErrorContainer: palette.error,
        surface: palette.paper,
        onSurface: palette.ink,
        onSurfaceVariant: palette.quiet,
        surfaceContainerLowest: palette.raised,
        surfaceContainerLow: palette.raised,
        surfaceContainer: palette.band,
        surfaceContainerHigh: palette.band,
        surfaceContainerHighest: palette.band,
        outline: palette.edge,
        outlineVariant: palette.hairline,
        inverseSurface: palette.ink,
        onInverseSurface: palette.paper,
        inversePrimary: palette.mark,
        shadow: const Color(0xFF000000),
        surfaceTint: Colors.transparent,
      );

  static TextTheme _textTheme(LooktaType type) => TextTheme(
    displayLarge: type.cover,
    headlineMedium: type.headline,
    titleLarge: type.title,
    titleMedium: type.title,
    bodyLarge: type.body,
    bodyMedium: type.body,
    labelLarge: type.label,
    labelMedium: type.label,
    bodySmall: type.caption,
    labelSmall: type.caption,
  );
}

/// Short access to Lookta's tokens.
extension LooktaLook on BuildContext {
  /// The active palette.
  LooktaPalette get palette => Theme.of(this).extension<LooktaPalette>()!;

  /// The active type scale.
  LooktaType get type => Theme.of(this).extension<LooktaType>()!;

  /// Whether enlarged text needs a roomier arrangement.
  bool get largeText => MediaQuery.textScalerOf(this).scale(16) > 22;
}
