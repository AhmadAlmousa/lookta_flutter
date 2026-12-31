import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../catalog/domain/catalog_item.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import '../application/scrapbook_providers.dart';
import 'board_sheet.dart';

/// Finds one below another, each with the reader's own note.
class SliverNotedFinds extends StatelessWidget {
  /// Creates the list.
  const SliverNotedFinds(this.finds, {required this.placement, super.key});

  /// The finds, in reading order.
  final List<CatalogItem> finds;

  /// Surface a find is opened from.
  final String placement;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
    sliver: SliverConstrainedCrossAxis(
      maxExtent: 720,
      sliver: SliverList.separated(
        itemCount: finds.length,
        separatorBuilder: (_, _) => const Hairline(),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(top: Gap.md, bottom: Gap.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProductCard(
                product: finds[index],
                compact: true,
                placement: placement,
              ),
              _NoteLine(finds[index]),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NoteLine extends ConsumerWidget {
  const _NoteLine(this.find);

  final CatalogItem find;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final palette = context.palette;
    final note = ref.watch(
      scrapbookProvider.select((book) => book.asData?.value.notes[find.id]),
    );
    return Pressable(
      label: note == null ? l10n.noteAdd : l10n.noteEdit(note),
      onTap: () => unawaited(openBoardSheet(context, find)),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Gap.touch),
          child: Row(
            children: [
              LooktaIcon(LooktaGlyph.note, size: 18, color: palette.quiet),
              const SizedBox(width: Gap.xs),
              Expanded(
                child: Text(
                  note ?? l10n.noteAdd,
                  style: context.type.label.tint(
                    note == null ? palette.quiet : palette.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
