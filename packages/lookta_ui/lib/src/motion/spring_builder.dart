import 'package:flutter/widgets.dart';

import '../tokens/motion.dart';

/// Rebuilds as [value] springs towards each new target.
///
/// A change that arrives mid-movement carries the current velocity on, so the
/// animation can be interrupted at any point without a visible seam.
class SpringBuilder extends StatefulWidget {
  /// Creates a spring-driven builder.
  const SpringBuilder({
    required this.value,
    required this.spring,
    required this.builder,
    this.child,
    super.key,
  });

  /// Where the spring is heading.
  final double value;

  /// How it gets there.
  final SpringDescription spring;

  /// Builds the subtree for the spring's current position.
  final ValueWidgetBuilder<double> builder;

  /// A subtree that does not depend on the position.
  final Widget? child;

  @override
  State<SpringBuilder> createState() => _SpringBuilderState();
}

class _SpringBuilderState extends State<SpringBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(SpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    if (context.reduceMotion) {
      _controller.value = widget.value;
    } else {
      springTo(_controller, widget.value, widget.spring);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child),
    child: widget.child,
  );
}
