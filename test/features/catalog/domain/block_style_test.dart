import 'dart:convert';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/domain/block_style.dart';

void main() {
  group('reading a stored style', () {
    test('an empty object is every default', () {
      const defaults = BlockStyle();
      final read = BlockStyle.fromJson(const <String, Object?>{});
      check(read.accent).equals(defaults.accent);
      check(read.overlay).equals(defaults.overlay);
      check(read.textScale).equals(defaults.textScale);
      check(read.showPrice).equals(defaults.showPrice);
    });

    test('a value this build has never heard of falls back, never throws', () {
      // The vocabulary can grow server-side before a client ships, and a page
      // that will not draw is worse than one drawn plainly.
      final read = BlockStyle.fromJson(const <String, Object?>{
        'accent': 'chartreuse',
        'overlay': 'diagonal',
        'text_scale': 'gigantic',
        'aspect': 'hexagon',
      });
      check(read.accent).equals(BlockAccent.none);
      check(read.aspect).equals(BlockAspect.auto);
    });

    test('something that is not an object at all reads as defaults', () {
      check(BlockStyle.fromJson(null).accent).equals(BlockAccent.none);
      check(BlockStyle.fromJson('nonsense').corner).equals(BlockCorner.theme);
    });
  });

  group('writing a style', () {
    test('only what differs from the default is stored', () {
      // A style object listing every key would make the column a record of
      // the editor's defaults rather than of the editor's decisions, and
      // changing a default later would then change nothing.
      check(const BlockStyle().toJson()).isEmpty();

      final json = const BlockStyle()
          .copyWith(accent: BlockAccent.plum, showPrice: false)
          .toJson();
      check(
        json,
      ).deepEquals(<String, Object?>{'accent': 'plum', 'show_price': false});
    });

    test('a round trip through the wire changes nothing', () {
      const style = BlockStyle(
        accent: BlockAccent.olive,
        surface: BlockSurface.accentWash,
        imageSource: BlockImageSource.uploaded,
        imageFit: BoxFit.contain,
        focal: BlockFocal.bottomEnd,
        overlay: BlockOverlay.gradientBottom,
        textPlacement: BlockTextPlacement.overTop,
        textScale: BlockTextScale.xl,
        aspect: BlockAspect.panorama,
        corner: BlockCorner.round,
        emphasis: BlockEmphasis.lifted,
        showPrice: false,
        showCurator: true,
        showCount: true,
        showViewAll: false,
      );
      final read = BlockStyle.fromJson(style.toJson());
      check(read.toJson()).deepEquals(style.toJson());
      check(read.focal).equals(BlockFocal.bottomEnd);
      check(read.surface).equals(BlockSurface.accentWash);
      check(read.imageFit).equals(BoxFit.contain);
    });

    test('every wire name is snake_case, as the validator expects', () {
      // The database refuses an unknown key outright, so a camelCase name
      // escaping here would be a block that cannot be saved at all.
      final json = const BlockStyle()
          .copyWith(
            surface: BlockSurface.accentWash,
            imageSource: BlockImageSource.firstProduct,
            focal: BlockFocal.topStart,
            overlay: BlockOverlay.gradientBottom,
            textPlacement: BlockTextPlacement.overBottom,
          )
          .toJson();
      for (final key in json.keys) {
        check(because: key, key).equals(key.toLowerCase());
        check(
          because: key,
          RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(key),
        ).isTrue();
      }
      for (final value in json.values) {
        if (value is! String) continue;
        check(
          because: value,
          RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value),
        ).isTrue();
      }
    });
  });

  group('the one contrast rule the theme cannot enforce', () {
    test('a title over an image always keeps an overlay', () {
      // White type on a photograph nobody chose for its legibility is the one
      // failure a palette cannot prevent, so it is not authorable.
      const overImage = BlockStyle(
        textPlacement: BlockTextPlacement.overBottom,
        overlay: BlockOverlay.none,
      );
      check(
        overImage.effectiveOverlay,
      ).not((it) => it.equals(BlockOverlay.none));

      // Below the image there is a real surface behind the text, so "none" is
      // an honest answer there.
      const below = BlockStyle(
        textPlacement: BlockTextPlacement.below,
        overlay: BlockOverlay.none,
      );
      check(below.effectiveOverlay).equals(BlockOverlay.none);
    });
  });

  group('the Dart vocabulary matches the database validator', () {
    test('every value this build can emit is one the column accepts', () {
      // Two copies of one vocabulary, held together by a third file. The
      // authority is `private.homepage_style_is_valid`, which backs a check
      // constraint; this contract was verified against it. Without this the
      // first symptom of a drift would be a block an administrator styled and
      // then could not save.
      final contract =
          jsonDecode(
                File(
                  'contracts/homepage_style_vocabulary.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      final keys = contract['keys']! as Map<String, Object?>;
      final booleanKeys = (contract['boolean_keys']! as List<Object?>)
          .cast<String>();

      const base = BlockStyle();
      final emitted = <String, Set<String>>{};
      void record(BlockStyle style) {
        style.toJson().forEach((key, value) {
          if (value is String) {
            emitted.putIfAbsent(key, () => <String>{}).add(value);
          } else {
            check(
              because: '$key is a boolean key',
              booleanKeys.contains(key),
            ).isTrue();
          }
        });
      }

      for (final value in BlockAccent.values) {
        record(base.copyWith(accent: value));
      }
      for (final value in BlockSurface.values) {
        record(base.copyWith(surface: value));
      }
      for (final value in BlockImageSource.values) {
        record(base.copyWith(imageSource: value));
      }
      for (final value in [BoxFit.cover, BoxFit.contain]) {
        record(base.copyWith(imageFit: value));
      }
      for (final value in BlockFocal.values) {
        record(base.copyWith(focal: value));
      }
      for (final value in BlockOverlay.values) {
        record(base.copyWith(overlay: value));
      }
      for (final value in BlockTextPlacement.values) {
        record(base.copyWith(textPlacement: value));
      }
      for (final value in BlockTextScale.values) {
        record(base.copyWith(textScale: value));
      }
      for (final value in BlockAspect.values) {
        record(base.copyWith(aspect: value));
      }
      for (final value in BlockCorner.values) {
        record(base.copyWith(corner: value));
      }
      for (final value in BlockEmphasis.values) {
        record(base.copyWith(emphasis: value));
      }
      for (final value in [true, false]) {
        record(base.copyWith(showPrice: value));
        record(base.copyWith(showCurator: value));
        record(base.copyWith(showCount: value));
        record(base.copyWith(showViewAll: value));
      }

      // Something was emitted for every key the contract knows about, and
      // nothing was emitted for a key it does not.
      for (final entry in emitted.entries) {
        final allowed = (keys[entry.key] as List<Object?>?)?.cast<String>();
        check(because: 'the contract knows ${entry.key}', allowed).isNotNull();
        for (final value in entry.value) {
          check(
            because: '${entry.key} = $value',
            allowed!.contains(value),
          ).isTrue();
        }
      }
    });
  });

  group('nothing in the vocabulary is a colour or a length', () {
    test('no wire value parses as a hex colour or a pixel measurement', () {
      // The property the whole design rests on. If a value here ever became
      // free-form, contrast and RTL would both stop being guaranteed.
      final everything = <String, Object?>{};
      for (final accent in BlockAccent.values) {
        everything.addAll(const BlockStyle().copyWith(accent: accent).toJson());
      }
      for (final surface in BlockSurface.values) {
        everything.addAll(
          const BlockStyle().copyWith(surface: surface).toJson(),
        );
      }
      for (final focal in BlockFocal.values) {
        everything.addAll(const BlockStyle().copyWith(focal: focal).toJson());
      }
      for (final entry in everything.entries) {
        final value = entry.value;
        if (value is! String) continue;
        check(because: entry.key, value.startsWith('#')).isFalse();
        check(
          because: entry.key,
          RegExp(r'\d+(px|pt|rem|%)').hasMatch(value),
        ).isFalse();
      }
    });
  });
}
