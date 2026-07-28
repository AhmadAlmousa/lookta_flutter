import 'dart:async';

import 'package:lookta/features/engagement/data/push_messaging.dart';

/// A device-messaging seam the journey drives by hand.
///
/// [deliver] is how a journey models the shopper tapping a device
/// notification, which is the one engagement path that cannot be reached
/// through the widget tree.
class FakePushMessaging implements PushMessaging {
  final _opened = StreamController<String?>.broadcast();
  final _rotations = StreamController<String>.broadcast();

  /// Whether the operating system grants notification permission.
  bool permissionGranted = true;

  /// The token this device reports, or `null` when it has none.
  String? deviceToken = 'device-token-1';

  @override
  String get platform => 'android';

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<String?> token() async => deviceToken;

  @override
  Stream<String> tokenRefreshes() => _rotations.stream;

  @override
  Stream<String?> openedDestinations() => _opened.stream;

  /// Delivers a tapped notification carrying [destination].
  void deliver(String? destination) => _opened.add(destination);

  /// Issues a rotated device token.
  void rotateToken(String token) {
    deviceToken = token;
    _rotations.add(token);
  }

  /// Releases both streams.
  Future<void> dispose() async {
    await _opened.close();
    await _rotations.close();
  }
}
