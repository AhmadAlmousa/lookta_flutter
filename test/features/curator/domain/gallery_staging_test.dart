import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

CuratorMedia _source(String id, {bool isHero = false, int sortOrder = 0}) =>
    CuratorMedia(
      id: id,
      isHero: isHero,
      sortOrder: sortOrder,
      sourceUrl: 'https://example.com/$id.jpg',
    );

CuratorMedia _upload(String path) =>
    CuratorMedia(isHero: false, sortOrder: 0, storagePath: 'product/$path.jpg');

void main() {
  group('normalizedMedia', () {
    test('renumbers the gallery from zero', () {
      final gallery = normalizedMedia([
        _source('a', isHero: true, sortOrder: 7),
        _source('b', sortOrder: 3),
      ]);

      expect(gallery.map((item) => item.sortOrder), [0, 1]);
    });

    test('promotes the first image when none is marked hero', () {
      final gallery = normalizedMedia([_source('a'), _source('b')]);

      expect(gallery.heroFlags, [true, false]);
    });

    test('keeps exactly one hero when several claim it', () {
      final gallery = normalizedMedia([
        _source('a'),
        _source('b', isHero: true),
        _source('c', isHero: true),
      ]);

      expect(gallery.heroFlags, [false, true, false]);
    });

    test('an empty gallery stays empty', () {
      expect(normalizedMedia(const []), isEmpty);
    });
  });

  group('movedMedia', () {
    test('moving carries the hero with the image, not the position', () {
      final gallery = movedMedia(
        [_source('a', isHero: true), _source('b'), _source('c')],
        0,
        2,
      );

      expect(gallery.map((item) => item.id), ['b', 'c', 'a']);
      expect(gallery.heroFlags, [false, false, true]);
      expect(gallery.map((item) => item.sortOrder), [0, 1, 2]);
    });

    test('an out-of-range move leaves the gallery valid', () {
      final gallery = movedMedia([_source('a'), _source('b')], 0, 5);

      expect(gallery.map((item) => item.id), ['a', 'b']);
      expect(gallery.heroFlags, [true, false]);
    });
  });

  group('promotedHero', () {
    test('exactly one image ends up hero', () {
      final gallery = promotedHero([
        _source('a', isHero: true),
        _source('b'),
      ], 'b');

      expect(gallery.heroFlags, [false, true]);
    });

    test('an unknown key never leaves the gallery heroless', () {
      final gallery = promotedHero([
        _source('a', isHero: true),
        _source('b'),
      ], 'missing');

      expect(gallery.heroFlags, [true, false]);
    });
  });

  group('removedMedia', () {
    test('removing the hero promotes the first survivor', () {
      final gallery = removedMedia([
        _source('a', isHero: true),
        _source('b'),
        _source('c'),
      ], 'a');

      expect(gallery.map((item) => item.id), ['b', 'c']);
      expect(gallery.heroFlags, [true, false]);
    });

    test('removing the last image empties the gallery', () {
      expect(removedMedia([_source('a', isHero: true)], 'a'), isEmpty);
    });
  });

  group('appendedMedia', () {
    test('a staged upload keyed by its storage path joins the end', () {
      final gallery = appendedMedia([
        _source('a', isHero: true),
      ], _upload('one'));

      expect(gallery.last.key, 'product/one.jpg');
      expect(gallery.last.isUpload, isTrue);
      expect(gallery.heroFlags, [true, false]);
    });

    test('the first image of an empty gallery becomes the hero', () {
      final gallery = appendedMedia(const [], _upload('one'));

      expect(gallery.single.isHero, isTrue);
    });
  });

  group('mediaPatch', () {
    test('a saved image is identified and a staged upload is not', () {
      final patch = mediaPatch(
        appendedMedia([_source('a', isHero: true)], _upload('one')),
      );

      expect(patch, [
        {
          'id': 'a',
          'source_url': 'https://example.com/a.jpg',
          'storage_path': null,
          'sort_order': 0,
          'is_hero': true,
        },
        {
          'id': null,
          'source_url': null,
          'storage_path': 'product/one.jpg',
          'sort_order': 1,
          'is_hero': false,
        },
      ]);
    });

    test('`save_product_draft` always receives exactly one hero', () {
      // The RPC refuses a non-empty gallery without one, so every staging
      // action has to leave the set in that state.
      final patch = mediaPatch(
        removedMedia(
          movedMedia(
            [_source('a', isHero: true), _source('b'), _source('c')],
            2,
            0,
          ),
          'a',
        ),
      );

      expect(patch.where((item) => item['is_hero'] == true), hasLength(1));
      expect(patch.map((item) => item['sort_order']), [0, 1]);
    });
  });
}

extension on Iterable<CuratorMedia> {
  List<bool> get heroFlags =>
      map((item) => item.isHero).toList(growable: false);
}
