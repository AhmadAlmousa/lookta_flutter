import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../links.dart';
import '../model.dart';

/// Two finds side by side, the second set lower, like a spread.
class FindPair extends StatelessWidget {
  /// Creates a pair. A single find runs the full width instead.
  const FindPair({
    required this.finds,
    required this.surface,
    required this.block,
    super.key,
  });

  /// One or two finds.
  final List<Find> finds;

  /// The screen, for flights.
  final String surface;

  /// The part of the screen, for flights.
  final String block;

  @override
  Widget build(BuildContext context) {
    FindCard card(Find find, {double? ratio, bool line = false}) => FindCard(
      summarize(context, find, surface: surface, block: block),
      aspectRatio: ratio ?? find.aspectRatio,
      showLine: line,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
      child: finds.length == 1 || context.largeText
          ? Column(
              children: [
                for (final find in finds)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: card(find, ratio: 1, line: true),
                  ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: card(finds[0], ratio: 3 / 4)),
                const SizedBox(width: Gap.md),
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.only(top: Gap.section),
                    child: card(finds[1], ratio: 4 / 5),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Finds in columns of uneven height, built only as they scroll into view.
class FindMasonry extends StatelessWidget {
  /// Creates the grid as a sliver.
  const FindMasonry({
    required this.finds,
    required this.surface,
    required this.block,
    super.key,
  });

  /// The finds, in reading order.
  final List<Find> finds;

  /// The screen, for flights.
  final String surface;

  /// The part of the screen, for flights.
  final String block;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.widthOf(context);
    final count = context.largeText
        ? 1
        : width >= 1000
        ? 4
        : width >= 640
        ? 3
        : 2;
    final columns = List.generate(count, (_) => <Find>[]);
    final heights = List.filled(count, 0.0);
    for (final find in finds) {
      var shortest = 0;
      for (var column = 1; column < count; column++) {
        if (heights[column] < heights[shortest] - 0.01) shortest = column;
      }
      columns[shortest].add(find);
      heights[shortest] += 1 / find.aspectRatio + 0.42;
    }
    final margin = Gap.margin(context);
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: margin - Gap.photo / 2),
      sliver: SliverCrossAxisGroup(
        slivers: [
          for (final column in columns)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.photo / 2),
              sliver: SliverList.builder(
                itemCount: column.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: FindCard(
                    summarize(
                      context,
                      column[index],
                      surface: surface,
                      block: block,
                    ),
                    aspectRatio: column[index].aspectRatio,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A row that scrolls sideways and lets the next item show.
class Rail extends StatelessWidget {
  /// Creates a rail of equal-width items.
  const Rail({
    required this.itemCount,
    required this.itemBuilder,
    this.itemWidth = 240,
    super.key,
  });

  /// How many items there are.
  final int itemCount;

  /// Builds one.
  final IndexedWidgetBuilder itemBuilder;

  /// How wide each is.
  final double itemWidth;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < itemCount; index++)
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: index == itemCount - 1 ? 0 : Gap.photo,
            ),
            child: SizedBox(
              width: itemWidth,
              child: itemBuilder(context, index),
            ),
          ),
      ],
    ),
  );
}

/// Vertical space in a scroll view.
class SliverGap extends StatelessWidget {
  /// Creates space of [height].
  const SliverGap(this.height, {super.key});

  /// How much.
  final double height;

  @override
  Widget build(BuildContext context) =>
      SliverToBoxAdapter(child: SizedBox(height: height));
}
