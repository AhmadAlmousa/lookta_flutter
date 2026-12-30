import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lookta_prototype/src/app_state.dart';
import 'package:lookta_prototype/src/content/finds.dart';
import 'package:lookta_prototype/src/content/issue.dart';
import 'package:lookta_prototype/src/discovery.dart';
import 'package:lookta_prototype/src/model.dart';

void main() {
  test('every interest is written in an ink of its own', () {
    final inks = {for (final interest in Interest.values) interest.spot};
    expect(inks, hasLength(Interest.values.length));
  });

  group('sample content', () {
    test('every find named by the issue exists', () {
      final named = {
        SampleIssue.coverFind,
        for (final story in SampleIssue.stories) ...[
          ...story.finds,
          for (final (_, finds) in story.passages) ...finds,
        ],
        for (final set in SampleIssue.collections) ...set.finds,
        ...AppState().saved,
        ...AppState().recent,
      };
      expect(named.difference(findsById.keys.toSet()), isEmpty);
    });

    test('every trail and past issue leads somewhere', () {
      for (final story in SampleIssue.stories) {
        story.trails.forEach(SampleIssue.collection);
      }
      for (final issue in SampleIssue.archive) {
        SampleIssue.collection(issue.collection);
      }
    });

    test('the under-60 collection keeps its promise', () {
      for (final id in SampleIssue.collection('under50').finds) {
        expect(findsById[id]!.price, lessThan(60), reason: id);
      }
    });
  });

  group('search', () {
    test('ignores the spellings Arabic readers swap', () {
      final expected = searchFinds('قهوة').map((find) => find.id).toSet();
      expect(expected, isNotEmpty);
      expect(searchFinds('قهوه').map((find) => find.id).toSet(), expected);
      expect(searchFinds('قَهْوة').map((find) => find.id).toSet(), expected);
    });

    test('works in English, in any case', () {
      expect(searchFinds('COFFEE'), isNotEmpty);
      expect(searchFinds('zzz'), isEmpty);
    });

    test('filters and orders together', () {
      final finds = searchFinds(
        '',
        const Filters(maxPrice: 60, sort: SortBy.cheapest),
      );
      expect(finds, isNotEmpty);
      for (final (index, find) in finds.indexed) {
        expect(find.price, lessThanOrEqualTo(60));
        if (index > 0) {
          expect(find.price, greaterThanOrEqualTo(finds[index - 1].price));
        }
      }
    });
  });

  test('ranking leaves out saves and leads with chosen interests', () {
    final ranked = rankForYou(
      interests: {Interest.coffee},
      saved: ['dripper'],
      recent: const [],
    );
    expect(ranked.map((find) => find.id), isNot(contains('dripper')));
    expect(ranked.first.interests, contains(Interest.coffee));
  });

  test('a draw is five different finds, and avoids the last one', () {
    for (var seed = 0; seed < 40; seed++) {
      final random = math.Random(seed);
      final first = drawFive(interests: {Interest.desk}, random: random);
      final ids = {for (final find in first) find.id};
      expect(ids, hasLength(5));
      final second = drawFive(
        interests: {Interest.desk},
        random: random,
        avoid: ids,
      );
      expect(second.map((find) => find.id).toSet().intersection(ids), isEmpty);
    }
  });

  group('state', () {
    test('letting go can be undone, boards and all', () {
      final app = AppState();
      final saved = [...app.saved];
      final board = [...app.boards.first.finds];
      final undo = app.letGo('mushroom');
      expect(app.isSaved('mushroom'), isFalse);
      expect(app.boards.first.finds, isNot(contains('mushroom')));
      undo();
      expect(app.saved, saved);
      expect(app.boards.first.finds, board);
    });

    test('an old issue shows no price rather than a stale one', () {
      final app = AppState();
      expect(app.price(214)?.amount, 214);
      app.edition = EditionAge.old;
      expect(app.price(214), isNull);
    });
  });
}
