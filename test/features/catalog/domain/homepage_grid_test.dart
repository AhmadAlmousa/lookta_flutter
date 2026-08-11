import 'dart:convert';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/catalog/domain/homepage_grid.dart';

/// The vectors the React catalogue's implementation is held to as well.
///
/// Read from the contract rather than restated here on purpose: two renderers
/// of one authored layout must never disagree about how wide a block is, and
/// the only way to guarantee that is for both to fail the same file.
Map<String, Object?> _vectors() {
  final file = File('contracts/homepage_grid_vectors.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
}

HomeGridBreakpoint _named(String name) => switch (name) {
  'desktop' => HomeGridBreakpoint.desktop,
  'tablet' => HomeGridBreakpoint.tablet,
  'phone' => HomeGridBreakpoint.phone,
  _ => throw ArgumentError('Unknown breakpoint $name'),
};

void main() {
  final vectors = _vectors();

  group('the contract and the code agree on the grid itself', () {
    test('authored columns', () {
      check(vectors['authored_columns']).equals(authoredColumns);
    });

    test('every breakpoint has the columns and threshold it claims', () {
      final declared = vectors['breakpoints']! as List<Object?>;
      check(declared).length.equals(HomeGridBreakpoint.values.length);
      for (final entry in declared.cast<Map<String, Object?>>()) {
        final breakpoint = _named(entry['name']! as String);
        check(breakpoint.columns).equals(entry['columns']! as int);
        check(
          breakpoint.minimumWidth,
        ).equals((entry['minimum_width']! as num).toDouble());
      }
    });
  });

  group('breakpoint selection', () {
    test('a viewport width falls into the breakpoint the contract names', () {
      final cases = vectors['breakpoint_selection']! as List<Object?>;
      for (final entry in cases.cast<Map<String, Object?>>()) {
        final width = (entry['width']! as num).toDouble();
        check(
          because: 'width $width',
          HomeGridBreakpoint.of(width),
        ).equals(_named(entry['expected']! as String));
      }
    });
  });

  group('the collapse rule', () {
    test('every authored span collapses as the contract says', () {
      final cases = vectors['spans']! as List<Object?>;
      for (final entry in cases.cast<Map<String, Object?>>()) {
        final authored = entry['authored']! as int;
        for (final name in ['desktop', 'tablet', 'phone']) {
          check(
            because: 'span $authored at $name',
            collapsedSpan(authored, _named(name)),
          ).equals(entry[name]! as int);
        }
      }
    });

    test('a full-width block takes the whole row at every width', () {
      final cases = vectors['full_width_spans']! as List<Object?>;
      for (final entry in cases.cast<Map<String, Object?>>()) {
        final authored = entry['authored']! as int;
        for (final name in ['desktop', 'tablet', 'phone']) {
          check(
            because: 'full-width span $authored at $name',
            collapsedSpan(authored, _named(name), fullWidth: true),
          ).equals(entry[name]! as int);
        }
      }
    });

    test(
      'no collapsed span ever exceeds its breakpoint or falls below one',
      () {
        for (final breakpoint in HomeGridBreakpoint.values) {
          for (var span = 1; span <= authoredColumns; span++) {
            final collapsed = collapsedSpan(span, breakpoint);
            check(
              because: 'span $span at ${breakpoint.name}',
              collapsed,
            ).isGreaterOrEqual(1);
            check(collapsed).isLessOrEqual(breakpoint.columns);
          }
        }
      },
    );

    test('a span outside one to twelve is clamped rather than trusted', () {
      // The column has a check constraint, but this function is also called
      // with whatever a stale client cached, and a zero-width block would
      // divide the row into nothing.
      check(collapsedSpan(0, HomeGridBreakpoint.desktop)).equals(1);
      check(collapsedSpan(99, HomeGridBreakpoint.desktop)).equals(12);
      check(collapsedSpan(-4, HomeGridBreakpoint.tablet)).equals(1);
    });

    test('collapsing never inverts the order of two spans', () {
      // A block authored wider than another must never render narrower. This
      // is the property the arithmetic exists to preserve, and it is easy to
      // break by "improving" one branch of the rule.
      for (final breakpoint in HomeGridBreakpoint.values) {
        for (var wide = 2; wide <= authoredColumns; wide++) {
          for (var narrow = 1; narrow < wide; narrow++) {
            check(
              because: '$wide vs $narrow at ${breakpoint.name}',
              collapsedSpan(wide, breakpoint),
            ).isGreaterOrEqual(collapsedSpan(narrow, breakpoint));
          }
        }
      }
    });
  });

  group('block width', () {
    test('a block measures what the contract says', () {
      final cases = vectors['widths']! as List<Object?>;
      for (final entry in cases.cast<Map<String, Object?>>()) {
        final width = blockWidth(
          available: (entry['available']! as num).toDouble(),
          span: entry['span']! as int,
          breakpoint: _named(entry['breakpoint']! as String),
          gap: (entry['gap']! as num).toDouble(),
        );
        check(
          because: '${entry['span']} of ${entry['breakpoint']}',
          width,
        ).isCloseTo((entry['expected']! as num).toDouble(), 0.001);
      }
    });

    test('a full row of blocks measures exactly the row', () {
      // The property that makes a grid look aligned rather than almost
      // aligned: gaps belong to a spanning block, not lost at its edges.
      const available = 1188.0;
      const gap = 12.0;
      for (final split in [
        [12],
        [6, 6],
        [4, 4, 4],
        [3, 3, 3, 3],
        [8, 4],
        [9, 3],
      ]) {
        final total =
            split
                .map(
                  (span) => blockWidth(
                    available: available,
                    span: span,
                    breakpoint: HomeGridBreakpoint.desktop,
                    gap: gap,
                  ),
                )
                .reduce((a, b) => a + b) +
            gap * (split.length - 1);
        check(because: 'row $split', total).isCloseTo(available, 0.001);
      }
    });

    test('a block never measures wider than the row it sits in', () {
      check(
        blockWidth(
          available: 320,
          span: 12,
          breakpoint: HomeGridBreakpoint.phone,
          gap: 14,
        ),
      ).isLessOrEqual(320);
    });
  });
}
