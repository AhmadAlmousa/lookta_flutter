import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../model.dart';

/// Puts a find on boards and keeps a private note with it.
Future<void> openBoardSheet(BuildContext context, Find find) =>
    showPaperSheet<void>(
      context,
      title: context.tr(find.title),
      builder: (context) => _BoardChoices(find),
    );

/// Asks for a name and makes a board.
Future<void> openNewBoard(BuildContext context, {Find? first}) =>
    showPaperSheet<void>(
      context,
      title: context.say('لوحة جديدة', 'New board'),
      builder: (context) => _NewBoard(first: first),
    );

class _BoardChoices extends StatefulWidget {
  const _BoardChoices(this.find);

  final Find find;

  @override
  State<_BoardChoices> createState() => _BoardChoicesState();
}

class _BoardChoicesState extends State<_BoardChoices> {
  late final _note = TextEditingController(
    text: context.appOnce.notes[widget.find.id],
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggle(Board board, bool on) => context.appOnce.update(() {
    final app = context.appOnce;
    final id = widget.find.id;
    board.finds.remove(id);
    if (!on) return;
    board.finds.insert(0, id);
    if (!app.saved.contains(id)) {
      app.saved.insert(0, id);
      app.catches++;
    }
  });

  void _done() {
    final app = context.appOnce;
    final text = _note.text.trim();
    app.update(() {
      if (text.isEmpty) {
        app.notes.remove(widget.find.id);
      } else {
        app.notes[widget.find.id] = text;
        if (!app.saved.contains(widget.find.id)) {
          app.saved.insert(0, widget.find.id);
          app.catches++;
        }
      }
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final board in context.app.boards) ...[
        ToggleRow(
          label: context.tr(board.name),
          value: board.finds.contains(widget.find.id),
          onChanged: (on) => _toggle(board, on),
        ),
        const Hairline(),
      ],
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextAction(
          label: context.say('لوحة جديدة', 'New board'),
          onTap: () {
            Navigator.of(context).pop();
            openNewBoard(context, first: widget.find);
          },
        ),
      ),
      const SizedBox(height: Gap.sm),
      PaperField(
        controller: _note,
        label: context.say('ملاحظة لك وحدك', 'A note only you can see'),
      ),
      const SizedBox(height: Gap.md),
      InkButton(label: context.say('تم', 'Done'), onTap: _done),
    ],
  );
}

class _NewBoard extends StatefulWidget {
  const _NewBoard({this.first});

  final Find? first;

  @override
  State<_NewBoard> createState() => _NewBoardState();
}

class _NewBoardState extends State<_NewBoard> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final app = context.appOnce;
    final first = widget.first?.id;
    app.update(() {
      app.boards.insert(0, Board((ar: name, en: name), [?first]));
      if (first != null && !app.saved.contains(first)) {
        app.saved.insert(0, first);
        app.catches++;
      }
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PaperField(
        controller: _name,
        autofocus: true,
        label: context.say('اسم اللوحة', 'Board name'),
        onSubmitted: (_) => _create(),
      ),
      const SizedBox(height: Gap.md),
      ValueListenableBuilder(
        valueListenable: _name,
        builder: (context, value, _) => InkButton(
          label: context.say('أنشئها', 'Create'),
          onTap: value.text.trim().isEmpty ? null : _create,
        ),
      ),
    ],
  );
}

/// A labelled text box.
class PaperField extends StatelessWidget {
  /// Creates a text box.
  const PaperField({
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.onSubmitted,
    super.key,
  });

  /// Holds the text.
  final TextEditingController controller;

  /// What to write.
  final String label;

  /// Whether to open the keyboard at once.
  final bool autofocus;

  /// Called when the reader finishes.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    onSubmitted: onSubmitted,
    style: context.type.body,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: label,
      labelStyle: context.type.label.tint(context.palette.quiet),
      contentPadding: const EdgeInsets.all(Gap.md),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Corner.control),
        borderSide: BorderSide(color: context.palette.edge),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Corner.control),
        borderSide: BorderSide(color: context.palette.ink, width: 2),
      ),
    ),
  );
}
