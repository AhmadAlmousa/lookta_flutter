import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runtime configuration injected by CI with `--dart-define-from-file`.
class AppConfig {
  /// Creates immutable application configuration.
  const AppConfig({
    required this.environmentName,
    required this.siteUrl,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    required this.enableFirebase,
  });

  /// Reads public configuration from compile-time environment values.
  const AppConfig.fromEnvironment()
    : environmentName = const String.fromEnvironment(
        'LOOKTA_ENVIRONMENT',
        defaultValue: 'development',
      ),
      siteUrl = const String.fromEnvironment(
        'LOOKTA_SITE_URL',
        defaultValue: 'http://localhost:3000',
      ),
      supabaseUrl = const String.fromEnvironment('LOOKTA_SUPABASE_URL'),
      supabasePublishableKey = const String.fromEnvironment(
        'LOOKTA_SUPABASE_PUBLISHABLE_KEY',
      ),
      enableFirebase = const bool.fromEnvironment('LOOKTA_ENABLE_FIREBASE');

  /// Human-readable environment identifier.
  final String environmentName;

  /// Public catalog and verified App Links origin.
  final String siteUrl;

  /// Supabase project URL for the selected environment.
  final String supabaseUrl;

  /// Public Supabase publishable key.
  final String supabasePublishableKey;

  /// Whether this flavor has generated Firebase configuration.
  final bool enableFirebase;

  /// Whether remote Supabase services can be initialized.
  bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}

/// Provides public runtime configuration to the application.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw StateError('AppConfig must be overridden at the root.'),
);
