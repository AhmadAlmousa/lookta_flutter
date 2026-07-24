import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';

void main() {
  for (final (name, theme) in [
    ('light', LooktaTheme.light),
    ('dark', LooktaTheme.dark),
  ]) {
    testWidgets('$name Quiet Gallery roles meet text contrast', (tester) async {
      late LooktaTokens tokens;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              tokens = context.lookta;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(_contrast(tokens.ink, tokens.paper), greaterThanOrEqualTo(4.5));
      expect(
        _contrast(tokens.mutedInk, tokens.paper),
        greaterThanOrEqualTo(4.5),
      );
      for (final signal in [
        tokens.positiveSignal,
        tokens.orderSignal,
        tokens.curatorSignal,
      ]) {
        final background = Color.alphaBlend(
          signal.withValues(alpha: 0.12),
          tokens.surface,
        );
        expect(_contrast(signal, background), greaterThanOrEqualTo(4.5));
      }
    });
  }

  testWidgets('light and dark themes expose every semantic state role', (
    tester,
  ) async {
    late LooktaTokens light;
    late LooktaTokens dark;
    await tester.pumpWidget(
      MaterialApp(
        theme: LooktaTheme.light,
        darkTheme: LooktaTheme.dark,
        home: Builder(
          builder: (context) {
            light = context.lookta;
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
            dark = context.lookta;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(light.success, isNot(light.warning));
    expect(light.warning, isNot(light.danger));
    expect(dark.success, isNot(dark.warning));
    expect(dark.warning, isNot(dark.danger));
    expect(light.minimumTargetSize, greaterThanOrEqualTo(44));
    expect(dark.minimumTargetSize, greaterThanOrEqualTo(44));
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
