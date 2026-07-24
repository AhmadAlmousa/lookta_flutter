import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/curator_rating.dart';

void main() {
  group('CuratorRating', () {
    test('retains a valid zero-to-five rating', () {
      final rating = CuratorRating(4.5);

      expect(rating.value, 4.5);
    });

    test('rejects ratings outside the supported range in checked builds', () {
      expect(() => CuratorRating(-0.1), throwsRangeError);
      expect(() => CuratorRating(5.1), throwsRangeError);
      expect(() => CuratorRating(4.55), throwsArgumentError);
    });

    test('serializes the rating as its numeric transport value', () {
      const converter = CuratorRatingJsonConverter();

      expect(converter.fromJson(3.5), CuratorRating(3.5));
      expect(converter.toJson(CuratorRating(3.5)), 3.5);
    });
  });
}
