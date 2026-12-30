import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/lookta_app.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/account/application/account_providers.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/engagement/application/device_notifications.dart';
import 'package:lookta/features/engagement/application/engagement_providers.dart';
import 'package:lookta/features/operations/application/ali_ingest_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_account.dart';
import 'fake_admin.dart';
import 'fake_ali_ingest.dart';
import 'fake_auth.dart';
import 'fake_curator.dart';
import 'fake_engagement.dart';
import 'fake_push.dart';
import 'fake_saved_products.dart';

export 'fake_account.dart';
export 'fake_admin.dart';
export 'fake_ali_ingest.dart';
export 'fake_auth.dart';
export 'fake_curator.dart';
export 'fake_engagement.dart';
export 'fake_push.dart';
export 'fake_saved_products.dart';

/// Boots the real application over in-memory backends.
///
/// The journeys exercise the shipped widget tree, router, guards, and local
/// database. Only the remote boundaries are replaced, and each is replaced at
/// its own repository interface rather than at the provider that reads it, so
/// the guards, parsing, and failure mapping in between still run for real.
class AppHarness {
  AppHarness._({
    required this.tester,
    required this.config,
    required this.database,
    required this.auth,
    required this.account,
    required this.engagement,
    required this.admin,
    required this.curator,
    required this.aliIngest,
    required this.push,
    required this.savedProducts,
  });

  /// A build with no remote credentials.
  ///
  /// The delivery order requires every phase to pass on the demo build as
  /// well as a configured one, so this is the default the journeys run under.
  static const demoConfig = AppConfig(
    environmentName: 'integration',
    siteUrl: 'https://lookta.test',
    supabaseUrl: '',
    supabasePublishableKey: '',
    enableFirebase: false,
  );

  /// Boots the app and waits for the startup gate to open.
  static Future<AppHarness> start(
    WidgetTester tester, {
    AppConfig config = demoConfig,
    AppDatabase? database,
    FakeAuthRepository? auth,
    FakeAccountRepository? account,
    FakeEngagementRepository? engagement,
    FakeAdminRepository? admin,
    FakeCuratorRepository? curator,
    FakeAliIngestRepository? aliIngest,
    FakePushMessaging? push,
    FakeSavedProductsRepository? savedProducts,
  }) async {
    final harness = AppHarness._(
      tester: tester,
      config: config,
      database: database ?? AppDatabase(NativeDatabase.memory()),
      auth: auth ?? FakeAuthRepository(),
      account: account ?? FakeAccountRepository(),
      engagement: engagement ?? FakeEngagementRepository(),
      admin: admin ?? FakeAdminRepository(),
      curator: curator ?? FakeCuratorRepository(),
      aliIngest: aliIngest ?? FakeAliIngestRepository(),
      push: push ?? FakePushMessaging(),
      savedProducts: savedProducts ?? FakeSavedProductsRepository(),
    );
    _stubPlatformChannels();
    addTearDown(harness._dispose);
    await harness._pump();
    return harness;
  }

  /// Answers the platform plugins the way a device would.
  ///
  /// These are not product behaviour, so leaving them unanswered only
  /// produces `MissingPluginException`s that say nothing about the app:
  /// incoming share reports nothing shared, and the storage directories the
  /// image cache asks for resolve to a scratch directory.
  static void _stubPlatformChannels() {
    const share = 'com.shoutsocial.share_handler';
    final scratch = Directory.systemTemp.createTempSync('lookta_journey');
    addTearDown(() => scratch.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel(share),
        (call) async => null,
      )
      ..setMockStreamHandler(
        const EventChannel('$share/sharedMediaStream'),
        MockStreamHandler.inline(onListen: (arguments, events) {}),
      )
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => scratch.path,
      );
  }

  /// The driver this journey runs on.
  final WidgetTester tester;

  /// Public runtime configuration this run booted with.
  final AppConfig config;

  /// Local database, shared across every restart within one journey.
  final AppDatabase database;

  /// The session the app restores on boot.
  final FakeAuthRepository auth;

  /// Server-authoritative role and active state.
  final FakeAccountRepository account;

  /// Monitoring and messaging state, kept the way a server would keep it.
  final FakeEngagementRepository engagement;

  /// Catalogue governance state for administrator journeys.
  final FakeAdminRepository admin;

  /// The editorial workflow the signed-in curator owns.
  ///
  /// Empty by default, so a journey that never authors anything sees the same
  /// workspace a curator with no products would.
  final FakeCuratorRepository curator;

  /// The `ali-ingest` source preview, answering only for a seeded source.
  final FakeAliIngestRepository aliIngest;

  /// Device messaging, so a tapped push can be delivered by hand.
  final FakePushMessaging push;

  /// The account's own shortlist, once one exists to migrate into.
  final FakeSavedProductsRepository savedProducts;

  Future<void> _pump() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          appDatabaseProvider.overrideWithValue(database),
          authRepositoryProvider.overrideWithValue(auth),
          accountRepositoryProvider.overrideWithValue(account),
          engagementRepositoryProvider.overrideWithValue(engagement),
          adminRepositoryProvider.overrideWithValue(admin),
          curatorRepositoryProvider.overrideWithValue(curator),
          aliIngestRepositoryProvider.overrideWithValue(aliIngest),
          pushMessagingProvider.overrideWithValue(push),
          savedProductsRepositoryProvider.overrideWithValue(savedProducts),
        ],
        child: const LooktaApp(),
      ),
    );
    await settle();
  }

  /// Tears the app down and boots it again over the same stored state.
  ///
  /// This is what "survives a restart" has to mean for a client that keeps
  /// durable state in its own database and account state on a server: both
  /// outlive the widget tree, and nothing else may.
  Future<void> restart() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await _pump();
  }

  /// Delivers the platform "app resumed" signal.
  ///
  /// The root widget rechecks the restored session here, so this is how a
  /// journey asserts that state survives an authentication refresh.
  Future<void> resume() async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/lifecycle',
      const StringCodec().encodeMessage('AppLifecycleState.resumed'),
      (_) {},
    );
    await settle();
  }

  /// Presses the platform back control, the way Android's gesture does.
  ///
  /// This is the same channel the engine uses, so it runs the real
  /// `PopScope` handlers rather than calling a navigator directly — which is
  /// the whole point, since those handlers are what decide where back goes.
  Future<void> pressBack() async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
      (_) {},
    );
    await settle();
  }

  /// Opens [location] the way a deep link or a tapped push does.
  Future<void> openDeepLink(String location) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', <String, Object?>{
          'location': location,
        }),
      ),
      (_) {},
    );
    await settle();
  }

  /// Pumps until nothing is animating, tolerating never-settling surfaces.
  ///
  /// The real event loop is drained first: Drift's query streams complete
  /// there, and the test binding's fake clock never advances it, so a screen
  /// reading local state would otherwise sit in its loading state forever.
  ///
  /// The settle itself is bounded because several surfaces run an ambient
  /// animation; an unbounded `pumpAndSettle` hangs on screens that are
  /// perfectly healthy.
  Future<void> settle() async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 50),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
    } on FlutterError {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// Scrolls the page down until something matching [finder] is built.
  ///
  /// Home builds its rows as they come into view, so a product below the
  /// cover does not exist yet when the page opens.
  Future<void> scrollTo(Finder finder) async {
    final page = find.byType(CustomScrollView).first;
    for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
      await tester.drag(page, const Offset(0, -300));
      await settle();
    }
  }

  /// Scrolls [finder] into view and taps it.
  ///
  /// The console surfaces are longer than the test viewport, so a plain tap
  /// silently misses a control that is only below the fold — a false failure
  /// that says nothing about the product.
  Future<void> tap(Finder finder) async {
    if (finder.evaluate().isNotEmpty &&
        find
            .ancestor(of: finder, matching: find.byType(Scrollable))
            .evaluate()
            .isNotEmpty) {
      await tester.ensureVisible(finder);
      await settle();
    }
    await tester.tap(finder);
    await settle();
  }

  /// The router's current location.
  String get location => GoRouter.of(_context).state.uri.toString();

  /// The localized copy the app is actually rendering.
  ///
  /// The product's default language is Arabic, so a journey that hard-coded
  /// English strings would assert against a screen no shopper sees by
  /// default. Reading the bundle keeps every assertion language-independent.
  AppLocalizations get l10n => AppLocalizations.of(_context);

  Element get _context => tester.element(find.byType(Navigator).first);

  /// Runs out the background work a journey started but never asserts on.
  ///
  /// The image cache reads its index from a real sqlite file and then
  /// schedules a housekeeping sweep ten seconds out. Both steps are
  /// asynchronous, so the sweep can be scheduled well after the navigation
  /// that caused it, and a journey that visits enough screens ends its body
  /// with the sweep still pending — which fails the test.
  ///
  /// This has to be called from the test body. The pending-timer check runs
  /// at the end of the body, *before* `tearDown`, so draining in teardown is
  /// always too late. Each sweep gives the sqlite read real time to land and
  /// then advances the fake clock past the ten seconds it asks for; the loop
  /// covers a read that only schedules its timer once an earlier one fired.
  Future<void> drainBackgroundWork() async {
    for (var sweep = 0; sweep < 3; sweep++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(seconds: 11));
    }
  }

  Future<void> _dispose() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await push.dispose();
    await auth.dispose();
    await database.close();
  }
}
