import 'package:flutter/foundation.dart';

import '../foundation/app_logger.dart';

/// Subsystem name every uncaught failure is filed under.
const _framework = 'lookta.uncaught';

/// Routes failures nobody caught into [AppLogger].
///
/// Without this, a build error inside a widget prints to the console of a
/// device nobody is holding, and an asynchronous failure on the platform
/// thread is lost entirely — which is why a crash service that is configured
/// but never handed anything reports a healthy application.
///
/// Returns a function that restores the previous handlers, so a test can
/// install these without leaking them into the test that runs next.
VoidCallback installUncaughtFailureHandlers() {
  final previousFlutterHandler = FlutterError.onError;
  final previousPlatformHandler = PlatformDispatcher.instance.onError;

  FlutterError.onError = (details) {
    // Keep the framework's own presentation: a red error box during
    // development is more useful than a silent report.
    previousFlutterHandler?.call(details);
    AppLogger.error(
      name: _framework,
      message: details.context?.toDescription() ?? 'Uncaught framework error',
      error: details.exception,
      stackTrace: details.stack ?? StackTrace.current,
      fatal: true,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error(
      name: _framework,
      message: 'Uncaught asynchronous error',
      error: error,
      stackTrace: stackTrace,
      fatal: true,
    );
    // Reporting is not handling. Claiming the error would suppress the
    // platform's own dump, and an added report must never replace the
    // presentation a developer is already reading.
    return previousPlatformHandler?.call(error, stackTrace) ?? false;
  };

  return () {
    FlutterError.onError = previousFlutterHandler;
    PlatformDispatcher.instance.onError = previousPlatformHandler;
  };
}
