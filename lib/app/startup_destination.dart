import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/navigation/internal_destination.dart';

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
    final platformDestination = validInternalDestination(
      WidgetsBinding.instance.platformDispatcher.defaultRouteName,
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
