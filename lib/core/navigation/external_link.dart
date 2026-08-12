import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Android side of [openExternally]; see `MainActivity.kt`.
const _androidChannel = MethodChannel('dev.lookta/external_link');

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
/// On Android both attempts go through [_openInOwnTask] rather than
/// `url_launcher`, which starts the other app's activity with no flags and so
/// pushes it onto Lookta's own back stack: AliExpress then opens *inside*
/// Lookta, sharing its Recents entry, and the back gesture returns to the
/// catalogue instead of to AliExpress. Handing it `FLAG_ACTIVITY_NEW_TASK`
/// gives it the separate instance a shopper leaving to spend money expects.
/// `url_launcher` remains the fallback there and the only path everywhere
/// else, where a launch is already external by definition.
///
/// Never opens in an in-app view. The shopper is leaving to spend money, and
/// an embedded browser hides the address bar they need in order to see who
/// they are paying.
Future<bool> openExternally(Uri target) async {
  if (await _openInOwnTask(target, requireApp: true) ||
      await _openInOwnTask(target, requireApp: false)) {
    return true;
  }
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

/// Starts [target] in its own Android task, or answers false to say it did not.
///
/// False on every other platform and on any channel failure, so the caller
/// falls through to `url_launcher` rather than losing the link: an outbound
/// click that opens nothing is worse than one that opens in the wrong task.
Future<bool> _openInOwnTask(Uri target, {required bool requireApp}) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }
  try {
    final opened = await _androidChannel.invokeMethod<bool>('openInOwnTask', {
      'url': target.toString(),
      'requireApp': requireApp,
    });
    return opened ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
