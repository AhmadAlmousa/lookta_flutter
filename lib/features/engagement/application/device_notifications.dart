import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_config.dart';
import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../../core/foundation/app_logger.dart';
import '../../../core/navigation/internal_destination.dart';
import '../../auth/application/auth_controller.dart';
import '../data/push_messaging.dart';
import 'engagement_providers.dart';

/// Provides the device-messaging seam for builds that have Firebase.
final pushMessagingProvider = Provider<PushMessaging?>((ref) {
  if (!ref.watch(appConfigProvider).enableFirebase) {
    return null;
  }
  try {
    return FirebasePushMessaging.instance();
  } on Object {
    // A build flag can claim Firebase before the platform app exists. That is
    // a configuration problem, not a reason to fail the whole app.
    return null;
  }
});

/// Whether this device currently receives Lookta notifications.
///
/// Device delivery needs three things at once: a stored opt-in, an active
/// session, and a current device token. The controller reports `true` only
/// when all three hold, so the Profile switch never claims a delivery channel
/// that does not exist.
final deviceNotificationsProvider =
    AsyncNotifierProvider<DeviceNotificationsController, bool>(
      DeviceNotificationsController.new,
    );

/// Registers, refreshes, and retires this device's push token.
class DeviceNotificationsController extends AsyncNotifier<bool> {
  /// Preference key holding the shopper's opt-in.
  static const preferenceKey = 'notifications.device';

  String? _token;

  @override
  Future<bool> build() async {
    final messaging = ref.watch(pushMessagingProvider);
    final repository = ref.watch(engagementRepositoryProvider);
    final user = ref.watch(authControllerProvider).asData?.value;
    final database = ref.watch(appDatabaseProvider);

    if (messaging != null) {
      final subscription = messaging.openedDestinations().listen(_open);
      ref.onDispose(subscription.cancel);
    }

    final optedIn = await database.readPreference(preferenceKey) == 'true';
    if (!optedIn || messaging == null || repository == null || user == null) {
      return false;
    }

    final token = await messaging.token();
    if (token == null) {
      return false;
    }
    _token = token;
    await repository.registerPushToken(
      userId: user.id,
      token: token,
      platform: messaging.platform,
    );

    final refreshes = messaging.tokenRefreshes().listen((rotated) {
      _token = rotated;
      unawaited(
        repository.registerPushToken(
          userId: user.id,
          token: rotated,
          platform: messaging.platform,
        ),
      );
    });
    ref.onDispose(refreshes.cancel);
    return true;
  }

  /// Turns device delivery on or off, reporting the state actually reached.
  ///
  /// Turning it on can still end at `false` when the operating system refuses
  /// permission; the caller shows that outcome rather than a success message.
  Future<bool> setEnabled({required bool enabled}) async {
    final database = ref.read(appDatabaseProvider);
    if (!enabled) {
      await database.writePreference(preferenceKey, 'false');
      final token = _token;
      final repository = ref.read(engagementRepositoryProvider);
      if (token != null && repository != null) {
        await _ignoringFailure(() => repository.deactivatePushToken(token));
      }
      _token = null;
      state = const AsyncData(false);
      return false;
    }

    final messaging = ref.read(pushMessagingProvider);
    if (messaging == null || !await messaging.requestPermission()) {
      await database.writePreference(preferenceKey, 'false');
      state = const AsyncData(false);
      return false;
    }
    await database.writePreference(preferenceKey, 'true');
    ref.invalidateSelf();
    return future;
  }

  void _open(String? destination) {
    final path = validInternalDestination(destination);
    if (path == null) {
      return;
    }
    ref.read(appRouterProvider).go(path);
  }

  Future<void> _ignoringFailure(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stackTrace) {
      AppLogger.error(
        name: 'lookta.engagement.push',
        message: 'The device token could not be retired.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
