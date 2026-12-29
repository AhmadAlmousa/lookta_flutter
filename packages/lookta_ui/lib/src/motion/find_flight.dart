import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/motion.dart';
import '../tokens/space.dart';

/// Names one photograph on one part of one screen.
///
/// The same find can appear twice on a screen, so its ID alone would make two
/// heroes collide.
String findTag(String surface, String block, String id) =>
    'find/$surface/$block/$id';

/// A photograph that flies between its card and its page.
///
/// Both ends paint the same photo with the same focal point, so the crop
/// itself is what interpolates on the way.
class FindFlight extends StatelessWidget {
  /// Creates one end of a flight.
  const FindFlight({required this.tag, required this.child, super.key});

  /// Shared by both ends. Null opts out.
  final String? tag;

  /// The photograph, with no text or controls over it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tag = this.tag;
    if (tag == null) return child;
    return HeroMode(
      enabled: !context.reduceMotion,
      child: Hero(
        tag: tag,
        // The route already runs on a spring. Easing it again would blunt it.
        curve: Curves.linear,
        createRectTween: (begin, end) => RectTween(begin: begin, end: end),
        flightShuttleBuilder: _shuttle,
        child: child,
      ),
    );
  }

  static Widget _shuttle(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext from,
    BuildContext to,
  ) {
    final push = direction == HeroFlightDirection.push;
    final card = ((push ? from : to).widget as Hero).child;
    final page = ((push ? to : from).widget as Hero).child;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => ClipRRect(
        borderRadius: BorderRadius.all(
          Radius.lerp(Corner.photo, Corner.bleed, animation.value)!,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            card,
            Opacity(opacity: animation.value.clamp(0, 1), child: page),
          ],
        ),
      ),
    );
  }
}

/// The route a find's page arrives on.
///
/// The photograph does the travelling. The page itself only fades, in quickly
/// and out more quickly still, so nothing competes with the flight.
class FindRoute<T> extends PageRoute<T> {
  /// Creates the route.
  FindRoute({required this.builder, super.settings});

  /// Builds the page.
  final WidgetBuilder builder;

  bool get _reduced => navigator?.context.reduceMotion ?? false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration =>
      _reduced ? LooktaFades.swap : const Duration(milliseconds: 350);

  @override
  Simulation? createSimulation({required bool forward}) => _reduced
      ? null
      : SpringSimulation(
          LooktaSprings.travel,
          controller!.value,
          forward ? 1 : 0,
          0,
          snapToEnd: true,
        );

  /// Uncovers the page below while the reader pulls this one away.
  void uncover({required bool below}) {
    if (overlayEntries.isNotEmpty) overlayEntries.first.opaque = !below;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: const Interval(0.1, 0.75))),
    child: child,
  );
}
