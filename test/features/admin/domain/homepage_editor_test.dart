import 'dart:convert';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/application/homepage_editor_controller.dart';
import 'package:lookta/features/admin/domain/homepage_layout_models.dart';
import 'package:lookta/features/catalog/domain/homepage_grid.dart';

HomepageEditorController _controller() {
  var counter = 0;
  return HomepageEditorController(
    repository: null,
    newId: () => 'block-${counter++}',
  );
}

void main() {
  group('the compatibility matrix', () {
    test('the Dart copy matches the database, pair for pair', () {
      // Two copies of one rule, held together by a third file. The authority
      // is `private.homepage_presentation_allowed`, which backs a check
      // constraint; this contract was generated from it, and the palette is
      // built from the Dart map. Without this the first symptom of a drift
      // would be an administrator picking a look the database then refuses.
      final contract =
          jsonDecode(
                File('contracts/homepage_block_matrix.json').readAsStringSync(),
              )
              as Map<String, Object?>;
      final sources = contract['sources']! as Map<String, Object?>;

      for (final entry in sources.entries) {
        final source = BlockSource.fromName(entry.key);
        check(
          because: entry.key,
          source,
        ).not((it) => it.equals(BlockSource.unknown));
        final expected = (entry.value! as List<Object?>).cast<String>().toList()
          ..sort();
        final actual =
            (blockLooksBySource[source] ?? const <BlockLook>[])
                .map((look) => look.name)
                .toList()
              ..sort();
        check(because: entry.key, actual).deepEquals(expected);
      }

      // Nothing offered in Dart that the contract has never heard of.
      for (final source in BlockSource.values) {
        if (source == BlockSource.unknown) continue;
        check(
          because: 'the contract knows ${source.name}',
          sources.containsKey(source.name),
        ).isTrue();
      }
    });

    test('every offered pair is one the database would accept', () {
      // The authority is `private.homepage_presentation_allowed`, which backs
      // a check constraint. This map is the second copy, kept so the palette
      // can be built without a round trip. The two are held together here by
      // restating the database's rules as properties rather than as a list.
      for (final entry in blockLooksBySource.entries) {
        final source = entry.key;
        final looks = entry.value;

        if (source == BlockSource.unknown) {
          check(looks).isEmpty();
          continue;
        }
        check(because: '${source.name} offers something', looks).isNotEmpty();
        check(
          because: '${source.name} offers no duplicates',
          looks.toSet().length,
        ).equals(looks.length);

        // A single product cannot be a rail or a grid of itself.
        if (source == BlockSource.product) {
          check(looks).not((it) => it.contains(BlockLook.rail));
          check(looks).not((it) => it.contains(BlockLook.grid));
        }
        // A query has no artwork of its own, so no tile and no banner.
        if (source == BlockSource.query) {
          check(looks).not((it) => it.contains(BlockLook.tile));
          check(looks).not((it) => it.contains(BlockLook.banner));
        }
        // Only a source that shows one thing large may be a spotlight.
        if (looks.contains(BlockLook.spotlight)) {
          check(source).equals(BlockSource.product);
        }
      }
    });

    test('every source the palette can produce has at least one look', () {
      for (final source in BlockSource.values) {
        if (source == BlockSource.unknown) continue;
        check(
          because: source.name,
          blockLooksBySource[source] ?? const <BlockLook>[],
        ).isNotEmpty();
      }
    });
  });

  group('a draft block', () {
    test('knows when it does not yet name what it points at', () {
      const block = HomepageDraftBlock(
        id: 'a',
        source: BlockSource.category,
        look: BlockLook.tile,
      );
      check(block.isComplete).isFalse();
      check(block.copyWith(categoryId: 'c1').isComplete).isTrue();
    });

    test('changing source clears the target the old one used', () {
      // A row carrying two targets is refused by `homepage_blocks_one_target`,
      // and that refusal would name a constraint rather than the tap that
      // caused it.
      const block = HomepageDraftBlock(
        id: 'a',
        source: BlockSource.category,
        look: BlockLook.tile,
        categoryId: 'c1',
      );
      final next = block.withSource(BlockSource.query);
      check(next.categoryId).isNull();
      check(next.source).equals(BlockSource.query);
      // `tile` is not a look a query allows, so it moves to one that is.
      check(next.look).equals(BlockLook.rail);
      check(
        blockLooksBySource[BlockSource.query]!.contains(next.look),
      ).isTrue();
    });

    test('changing source keeps a look the new source also allows', () {
      const block = HomepageDraftBlock(
        id: 'a',
        source: BlockSource.category,
        look: BlockLook.grid,
        categoryId: 'c1',
      );
      check(block.withSource(BlockSource.tag).look).equals(BlockLook.grid);
    });

    test('serializes without a sort order and without absent targets', () {
      const block = HomepageDraftBlock(
        id: 'a',
        source: BlockSource.query,
        look: BlockLook.rail,
        queryKey: 'trending',
        title: 'رائج',
        titleEnglish: 'Trending',
      );
      final json = block.toJson();
      // Position is the array's own order, so a client cannot send a list
      // whose order and numbering disagree.
      check(json).not((it) => it.containsKey('sort_order'));
      check(json).not((it) => it.containsKey('category_id'));
      check(json['query_key']).equals('trending');
      check(json['default_title']).equals('رائج');
      final english =
          (json['translations']! as Map<String, Object?>)['en']!
              as Map<String, Object?>;
      check(english).deepEquals(<String, Object?>{'title': 'Trending'});
    });

    test('an empty English title writes no translation row at all', () {
      const block = HomepageDraftBlock(
        id: 'a',
        source: BlockSource.query,
        look: BlockLook.rail,
        queryKey: 'trending',
        titleEnglish: '   ',
      );
      check(block.toJson()).not((it) => it.containsKey('translations'));
    });
  });

  group('resizing', () {
    test('a width snaps to an offered fraction', () {
      check(nearestWidth(12)).equals(12);
      check(nearestWidth(7)).equals(6);
      check(nearestWidth(4)).equals(4);
      check(nearestWidth(1)).equals(3);
    });

    test('a width exactly between two stops takes the wider one', () {
      // Five is equally far from four and six. Committing to the direction of
      // the drag is the behaviour; the iteration order of the choices must
      // not be what decides it.
      check(nearestWidth(5)).equals(6);
      check(nearestWidth(9)).equals(12);
    });

    test('stepping wider and narrower walks the same set', () {
      check(adjacentWidth(3, wider: true)).equals(4);
      check(adjacentWidth(4, wider: true)).equals(6);
      check(adjacentWidth(6, wider: true)).equals(12);
      check(adjacentWidth(12, wider: true)).equals(12);
      check(adjacentWidth(12, wider: false)).equals(6);
      check(adjacentWidth(3, wider: false)).equals(3);
    });

    test('a block reports the width it renders at, not the one authored', () {
      const block = HomepageDraftBlock(
        id: 'a',
        source: BlockSource.category,
        look: BlockLook.tile,
        columnSpan: 6,
      );
      check(block.spanAt(HomeGridBreakpoint.desktop)).equals(6);
      check(block.spanAt(HomeGridBreakpoint.tablet)).equals(4);
      check(block.spanAt(HomeGridBreakpoint.phone)).equals(2);

      // A rail ignores its authored span at every width.
      const rail = HomepageDraftBlock(
        id: 'b',
        source: BlockSource.query,
        look: BlockLook.rail,
        columnSpan: 3,
      );
      check(rail.spanAt(HomeGridBreakpoint.desktop)).equals(12);
      check(rail.spanAt(HomeGridBreakpoint.phone)).equals(4);
    });
  });

  group('reordering', () {
    test('a move is remove-then-insert, matching onReorderItem', () {
      final blocks = [
        for (final id in ['a', 'b', 'c'])
          HomepageDraftBlock(
            id: id,
            source: BlockSource.query,
            look: BlockLook.rail,
            queryKey: 'trending',
          ),
      ];
      check(
        reorderedBlocks(blocks, 0, 1).map((b) => b.id).toList(),
      ).deepEquals(['b', 'a', 'c']);
      check(
        reorderedBlocks(blocks, 2, 0).map((b) => b.id).toList(),
      ).deepEquals(['c', 'a', 'b']);
    });

    test('an out-of-range move changes nothing rather than throwing', () {
      final blocks = [
        const HomepageDraftBlock(
          id: 'a',
          source: BlockSource.query,
          look: BlockLook.rail,
          queryKey: 'trending',
        ),
      ];
      check(identical(reorderedBlocks(blocks, 0, 5), blocks)).isTrue();
      check(identical(reorderedBlocks(blocks, -1, 0), blocks)).isTrue();
    });

    test('a drop after the dragged block accounts for its own removal', () {
      // Dropping onto a gap *after* the dragged block shifts everything
      // between them back by one, so the gap index is not the landing index.
      check(dropIndexFor(dragged: 0, target: 2)).equals(1);
      check(dropIndexFor(dragged: 2, target: 0)).equals(0);
      check(dropIndexFor(dragged: 1, target: 1)).equals(1);
      check(dropIndexFor(dragged: 0, target: 0)).equals(0);
    });
  });

  group('the editor controller', () {
    test('every edit is undoable, and undo restores exactly', () {
      final controller = _controller();
      controller.insert(source: BlockSource.query, look: BlockLook.rail);
      controller.insert(source: BlockSource.category, look: BlockLook.tile);
      check(controller.value.blocks).length.equals(2);

      controller.reorder(0, 1);
      check(
        controller.value.blocks.map((b) => b.source).toList(),
      ).deepEquals([BlockSource.category, BlockSource.query]);

      controller.undo();
      check(
        controller.value.blocks.map((b) => b.source).toList(),
      ).deepEquals([BlockSource.query, BlockSource.category]);

      controller.redo();
      check(
        controller.value.blocks.map((b) => b.source).toList(),
      ).deepEquals([BlockSource.category, BlockSource.query]);

      controller.undo();
      controller.undo();
      controller.undo();
      check(controller.value.blocks).isEmpty();
      check(controller.value.canUndo).isFalse();
    });

    test('a fresh edit discards the redo branch', () {
      final controller = _controller();
      controller.insert(source: BlockSource.query, look: BlockLook.rail);
      controller.undo();
      check(controller.value.canRedo).isTrue();
      controller.insert(source: BlockSource.category, look: BlockLook.tile);
      check(controller.value.canRedo).isFalse();
    });

    test('an edit and its undo leave the editor genuinely clean', () {
      // Dirtiness is compared by content rather than tracked as a flag, so a
      // round trip does not leave the editor claiming unsaved work it does
      // not have.
      final controller = _controller();
      check(controller.value.isDirty).isFalse();
      controller.insert(source: BlockSource.query, look: BlockLook.rail);
      check(controller.value.isDirty).isTrue();
      controller.undo();
      check(controller.value.isDirty).isFalse();
    });

    test('an incomplete block blocks publishing but never saving', () {
      final controller = _controller();
      controller.insert(source: BlockSource.category, look: BlockLook.tile);
      check(controller.value.incompleteBlocks).length.equals(1);
      check(controller.value.canPublish).isFalse();

      controller.update(
        controller.value.blocks.first.id,
        (block) => block.copyWith(categoryId: 'c1'),
      );
      check(controller.value.canPublish).isTrue();
    });

    test('a new block starts full width and tall enough to see', () {
      final controller = _controller();
      final rail = controller.insert(
        source: BlockSource.query,
        look: BlockLook.rail,
      );
      check(rail.columnSpan).equals(12);
      final banner = controller.insert(
        source: BlockSource.category,
        look: BlockLook.banner,
      );
      check(banner.rowSpan).equals(3);
    });

    test('resizing snaps and clamps rather than trusting the caller', () {
      final controller = _controller();
      final block = controller.insert(
        source: BlockSource.category,
        look: BlockLook.tile,
      );
      controller.resizeWidth(block.id, 7);
      check(controller.value.blocks.single.columnSpan).equals(6);
      controller.resizeWidth(block.id, 99);
      check(controller.value.blocks.single.columnSpan).equals(12);
      controller.resizeHeight(block.id, 99);
      check(controller.value.blocks.single.rowSpan).equals(6);
    });

    test('an update that changes nothing does not grow the undo stack', () {
      final controller = _controller();
      final block = controller.insert(
        source: BlockSource.query,
        look: BlockLook.rail,
      );
      final depth = controller.value.past.length;
      controller.update(block.id, (current) => current);
      check(controller.value.past).length.equals(depth);
    });

    test('removing a block closes its open sheet', () {
      final controller = _controller();
      final block = controller.insert(
        source: BlockSource.query,
        look: BlockLook.rail,
      );
      controller.select(block.id);
      check(controller.value.selected).isNotNull();
      controller.remove(block.id);
      check(controller.value.selectedId).isNull();
    });

    test('discarding returns to the last saved canvas', () {
      final controller = _controller();
      controller.insert(source: BlockSource.query, look: BlockLook.rail);
      controller.discard();
      check(controller.value.blocks).isEmpty();
      check(controller.value.isDirty).isFalse();
      check(controller.value.canUndo).isFalse();
    });
  });
}
