import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/paper_field.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_item.dart';
import '../application/scrapbook_providers.dart';
import '../domain/scrapbook.dart';

/// Puts a find on boards and keeps a private note with it.
Future<void> openBoardSheet(BuildContext context, CatalogItem find) =>
    showPaperSheet<void>(
      context,
      title: find.title(Localizations.localeOf(context).languageCode),
      builder: (context) => _BoardChoices(find),
    );

/// Asks for a name and makes a board, with [first] on it.
Future<void> openNewBoard(BuildContext context, {CatalogItem? first}) =>
    showPaperSheet<void>(
      context,
      title: context.l10n.boardNew,
      builder: (context) => _BoardName(first: first),
    );

/// Asks for another name for [board].
Future<void> openRenameBoard(BuildContext context, Board board) =>
    showPaperSheet<void>(
      context,
      title: context.l10n.boardRename,
      builder: (context) => _BoardName(board: board),
    );

/// Waits for a change, and says so if it could not be stored.
Future<void> _orSay(BuildContext context, Future<void> change) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.boardSaveFailed;
  try {
    await change;
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

/// Filing a find also saves it, so it can be found again without its board.
Future<void> _save(WidgetRef ref, CatalogItem find) async {
  final likes = ref.read(guestLikesProvider.notifier);
  final saved = await ref.read(guestLikesProvider.future);
  if (!saved.contains(find.id)) await likes.toggle(find.id);
}

class _BoardChoices extends ConsumerStatefulWidget {
  const _BoardChoices(this.find);

  final CatalogItem find;

  @override
  ConsumerState<_BoardChoices> createState() => _BoardChoicesState();
}

class _BoardChoicesState extends ConsumerState<_BoardChoices> {
  late final _note = TextEditingController(
    text: ref.read(scrapbookProvider).asData?.value.notes[widget.find.id],
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _toggle(Board board, bool on) async {
    await ref
        .read(scrapbookProvider.notifier)
        .setOnBoard(board, widget.find, on: on);
    if (on && mounted) await _save(ref, widget.find);
  }

  void _done() {
    final text = _note.text.trim();
    final before =
        ref.read(scrapbookProvider).asData?.value.notes[widget.find.id] ?? '';
    if (text != before) {
      final change = ref
          .read(scrapbookProvider.notifier)
          .setNote(widget.find, text);
      unawaited(_orSay(context, change));
      if (text.isNotEmpty) unawaited(_orSay(context, _save(ref, widget.find)));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final boards =
        ref.watch(scrapbookProvider).asData?.value.boards ?? const <Board>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final board in boards) ...[
          ToggleRow(
            label: board.name,
            value: board.finds.contains(widget.find.id),
            onChanged: (on) => unawaited(_orSay(context, _toggle(board, on))),
          ),
          const Hairline(),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextAction(
            label: context.l10n.boardNew,
            onTap: () {
              final navigator = Navigator.of(context)..pop();
              unawaited(openNewBoard(navigator.context, first: widget.find));
            },
          ),
        ),
        const SizedBox(height: Gap.sm),
        PaperField(
          key: const ValueKey('find-note'),
          controller: _note,
          label: context.l10n.notePrivate,
          maxLength: 500,
        ),
        const SizedBox(height: Gap.xs),
        Text(
          context.l10n.boardsOnPhone,
          style: context.type.caption.tint(context.palette.quiet),
        ),
        const SizedBox(height: Gap.md),
        InkButton(label: context.l10n.doneAction, onTap: _done),
      ],
    );
  }
}

class _BoardName extends ConsumerStatefulWidget {
  const _BoardName({this.first, this.board});

  final CatalogItem? first;
  final Board? board;

  @override
  ConsumerState<_BoardName> createState() => _BoardNameState();
}

class _BoardNameState extends ConsumerState<_BoardName> {
  late final _name = TextEditingController(text: widget.board?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final scrapbook = ref.read(scrapbookProvider.notifier);
    final first = widget.first;
    final change = switch (widget.board) {
      final board? => scrapbook.renameBoard(board, name),
      null => scrapbook.createBoard(name, first: first),
    };
    unawaited(_orSay(context, change));
    if (first != null) unawaited(_orSay(context, _save(ref, first)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PaperField(
        key: const ValueKey('board-name'),
        controller: _name,
        autofocus: true,
        label: context.l10n.boardName,
        maxLength: 60,
        onSubmitted: (_) => _submit(),
      ),
      const SizedBox(height: Gap.md),
      ValueListenableBuilder(
        valueListenable: _name,
        builder: (context, value, _) => InkButton(
          label: widget.board == null
              ? context.l10n.boardCreate
              : context.l10n.doneAction,
          onTap: value.text.trim().isEmpty ? null : _submit,
        ),
      ),
    ],
  );
}
