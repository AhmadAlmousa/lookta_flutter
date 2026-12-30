import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../content/finds.dart';
import '../links.dart';
import '../model.dart';
import '../widgets/board_sheet.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/find_layouts.dart';
import 'set_page.dart';

const _surface = 'saved';

/// The reader's scrapbook: boards, a contact sheet of saves, and notes.
class SavedScreen extends StatefulWidget {
  /// Creates the screen.
  const SavedScreen({required this.scroll, required this.onGo, super.key});

  /// Shared with the shell, which can return it to the top.
  final ScrollController scroll;

  /// Moves to another place in the shell.
  final ValueChanged<int> onGo;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  bool _sheet = true;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final type = context.type;
    final finds = app.savedFinds;
    final margin = Gap.margin(context);
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        controller: widget.scroll,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(margin, Gap.lg, margin, Gap.lg),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      context.say('لقطاتي', 'My finds'),
                      style: type.cover,
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                  Text(
                    finds.isEmpty
                        ? context.say('ما حفظت شيء للحين', 'Nothing saved yet')
                        : context.say(
                            '${findCount(context, finds.length)} على هالجوال',
                            '${findCount(context, finds.length)} on this phone',
                          ),
                    style: type.label.tint(context.palette.quiet),
                  ),
                ],
              ),
            ),
          ),
          if (finds.isEmpty)
            SliverToBoxAdapter(
              child: EmptyPage(
                title: context.say('ابدأ بلقطة وحدة', 'Start with one'),
                message: context.say(
                  'اضغط على الإطار جنب أي شيء يعجبك، وبتلقاه هنا حتى بدون نت.',
                  'Tap the frame beside anything you like. It stays here, even '
                      'offline.',
                ),
                action: InkButton(
                  label: context.say('افتح العدد', 'Open the issue'),
                  onTap: () => widget.onGo(0),
                ),
              ),
            )
          else ...[
            SliverToBoxAdapter(child: _Boards(boards: app.boards)),
            const SliverGap(Gap.xl),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: TabChoice(
                  options: const [true, false],
                  value: _sheet,
                  labelOf: (sheet) => sheet
                      ? context.say('صور', 'Photos')
                      : context.say('قائمة وملاحظات', 'List and notes'),
                  onChanged: (sheet) => setState(() => _sheet = sheet),
                ),
              ),
            ),
            if (_sheet) ...[
              const SliverGap(Gap.xxs),
              _ContactSheet(finds),
            ] else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: SliverList.separated(
                  itemCount: finds.length,
                  separatorBuilder: (_, _) => const Hairline(),
                  itemBuilder: (context, index) =>
                      SavedRow(finds[index], surface: _surface),
                ),
              ),
          ],
          if (app.recent.isNotEmpty) ...[
            const SliverGap(Gap.xxl),
            SliverSection(
              toned: true,
              head: SectionHead(
                context.say('شفتها قبل شوي', 'Recently opened'),
                actionLabel: context.say('امسح', 'Clear'),
                onAction: () => app.update(app.recent.clear),
                spot: SpotInk.teal,
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Rail(
                    itemWidth: 136,
                    itemCount: app.recent.length,
                    itemBuilder: (context, index) => FindCard(
                      summarize(
                        context,
                        findsById[app.recent[index]]!,
                        surface: _surface,
                        block: 'recent',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else
            const SliverGap(Gap.section),
          const SliverBarGap(),
        ],
      ),
    );
  }
}

class _Boards extends StatelessWidget {
  const _Boards({required this.boards});

  final List<Board> boards;

  @override
  Widget build(BuildContext context) => Rail(
    itemWidth: 200,
    itemCount: boards.length + 1,
    itemBuilder: (context, index) {
      if (index == boards.length) {
        return Pressable(
          onTap: () => openNewBoard(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 6 / 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: context.palette.edge),
                    borderRadius: const BorderRadius.all(Corner.photo),
                  ),
                  child: const Center(child: LooktaIcon(LooktaGlyph.add)),
                ),
              ),
              const SizedBox(height: Gap.sm),
              Text(
                context.say('لوحة جديدة', 'New board'),
                style: context.type.title,
              ),
            ],
          ),
        );
      }
      final board = boards[index];
      return CollectionTile(
        title: context.tr(board.name),
        count: board.finds.isEmpty
            ? context.say('فاضية', 'Empty')
            : findCount(context, board.finds.length),
        spot: board.finds.isEmpty ? null : findsById[board.finds.first]!.spot,
        photos: [for (final id in board.finds.take(3)) findsById[id]!.photo],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (context) => SetPage.board(board)),
        ),
      );
    },
  );
}

/// Every save as a frame of film. Hold one to file it.
class _ContactSheet extends StatelessWidget {
  const _ContactSheet(this.finds);

  final List<Find> finds;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: context.largeText ? 260 : 150,
      mainAxisSpacing: Gap.xxs,
      crossAxisSpacing: Gap.xxs,
      childAspectRatio: 4 / 5,
    ),
    itemCount: finds.length,
    itemBuilder: (context, index) {
      final find = finds[index];
      final tag = findTag(_surface, 'sheet', find.id);
      return Pressable(
        label: context.tr(find.title),
        hint: context.say(
          'اضغط مطوّلًا عشان تحطّها في لوحة',
          'Hold to add to a board',
        ),
        onTap: () => openFind(context, find, tag: tag),
        onLongPress: () => openBoardSheet(context, find),
        child: FindFlight(tag: tag, child: FindImage(find.photo)),
      );
    },
  );
}
