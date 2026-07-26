import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/navigation/internal_destination.dart';

void main() {
  group('shared AliExpress URL resume', () {
    const shared =
        '/curator/new?url=https%3A%2F%2Fwww.aliexpress.com%2Fitem%2F123.html';

    test('survives the sign-in round trip with its query intact', () {
      // RoleGate encodes the full requested location as returnTo, the router
      // validates it, and AuthPage navigates to it after a successful sign-in.
      final encoded = Uri.encodeComponent(shared);
      final loginLocation = Uri.parse('/login?returnTo=$encoded');

      final returnTo = validInternalDestination(
        loginLocation.queryParameters['returnTo'],
      );

      check(returnTo).equals(shared);
      check(
        Uri.parse(returnTo!).queryParameters['url'],
      ).equals('https://www.aliexpress.com/item/123.html');
    });

    test('rejects an external destination smuggled through returnTo', () {
      check(
        validInternalDestination('https://evil.example/curator/new'),
      ).isNull();
      check(validInternalDestination('//evil.example/curator')).isNull();
      check(validInternalDestination('javascript:alert(1)')).isNull();
    });
  });
}
