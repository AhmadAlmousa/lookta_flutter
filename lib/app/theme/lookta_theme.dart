import 'package:flutter/material.dart';

import 'lookta_tokens.dart';

/// Centralized Material 3 themes for Lookta.
abstract final class LooktaTheme {
  /// Light editorial theme.
  static final ThemeData light = _build(Brightness.light);

  /// Dark editorial theme.
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final paper = isDark ? const Color(0xFF171613) : const Color(0xFFF7F1E7);
    final surface = isDark ? const Color(0xFF24221E) : const Color(0xFFFFFBF4);
    final mutedSurface = isDark
        ? const Color(0xFF302D27)
        : const Color(0xFFEDE4D7);
    final ink = isDark ? const Color(0xFFF9F2E7) : const Color(0xFF24221E);
    final muted = isDark ? const Color(0xFFC6BCAF) : const Color(0xFF625C53);
    final coral = isDark ? const Color(0xFFFF8A72) : const Color(0xFFE86E55);
    const lime = Color(0xFFBEDB63);
    final positiveSignal = isDark
        ? const Color(0xFFC5DB86)
        : const Color(0xFF4E6428);
    final orderSignal = isDark
        ? const Color(0xFF98C8F1)
        : const Color(0xFF2D618C);
    // Plum, because the three signals beside it are olive, blue and
    // terracotta and this one has to be told apart from the terracotta
    // Curator rating at a glance. Both values clear 4.5:1 against the tinted
    // signal background: 5.81:1 light, 6.58:1 dark.
    final marketplaceRatingSignal = isDark
        ? const Color(0xFFCFB2E8)
        : const Color(0xFF6A4A86);
    final curatorSignal = isDark
        ? const Color(0xFFF3A38E)
        : const Color(0xFF9C4934);
    final success = isDark ? const Color(0xFF8AD9B0) : const Color(0xFF2D6A4F);
    final warning = isDark ? const Color(0xFFFFCB69) : const Color(0xFF815600);
    final danger = isDark ? const Color(0xFFFFA0A0) : const Color(0xFFA33434);
    final border = muted.withValues(alpha: isDark ? 0.36 : 0.28);
    final focusRing = isDark
        ? const Color(0xFF9DCBFF)
        : const Color(0xFF215A91);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: coral,
          brightness: brightness,
          surface: paper,
        ).copyWith(
          primary: coral,
          onPrimary: const Color(0xFF21130F),
          secondary: lime,
          onSecondary: const Color(0xFF1D2410),
          surface: paper,
          onSurface: ink,
          surfaceContainerLowest: paper,
          surfaceContainerLow: surface,
          surfaceContainer: mutedSurface,
          surfaceContainerHigh: mutedSurface,
          error: danger,
          onError: isDark ? const Color(0xFF300606) : Colors.white,
          outline: border,
          outlineVariant: border.withValues(alpha: 0.72),
        );
    final textTheme =
        ThemeData(brightness: brightness, fontFamily: 'Alexandria').textTheme
            .apply(bodyColor: ink, displayColor: ink, fontFamily: 'Alexandria');
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    final minimumControlSize = const Size(48, 48);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      fontFamily: 'Alexandria',
      focusColor: focusRing.withValues(alpha: 0.28),
      hoverColor: coral.withValues(alpha: 0.07),
      splashColor: coral.withValues(alpha: 0.12),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // Alexandria has a tall x-height, so every role reads about a step
      // larger than it measures. The ramp below is the Material scale trimmed
      // by roughly an eighth, including the two roles Material would
      // otherwise size from its own geometry.
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontSize: 44,
          height: 0.98,
          fontWeight: FontWeight.w700,
          letterSpacing: -2,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontSize: 27,
          height: 1.08,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(fontSize: 25),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          height: 1.18,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(fontSize: 18),
        titleMedium: textTheme.titleMedium?.copyWith(fontSize: 14, height: 1.3),
        titleSmall: textTheme.titleSmall?.copyWith(
          fontSize: 12,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: 14, height: 1.55),
        bodyMedium: textTheme.bodyMedium?.copyWith(fontSize: 12, height: 1.5),
        bodySmall: textTheme.bodySmall?.copyWith(fontSize: 11, height: 1.4),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: ink,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: surface,
        indicatorColor: coral.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelSmall?.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(minimumControlSize),
          shape: WidgetStatePropertyAll(controlShape),
          iconColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? muted : ink,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: controlShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minimumControlSize,
          shape: controlShape,
          side: BorderSide(color: border),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minimumControlSize,
          shape: controlShape,
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
      extensions: [
        LooktaTokens(
          paper: paper,
          surface: surface,
          mutedSurface: mutedSurface,
          ink: ink,
          coral: coral,
          lime: lime,
          positiveSignal: positiveSignal,
          orderSignal: orderSignal,
          marketplaceRatingSignal: marketplaceRatingSignal,
          curatorSignal: curatorSignal,
          success: success,
          warning: warning,
          danger: danger,
          mutedInk: muted,
          border: border,
          focusRing: focusRing,
          deepShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
              blurRadius: 36,
              offset: const Offset(0, 18),
            ),
            BoxShadow(
              color: coral.withValues(alpha: isDark ? 0.04 : 0.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
          softShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
          cardRadius: 28,
          controlRadius: 18,
          minimumTargetSize: 48,
          operationalTextStyle: TextStyle(
            color: muted,
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.45,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
