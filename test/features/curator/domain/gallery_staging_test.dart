import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/media_crop.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

CuratorMedia _source(
  String id, {
  bool isHero = false,
  bool isHidden = false,
  int sortOrder = 0,
}) => CuratorMedia(
  id: id,
  isHero: isHero,
  isHidden: isHidden,
  sortOrder: sortOrder,
  sourceUrl: 'https://example.com/$id.jpg',
);

const _halfFrame = MediaCrop(left: 0.1, top: 0.2, width: 0.5, height: 0.5);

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

  group('toggledMediaVisibility', () {
    test('hiding the hero keeps the row and promotes the next visible', () {
      final gallery = toggledMediaVisibility([
        _source('a', isHero: true),
        _source('b'),
        _source('c'),
      ], 'a');

      // The point of hiding rather than deleting: nothing is lost, so the
      // curator can undo a misjudged tap with the same tap.
      expect(gallery.map((item) => item.id), ['a', 'b', 'c']);
      expect(gallery.map((item) => item.isHidden), [true, false, false]);
      expect(gallery.heroFlags, [false, true, false]);
    });

    test('showing an image again restores it', () {
      final hidden = toggledMediaVisibility([
        _source('a', isHero: true),
        _source('b'),
      ], 'b');
      final shown = toggledMediaVisibility(hidden, 'b');

      expect(shown.map((item) => item.isHidden), [false, false]);
    });

    test('the last visible image cannot be hidden', () {
      // Hiding it would leave a product with no hero, which neither
      // `save_product_draft` nor `submit_product` accepts.
      final gallery = toggledMediaVisibility([
        _source('a', isHero: true),
        _source('b', isHidden: true),
      ], 'a');

      expect(gallery.map((item) => item.isHidden), [false, true]);
      expect(gallery.heroFlags, [true, false]);
    });

    test('a hidden image is sent in the patch, never omitted', () {
      final patch = mediaPatch(
        toggledMediaVisibility([_source('a', isHero: true), _source('b')], 'b'),
      );

      // The RPC deletes any stored row the patch omits, so an absent hidden
      // image would make hiding a delete under another name.
      expect(patch, hasLength(2));
      expect(patch.map((item) => item['is_hidden']), [false, true]);
    });
  });

  group('croppedMedia', () {
    test('only the named image is reframed', () {
      final gallery = croppedMedia(
        [_source('a', isHero: true), _source('b')],
        'b',
        _halfFrame,
      );

      expect(gallery.first.crop, isNull);
      expect(gallery.last.crop, _halfFrame);
    });

    test('a null crop restores the whole image', () {
      final cropped = croppedMedia([_source('a')], 'a', _halfFrame);

      expect(croppedMedia(cropped, 'a', null).single.crop, isNull);
    });
  });

  group('mediaPatch', () {
    test('an uncropped image sends an empty crop, not a null', () {
      // The RPC replaces `crop_metadata` from this key, so an absent framing
      // has to be an empty object or an undone crop would survive the save.
      final patch = mediaPatch([
        _source('a', isHero: true),
        _source('b').copyWith(crop: (value: _halfFrame)),
      ]);

      expect(patch, [
        {
          'id': 'a',
          'source_url': 'https://example.com/a.jpg',
          'storage_path': null,
          'sort_order': 0,
          'is_hero': true,
          'is_hidden': false,
          'crop': <String, double>{},
        },
        {
          'id': 'b',
          'source_url': 'https://example.com/b.jpg',
          'storage_path': null,
          'sort_order': 1,
          'is_hero': false,
          'is_hidden': false,
          'crop': {'x': 0.1, 'y': 0.2, 'width': 0.5, 'height': 0.5},
        },
      ]);
    });

    test('a generated image travels as a path with no source URL', () {
      // `product_media` allows exactly one of the two, and
      // `save_product_draft` accepts a stored path only where `id` is null.
      const generated = CuratorMedia(
        isHero: false,
        sortOrder: 1,
        storagePath:
            '11111111-1111-4111-8111-111111111111/generated/'
            '22222222-2222-4222-8222-222222222222.png',
        isGenerated: true,
      );

      final patch = mediaPatch([_source('a', isHero: true), generated]);

      expect(patch.last['id'], isNull);
      expect(patch.last['source_url'], isNull);
      expect(patch.last['storage_path'], generated.storagePath);
    });

    test('a generated image keeps its origin through a reorder', () {
      // Reordering rebuilds every entry, and the origin is what the editor
      // marks the image by, so losing it here would silently unmark it.
      const generated = CuratorMedia(
        isHero: false,
        sortOrder: 1,
        storagePath:
            '11111111-1111-4111-8111-111111111111/generated/'
            '22222222-2222-4222-8222-222222222222.png',
        isGenerated: true,
      );

      final moved = movedMedia([_source('a', isHero: true), generated], 1, 0);

      expect(moved.first.isGenerated, isTrue);
      expect(moved.first.storagePath, generated.storagePath);
    });

    test('`save_product_draft` always receives exactly one hero', () {
      // The RPC refuses a non-empty gallery without one, so every staging
      // action has to leave the set in that state.
      final patch = mediaPatch(
        toggledMediaVisibility(
          movedMedia(
            [_source('a', isHero: true), _source('b'), _source('c')],
            2,
            0,
          ),
          'c',
        ),
      );

      expect(patch.where((item) => item['is_hero'] == true), hasLength(1));
      expect(patch.map((item) => item['sort_order']), [0, 1, 2]);
    });
  });

  _addedByUrlTests();
}

extension on Iterable<CuratorMedia> {
  List<bool> get heroFlags =>
      map((item) => item.isHero).toList(growable: false);
}

void _addedByUrlTests() {
  group('adding an image by address', () {
    const approved = 'https://ae01.alicdn.com/kf/added.jpg';

    test('the first image added becomes the hero', () {
      final gallery = addedMedia(const <CuratorMedia>[], approved);

      expect(gallery, hasLength(1));
      expect(gallery.single.isHero, isTrue);
      expect(gallery.single.sourceUrl, approved);
      // No identifier yet: the row does not exist until the draft is saved.
      expect(gallery.single.id, isNull);
    });

    test('a later image joins the end without stealing the hero', () {
      final gallery = addedMedia(
        addedMedia(const <CuratorMedia>[], approved),
        'https://ae01.alicdn.com/kf/second.jpg',
      );

      expect(gallery, hasLength(2));
      expect(gallery.first.isHero, isTrue);
      expect(gallery.last.isHero, isFalse);
      expect(gallery.last.sortOrder, 1);
    });

    test('an unapproved host is refused, and so is a dressed-up one', () {
      for (final hostile in <String>[
        'http://ae01.alicdn.com/kf/a.jpg',
        'https://evil.example/a.jpg',
        'https://user:pass@ae01.alicdn.com/a.jpg',
        'https://ae01.alicdn.com:8080/a.jpg',
        'https://ae01.alicdn.com.evil.example/a.jpg',
        'javascript:alert(1)',
        '',
      ]) {
        expect(isApprovedMediaUrl(hostile), isFalse, reason: hostile);
        expect(
          addedMedia(const <CuratorMedia>[], hostile),
          isEmpty,
          reason: hostile,
        );
      }
    });

    test('the same address is not added twice', () {
      final once = addedMedia(const <CuratorMedia>[], approved);

      expect(addedMedia(once, approved), hasLength(1));
      expect(addedMedia(once, '  $approved  '), hasLength(1));
    });
  });
}
