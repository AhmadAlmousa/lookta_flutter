import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, theme) in [
    ('light', LooktaTheme.light),
    ('dark', LooktaTheme.dark),
  ]) {
    testWidgets('$name expressive roles meet text contrast', (tester) async {
      late ColorScheme scheme;
      late LooktaSemanticColors semantics;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              scheme = Theme.of(context).colorScheme;
              semantics = context.semantics;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        _contrast(scheme.onSurface, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.onSurfaceVariant, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      for (final signal in [
        semantics.positiveSignal,
        semantics.orderSignal,
        semantics.curatorSignal,
      ]) {
        final background = Color.alphaBlend(
          signal.withValues(alpha: 0.12),
          scheme.surfaceContainerLow,
        );
        expect(_contrast(signal, background), greaterThanOrEqualTo(4.5));
      }
    });
  }

  testWidgets('light and dark themes expose every semantic state role', (
    tester,
  ) async {
    late LooktaSemanticColors light;
    late LooktaSemanticColors dark;
    late LooktaShapes shapes;
    await tester.pumpWidget(
      MaterialApp(
        theme: LooktaTheme.light,
        darkTheme: LooktaTheme.dark,
        home: Builder(
          builder: (context) {
            light = context.semantics;
            shapes = context.shapes;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: LooktaTheme.dark,
        home: Builder(
          builder: (context) {
            dark = context.semantics;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(light.success, isNot(light.warning));
    expect(light.warning, isNot(LooktaTheme.light.colorScheme.error));
    expect(dark.success, isNot(dark.warning));
    expect(dark.warning, isNot(LooktaTheme.dark.colorScheme.error));
    expect(shapes.extraSmall, Corner.photo.x);
    expect(shapes.medium, Corner.control.x);
    expect(shapes.extraLarge, Corner.sheet.x);
  });

  test('the same inputs return the same theme instance', () {
    // `MaterialApp` animates between two themes it finds unequal, rebuilding
    // every widget that reads the theme on every frame of that animation. This
    // theme can never compare equal to a rebuilt copy of itself, because the
    // button themes carry `WidgetStateProperty.resolveWith` closures and
    // closures compare by identity. Returning the same instance is what keeps
    // a root rebuild from costing half a second of full-tree rebuilds.
    final first = LooktaTheme.of(Brightness.light, 'en');
    final second = LooktaTheme.of(Brightness.light, 'en');

    expect(identical(first, second), isTrue);
    expect(first, second);
  });

  test('a different brightness or language is still a different theme', () {
    final light = LooktaTheme.of(Brightness.light, 'en');
    final dark = LooktaTheme.of(Brightness.dark, 'en');
    final arabic = LooktaTheme.of(Brightness.light, 'ar');

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(
      arabic.textTheme.bodyLarge!.height,
      greaterThan(light.textTheme.bodyLarge!.height!),
    );
  });

  test('every text role is set in Alexandria and none is under 13', () {
    for (final code in ['ar', 'en']) {
      final text = LooktaTheme.of(Brightness.light, code).textTheme;
      for (final style in [
        text.displayLarge,
        text.displayMedium,
        text.displaySmall,
        text.headlineLarge,
        text.headlineMedium,
        text.headlineSmall,
        text.titleLarge,
        text.titleMedium,
        text.titleSmall,
        text.bodyLarge,
        text.bodyMedium,
        text.bodySmall,
        text.labelLarge,
        text.labelMedium,
        text.labelSmall,
      ]) {
        expect(style!.fontFamily, LooktaType.family);
        expect(style.fontSize, greaterThanOrEqualTo(13));
        expect(style.letterSpacing, 0);
      }
    }
  });

  test('text selection draws in the app palette in both brightnesses', () {
    for (final theme in [LooktaTheme.light, LooktaTheme.dark]) {
      final palette = theme.extension<LooktaPalette>()!;

      expect(theme.textSelectionTheme.cursorColor, palette.action);
      expect(theme.textSelectionTheme.selectionHandleColor, palette.action);
    }
  });

  test('theme extensions compare by value', () {
    // `ThemeData.==` compares extensions by value, so an extension left on
    // identity equality would defeat the caching above the moment any caller
    // rebuilt one.
    final theme = LooktaTheme.of(Brightness.light, 'en');
    final semantics = theme.extension<LooktaSemanticColors>()!;
    final elevation = theme.extension<LooktaElevation>()!;

    expect(semantics, semantics.copyWith());
    expect(semantics.hashCode, semantics.copyWith().hashCode);
    expect(elevation, elevation.copyWith());
    expect(elevation.hashCode, elevation.copyWith().hashCode);
    expect(
      semantics,
      isNot(semantics.copyWith(success: const Color(0xFF00FF00))),
    );
  });
}

double _contrast(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = foreground == lighter ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}
