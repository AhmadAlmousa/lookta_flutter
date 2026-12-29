import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta_ui/lookta_ui.dart';

void main() {
  double peak(SpringDescription spring) {
    final motion = SpringSimulation(spring, 0, 1, 0);
    return [
      for (var ms = 0; ms < 1000; ms += 2) motion.x(ms / 1000),
    ].reduce((a, b) => a > b ? a : b);
  }

  test('only the catch overshoots', () {
    expect(peak(LooktaSprings.catching), inInclusiveRange(1.03, 1.07));
    for (final spring in [
      LooktaSprings.press,
      LooktaSprings.select,
      LooktaSprings.sheet,
      LooktaSprings.travel,
    ]) {
      expect(peak(spring), lessThan(1.01));
    }
  });

  test('nothing keeps the reader waiting', () {
    for (final spring in [
      LooktaSprings.press,
      LooktaSprings.catching,
      LooktaSprings.select,
      LooktaSprings.sheet,
      LooktaSprings.travel,
    ]) {
      final motion = SpringSimulation(spring, 0, 1, 0);
      expect((motion.x(0.4) - 1).abs(), lessThan(0.02));
    }
  });
}
