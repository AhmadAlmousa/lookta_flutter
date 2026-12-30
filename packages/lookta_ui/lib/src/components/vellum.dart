import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Tracing paper: a page seen through frosted paper.
///
/// It is only for things that float over what is still there: bars, controls
/// on a photograph. Anything read at length sits on solid paper.
///
/// Readers who ask their phone for more contrast get solid paper instead.
class Vellum extends StatelessWidget {
  /// Lays vellum behind [child].
  const Vellum({
    required this.child,
    this.thick = false,
    this.laid = 1,
    this.radius = Radius.zero,
    this.border,
    super.key,
  });

  /// How much paper [thick] vellum holds.
  ///
  /// Quiet text stays readable on it, whatever scrolls behind.
  static const thickPaper = 0.88;

  /// How much paper ordinary vellum holds.
  ///
  /// Only ink stays readable on it, whatever scrolls behind.
  static const thinPaper = 0.72;

  static const _blur = 20.0;

  /// Lifts colour, which the paper would otherwise wash out.
  static const _vivid = ColorFilter.matrix([
    1.473, -0.429, -0.043, 0, 0, //
    -0.128, 1.172, -0.043, 0, 0,
    -0.128, -0.429, 1.557, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  /// What sits on it.
  final Widget child;

  /// Whether it carries quiet text as well as ink.
  final bool thick;

  /// How present it is, from 0 for nothing to 1.
  final double laid;

  /// Its corners.
  final Radius radius;

  /// Its edges.
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final solid = MediaQuery.highContrastOf(context);
    final paper = solid ? 1.0 : (thick ? thickPaper : thinPaper);
    final sigma = _blur * laid;
    return ClipRRect(
      borderRadius: BorderRadius.all(radius),
      child: BackdropFilter(
        enabled: laid > 0 && !solid,
        filter: ImageFilter.compose(
          outer: _vivid,
          inner: ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.mirror,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.paper.withValues(alpha: paper * laid),
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Tells floating controls how far a bar has closed up behind them.
///
/// Their own discs thin out as it does, so vellum never lies on vellum.
class VellumBehind extends InheritedNotifier<ValueNotifier<double>> {
  /// Shares [notifier], which runs from 0 to 1.
  const VellumBehind({
    required super.notifier,
    required super.child,
    super.key,
  });

  /// How far the bar behind [context] has closed, or 0 without one.
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<VellumBehind>()
          ?.notifier
          ?.value ??
      0;
}

/// A bar of vellum that stays at the top while the page runs beneath it.
class SliverVellumBar extends StatelessWidget {
  /// Pins [child] to the top of a scrolling page.
  const SliverVellumBar({required this.child, super.key});

  /// What the bar holds.
  final Widget child;

  @override
  Widget build(BuildContext context) => PinnedHeaderSliver(
    child: _AlwaysInView(child: Vellum(child: child)),
  );
}

/// Stops a focused text field from scrolling the page back to its bar.
///
/// The page thinks the bar still lies at its very top, but it is pinned and
/// can already be seen.
class _AlwaysInView extends SingleChildRenderObjectWidget {
  const _AlwaysInView({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAlwaysInView();
}

class _RenderAlwaysInView extends RenderProxyBox {
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {}
}

/// Lets the end of a page scroll clear of a bar that floats over it.
class SliverBarGap extends StatelessWidget {
  /// Creates a gap as tall as the bar.
  const SliverBarGap({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
  );
}
