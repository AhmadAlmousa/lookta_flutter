import 'dart:math' as math;

import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A row that scrolls sideways and lets the next item show.
///
/// It is as tall as its tallest item, so every item is built at once: use it
/// for a dozen, not for hundreds.
class SideRail extends StatelessWidget {
  /// Creates a rail of equal-width items.
  const SideRail({required this.children, this.itemWidth = 240, super.key});

  /// The items, in reading order.
  final List<Widget> children;

  /// How wide each is, at least: enlarged words get more room.
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    final width = context.largeText ? math.max(itemWidth, 240.0) : itemWidth;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.photo,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      ),
    );
  }
}
