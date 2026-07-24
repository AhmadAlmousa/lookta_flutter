import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/curator_rating.dart';
import 'package:lookta/core/transport/public_product_contract.dart';

void main() {
  group('PublicProduct', () {
    test('parses schema fields while allowing RPC extension fields', () {
      final product = PublicProduct.fromJson(<String, Object?>{
        'id': '1d7df0ed-ec9d-4bd1-8cb0-58f8f7ed08df',
        'slug': 'quiet-lamp',
        'title': 'مصباح هادئ',
        'description': 'ضوء دافئ',
        'positive_feedback_percent': 96.8,
        'orders_30d': 842,
        'price_amount': 126.5,
        'price_currency': 'SAR',
        'curator_rating': 4.5,
        'category_name': 'إضاءة',
      });

      check(product.priceAmount).equals(126.5);
      check(product.priceCurrency).equals('SAR');
      check(product.positiveFeedbackPercent).equals(96.8);
      check(product.thirtyDayOrders).equals(842);
      check(product.curatorRating).equals(CuratorRating(4.5));
    });

    test('rejects invalid rating scales and non-integer order counts', () {
      expect(
        () => PublicProduct.fromJson(<String, Object?>{
          'id': '1d7df0ed-ec9d-4bd1-8cb0-58f8f7ed08df',
          'slug': 'quiet-lamp',
          'title': 'Desk lamp',
          'description': 'Warm light',
          'positive_feedback_percent': 96.8,
          'orders_30d': 42.5,
          'curator_rating': 5.1,
        }),
        throwsFormatException,
      );
    });
  });
}
