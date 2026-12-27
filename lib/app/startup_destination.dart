import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/navigation/internal_destination.dart';
import 'app_config.dart';

/// Holds the validated route selected before the application shell starts.
final initialAppLocationProvider =
    NotifierProvider<InitialAppLocationController, String>(
      InitialAppLocationController.new,
    );

/// Coordinates platform, recovered, and inbound-share startup destinations.
class InitialAppLocationController extends Notifier<String> {
  var _hasPlatformRoute = false;
  var _hasExplicitRoute = false;

  @override
  String build() {
    // A cold start from a link hands us the intent's whole URI, so this is one
    // of the two doors an App Link or a `lookta://` address comes through.
    final platformDestination = inboundDestination(
      WidgetsBinding.instance.platformDispatcher.defaultRouteName,
      siteUrl: ref.watch(appConfigProvider).siteUrl,
    );
    _hasPlatformRoute =
        platformDestination != null && platformDestination != '/';
    return platformDestination ?? '/';
  }

  /// Restores a destination unless a platform or inbound route takes priority.
  void restore(String? destination) {
    if (_hasPlatformRoute || _hasExplicitRoute) {
      return;
    }
    state = validInternalDestination(destination) ?? state;
  }

  /// Selects a trusted inbound destination, such as an AliExpress share.
  void select(String destination) {
    final validDestination = validInternalDestination(destination);
    if (validDestination == null) {
      return;
    }
    _hasExplicitRoute = true;
    state = validDestination;
  }
}
