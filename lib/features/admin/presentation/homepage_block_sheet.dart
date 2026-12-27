/// The palette that adds a block, and the sheet that sizes one.
///
/// Both are sheets rather than panels, on every platform. A side panel is the
/// better shape on a wide screen, and it arrives with the full properties
/// surface; what a phone needs first is the size control, because that is the
/// one thing a resize grip cannot give a thumb. See decision 36.
library;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/homepage_editor_controller.dart';
import '../data/admin_repository.dart';
import '../domain/homepage_layout_models.dart';
import 'homepage_editor_overlay.dart';
import 'homepage_style_controls.dart';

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
  String blockId, {
  AdminRepository? repository,
}) {
  controller.select(blockId);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    // Nearly full height: this sheet carries the whole properties surface, and
    // a half-height sheet would put the style controls behind a scroll nobody
    // knows is there.
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.92,
    ),
    builder: (context) => _BlockSheet(
      controller: controller,
      id: blockId,
      repository: repository,
    ),
  ).whenComplete(() => controller.select(null));
}

class _BlockSheet extends StatelessWidget {
  const _BlockSheet({
    required this.controller,
    required this.id,
    this.repository,
  });

  final HomepageEditorController controller;
  final String id;
  final AdminRepository? repository;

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
                            color: context.semantics.warning,
                          ),
                          label: Text(context.l10n.blockIncomplete),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // The target first: it is the question with a real answer,
                  // and the one thing standing between this block and a
                  // publish.
                  if (block.source.needsTarget) ...[
                    _TargetPicker(
                      controller: controller,
                      block: block,
                      repository: repository,
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (block.source == BlockSource.query) ...[
                    _Label(context.l10n.blockTargetLabel),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final key in queryKeys)
                          ChoiceChip(
                            label: Text(_queryLabel(context, key)),
                            selected: block.queryKey == key,
                            onSelected: (_) => controller.update(
                              id,
                              (current) => current.copyWith(queryKey: key),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  _TitleFields(controller: controller, block: block),
                  const SizedBox(height: 20),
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
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                  if (block.source.hasProducts &&
                      block.look != BlockLook.tile &&
                      block.look != BlockLook.banner) ...[
                    _Label(context.l10n.blockProductLimit),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final limit in const [4, 6, 8, 12, 16, 24])
                          ChoiceChip(
                            label: Text('$limit'),
                            selected: block.productLimit == limit,
                            onSelected: (_) => controller.update(
                              id,
                              (current) =>
                                  current.copyWith(productLimit: limit),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.show),
                    value: block.isVisible,
                    onChanged: (value) => controller.update(
                      id,
                      (current) => current.copyWith(isVisible: value),
                    ),
                  ),
                  _Schedule(controller: controller, block: block),
                  const Divider(height: 32),
                  _Label(context.l10n.blockStyleSection),
                  const SizedBox(height: 10),
                  BlockStyleControls(
                    style: block.style,
                    showsArtwork: block.look.drawsArtwork,
                    showsProducts: block.source.hasProducts,
                    onChanged: (style) => controller.update(
                      id,
                      (current) => current.copyWith(style: style),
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
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Picks the category, collection, campaign, product, curator or tag.
///
/// Loaded on demand rather than up front: six tables' worth of options is a
/// lot to fetch for an administrator who only came to change a width.
class _TargetPicker extends StatefulWidget {
  const _TargetPicker({
    required this.controller,
    required this.block,
    required this.repository,
  });

  final HomepageEditorController controller;
  final HomepageDraftBlock block;
  final AdminRepository? repository;

  @override
  State<_TargetPicker> createState() => _TargetPickerState();
}

class _TargetPickerState extends State<_TargetPicker> {
  Future<List<BlockTargetOption>>? _options;
  BlockSource? _loadedFor;

  @override
  Widget build(BuildContext context) {
    final repository = widget.repository;
    if (_loadedFor != widget.block.source) {
      _loadedFor = widget.block.source;
      _options = repository?.fetchBlockTargets(widget.block.source);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(context.l10n.blockTargetLabel),
        const SizedBox(height: 8),
        FutureBuilder<List<BlockTargetOption>>(
          future: _options,
          builder: (context, snapshot) {
            if (_options == null) {
              return Text(context.l10n.blockTargetEmpty);
            }
            if (!snapshot.hasData) {
              return const LinearProgressIndicator(minHeight: 2);
            }
            final options = snapshot.data!;
            if (options.isEmpty) {
              return Text(context.l10n.blockTargetEmpty);
            }
            return DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _selectedId(widget.block),
              decoration: InputDecoration(
                labelText: context.l10n.blockTargetChoose,
                helperText: widget.block.isComplete
                    ? null
                    : context.l10n.blockTargetNone,
              ),
              items: [
                for (final option in options)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(option.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => widget.controller.update(
                widget.block.id,
                (current) => _withTarget(current, value),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// The identifier currently held for whichever target this source uses.
String? _selectedId(HomepageDraftBlock block) => switch (block.source) {
  BlockSource.category => block.categoryId,
  BlockSource.collection => block.collectionId,
  BlockSource.campaign => block.campaignId,
  BlockSource.product => block.productId,
  BlockSource.curator => block.curatorId,
  BlockSource.tag => block.tagId,
  _ => null,
};

/// Sets the one target column this source uses, leaving the others null.
HomepageDraftBlock _withTarget(HomepageDraftBlock block, String? id) =>
    switch (block.source) {
      BlockSource.category => block.copyWith(categoryId: id),
      BlockSource.collection => block.copyWith(collectionId: id),
      BlockSource.campaign => block.copyWith(campaignId: id),
      BlockSource.product => block.copyWith(productId: id),
      BlockSource.curator => block.copyWith(curatorId: id),
      BlockSource.tag => block.copyWith(tagId: id),
      _ => block,
    };

/// Arabic and English titles, in that order.
///
/// Arabic first because it is the catalogue's primary language, and the field
/// an editor fills. English is the only other language this build authors.
class _TitleFields extends StatefulWidget {
  const _TitleFields({required this.controller, required this.block});

  final HomepageEditorController controller;
  final HomepageDraftBlock block;

  @override
  State<_TitleFields> createState() => _TitleFieldsState();
}

class _TitleFieldsState extends State<_TitleFields> {
  late final _arabic = TextEditingController(text: widget.block.title);
  late final _english = TextEditingController(text: widget.block.titleEnglish);

  @override
  void dispose() {
    _arabic.dispose();
    _english.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _arabic,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(labelText: context.l10n.blockTitleArabic),
          onChanged: (value) => widget.controller.update(
            widget.block.id,
            (current) => current.copyWith(title: value),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _english,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: context.l10n.blockTitleEnglish,
          ),
          onChanged: (value) => widget.controller.update(
            widget.block.id,
            (current) => current.copyWith(titleEnglish: value),
          ),
        ),
      ],
    );
  }
}

/// When a block starts and stops showing.
///
/// Per block rather than per layout, so a Ramadan banner can expire on its own
/// without anyone republishing the page around it.
class _Schedule extends StatelessWidget {
  const _Schedule({required this.controller, required this.block});

  final HomepageEditorController controller;
  final HomepageDraftBlock block;

  Future<void> _pick(BuildContext context, {required bool isStart}) async {
    final now = DateTime.now();
    final initial = (isStart ? block.startsAt : block.endsAt) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    controller.update(
      block.id,
      (current) => isStart
          ? current.copyWith(startsAt: picked)
          : current.copyWith(endsAt: picked),
    );
  }

  String _label(BuildContext context, DateTime? value) => value == null
      ? context.l10n.blockScheduleAlways
      : MaterialLocalizations.of(context).formatMediumDate(value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Label(context.l10n.blockSchedule),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pick(context, isStart: true),
                icon: const Icon(Icons.event_available_outlined, size: 16),
                label: Text(
                  '${context.l10n.blockScheduleFrom}: '
                  '${_label(context, block.startsAt)}',
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _pick(context, isStart: false),
                icon: const Icon(Icons.event_busy_outlined, size: 16),
                label: Text(
                  '${context.l10n.blockScheduleUntil}: '
                  '${_label(context, block.endsAt)}',
                ),
              ),
              if (block.startsAt != null || block.endsAt != null)
                TextButton(
                  onPressed: () => controller.update(
                    block.id,
                    (current) => current.copyWith(startsAt: null, endsAt: null),
                  ),
                  child: Text(context.l10n.blockScheduleAlways),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _queryLabel(BuildContext context, String key) => switch (key) {
  'newest' => context.l10n.queryNewest,
  'most_saved' => context.l10n.queryMostSaved,
  'biggest_discount' => context.l10n.queryBiggestDiscount,
  _ => context.l10n.queryTrending,
};

/// Past publishes, offered for copying back into the draft.
///
/// Restoring never publishes on its own. The point of keeping revisions is to
/// look at one again, and a restore that went straight to shoppers would make
/// the history the most dangerous control in the console.
Future<String?> showRevisionHistory(
  BuildContext context, {
  required AdminRepository? repository,
  required String? countryCode,
}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.revisionHistory,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<HomepageRevision>>(
              future: repository?.fetchHomepageRevisions(
                countryCode: countryCode,
              ),
              builder: (context, snapshot) {
                if (repository == null) {
                  return Text(context.l10n.revisionEmpty);
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator(minHeight: 2);
                }
                final revisions = snapshot.data!;
                if (revisions.isEmpty) {
                  return Text(context.l10n.revisionEmpty);
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final revision in revisions)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          revision.label.isEmpty
                              ? context.l10n.revisionPublishedAt(
                                  revision.publishedAt == null
                                      ? '—'
                                      : MaterialLocalizations.of(
                                          context,
                                        ).formatMediumDate(
                                          revision.publishedAt!,
                                        ),
                                )
                              : revision.label,
                        ),
                        subtitle: revision.publishedAt == null
                            ? null
                            : Text(
                                MaterialLocalizations.of(
                                  context,
                                ).formatMediumDate(revision.publishedAt!),
                              ),
                        trailing: TextButton(
                          onPressed: () =>
                              Navigator.of(context).pop(revision.id),
                          child: Text(context.l10n.revisionRestore),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
