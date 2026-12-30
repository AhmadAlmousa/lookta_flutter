import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'lookta_tokens.dart';

/// Lookta's application theme: the design system, plus the Material controls
/// that the design system has no component for.
///
/// `LooktaUiTheme` decides the paper, the ink and the type. This adds the
/// buttons, fields, menus and dialogs that the consoles and forms still take
/// from Material, so that they wear the same look as everything else.
abstract final class LooktaTheme {
  /// The light theme in English, for isolated widgets and tests.
  static final ThemeData light = of(Brightness.light, 'en');

  /// The dark theme in English, for isolated widgets and tests.
  static final ThemeData dark = of(Brightness.dark, 'en');

  /// Themes already built, one for each brightness and language.
  ///
  /// `MaterialApp` animates between two themes that are not equal, and a theme
  /// carrying `WidgetStateProperty` closures is never equal to a fresh copy of
  /// itself. Without this, every root rebuild would start an animation that
  /// rebuilds every widget reading the theme.
  static final _cache = <(Brightness, String), ThemeData>{};

  /// The theme for one [brightness] and language.
  static ThemeData of(Brightness brightness, String languageCode) =>
      _cache[(brightness, languageCode)] ??= _build(brightness, languageCode);

  static const _control = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Corner.control),
  );
  static const _sheet = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Corner.sheet),
  );

  static ThemeData _build(Brightness brightness, String languageCode) {
    final base = LooktaUiTheme.of(brightness, languageCode);
    final palette = base.extension<LooktaPalette>()!;
    final type = base.extension<LooktaType>()!;
    final scheme = base.colorScheme;
    final text = _textTheme(arabic: languageCode == 'ar', ink: palette.ink);
    final button = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: Gap.lg),
      ),
      shape: const WidgetStatePropertyAll(_control),
      textStyle: WidgetStatePropertyAll(text.labelLarge),
      elevation: const WidgetStatePropertyAll(0),
    );
    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: const BorderRadius.all(Corner.control),
          borderSide: BorderSide(color: color, width: width),
        );
    // A chosen control turns to solid ink, the way the prototype marks one.
    Color chosen(Set<WidgetState> states, Color on, Color off) =>
        states.contains(WidgetState.selected) ? on : off;

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      iconTheme: IconThemeData(color: palette.ink),
      appBarTheme: AppBarThemeData(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: palette.paper,
        foregroundColor: palette.ink,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: palette.band,
        shape: _control,
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.paper,
        elevation: 0,
        indicatorColor: palette.band,
        indicatorShape: _control,
        selectedIconTheme: IconThemeData(color: palette.ink),
        unselectedIconTheme: IconThemeData(color: palette.quiet),
        selectedLabelTextStyle: text.labelLarge,
        unselectedLabelTextStyle: text.labelLarge?.tint(palette.quiet),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.square(Gap.touch)),
          shape: WidgetStatePropertyAll(_control),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: button),
      elevatedButtonTheme: ElevatedButtonThemeData(style: button),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button.copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? palette.hairline
                  : palette.edge,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: button.copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: Gap.md),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        backgroundColor: palette.ink,
        foregroundColor: palette.paper,
        shape: _control,
      ),
      chipTheme: ChipThemeData(
        elevation: 0,
        pressElevation: 0,
        backgroundColor: Colors.transparent,
        selectedColor: palette.ink,
        checkmarkColor: palette.paper,
        deleteIconColor: palette.quiet,
        side: BorderSide(color: palette.edge),
        shape: _control,
        labelStyle: text.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => chosen(states, palette.paper, palette.ink),
          ),
        ),
        secondaryLabelStyle: text.labelLarge?.tint(palette.paper),
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.xs,
          vertical: Gap.xxs,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        selectedIcon: const Icon(Icons.check_rounded, size: 18),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(Gap.touch)),
          shape: const WidgetStatePropertyAll(_control),
          side: WidgetStatePropertyAll(BorderSide(color: palette.edge)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => chosen(states, palette.ink, Colors.transparent),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? palette.quiet.withValues(alpha: 0.5)
                : chosen(states, palette.paper, palette.ink),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: palette.raised,
        hintStyle: text.bodyLarge?.tint(palette.quiet),
        border: field(palette.edge),
        enabledBorder: field(palette.edge),
        focusedBorder: field(palette.ink, 2),
        errorBorder: field(palette.error),
        contentPadding: const EdgeInsets.all(Gap.md),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: palette.raised,
        shape: _sheet,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        modalBackgroundColor: palette.raised,
        showDragHandle: true,
        dragHandleColor: palette.edge,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.raised,
        elevation: 3,
        shape: _control,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(palette.raised),
        side: WidgetStatePropertyAll(BorderSide(color: palette.edge)),
        shape: const WidgetStatePropertyAll(_control),
        constraints: const BoxConstraints(minHeight: 56),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: Gap.md),
        ),
        textStyle: WidgetStatePropertyAll(text.bodyLarge),
        hintStyle: WidgetStatePropertyAll(text.bodyLarge?.tint(palette.quiet)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.ink,
        linearTrackColor: palette.hairline,
        circularTrackColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: palette.hairline,
        indicatorColor: palette.ink,
        labelColor: palette.ink,
        unselectedLabelColor: palette.quiet,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: const BorderRadius.all(Corner.photo),
        ),
        textStyle: text.bodySmall?.tint(palette.paper),
      ),
      extensions: [
        palette,
        type,
        const LooktaMotion(),
        const LooktaShapes(),
        LooktaSemanticColors(
          success: palette.feedback,
          warning: palette.orders,
          positiveSignal: palette.feedback,
          orderSignal: palette.orders,
          marketplaceRatingSignal: palette.marketplace,
          curatorSignal: palette.curator,
        ),
        _elevation(dark: brightness == Brightness.dark),
      ],
    );
  }

  /// Every Material text role, set in Alexandria.
  ///
  /// Nothing is smaller than 13, and Arabic takes the taller line it needs.
  static TextTheme _textTheme({required bool arabic, required Color ink}) {
    TextStyle style(double size, double line, double arabicLine, int weight) =>
        TextStyle(
          fontFamily: LooktaType.family,
          fontSize: size,
          height: (arabic ? arabicLine : line) / size,
          fontWeight: FontWeight(weight),
          letterSpacing: 0,
          leadingDistribution: TextLeadingDistribution.even,
          color: ink,
        );
    return TextTheme(
      displayLarge: style(44, 50, 62, 700),
      displayMedium: style(40, 46, 56, 700),
      displaySmall: style(36, 42, 52, 700),
      headlineLarge: style(30, 36, 44, 650),
      headlineMedium: style(26, 32, 38, 650),
      headlineSmall: style(22, 28, 34, 650),
      titleLarge: style(19, 26, 30, 600),
      titleMedium: style(16, 23, 26, 600),
      titleSmall: style(14, 20, 22, 600),
      bodyLarge: style(16, 25, 28, 400),
      bodyMedium: style(14, 21, 24, 400),
      bodySmall: style(13, 18, 20, 400),
      labelLarge: style(14, 20, 22, 550),
      labelMedium: style(13, 18, 20, 550),
      labelSmall: style(13, 18, 20, 450),
    );
  }

  /// Paper lies flat. Only what truly floats, such as a menu, casts a shadow.
  static LooktaElevation _elevation({required bool dark}) {
    List<BoxShadow> soft(double blur, double drop) => [
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, dark ? 0.45 : 0.14),
        blurRadius: blur,
        offset: Offset(0, drop),
      ),
    ];
    return LooktaElevation(
      level1: const [],
      level2: const [],
      level3: soft(16, 4),
      level4: soft(20, 6),
      level5: soft(28, 10),
    );
  }
}
