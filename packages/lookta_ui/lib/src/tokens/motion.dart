import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Lookta's five springs. All use mass 1.
///
/// Only [catching] overshoots. It is the one moment meant to feel like a snap.
abstract final class LooktaSprings {
  /// Release after a press. Settles in about 140 ms.
  static const press = SpringDescription(mass: 1, stiffness: 1400, damping: 68);

  /// The frame closing on a save. About 220 ms, with a 5% overshoot.
  static const catching = SpringDescription(
    mass: 1,
    stiffness: 900,
    damping: 42,
  );

  /// Navigation, tabs and filters. About 200 ms.
  static const select = SpringDescription(mass: 1, stiffness: 700, damping: 48);

  /// Sheets, carrying the finger's speed. About 330 ms.
  static const sheet = SpringDescription(mass: 1, stiffness: 320, damping: 34);

  /// Image flights and interactive return. About 350 ms.
  static const travel = SpringDescription(mass: 1, stiffness: 260, damping: 30);
}

/// Fixed times for fades, which have no momentum to carry.
abstract final class LooktaFades {
  /// The one ease-out curve.
  static const curve = Cubic(0.2, 0, 0, 1);

  /// A press going in.
  static const press = Duration(milliseconds: 80);

  /// A swap between two states, and all movement under reduced motion.
  static const swap = Duration(milliseconds: 100);

  /// A photograph arriving over its plate.
  static const reveal = Duration(milliseconds: 180);
}

/// Reads the reader's motion preference.
extension LooktaMotionContext on BuildContext {
  /// Whether the reader asked for less movement.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

/// Moves [controller] to [target] on [spring], keeping its current velocity.
TickerFuture springTo(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double? velocity,
}) => controller.animateWith(
  SpringSimulation(
    spring,
    controller.value,
    target,
    velocity ?? controller.velocity,
    snapToEnd: true,
  ),
);
