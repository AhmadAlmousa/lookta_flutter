import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../tokens/motion.dart';
import '../tokens/space.dart';
import 'find_flight.dart';

/// Lets the reader carry a find's page back to where it came from.
///
/// Dragging down from the top, or in from the starting edge, lifts the page and
/// shows the one below. Letting go past the threshold pops, and the photograph
/// flies home from wherever the finger left it. Letting go sooner springs back.
///
/// The page's back button does the same thing.
class PullToReturn extends StatefulWidget {
  /// Creates the gesture around a scrolling page.
  const PullToReturn({required this.builder, super.key});

  /// Builds the page. Give the returned physics to its vertical scroll view.
  final Widget Function(BuildContext context, ScrollPhysics physics) builder;

  @override
  State<PullToReturn> createState() => _PullToReturnState();
}

class _PullToReturnState extends State<PullToReturn>
    with SingleTickerProviderStateMixin {
  static const _threshold = 110.0;
  static const _flick = 700.0;
  static const _edge = 24.0;

  late final AnimationController _settle = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(_followSpring);
  late final _physics = _PullPhysics(_take);
  final _pull = ValueNotifier(Offset.zero);
  VelocityTracker? _velocity;
  Offset _released = Offset.zero;
  bool _leaving = false;

  void _followSpring() => _pull.value = _released * (1 - _settle.value);

  /// Takes the part of a downward drag that has nothing left to scroll.
  double _take(ScrollMetrics position, double offset) {
    final pulled = _pull.value.dy;
    final atTop = position.pixels <= position.minScrollExtent;
    if (_leaving || (pulled <= 0 && !(atTop && offset > 0))) return offset;
    final next = pulled + offset;
    _move(Offset(_pull.value.dx, next < 0 ? 0 : next));
    return next < 0 ? next : 0;
  }

  void _move(Offset value) {
    if (_leaving) return;
    _settle.stop();
    if (_pull.value == Offset.zero && value != Offset.zero) {
      _uncover(below: true);
    }
    _pull.value = value;
  }

  void _uncover({required bool below}) {
    final route = ModalRoute.of(context);
    if (route is FindRoute) route.uncover(below: below);
  }

  void _release(Velocity velocity) {
    final pull = _pull.value;
    if (_leaving || pull == Offset.zero) return;
    final speed = velocity.pixelsPerSecond;
    final along = pull.dx.abs() > pull.dy ? speed.dx * pull.dx.sign : speed.dy;
    if ((pull.distance > _threshold && along > -200) || along > _flick) {
      _leaving = true;
      Navigator.of(context).maybePop();
      return;
    }
    _released = pull;
    _settle.value = 0;
    springTo(
      _settle,
      1,
      LooktaSprings.travel,
      velocity: -along / pull.distance,
    ).whenComplete(() {
      if (mounted && _pull.value.distance < 0.5) _uncover(below: false);
    });
  }

  @override
  void dispose() {
    _settle.dispose();
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Listener(
      onPointerDown: (event) =>
          _velocity = VelocityTracker.withKind(event.kind),
      onPointerMove: (event) =>
          _velocity?.addPosition(event.timeStamp, event.position),
      onPointerUp: (_) => _release(_velocity?.getVelocity() ?? Velocity.zero),
      onPointerCancel: (_) => _release(Velocity.zero),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder(
            valueListenable: _pull,
            builder: (context, pull, child) {
              final progress = (pull.distance / 420).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(pull.dx * 0.9, pull.dy * 0.8),
                child: Transform.scale(
                  scale: 1 - 0.28 * progress,
                  child: ClipRRect(
                    clipBehavior: progress == 0 ? Clip.none : Clip.antiAlias,
                    borderRadius: BorderRadius.all(
                      Radius.lerp(
                        Corner.bleed,
                        Corner.sheet,
                        (progress * 4).clamp(0, 1),
                      )!,
                    ),
                    child: child,
                  ),
                ),
              );
            },
            child: widget.builder(context, _physics),
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: _edge,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onHorizontalDragUpdate: (details) {
                final dx = _pull.value.dx + details.delta.dx;
                _move(Offset(rtl ? dx.clamp(-900, 0) : dx.clamp(0, 900), 0));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PullPhysics extends ClampingScrollPhysics {
  const _PullPhysics(this.take, {super.parent});

  final double Function(ScrollMetrics position, double offset) take;

  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullPhysics(take, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      take(position, offset);

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;
}
