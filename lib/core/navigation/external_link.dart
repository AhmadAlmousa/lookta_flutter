import 'package:url_launcher/url_launcher.dart';

/// Hands [target] to another application, preferring one that is not a browser.
///
/// Every outbound link in Lookta goes to AliExpress, and on a device where the
/// AliExpress app is installed that app is where the shopper should land: it
/// is signed in, it holds their cart and their addresses, and a mobile web
/// listing asks them to do all of that again. `LaunchMode.externalApplication`
/// alone does not get them there — it asks Android to open the URL with
/// whatever handles it by default, which on most devices is the browser even
/// when the app is present, because the AliExpress App Links are not verified
/// for every one of its domains.
///
/// So the non-browser handler is asked for first and the ordinary external
/// open is the fallback. The fallback is not optional: `s.click.aliexpress.com`
/// affiliate links are frequently claimed by no app at all, and
/// [LaunchMode.externalNonBrowserApplication] throws rather than returning
/// false when nothing answers.
///
/// Never opens in an in-app view. The shopper is leaving to spend money, and
/// an embedded browser hides the address bar they need in order to see who
/// they are paying.
Future<bool> openExternally(Uri target) async {
  try {
    if (await launchUrl(
      target,
      mode: LaunchMode.externalNonBrowserApplication,
    )) {
      return true;
    }
  } on Object {
    // Nothing but a browser claims this address, which is the ordinary case
    // for an affiliate redirect. Not a failure yet.
  }
  return launchUrl(target, mode: LaunchMode.externalApplication);
}
