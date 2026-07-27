import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/discovery_import.dart';

void main() {
  group('toggledSelection', () {
    test('selects and deselects one candidate', () {
      final selected = toggledSelection(const <String>{}, 'a');
      expect(selected, {'a'});
      expect(toggledSelection(selected, 'a'), isEmpty);
    });

    test('stops at the batch cap', () {
      var selection = <String>{};
      for (var index = 0; index < maximumBulkImport + 5; index += 1) {
        selection = toggledSelection(selection, 'product-$index');
      }

      expect(selection, hasLength(maximumBulkImport));
      expect(selection.contains('product-$maximumBulkImport'), isFalse);
    });

    test('a full selection can still be changed', () {
      // Refusing to grow must not also freeze the choice: swapping one
      // candidate for another is the normal way to fill the last slot.
      var selection = <String>{
        for (var index = 0; index < maximumBulkImport; index += 1)
          'product-$index',
      };
      selection = toggledSelection(selection, 'product-0');
      selection = toggledSelection(selection, 'replacement');

      expect(selection, hasLength(maximumBulkImport));
      expect(selection, contains('replacement'));
      expect(selection, isNot(contains('product-0')));
    });
  });

  group('importTotals', () {
    test('separates imported, skipped, and failed', () {
      final totals = importTotals(const [
        ImportOutcome(productId: '1', status: ImportStatus.imported),
        ImportOutcome(productId: '2', status: ImportStatus.skipped),
        ImportOutcome(productId: '3', status: ImportStatus.imported),
        ImportOutcome(
          productId: '4',
          status: ImportStatus.failed,
          detail: 'The product slug is invalid.',
        ),
      ]);

      expect(totals.imported, 2);
      expect(totals.skipped, 1);
      expect(totals.failed, 1);
    });
  });
}
