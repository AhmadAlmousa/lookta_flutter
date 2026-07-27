import 'package:flutter/painting.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/media_crop.dart';

void main() {
  group('MediaCrop.fromJson', () {
    test('reads a stored framing', () {
      final crop = MediaCrop.fromJson(<String, Object?>{
        'x': 0.25,
        'y': 0.1,
        'width': 0.5,
        'height': 0.5,
      });

      expect(
        crop,
        const MediaCrop(left: 0.25, top: 0.1, width: 0.5, height: 0.5),
      );
    });

    test('a whole-image record is no crop at all', () {
      expect(
        MediaCrop.fromJson(<String, Object?>{
          'x': 0,
          'y': 0,
          'width': 1,
          'height': 1,
        }),
        isNull,
      );
    });

    test('an empty or absent record is no crop', () {
      expect(MediaCrop.fromJson(<String, Object?>{}), isNull);
      expect(MediaCrop.fromJson(null), isNull);
    });

    test('a rectangle reaching past the image is refused, not clamped', () {
      // Trusting it would stretch the edge pixels across the frame.
      expect(
        MediaCrop.fromJson(<String, Object?>{
          'x': 0.8,
          'y': 0,
          'width': 0.5,
          'height': 0.5,
        }),
        isNull,
      );
    });

    test('a zero-sized or non-numeric record is refused', () {
      expect(
        MediaCrop.fromJson(<String, Object?>{
          'x': 0,
          'y': 0,
          'width': 0,
          'height': 0.5,
        }),
        isNull,
      );
      expect(
        MediaCrop.fromJson(<String, Object?>{
          'x': 'left',
          'y': 0,
          'width': 0.5,
          'height': 0.5,
        }),
        isNull,
      );
    });
  });

  group('MediaCrop.fromRect', () {
    test('pixels become fractions so any display size frames the same', () {
      final crop = MediaCrop.fromRect(
        const Rect.fromLTWH(200, 100, 400, 500),
        const Size(800, 1000),
      );

      expect(
        crop,
        const MediaCrop(left: 0.25, top: 0.1, width: 0.5, height: 0.5),
      );
    });

    test('a round trip through pixels preserves the framing', () {
      const crop = MediaCrop(left: 0.25, top: 0.1, width: 0.5, height: 0.5);
      const size = Size(800, 1000);

      expect(MediaCrop.fromRect(crop.toRect(size), size), crop);
    });

    test('an unmeasured image yields no crop', () {
      expect(MediaCrop.fromRect(Rect.zero, Size.zero), isNull);
    });
  });

  group('alignment', () {
    test('the visible slack, not the offset, positions the image', () {
      // A left of 0.25 with 0.5 slack sits halfway through the travel, which
      // is Alignment.x 0. Using the offset directly would mis-frame it.
      const crop = MediaCrop(left: 0.25, top: 0, width: 0.5, height: 0.5);

      expect(crop.alignment.x, 0);
      expect(crop.alignment.y, -1);
    });

    test('an edge crop pins the image to that edge', () {
      const crop = MediaCrop(left: 0.5, top: 0.5, width: 0.5, height: 0.5);

      expect(crop.alignment, Alignment.bottomRight);
    });

    test('a full-width crop has no slack and centres', () {
      const crop = MediaCrop(left: 0, top: 0.5, width: 1, height: 0.5);

      expect(crop.alignment.x, 0);
    });
  });
}
