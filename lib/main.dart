import 'dart:developer' as developer;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_config.dart';
import 'app/lookta_app.dart';
import 'core/foundation/app_logger.dart';
import 'core/observability/crashlytics_error_reporter.dart';
import 'core/observability/performance_tracer.dart';
import 'core/observability/uncaught_failures.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Installed before anything else can fail: a failure during service
  // initialization is exactly the kind this build has never been able to see.
  installUncaughtFailureHandlers();

  const config = AppConfig.fromEnvironment();
  final tracer = await _initializeOptionalServices(config);

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        performanceTracerProvider.overrideWithValue(tracer),
      ],
      child: const LooktaApp(),
    ),
  );
}

/// Starts the services this flavor was built with and returns its tracer.
///
/// Diagnostics follow Firebase: a flavor without Firebase configuration
/// reports and measures nothing, which is what the credential-free demo build
/// wants.
Future<PerformanceTracer> _initializeOptionalServices(AppConfig config) async {
  if (config.hasSupabase) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  if (!config.enableFirebase) {
    return const NoopPerformanceTracer();
  }

  try {
    await Firebase.initializeApp();
    // Before any Gemini call. The assisted surfaces reach the model straight
    // from the device, so the Firebase identity in the APK is the only thing
    // standing between a stolen config and our Gemini quota — App Check is what
    // makes that identity provable. Debug builds use a token you register once
    // in the console; release builds attest through Play Integrity.
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? AndroidDebugProvider()
          : AndroidPlayIntegrityProvider(),
    );
    AppLogger.install(CrashlyticsErrorReporter.forFirebase());
    return FirebasePerformanceTracer.forFirebase();
  } on Object catch (error, stackTrace) {
    // Reported through `developer.log` rather than `AppLogger`, because the
    // reporter this failure would be sent to is the one that just failed to
    // start.
    developer.log(
      'Firebase configuration is not available for this build.',
      name: 'lookta.bootstrap',
      error: error,
      stackTrace: stackTrace,
    );
    return const NoopPerformanceTracer();
  }
}
