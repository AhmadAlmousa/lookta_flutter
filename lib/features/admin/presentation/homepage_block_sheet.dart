/// The palette that adds a block, and the sheet that sizes one.
///
/// Both are sheets rather than panels, on every platform. A side panel is the
/// better shape on a wide screen, and it arrives with the full properties
/// surface; what a phone needs first is the size control, because that is the
/// one thing a resize grip cannot give a thumb. See decision 36.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/homepage_editor_controller.dart';
import '../domain/homepage_layout_models.dart';
import 'homepage_editor_overlay.dart';

/// What the palette answers with.
class BlockChoice {
  /// Creates a choice.
  const BlockChoice({required this.source, required this.look});

  /// What the new block points at.
  final BlockSource source;

  /// How it draws.
  final BlockLook look;
}

/// Sources an administrator may add, in the order the palette lists them.
///
/// [BlockSource.unknown] is absent on purpose: it exists so a layout holding a
/// source this build has never heard of still opens, not so one can be made.
const _offeredSources = <BlockSource>[
  BlockSource.category,
  BlockSource.collection,
  BlockSource.campaign,
  BlockSource.product,
  BlockSource.curator,
  BlockSource.tag,
  BlockSource.query,
  BlockSource.static,
];

/// Asks what to add: a source first, then a look that source allows.
///
/// Source first because it is the question with a real answer — an
/// administrator knows they want the Ramadan campaign on the page long before
/// they know whether it should be a banner or a carousel. Offering the looks
/// first would mean offering combinations the database refuses.
Future<BlockChoice?> showBlockPalette(BuildContext context) {
  return showModalBottomSheet<BlockChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _PaletteSheet(),
  );
}

class _PaletteSheet extends StatefulWidget {
  const _PaletteSheet();

  @override
  State<_PaletteSheet> createState() => _PaletteSheetState();
}

class _PaletteSheetState extends State<_PaletteSheet> {
  BlockSource? _source;

  @override
  Widget build(BuildContext context) {
    final looks = _source == null
        ? const <BlockLook>[]
        : blockLooksBySource[_source] ?? const <BlockLook>[];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.blockAdd,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _Label(context.l10n.blockSourceLabel),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final source in _offeredSources)
                    ChoiceChip(
                      label: Text(sourceLabel(context, source)),
                      selected: _source == source,
                      onSelected: (_) => setState(() => _source = source),
                    ),
                ],
              ),
              if (_source != null) ...[
                const SizedBox(height: 20),
                _Label(context.l10n.blockLookLabel),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final look in looks)
                      ActionChip(
                        avatar: Icon(_lookIcon(look), size: 18),
                        label: Text(lookLabel(context, look)),
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(BlockChoice(source: _source!, look: look)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the sheet that sizes and hides one block.
///
/// The full properties surface — target picker, bilingual titles, scheduling,
/// style — arrives in the next phase. What is here is what arranging needs and
/// what a grip cannot give a thumb.
Future<void> showBlockSheet(
  BuildContext context,
  HomepageEditorController controller,
  String blockId,
) {
  controller.select(blockId);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _BlockSheet(controller: controller, id: blockId),
  ).whenComplete(() => controller.select(null));
}

class _BlockSheet extends StatelessWidget {
  const _BlockSheet({required this.controller, required this.id});

  final HomepageEditorController controller;
  final String id;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HomepageEditorState>(
      valueListenable: controller,
      builder: (context, state, _) {
        HomepageDraftBlock? block;
        for (final candidate in state.blocks) {
          if (candidate.id == id) block = candidate;
        }
        // Deleted from underneath the sheet, which a second window or an undo
        // can do. Closing is the honest answer; editing a block that is gone
        // would write it back.
        if (block == null) return const SizedBox.shrink();
        final looks = blockLooksBySource[block.source] ?? const <BlockLook>[];
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.blockSettings,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (!block.isComplete)
                        Chip(
                          avatar: Icon(
                            Icons.error_outline_rounded,
                            size: 16,
                            color: context.lookta.warning,
                          ),
                          label: Text(context.l10n.blockIncomplete),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _Label(context.l10n.blockLookLabel),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final look in looks)
                        ChoiceChip(
                          avatar: Icon(_lookIcon(look), size: 18),
                          label: Text(lookLabel(context, look)),
                          selected: block.look == look,
                          onSelected: (_) => controller.update(
                            id,
                            (current) => current.copyWith(look: look),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // The touch answer to the resize grip. Named fractions, not
                  // a slider: a layout is read as halves and thirds, and no
                  // precision is required to say which one is wanted.
                  _Label(context.l10n.blockWidth),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final span in blockWidthChoices)
                        ChoiceChip(
                          label: Text(_widthLabel(context, span)),
                          selected: block.columnSpan == span,
                          // A rail is full width at every size, so offering it
                          // a width would be offering a setting with no
                          // effect.
                          onSelected: block.look.isFullWidth
                              ? null
                              : (_) => controller.resizeWidth(id, span),
                        ),
                    ],
                  ),
                  if (block.look.isFullWidth) ...[
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.lookRail,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.lookta.mutedInk,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _Label(context.l10n.blockHeight),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final rows in blockHeightChoices)
                        ChoiceChip(
                          label: Text('$rows'),
                          selected: block.rowSpan == rows,
                          onSelected: (_) => controller.resizeHeight(id, rows),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.show),
                    value: block.isVisible,
                    onChanged: (value) => controller.update(
                      id,
                      (current) => current.copyWith(isVisible: value),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

String _widthLabel(BuildContext context, int span) => switch (span) {
  12 => context.l10n.blockWidthFull,
  6 => context.l10n.blockWidthHalf,
  4 => context.l10n.blockWidthThird,
  _ => context.l10n.blockWidthQuarter,
};

IconData _lookIcon(BlockLook look) => switch (look) {
  BlockLook.tile => Icons.crop_square_rounded,
  BlockLook.rail => Icons.view_carousel_outlined,
  BlockLook.grid => Icons.grid_view_rounded,
  BlockLook.banner => Icons.crop_16_9_rounded,
  BlockLook.spotlight => Icons.star_outline_rounded,
  BlockLook.carousel => Icons.animation_rounded,
  BlockLook.list => Icons.view_list_outlined,
  BlockLook.marquee => Icons.campaign_outlined,
};

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        letterSpacing: 1.1,
        fontWeight: FontWeight.w800,
        color: context.lookta.mutedInk,
      ),
    );
  }
}
