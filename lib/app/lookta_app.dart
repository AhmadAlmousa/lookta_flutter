import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_handler/share_handler.dart';

import '../core/incoming_share/incoming_share_coordinator.dart';
import '../core/navigation/internal_destination.dart';
import '../core/navigation/pending_destination_repository.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/engagement/application/device_notifications.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_config.dart';
import 'app_startup.dart';
import 'router/app_router.dart';
import 'settings/app_settings.dart';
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
  bool? _wallpaperColorsAvailable;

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
    // The other door a link comes through: this one fires while Lookta is
    // already running, which — with `singleTask` — is how a re-authorization
    // redirect reaches an operator who never closed the app.
    final destination = inboundDestination(
      routeInformation.uri.toString(),
      siteUrl: ref.read(appConfigProvider).siteUrl,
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
    final themeColorSource = ref.watch(themeColorSourceControllerProvider);
    final contentSchemes = ref.watch(editorialContentSchemesProvider);
    _clearInitialDestination();

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final wallpaperAvailable = lightDynamic != null && darkDynamic != null;
        _reportWallpaperColorAvailability(wallpaperAvailable);
        final useWallpaper =
            themeColorSource == ThemeColorSource.wallpaper &&
            wallpaperAvailable;
        final schemes = useWallpaper
            ? LooktaColorSchemes(
                light: lightDynamic.harmonized(),
                dark: darkDynamic.harmonized(),
              )
            : contentSchemes;
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Lookta',
          theme: LooktaTheme.build(
            colorScheme: schemes.light,
            languageCode: locale.languageCode,
          ),
          darkTheme: LooktaTheme.build(
            colorScheme: schemes.dark,
            languageCode: locale.languageCode,
          ),
          themeMode: themeMode,
          themeAnimationStyle: const AnimationStyle(
            duration: Duration(milliseconds: 500),
            reverseDuration: Duration(milliseconds: 500),
            curve: Cubic(0.2, 0, 0, 1),
            reverseCurve: Cubic(0.3, 0, 1, 1),
          ),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          // Listed here rather than taken from `AppLocalizations`: a Flutter
          // older than 3.50.2 generates that list with the deprecated
          // delegates, which leave Material text in English.
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          // `croppy` still builds on the framework's deprecated Material
          // library, which cannot see this app's theme or localizations
          // without the bridge. Remove it once `croppy` moves to
          // `material_ui`.
          builder: (context, child) =>
              // ignore: deprecated_member_use
              MaterialUiCompatibilityBridge(child: child!),
          onNavigationNotification: _handlesBack,
          routerConfig: router,
        );
      },
    );
  }

  void _reportWallpaperColorAvailability(bool available) {
    if (_wallpaperColorsAvailable == available) return;
    _wallpaperColorsAvailable = available;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(wallpaperColorAvailabilityProvider.notifier)
          .setAvailable(available);
    });
  }

  /// Tells Android that Lookta answers the back gesture, everywhere.
  ///
  /// This is the fix for back closing the app from a console or Studio
  /// subpage, and the reason two earlier attempts at that bug did not work:
  /// they made `popRoute` answer correctly, and `popRoute` was never called.
  ///
  /// Since Android 13, and by default for the SDK level this app targets, the
  /// platform only routes back into Flutter when the framework has claimed the
  /// gesture through `SystemNavigator.setFrameworkHandlesBack`. The default
  /// implementation of this callback forwards whatever the innermost
  /// [Navigator] last said — and every shell in this app puts a nested
  /// navigator holding exactly one page under a `PopScope` that lives *above*
  /// it. That navigator cannot pop and hosts no `PopScope` of its own, so it
  /// reported "nothing to handle", `Navigator`'s own listener passes that
  /// upward unchanged whenever the root navigator also cannot pop, and the last
  /// word Android heard was `false`. Android then finished the activity itself
  /// and no Lookta code ran at all.
  ///
  /// Answering `true` unconditionally is honest here rather than merely
  /// convenient: every shell blocks the pop and routes it somewhere, and where
  /// nothing does, `WidgetsBinding.handlePopRoute` falls through to
  /// `SystemNavigator.pop()` — the same exit Android would have performed. The
  /// cost is the platform's predictive-back preview animation, which a
  /// `PopScope` that refuses to pop already suppresses.
  bool _handlesBack(NavigationNotification notification) {
    SystemNavigator.setFrameworkHandlesBack(true);
    return true;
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
