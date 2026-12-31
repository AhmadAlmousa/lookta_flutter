import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import '../../catalog/presentation/widgets/product_grid.dart';
import '../application/scrapbook_providers.dart';
import '../domain/scrapbook.dart';
import 'board_sheet.dart';
import 'noted_find.dart';

/// One of the reader's own boards.
class BoardPage extends ConsumerWidget {
  /// Creates the page for the board called [id].
  const BoardPage({required this.id, super.key});

  /// Which board.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scrapbook = ref.watch(scrapbookProvider);
    final board = scrapbook.asData?.value.board(id);
    final known = ref.watch(knownFindsProvider);
    final margin = Gap.margin(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverVellumBar(child: _BoardBar(board)),
          if (board == null)
            SliverToBoxAdapter(
              child: scrapbook.isLoading
                  ? Padding(
                      padding: EdgeInsets.all(margin),
                      child: const ProductGridSkeleton(),
                    )
                  : EmptyPage(
                      title: l10n.boardGoneTitle,
                      message: l10n.boardGoneBody,
                    ),
            )
          else ...[
            SliverPadding(
              padding: EdgeInsets.all(margin),
              sliver: SliverToBoxAdapter(
                child: Semantics(
                  header: true,
                  child: Text(
                    board.name,
                    style: context.type.cover.tint(
                      context.palette.spot(
                        known[board.finds.firstOrNull]?.spot,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (board.finds.isEmpty)
              SliverToBoxAdapter(
                child: EmptyPage(
                  title: l10n.boardEmptyTitle,
                  message: l10n.boardEmptyBody,
                ),
              )
            else
              SliverNotedFinds([
                for (final id in board.finds) ?known[id],
              ], placement: 'board'),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: Gap.section)),
          const SliverBarGap(),
        ],
      ),
    );
  }
}

class _BoardBar extends ConsumerWidget {
  const _BoardBar(this.board);

  final Board? board;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    bottom: false,
    minimum: const EdgeInsets.symmetric(horizontal: Gap.xs),
    child: Row(
      children: [
        IconAction(
          glyph: LooktaGlyph.back,
          label: MaterialLocalizations.of(context).backButtonTooltip,
          onTap: () => _leave(context),
        ),
        const Spacer(),
        if (board case final board?) ...[
          IconAction(
            glyph: LooktaGlyph.note,
            label: context.l10n.boardRename,
            onTap: () => unawaited(openRenameBoard(context, board)),
          ),
          IconAction(
            glyph: LooktaGlyph.remove,
            label: context.l10n.boardDelete,
            onTap: () => _delete(context, ref, board),
          ),
        ],
      ],
    ),
  );

  void _leave(BuildContext context) =>
      context.canPop() ? context.pop() : context.go('/likes');

  void _delete(BuildContext context, WidgetRef ref, Board board) {
    final scrapbook = ref.read(scrapbookProvider.notifier);
    unawaited(scrapbook.deleteBoard(board));
    showNotice(
      context,
      context.l10n.boardDeleted,
      undoLabel: context.l10n.undoAction,
      onUndo: () => unawaited(scrapbook.restoreBoard(board)),
    );
    _leave(context);
  }
}
