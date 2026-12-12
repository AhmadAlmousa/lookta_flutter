import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// The device-messaging surface the engagement feature actually needs.
///
/// Firebase Messaging is unavailable in tests and in the no-credentials demo
/// build, so the controller depends on this narrow seam instead of the plugin.
abstract class PushMessaging {
  /// Asks the operating system for permission, reporting whether it was given.
  Future<bool> requestPermission();

  /// Current device token, or `null` when the device has none.
  Future<String?> token();

  /// Tokens issued after a rotation.
  Stream<String> tokenRefreshes();

  /// Internal paths carried by notifications the shopper opened.
  ///
  /// The first event is the notification that launched the app, when there was
  /// one, so a cold start from a notification is not lost.
  Stream<String?> openedDestinations();

  /// This device's `push_tokens.platform` value.
  String get platform;
}

/// [PushMessaging] backed by the Firebase Messaging plugin.
class FirebasePushMessaging implements PushMessaging {
  /// Creates a messaging seam over [_messaging].
  FirebasePushMessaging(this._messaging);

  /// Creates a seam over the default Firebase Messaging instance.
  factory FirebasePushMessaging.instance() =>
      FirebasePushMessaging(FirebaseMessaging.instance);

  final FirebaseMessaging _messaging;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => true,
      _ => false,
    };
  }

  // The replacements, register() and onRegistered, hand out a Firebase
  // Installation ID. The push sender addresses registration tokens, so keep
  // the token API until the backend accepts Installation IDs.
  @override
  // ignore: deprecated_member_use
  Future<String?> token() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> tokenRefreshes() => _messaging.onTokenRefresh;

  @override
  Stream<String?> openedDestinations() async* {
    yield _destination(await _messaging.getInitialMessage());
    yield* FirebaseMessaging.onMessageOpenedApp.map(_destination);
  }

  @override
  String get platform => switch (defaultTargetPlatform) {
    _ when kIsWeb => 'web',
    TargetPlatform.iOS || TargetPlatform.macOS => 'ios',
    _ => 'android',
  };

  String? _destination(RemoteMessage? message) =>
      message?.data['internal_path'] as String?;
}
