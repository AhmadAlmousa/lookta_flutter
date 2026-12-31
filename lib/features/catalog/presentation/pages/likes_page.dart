import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lookta_state_widgets.dart';
import '../../../../shared/widgets/side_rail.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../scrapbook/application/scrapbook_providers.dart';
import '../../../scrapbook/domain/scrapbook.dart';
import '../../../scrapbook/presentation/board_sheet.dart';
import '../../../scrapbook/presentation/noted_find.dart';
import '../../application/catalog_providers.dart';
import '../../domain/catalog_item.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid.dart';

/// The reader's scrapbook: boards, a contact sheet of saves, and notes.
class LikesPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const LikesPage({super.key});

  @override
  ConsumerState<LikesPage> createState() => _LikesPageState();
}

class _LikesPageState extends ConsumerState<LikesPage> {
  bool _sheet = true;

  Future<void> _refresh() async {
    ref
      ..invalidate(savedCatalogProvider)
      ..invalidate(guestLikesProvider);
    await ref.read(savedCatalogProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final likes = ref.watch(guestLikesProvider);
    final catalog = ref.watch(savedCatalogProvider);
    final known = ref.watch(knownFindsProvider);
    final book = ref.watch(scrapbookProvider).asData?.value;
    final signedIn = ref.watch(authControllerProvider).asData?.value != null;
    final ids = likes.asData?.value ?? const <String>{};
    final finds = [for (final id in ids) ?known[id]];
    final failed = likes.hasError || catalog.hasError;
    final waiting =
        !failed && finds.isEmpty && (likes.isLoading || catalog.isLoading);
    final empty = likes.hasValue && ids.isEmpty;
    final missing = ids.length - finds.length;
    final count = l10n.findCount(ids.length);
    final margin = Gap.margin(context);
    Widget inset(Widget child) => SliverPadding(
      padding: EdgeInsets.fromLTRB(margin, 0, margin, Gap.lg),
      sliver: SliverToBoxAdapter(child: child),
    );
    return RefreshIndicator(
      edgeOffset: MediaQuery.paddingOf(context).top,
      onRefresh: _refresh,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          key: const PageStorageKey<String>('likes-scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _Title(
                note: empty
                    ? l10n.savedNone
                    : !likes.hasValue
                    ? null
                    : signedIn
                    ? l10n.savedOnAccount(count)
                    : l10n.savedOnPhone(count),
              ),
            ),
            if (failed)
              inset(
                LooktaInlineError(
                  message: l10n.likesLoadFailed,
                  contentRemainsAvailable: finds.isNotEmpty,
                  onRetry: () => unawaited(_refresh()),
                ),
              ),
            if (empty)
              SliverToBoxAdapter(
                child: EmptyPage(
                  title: l10n.savedStartTitle,
                  message: l10n.savedStartBody,
                  action: InkButton(
                    label: l10n.savedOpenHome,
                    onTap: () => context.go('/'),
                  ),
                ),
              ),
            if (book != null && (!empty || book.boards.isNotEmpty))
              SliverPadding(
                padding: const EdgeInsets.only(bottom: Gap.xl),
                sliver: SliverToBoxAdapter(
                  child: _Boards(boards: book.boards, known: known),
                ),
              ),
            if (waiting) inset(const ProductGridSkeleton()),
            if (finds.isNotEmpty) ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(margin, 0, margin, Gap.xxs),
                sliver: SliverToBoxAdapter(
                  child: TabChoice(
                    options: const [true, false],
                    value: _sheet,
                    labelOf: (sheet) =>
                        sheet ? l10n.savedPhotos : l10n.savedList,
                    onChanged: (sheet) => setState(() => _sheet = sheet),
                  ),
                ),
              ),
              if (_sheet)
                _ContactSheet(finds)
              else
                SliverNotedFinds(finds, placement: 'likes'),
            ],
            if (missing > 0 && !waiting && !failed && !catalog.isLoading)
              SliverPadding(
                padding: EdgeInsets.all(margin),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.savedMissing(missing),
                    style: context.type.label.tint(context.palette.quiet),
                  ),
                ),
              ),
            if (book != null && book.opened.isNotEmpty)
              _RecentlyOpened([for (final id in book.opened) ?known[id]]),
            const SliverToBoxAdapter(child: SizedBox(height: Gap.section)),
            const SliverBarGap(),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.note});

  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: Gap.margin(context),
      vertical: Gap.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(context.l10n.savedTitle, style: context.type.cover),
        ),
        const SizedBox(height: Gap.sm),
        Text(note ?? '', style: context.type.label.tint(context.palette.quiet)),
      ],
    ),
  );
}

class _Boards extends StatelessWidget {
  const _Boards({required this.boards, required this.known});

  final List<Board> boards;
  final Map<String, CatalogItem> known;

  @override
  Widget build(BuildContext context) => SideRail(
    itemWidth: 200,
    children: [
      for (final board in boards) _tile(context, board),
      Pressable(
        onTap: () => unawaited(openNewBoard(context)),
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
            Text(context.l10n.boardNew, style: context.type.title),
          ],
        ),
      ),
    ],
  );

  Widget _tile(BuildContext context, Board board) {
    final finds = [for (final id in board.finds) ?known[id]];
    return CollectionTile(
      title: board.name,
      count: board.finds.isEmpty
          ? context.l10n.boardEmpty
          : context.l10n.findCount(board.finds.length),
      spot: finds.firstOrNull?.spot,
      photos: [
        for (final find in finds.take(3)) find.photo(context.palette.band),
      ],
      onTap: () => context.push('/likes/board/${board.id}'),
    );
  }
}

/// Every save as a frame of film. Hold one to file it.
class _ContactSheet extends StatelessWidget {
  const _ContactSheet(this.finds);

  final List<CatalogItem> finds;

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
      return Pressable(
        key: ValueKey('saved-${find.id}'),
        label: find.title(Localizations.localeOf(context).languageCode),
        hint: context.l10n.savedHoldHint,
        onTap: () => context.push('/product/${find.slug}?placement=likes'),
        onLongPress: () => unawaited(openBoardSheet(context, find)),
        child: ExcludeSemantics(child: CatalogItemPhoto(find)),
      );
    },
  );
}

class _RecentlyOpened extends ConsumerWidget {
  const _RecentlyOpened(this.finds);

  final List<CatalogItem> finds;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliverPadding(
    padding: const EdgeInsets.only(top: Gap.xxl),
    sliver: SliverSection(
      toned: true,
      head: SectionHead(
        context.l10n.recentlyOpened,
        actionLabel: context.l10n.clear,
        onAction: () =>
            unawaited(ref.read(scrapbookProvider.notifier).clearOpened()),
        spot: SpotInk.teal,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SideRail(
            itemWidth: 148,
            children: [
              for (final find in finds)
                ProductCard(product: find, placement: 'recently_opened'),
            ],
          ),
        ),
      ],
    ),
  );
}
