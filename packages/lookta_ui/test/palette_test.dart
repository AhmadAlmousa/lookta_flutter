import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final (first, second) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

void main() {
  for (final (name, palette) in [
    ('light', LooktaPalette.light),
    ('dark', LooktaPalette.dark),
  ]) {
    final surfaces = [palette.paper, palette.band, palette.raised];

    test('$name text colours pass 4.5:1 on both surfaces', () {
      final words = {
        'ink': palette.ink,
        'quiet': palette.quiet,
        'action': palette.action,
        'curator': palette.curator,
        'marketplace': palette.marketplace,
        'feedback': palette.feedback,
        'orders': palette.orders,
        'error': palette.error,
        for (final ink in SpotInk.values) ink.name: palette.spot(ink),
      };
      for (final MapEntry(:key, :value) in words.entries) {
        for (final surface in surfaces) {
          expect(contrast(value, surface), greaterThan(4.5), reason: key);
        }
      }
      expect(contrast(palette.onAction, palette.action), greaterThan(4.5));
      expect(contrast(palette.paper, palette.ink), greaterThan(4.5));
    });

    test('$name text stays readable on vellum over anything', () {
      for (final behind in [Colors.black, Colors.white]) {
        Color over(double paper) =>
            Color.alphaBlend(palette.paper.withValues(alpha: paper), behind);
        final thick = over(Vellum.thickPaper);
        expect(contrast(palette.ink, over(Vellum.thinPaper)), greaterThan(4.5));
        expect(contrast(palette.ink, thick), greaterThan(4.5));
        expect(contrast(palette.quiet, thick), greaterThan(4.5));
      }
    });

    test('$name control edges and the frame pass 3:1', () {
      for (final surface in surfaces) {
        expect(contrast(palette.edge, surface), greaterThan(3));
        expect(contrast(palette.mark, surface), greaterThan(3));
      }
    });
  }
}
