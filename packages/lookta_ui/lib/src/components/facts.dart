import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';

/// Which of the four trust facts a figure belongs to.
///
/// They measure different things and come from different places, so they are
/// never blended, averaged or given one shared label.
enum FactKind {
  /// The marketplace's positive-feedback share.
  feedback,

  /// The marketplace's orders over 30 days.
  orders,

  /// The marketplace's shopper rating.
  marketplace,

  /// Lookta's own Curator rating.
  curator;

  Color _color(BuildContext context) => switch (this) {
    feedback => context.palette.feedback,
    orders => context.palette.orders,
    marketplace => context.palette.marketplace,
    curator => context.palette.curator,
  };
}

/// One trust fact: a figure, what it counts and who says so.
class FactLine extends StatelessWidget {
  /// Creates a fact.
  const FactLine({
    required this.kind,
    required this.figure,
    required this.label,
    required this.source,
    super.key,
  });

  /// Which fact this is.
  final FactKind kind;

  /// The number, already formatted.
  final String figure;

  /// What it counts.
  final String label;

  /// Whose number it is.
  final String source;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            figure,
            textDirection: TextDirection.ltr,
            style: type.headline.tabular.tint(kind._color(context)),
          ),
          Text(label, style: type.label),
          Text(source, style: type.caption.tint(context.palette.quiet)),
        ],
      ),
    );
  }
}

/// The four facts, two by two, or stacked for large text.
class FactGrid extends StatelessWidget {
  /// Creates the grid.
  const FactGrid(this.facts, {super.key});

  /// The facts to show. Leave out any that are unknown.
  final List<FactLine> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = context.largeText ? 1 : 2;
      final width =
          (constraints.maxWidth - Gap.lg * (columns - 1)) / columns - 0.01;
      return Wrap(
        spacing: Gap.lg,
        runSpacing: Gap.lg,
        children: [
          for (final fact in facts) SizedBox(width: width, child: fact),
        ],
      );
    },
  );
}

/// What a product is made of, as label and value pairs.
class AttributeTable extends StatelessWidget {
  /// Creates the table.
  const AttributeTable(this.rows, {super.key});

  /// Label and value, in order.
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final palette = context.palette;
    return Column(
      children: [
        for (final (label, value) in rows)
          MergeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: Gap.sm),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.hairline)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(label, style: type.label.tint(palette.quiet)),
                  ),
                  const SizedBox(width: Gap.md),
                  Expanded(flex: 3, child: Text(value, style: type.label)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
