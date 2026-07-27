import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/engagement/application/device_notifications.dart';
import 'package:lookta/features/engagement/data/push_messaging.dart';

const _user = AppUser(id: 'user-1', email: 'shopper@lookta.test');

void main() {
  late AppDatabase database;
  late _FakeMessaging messaging;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    messaging = _FakeMessaging();
  });

  tearDown(() => database.close());

  ProviderContainer container({AppUser? user = _user}) {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environmentName: 'test',
            siteUrl: 'https://lookta.test',
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableFirebase: false,
          ),
        ),
        appDatabaseProvider.overrideWithValue(database),
        pushMessagingProvider.overrideWithValue(messaging),
        authControllerProvider.overrideWith(() => _FakeAuthController(user)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('device delivery stays off until the shopper opts in', () async {
    final ref = container();

    expect(await ref.read(deviceNotificationsProvider.future), isFalse);
    expect(messaging.permissionRequests, 0);
  });

  test('a refused permission does not claim a delivery channel', () async {
    messaging.granted = false;
    final ref = container();
    await ref.read(deviceNotificationsProvider.future);

    final enabled = await ref
        .read(deviceNotificationsProvider.notifier)
        .setEnabled(enabled: true);

    expect(enabled, isFalse);
    expect(messaging.permissionRequests, 1);
    expect(
      await database.readPreference(
        DeviceNotificationsController.preferenceKey,
      ),
      'false',
    );
  });

  test('opting in without a session cannot register a token', () async {
    final ref = container(user: null);
    await ref.read(deviceNotificationsProvider.future);

    final enabled = await ref
        .read(deviceNotificationsProvider.notifier)
        .setEnabled(enabled: true);

    // Permission was granted and the choice was stored, but there is no
    // account to attach the token to, so delivery is honestly reported off.
    expect(messaging.permissionRequests, 1);
    expect(enabled, isFalse);
    expect(
      await database.readPreference(
        DeviceNotificationsController.preferenceKey,
      ),
      'true',
    );
  });

  test('opting out clears the stored choice', () async {
    final ref = container();
    await ref.read(deviceNotificationsProvider.future);
    await database.writePreference(
      DeviceNotificationsController.preferenceKey,
      'true',
    );

    final enabled = await ref
        .read(deviceNotificationsProvider.notifier)
        .setEnabled(enabled: false);

    expect(enabled, isFalse);
    expect(
      await database.readPreference(
        DeviceNotificationsController.preferenceKey,
      ),
      'false',
    );
  });
}

class _FakeMessaging implements PushMessaging {
  var granted = true;
  var permissionRequests = 0;
  final _opened = StreamController<String?>.broadcast();

  @override
  String get platform => 'android';

  @override
  Future<bool> requestPermission() async {
    permissionRequests += 1;
    return granted;
  }

  @override
  Future<String?> token() async => 'device-token';

  @override
  Stream<String> tokenRefreshes() => const Stream<String>.empty();

  @override
  Stream<String?> openedDestinations() => _opened.stream;
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this.user);

  final AppUser? user;

  @override
  AppUser? build() => user;
}
