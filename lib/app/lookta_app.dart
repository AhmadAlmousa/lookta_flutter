import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_handler/share_handler.dart';

import '../core/incoming_share/incoming_share_coordinator.dart';
import '../core/navigation/internal_destination.dart';
import '../core/navigation/pending_destination_repository.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/engagement/application/device_notifications.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_startup.dart';
import 'router/app_router.dart';
import 'startup_destination.dart';
import 'theme/lookta_theme.dart';
import 'theme/theme_controller.dart';

/// Root widget for the Lookta application.
class LooktaApp extends ConsumerStatefulWidget {
  /// Creates the root application.
  const LooktaApp({super.key});

  @override
  ConsumerState<LooktaApp> createState() => _LooktaAppState();
}

class _LooktaAppState extends ConsumerState<LooktaApp>
    with WidgetsBindingObserver {
  late final IncomingShareCoordinator _shareCoordinator;
  bool _shareReady = false;
  var _initialDestinationCleared = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shareCoordinator = IncomingShareCoordinator(ShareHandler.instance);
    _restoreIncomingShare();
  }

  Future<void> _restoreIncomingShare() async {
    await _shareCoordinator.start((uri) {
      final destination = _curatorNewProductLocation(uri);
      if (!_shareReady) {
        ref.read(initialAppLocationProvider.notifier).select(destination);
        unawaited(
          ref.read(pendingDestinationRepositoryProvider).save(destination),
        );
        return;
      }
      unawaited(_handleDestination(destination));
    });
    if (mounted) {
      setState(() => _shareReady = true);
    }
  }

  String _curatorNewProductLocation(Uri uri) => Uri(
    path: '/curator/new',
    queryParameters: {'url': uri.toString()},
  ).toString();

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    final destination = validInternalDestination(
      routeInformation.uri.toString(),
    );
    if (destination == null) {
      return Future<bool>.value(false);
    }
    unawaited(_handleDestination(destination));
    return Future<bool>.value(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(authControllerProvider.notifier).refresh();
    }
  }

  Future<void> _handleDestination(String destination) async {
    await ref.read(pendingDestinationRepositoryProvider).save(destination);
    if (!_shareReady) {
      ref.read(initialAppLocationProvider.notifier).select(destination);
      return;
    }
    if (!mounted) {
      return;
    }
    ref.read(appRouterProvider).go(destination);
    await ref.read(pendingDestinationRepositoryProvider).clear();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_shareCoordinator.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startup = ref.watch(appStartupProvider);
    if (!_shareReady || startup.isLoading) {
      return const _StartupSplash();
    }
    final router = ref.watch(appRouterProvider);
    // Kept alive here so device-token registration and notification taps work
    // wherever the shopper happens to be, not only on the Profile screen.
    ref.watch(deviceNotificationsProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    _clearInitialDestination();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Lookta',
      theme: LooktaTheme.light,
      darkTheme: LooktaTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }

  void _clearInitialDestination() {
    if (_initialDestinationCleared) {
      return;
    }
    _initialDestinationCleared = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(pendingDestinationRepositoryProvider).clear());
    });
  }
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: LooktaTheme.light,
      darkTheme: LooktaTheme.dark,
      home: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
