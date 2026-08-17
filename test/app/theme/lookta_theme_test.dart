import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';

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
    expect(shapes.extraLarge, 28);
    expect(shapes.extraExtraLarge, 48);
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
