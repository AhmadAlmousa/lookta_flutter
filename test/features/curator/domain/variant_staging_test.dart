import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/money.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

CuratorVariant _option(String id, {int sortOrder = 0}) => CuratorVariant(
  id: id,
  label: 'Option $id',
  sortOrder: sortOrder,
  isAvailable: true,
  imageUrl: 'https://example.com/$id.jpg',
  price: const Money(minorUnits: 1234, currency: 'USD'),
);

Map<String, Object?> _row({
  String id = 'v1',
  Object? label = 'Rouge / XL',
  Object? sortOrder = 3,
  Object? imageUrl = 'https://ae01.alicdn.com/kf/v1.jpg',
  Object? priceAmount = 12.34,
  Object? priceCurrency = 'USD',
  Object? isAvailable = true,
}) => <String, Object?>{
  'id': id,
  'default_label': label,
  'sort_order': sortOrder,
  'image_url': imageUrl,
  'price_amount': priceAmount,
  'price_currency': priceCurrency,
  'is_available': isAvailable,
};

void main() {
  group('normalizedVariants', () {
    test('renumbers the options from zero whatever the row said', () {
      final variants = normalizedVariants([
        _option('a', sortOrder: 7),
        _option('b', sortOrder: 3),
        _option('c', sortOrder: 7),
      ]);

      expect(variants.map((item) => item.sortOrder), [0, 1, 2]);
      expect(variants.ids, ['a', 'b', 'c']);
    });

    test('an empty option list stays empty', () {
      expect(normalizedVariants(const []), isEmpty);
    });
  });

  group('movedVariant', () {
    test('moving an option forward keeps the rest of the order', () {
      final variants = movedVariant(
        [_option('a'), _option('b'), _option('c')],
        0,
        2,
      );

      expect(variants.ids, ['b', 'c', 'a']);
      expect(variants.map((item) => item.sortOrder), [0, 1, 2]);
    });

    test('moving an option backward keeps the rest of the order', () {
      final variants = movedVariant(
        [_option('a'), _option('b'), _option('c')],
        2,
        0,
      );

      expect(variants.ids, ['c', 'a', 'b']);
      expect(variants.map((item) => item.sortOrder), [0, 1, 2]);
    });

    test('an out-of-range move leaves the list valid and renumbered', () {
      for (final (from, to) in const <(int, int)>[
        (0, 5),
        (5, 0),
        (-1, 1),
        (1, -1),
        (0, 2),
      ]) {
        final variants = movedVariant(
          [_option('a', sortOrder: 4), _option('b', sortOrder: 9)],
          from,
          to,
        );

        expect(variants.ids, ['a', 'b'], reason: '$from -> $to');
        expect(variants.map((item) => item.sortOrder), [
          0,
          1,
        ], reason: '$from -> $to');
      }
    });
  });

  group('removedVariant', () {
    test('removing an option renumbers the survivors', () {
      final variants = removedVariant([
        _option('a'),
        _option('b'),
        _option('c'),
      ], 'b');

      expect(variants.ids, ['a', 'c']);
      expect(variants.map((item) => item.sortOrder), [0, 1]);
    });

    test('an unknown identifier leaves the list intact but renumbered', () {
      final variants = removedVariant([
        _option('a', sortOrder: 6),
        _option('b', sortOrder: 2),
      ], 'missing');

      expect(variants.ids, ['a', 'b']);
      expect(variants.map((item) => item.sortOrder), [0, 1]);
    });

    test('removing the last option empties the list', () {
      // Unlike the gallery, there is no floor to defend: a product with no
      // options is ordinary.
      expect(removedVariant([_option('a')], 'a'), isEmpty);
    });
  });

  group('variantsPatch', () {
    test('the patch carries ordered identifiers and nothing else', () {
      // Label, price, image and availability are the provider's evidence, so
      // a patch that could carry them would let a client rewrite the source.
      final patch = variantsPatch([
        _option('sku-a', sortOrder: 9),
        _option('sku-b', sortOrder: 4),
      ]);

      expect(patch, <String>['sku-a', 'sku-b']);
    });

    test('an empty option list sends an empty key, not a null', () {
      // The RPC replaces the stored set from this key, so the curator having
      // removed every option has to be sent as an empty list.
      expect(variantsPatch(const []), <String>[]);
    });

    test('a move then a removal sends exactly the survivors in order', () {
      final patch = variantsPatch(
        removedVariant(
          movedVariant([_option('a'), _option('b'), _option('c')], 2, 0),
          'a',
        ),
      );

      expect(patch, <String>['c', 'b']);
    });
  });

  group('CuratorVariant.fromRow', () {
    test("a provider row keeps the provider's own label and order", () {
      final variant = CuratorVariant.fromRow(_row());

      expect(variant.id, 'v1');
      expect(variant.label, 'Rouge / XL');
      expect(variant.sortOrder, 3);
      expect(variant.imageUrl, 'https://ae01.alicdn.com/kf/v1.jpg');
      expect(variant.isAvailable, isTrue);
    });

    test('a quoted price becomes minor units, not a float', () {
      final variant = CuratorVariant.fromRow(_row(priceAmount: 12.34));

      expect(variant.price?.minorUnits, 1234);
      expect(variant.price?.currency, 'USD');
    });

    test('an option the provider priced in whole units still parses', () {
      final variant = CuratorVariant.fromRow(_row(priceAmount: 7));

      expect(variant.price?.minorUnits, 700);
    });

    test('an option with no image carries none', () {
      expect(CuratorVariant.fromRow(_row(imageUrl: null)).imageUrl, isNull);
    });

    test('an unpriced option has no price at all', () {
      final unpriced = CuratorVariant.fromRow(
        _row(priceAmount: null, priceCurrency: null),
      );

      expect(unpriced.price, isNull);
      // Half a quote is not a price either.
      expect(CuratorVariant.fromRow(_row(priceCurrency: null)).price, isNull);
      expect(CuratorVariant.fromRow(_row(priceAmount: null)).price, isNull);
    });

    test('an unknown availability counts as still listed', () {
      // Absent evidence is not evidence the option is gone.
      expect(
        CuratorVariant.fromRow(_row(isAvailable: null)).isAvailable,
        isTrue,
      );
    });

    test('a row with no label parses rather than throwing', () {
      final unlabelled = CuratorVariant.fromRow(_row(label: null));

      expect(unlabelled.label, isEmpty);
      expect(
        CuratorVariant.fromRow(<String, Object?>{'id': 'v2'}).label,
        isEmpty,
      );
    });

    test('a row with no order sorts first', () {
      expect(CuratorVariant.fromRow(_row(sortOrder: null)).sortOrder, 0);
    });
  });
}

extension on Iterable<CuratorVariant> {
  List<String> get ids => map((item) => item.id).toList(growable: false);
}
