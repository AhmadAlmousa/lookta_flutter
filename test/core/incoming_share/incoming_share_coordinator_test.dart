import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/incoming_share/incoming_share_coordinator.dart';

void main() {
  group('IncomingShareCoordinator.extractAliExpressUri', () {
    test('extracts an approved URL from surrounding share text', () {
      final uri = IncomingShareCoordinator.extractAliExpressUri(
        'Found this: https://www.aliexpress.com/item/100500123.html?x=1',
      );

      check(uri).isNotNull();
      check(uri!.host).equals('www.aliexpress.com');
      check(uri.path).equals('/item/100500123.html');
    });

    test('rejects credentials, ports, and lookalike domains', () {
      check(
        IncomingShareCoordinator.extractAliExpressUri(
          'https://user@aliexpress.com/item/1.html',
        ),
      ).isNull();
      check(
        IncomingShareCoordinator.extractAliExpressUri(
          'https://aliexpress.com:8443/item/1.html',
        ),
      ).isNull();
      check(
        IncomingShareCoordinator.extractAliExpressUri(
          'https://aliexpress.com.example.test/item/1.html',
        ),
      ).isNull();
    });
  });
}
