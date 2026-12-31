import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/curator_rating.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/scrapbook/domain/find_ranking.dart';

CatalogItem _find(Map<String, Object?> json) {
  final rating = json['rating'] as num?;
  return CatalogItem(
    id: json['id']! as String,
    slug: json['id']! as String,
    titleAr: '',
    titleEn: '',
    noteAr: '',
    noteEn: '',
    categoryAr: '',
    categoryEn: '',
    categoryId: json['category']! as String,
    priceMinorUnits: null,
    positiveFeedback: null,
    thirtyDayOrders: null,
    curatorRating: rating == null ? null : CuratorRating(rating.toDouble()),
    discoveryScore: (json['discovery']! as num).toDouble(),
    tags: (json['tags']! as List<Object?>).cast<String>(),
  );
}

void main() {
  final contract =
      jsonDecode(File('contracts/ranking_vectors.json').readAsStringSync())
          as Map<String, Object?>;
  final finds = [
    for (final find in contract['finds']! as List<Object?>)
      _find(find! as Map<String, Object?>),
  ];

  group('ordering follows the contract:', () {
    for (final vector
        in (contract['ranking']! as List<Object?>)
            .cast<Map<String, Object?>>()) {
      Set<String> ids(String key) => {
        ...(vector[key] as List<Object?>? ?? const []).cast<String>(),
      };
      test(vector['name']! as String, () {
        final ordered = rankForYou(
          finds.reversed.toList(),
          interests: ids('interests'),
          saved: ids('saved'),
          opened: ids('opened'),
          passed: ids('passed'),
        );
        check([
          for (final find in ordered) find.id,
        ]).deepEquals((vector['expected']! as List<Object?>).cast<String>());
      });
    }
  });

  group('a draw', () {
    test('is five different finds, led by a chosen interest', () {
      for (var seed = 0; seed < 50; seed++) {
        final drawn = drawFive(finds, interests: {'c'}, random: Random(seed));
        check({for (final find in drawn) find.id}).length.equals(5);
        check(drawn.first.categoryId).equals('c');
      }
    });

    test('goes to near categories second and third', () {
      for (var seed = 0; seed < 50; seed++) {
        final drawn = drawFive(finds, interests: {'a'}, random: Random(seed));
        check({drawn[1].id, drawn[2].id}).deepEquals({'b1', 'b2'});
      }
    });

    test('avoids what was just shown while there is anything else', () {
      final drawn = drawFive(
        finds,
        interests: const {},
        random: Random(1),
        avoid: {'a1', 'a2', 'a3'},
      );
      check({
        for (final find in drawn.take(3)) find.id,
      }).deepEquals({'b1', 'b2', 'c1'});
    });

    test('from a short catalogue is short, and never repeats', () {
      check(
        drawFive(
          finds.take(2).toList(),
          interests: {'a'},
          random: Random(1),
          avoid: {'a1'},
        ),
      ).length.equals(2);
      check(drawFive(const [], interests: const {}, random: Random(1))).isEmpty;
    });
  });
}
