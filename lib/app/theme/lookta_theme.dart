import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

import 'lookta_tokens.dart';

/// A paired light and dark color scheme from one personalization source.
@immutable
class LooktaColorSchemes {
  /// Creates a paired color scheme.
  const LooktaColorSchemes({required this.light, required this.dark});

  /// Light appearance colors.
  final ColorScheme light;

  /// Dark appearance colors.
  final ColorScheme dark;
}

/// Centralized Material 3 Expressive theme construction for Lookta.
abstract final class LooktaTheme {
  // Sampled from the warm focal tone in the editorial folio hero. Keeping the
  // source as a seed makes the content option deterministic at startup while
  // still producing Material's complete content-variant tonal palettes.
  static const _contentFallbackSeed = Color(0xFFB65F45);
  static const _shapes = LooktaShapes();
  static const _motion = LooktaMotion();

  /// Deterministic content colors used while image extraction is pending.
  static final LooktaColorSchemes fallbackSchemes = LooktaColorSchemes(
    light: _fallback(Brightness.light),
    dark: _fallback(Brightness.dark),
  );

  /// Compatibility light theme for isolated widgets and tests.
  static final ThemeData light = build(
    colorScheme: fallbackSchemes.light,
    languageCode: 'en',
  );

  /// Compatibility dark theme for isolated widgets and tests.
  static final ThemeData dark = build(
    colorScheme: fallbackSchemes.dark,
    languageCode: 'en',
  );

  /// Returns paired content colors sampled from Lookta's editorial hero.
  static LooktaColorSchemes editorialContentSchemes() => fallbackSchemes;

  /// Themes already built, keyed by the inputs that decide them.
  ///
  /// The root widget rebuilds whenever any app-wide provider settles, and each
  /// rebuild asks for the light and the dark theme again. Returning the same
  /// instance is not merely a saving on construction: `MaterialApp` animates
  /// between two themes that are not equal, and a theme carrying
  /// `WidgetStateProperty.resolveWith` closures can never *be* equal to a
  /// freshly built one, because closures compare by identity. Without this,
  /// every root rebuild started a 500ms animation that rebuilt every widget
  /// reading the theme on every frame of it.
  ///
  /// Only a handful of combinations are ever live — two brightnesses, two
  /// languages, and whichever palette the wallpaper supplies — but a wallpaper
  /// change produces new ones, so the cache is dropped rather than grown past
  /// a size that could only mean palettes are still arriving.
  static final Map<(ColorScheme, String), ThemeData> _cache = {};

  /// Builds the complete expressive theme around [colorScheme].
  static ThemeData build({
    required ColorScheme colorScheme,
    required String languageCode,
  }) {
    final key = (colorScheme, languageCode);
    if (_cache[key] case final cached?) {
      return cached;
    }
    if (_cache.length >= 8) {
      _cache.clear();
    }
    return _cache[key] = _build(
      colorScheme: colorScheme,
      languageCode: languageCode,
    );
  }

  static ThemeData _build({
    required ColorScheme colorScheme,
    required String languageCode,
  }) {
    final brightness = colorScheme.brightness;
    final isDark = brightness == Brightness.dark;
    final fontFamily = languageCode == 'ar' ? 'Noto Sans Arabic' : 'Roboto';
    final textTheme = _textTheme(
      brightness: brightness,
      color: colorScheme.onSurface,
      fontFamily: fontFamily,
    );
    final semanticColors = _semanticColors(colorScheme);
    final elevations = _elevations(isDark: isDark);
    final fullShape = _shapes.full;
    final selectedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_shapes.large),
    );
    final statefulControlShape =
        WidgetStateProperty.resolveWith<OutlinedBorder>(
          (states) =>
              states.contains(WidgetState.pressed) ? selectedShape : fullShape,
        );
    final stateOverlay = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.dragged)) {
        return colorScheme.onSurface.withValues(alpha: 0.16);
      }
      if (states.contains(WidgetState.focused) ||
          states.contains(WidgetState.pressed)) {
        return colorScheme.onSurface.withValues(alpha: 0.10);
      }
      if (states.contains(WidgetState.hovered)) {
        return colorScheme.onSurface.withValues(alpha: 0.08);
      }
      return null;
    });
    final buttonPadding = const EdgeInsets.symmetric(horizontal: 24);
    final minimumButtonSize = const WidgetStatePropertyAll(Size(48, 52));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: fontFamily,
      fontFamilyFallback: const ['Roboto', 'Noto Sans Arabic', 'sans-serif'],
      textTheme: textTheme,
      focusColor: colorScheme.primary.withValues(alpha: 0.10),
      hoverColor: colorScheme.onSurface.withValues(alpha: 0.08),
      splashColor: colorScheme.onSurface.withValues(alpha: 0.10),
      textSelectionTheme: TextSelectionThemeData(
        selectionColor: colorScheme.primary.withValues(alpha: 0.30),
        selectionHandleColor: colorScheme.primary,
        cursorColor: colorScheme.primary,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarThemeData(
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      // Flat and on the same corner as every grouped container the expressive
      // boards draw. Only the operational consoles use a bare `Card`, and a
      // console screen is a dozen of them: lifted, tighter-cornered cards on a
      // lower surface made each one a separate object competing to be read
      // first, beside the grouped surfaces around them.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shadowColor: colorScheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_shapes.extraLarge),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        elevation: 0,
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.secondaryContainer,
        indicatorShape: selectedShape,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        elevation: 0,
        indicatorColor: colorScheme.secondaryContainer,
        indicatorShape: selectedShape,
        selectedIconTheme: IconThemeData(
          color: colorScheme.onSecondaryContainer,
        ),
        selectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(48)),
          shape: statefulControlShape,
          overlayColor: stateOverlay,
          animationDuration: _motion.medium,
          iconColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colorScheme.onSurface.withValues(alpha: 0.38)
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: minimumButtonSize,
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: statefulControlShape,
          overlayColor: stateOverlay,
          animationDuration: _motion.medium,
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: minimumButtonSize,
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: statefulControlShape,
          overlayColor: stateOverlay,
          animationDuration: _motion.medium,
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: minimumButtonSize,
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: statefulControlShape,
          overlayColor: stateOverlay,
          animationDuration: _motion.medium,
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? colorScheme.onSurface.withValues(alpha: 0.12)
                  : colorScheme.outline,
            ),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: minimumButtonSize,
          padding: WidgetStatePropertyAll(buttonPadding),
          shape: statefulControlShape,
          overlayColor: stateOverlay,
          animationDuration: _motion.medium,
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 4,
        highlightElevation: 3,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_shapes.largeIncreased),
        ),
      ),
      chipTheme: ChipThemeData(
        elevation: 0,
        pressElevation: 0,
        backgroundColor: Colors.transparent,
        selectedColor: colorScheme.secondaryContainer,
        disabledColor: colorScheme.onSurface.withValues(alpha: 0.10),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_shapes.small),
        ),
        labelStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        selectedIcon: const Icon(Icons.check_rounded, size: 18),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          animationDuration: _motion.medium,
          shape: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected) ||
                states.contains(WidgetState.pressed)) {
              return selectedShape;
            }
            return fullShape;
          }),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.secondaryContainer
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_shapes.medium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_shapes.medium),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_shapes.medium),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_shapes.medium),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 3,
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: _shapes.modal,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 3,
        modalElevation: 3,
        backgroundColor: colorScheme.surfaceContainerLow,
        modalBackgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(_shapes.extraLarge),
          ),
        ),
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 3,
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_shapes.extraSmall),
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainerHigh,
        ),
        overlayColor: stateOverlay,
        shape: WidgetStatePropertyAll(fullShape),
        constraints: const BoxConstraints(minHeight: 56),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16),
        ),
        textStyle: WidgetStatePropertyAll(textTheme.bodyLarge),
        hintStyle: WidgetStatePropertyAll(
          textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.secondaryContainer,
        circularTrackColor: colorScheme.secondaryContainer,
        linearMinHeight: 6,
        strokeWidth: 4,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: colorScheme.outlineVariant,
        indicatorColor: colorScheme.primary,
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(_shapes.extraSmall),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
      ),
      extensions: [_motion, _shapes, semanticColors, elevations],
    );
  }

  static ColorScheme _fallback(Brightness brightness) => ColorScheme.fromSeed(
    seedColor: _contentFallbackSeed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.content,
  );

  static TextTheme _textTheme({
    required Brightness brightness,
    required Color color,
    required String fontFamily,
  }) {
    final base = ThemeData(brightness: brightness).textTheme.apply(
      bodyColor: color,
      displayColor: color,
      fontFamily: fontFamily,
      fontFamilyFallback: const ['Roboto', 'Noto Sans Arabic', 'sans-serif'],
    );
    return base.copyWith(
      displayLarge: _style(base.displayLarge, 57, 64, 400, -0.25),
      displayMedium: _style(base.displayMedium, 45, 52, 400, 0),
      displaySmall: _style(base.displaySmall, 36, 44, 400, 0),
      headlineLarge: _style(base.headlineLarge, 32, 40, 400, 0),
      headlineMedium: _style(base.headlineMedium, 28, 36, 400, 0),
      headlineSmall: _style(base.headlineSmall, 24, 32, 400, 0),
      titleLarge: _style(base.titleLarge, 22, 28, 400, 0),
      titleMedium: _style(base.titleMedium, 16, 24, 500, 0.15),
      titleSmall: _style(base.titleSmall, 14, 20, 500, 0.1),
      bodyLarge: _style(base.bodyLarge, 16, 24, 400, 0.5),
      bodyMedium: _style(base.bodyMedium, 14, 20, 400, 0.25),
      bodySmall: _style(base.bodySmall, 12, 16, 400, 0.4),
      labelLarge: _style(base.labelLarge, 14, 20, 500, 0.1),
      labelMedium: _style(base.labelMedium, 12, 16, 500, 0.5),
      labelSmall: _style(base.labelSmall, 11, 16, 500, 0.5),
    );
  }

  static TextStyle? _style(
    TextStyle? base,
    double size,
    double lineHeight,
    int weight,
    double tracking,
  ) => base?.copyWith(
    fontSize: size,
    height: lineHeight / size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    letterSpacing: tracking,
  );

  static LooktaSemanticColors _semanticColors(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    Color harmonized(Color color) => color.harmonizeWith(scheme.primary);
    return LooktaSemanticColors(
      success: harmonized(
        isDark ? const Color(0xFFA6D98B) : const Color(0xFF386A20),
      ),
      warning: harmonized(
        isDark ? const Color(0xFFF3C64F) : const Color(0xFF7A5900),
      ),
      positiveSignal: harmonized(
        isDark ? const Color(0xFFA6D98B) : const Color(0xFF386A20),
      ),
      orderSignal: harmonized(
        isDark ? const Color(0xFFA9C7F7) : const Color(0xFF3F608F),
      ),
      marketplaceRatingSignal: harmonized(
        isDark ? const Color(0xFFD5BEE1) : const Color(0xFF6B5778),
      ),
      curatorSignal: harmonized(
        isDark ? const Color(0xFFFFB0C8) : const Color(0xFF8C4A60),
      ),
    );
  }

  static LooktaElevation _elevations({required bool isDark}) {
    final key = Colors.black.withValues(alpha: isDark ? 0.45 : 0.30);
    final ambient = Colors.black.withValues(alpha: isDark ? 0.28 : 0.15);
    List<BoxShadow> pair({
      required Offset keyOffset,
      required double keyBlur,
      required Offset ambientOffset,
      required double ambientBlur,
      required double ambientSpread,
    }) => [
      BoxShadow(color: key, offset: keyOffset, blurRadius: keyBlur),
      BoxShadow(
        color: ambient,
        offset: ambientOffset,
        blurRadius: ambientBlur,
        spreadRadius: ambientSpread,
      ),
    ];
    return LooktaElevation(
      level1: pair(
        keyOffset: const Offset(0, 1),
        keyBlur: 2,
        ambientOffset: const Offset(0, 1),
        ambientBlur: 3,
        ambientSpread: 1,
      ),
      level2: pair(
        keyOffset: const Offset(0, 1),
        keyBlur: 2,
        ambientOffset: const Offset(0, 2),
        ambientBlur: 6,
        ambientSpread: 2,
      ),
      level3: pair(
        keyOffset: const Offset(0, 1),
        keyBlur: 3,
        ambientOffset: const Offset(0, 4),
        ambientBlur: 8,
        ambientSpread: 3,
      ),
      level4: pair(
        keyOffset: const Offset(0, 2),
        keyBlur: 3,
        ambientOffset: const Offset(0, 6),
        ambientBlur: 10,
        ambientSpread: 4,
      ),
      level5: pair(
        keyOffset: const Offset(0, 4),
        keyBlur: 4,
        ambientOffset: const Offset(0, 8),
        ambientBlur: 12,
        ambientSpread: 6,
      ),
    );
  }
}
