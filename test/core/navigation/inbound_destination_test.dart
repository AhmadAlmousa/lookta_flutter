import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/navigation/internal_destination.dart';

/// Android hands Lookta the intent's whole URI, not a path.
///
/// Both doors into the app — the cold-start route name and
/// `didPushRouteInformation` — receive `data.toString()`, so an App Link
/// arrives with its origin attached and the private scheme arrives with a
/// scheme the router has never heard of. Everything here is about reducing
/// those to one internal location, and about refusing the addresses that are
/// not ours to open.
void main() {
  const site = 'https://lookta.almou.sa';

  test('a plain internal path is unchanged', () {
    check(inboundDestination('/product/x', siteUrl: site)).equals('/product/x');
  });

  test('the private scheme reaches the AliExpress callback', () {
    // The spelling an operator or a provider console will use: the first
    // segment parses as an authority, not as part of the path.
    check(
      inboundDestination('lookta://auth/ali/callback?code=abc', siteUrl: site),
    ).equals('/auth/ali/callback?code=abc');
  });

  test('the private scheme is accepted with an empty authority too', () {
    check(
      inboundDestination('lookta:///auth/ali/callback?code=abc', siteUrl: site),
    ).equals('/auth/ali/callback?code=abc');
  });

  test('a verified App Link on our own origin is unwrapped', () {
    check(
      inboundDestination('$site/en/product/x?placement=home', siteUrl: site),
    ).equals('/en/product/x?placement=home');
  });

  test('the bare origin resolves to the start of the app', () {
    check(inboundDestination(site, siteUrl: site)).equals('/');
  });

  /// The refusals matter more than the acceptances.
  ///
  /// An AliExpress link is the one this app handles constantly, and reading it
  /// as an internal route would send a shopper to a Lookta page named after a
  /// seller's path instead of out to the seller. The rest are the ordinary
  /// open-redirect shapes.
  test('an address that is not ours is refused', () {
    final refused = [
      'https://www.aliexpress.com/item/1005010113590391.html',
      'https://lookta.almou.sa.evil.example/product/x',
      'https://evil.example/product/x',
      'http://lookta.almou.sa/product/x',
      '//evil.example/product/x',
      'javascript:alert(1)',
      '',
      null,
    ];
    for (final candidate in refused) {
      check(
        inboundDestination(candidate, siteUrl: site),
        because: '$candidate must not resolve to an internal destination',
      ).isNull();
    }
  });

  test('no configured origin means no https address is unwrapped', () {
    check(inboundDestination('$site/product/x')).isNull();
    // The private scheme still works, which is the point of having it.
    check(
      inboundDestination('lookta://auth/ali/callback?code=abc'),
    ).equals('/auth/ali/callback?code=abc');
  });
}
