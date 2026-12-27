import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/foundation/app_logger.dart';
import '../core/navigation/pending_destination_repository.dart';
import '../core/observability/performance_tracer.dart';
import '../features/auth/application/auth_controller.dart';
import 'settings/app_settings_repository.dart';
import 'startup_destination.dart';
import 'theme/theme_controller.dart';

/// Restores safe local state before the main application shell is built.
final appStartupProvider = FutureProvider<void>((ref) async {
  // Startup restoration runs before the first frame, so a regression here is
  // invisible from the interface: it only ever looks like a slow launch.
  await ref
      .read(performanceTracerProvider)
      .trace('app_startup', () => _restore(ref));
  await ref.read(authControllerProvider.future);
});

Future<void> _restore(Ref ref) async {
  try {
    // The platform locale seeds market preferences on a first run only; a
    // stored choice always wins, so changing device region never overrides it.
    final settingsFuture = ref
        .read(appSettingsRepositoryProvider)
        .read(deviceLocale: WidgetsBinding.instance.platformDispatcher.locale);
    final pendingDestinationFuture = ref
        .read(pendingDestinationRepositoryProvider)
        .read();
    final settings = await settingsFuture;
    final pendingDestination = await pendingDestinationFuture;
    await ref.read(appDatabaseProvider).readLikedProductIds();
    ref
        .read(localeControllerProvider.notifier)
        .restore(Locale(settings.languageCode));
    ref.read(themeModeControllerProvider.notifier).restore(settings.themeMode);
    ref
        .read(themeColorSourceControllerProvider.notifier)
        .restore(settings.themeColorSource);
    ref
        .read(displayCurrencyControllerProvider.notifier)
        .restore(settings.displayCurrency);
    ref
        .read(shippingCountryControllerProvider.notifier)
        .restore(settings.shippingCountry);
    ref.read(initialAppLocationProvider.notifier).restore(pendingDestination);
  } on Object catch (error, stackTrace) {
    AppLogger.error(
      name: 'lookta.startup',
      message:
          'Device settings could not be restored; safe defaults will be used.',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
