import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_config.dart';
import 'app/lookta_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const config = AppConfig.fromEnvironment();
  await _initializeOptionalServices(config);

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const LooktaApp(),
    ),
  );
}

Future<void> _initializeOptionalServices(AppConfig config) async {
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
    return;
  }

  try {
    await Firebase.initializeApp();
  } on Object catch (error, stackTrace) {
    developer.log(
      'Firebase configuration is not available for this build.',
      name: 'lookta.bootstrap',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
