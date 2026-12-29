import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../discovery.dart';
import '../links.dart';
import '../model.dart';
import '../widgets/board_sheet.dart';
import '../widgets/find_layouts.dart';

/// A named set of finds: a collection, an interest or one of your boards.
class SetPage extends StatelessWidget {
  const SetPage._({this.collection, this.interest, this.board});

  /// A curated collection.
  const SetPage.collection(Collection collection)
    : this._(collection: collection);

  /// Everything on one interest.
  const SetPage.interest(Interest interest) : this._(interest: interest);

  /// One of the reader's own boards.
  const SetPage.board(Board board) : this._(board: board);

  /// The collection, if that is what this shows.
  final Collection? collection;

  /// The interest, if that is what this shows.
  final Interest? interest;

  /// The board, if that is what this shows.
  final Board? board;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final type = context.type;
    final ids = collection?.finds ?? board?.finds;
    final finds = ids == null
        ? searchFinds('', Filters(interests: {interest!}))
        : [for (final id in ids) findsById[id]!];
    final title = context.tr(
      collection?.title ?? board?.name ?? interest!.title,
    );
    final note = collection == null ? null : context.tr(collection!.note);
    final surface = 'set-${collection?.id ?? interest?.name ?? title}';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconAction(
                      glyph: LooktaGlyph.back,
                      label: context.say('رجوع', 'Back'),
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    if (board case final board?)
                      IconAction(
                        glyph: LooktaGlyph.remove,
                        label: context.say('احذف اللوحة', 'Delete board'),
                        onTap: () => _delete(context, board),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                Gap.margin(context),
                Gap.lg,
                Gap.margin(context),
                Gap.lg,
              ),
              sliver: SliverList.list(
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: type.cover),
                  ),
                  if (note != null) ...[
                    const SizedBox(height: Gap.sm),
                    Text(note, style: type.body.tint(context.palette.quiet)),
                  ],
                  if (interest case final interest?)
                    ToggleRow(
                      label: context.say('من اهتماماتي', 'One of my interests'),
                      note: context.say(
                        'تأثّر على «على ذوقك» و«فاجئني» بس',
                        'Only affects “For you” and Surprise Me',
                      ),
                      value: app.interests.contains(interest),
                      onChanged: (on) => app.update(
                        () => on
                            ? app.interests.add(interest)
                            : app.interests.remove(interest),
                      ),
                    ),
                ],
              ),
            ),
            if (finds.isEmpty)
              SliverToBoxAdapter(
                child: EmptyPage(
                  title: context.say('اللوحة فاضية', 'This board is empty'),
                  message: context.say(
                    'افتح أي لقطة واضغط على علامة اللوحات تحت.',
                    'Open any find and tap the boards icon at the bottom.',
                  ),
                ),
              )
            else if (board != null)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
                sliver: SliverList.separated(
                  itemCount: finds.length,
                  separatorBuilder: (_, _) => const Hairline(),
                  itemBuilder: (context, index) =>
                      SavedRow(finds[index], surface: surface),
                ),
              )
            else
              FindMasonry(finds: finds, surface: surface, block: 'all'),
            const SliverGap(Gap.section),
          ],
        ),
      ),
    );
  }

  void _delete(BuildContext context, Board board) {
    final app = context.appOnce;
    final at = app.boards.indexOf(board);
    app.update(() => app.boards.remove(board));
    showNotice(
      context,
      context.say(
        'انحذفت اللوحة. اللقطات باقية عندك',
        'Board deleted. Its finds are still saved',
      ),
      undoLabel: context.say('رجّعها', 'Undo'),
      onUndo: () => app.update(() => app.boards.insert(at, board)),
    );
    Navigator.of(context).pop();
  }
}

/// A saved find with the reader's own note.
class SavedRow extends StatelessWidget {
  /// Creates the row.
  const SavedRow(this.find, {required this.surface, super.key});

  /// The find.
  final Find find;

  /// The screen, for flights.
  final String surface;

  @override
  Widget build(BuildContext context) {
    final note = context.app.notes[find.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FindRow(summarize(context, find, surface: surface, block: 'row')),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 92),
          child: Pressable(
            label: note == null
                ? context.say('اكتب ملاحظة', 'Add a note')
                : context.say(
                    'ملاحظتك: $note. عدّلها',
                    'Your note: $note. Edit',
                  ),
            onTap: () => openBoardSheet(context, find),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Gap.touch),
                child: Row(
                  children: [
                    LooktaIcon(
                      LooktaGlyph.note,
                      size: 18,
                      color: context.palette.quiet,
                    ),
                    const SizedBox(width: Gap.xs),
                    Expanded(
                      child: Text(
                        note ?? context.say('اكتب ملاحظة', 'Add a note'),
                        style: context.type.label.tint(
                          note == null
                              ? context.palette.quiet
                              : context.palette.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
