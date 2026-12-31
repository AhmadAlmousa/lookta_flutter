import 'package:flutter_test/flutter_test.dart';

import '../integration_test/journeys/account.dart' as account;
import '../integration_test/journeys/admin_console.dart' as admin_console;
import '../integration_test/journeys/curator_studio.dart' as curator_studio;
import '../integration_test/journeys/engagement.dart' as engagement;
import '../integration_test/journeys/navigation.dart' as navigation;
import '../integration_test/journeys/role_transitions.dart' as role_transitions;
import '../integration_test/journeys/scrapbook.dart' as scrapbook;
import '../integration_test/journeys/shopper.dart' as shopper;

/// Runs the whole-app journeys headless, under the ordinary test binding.
///
/// `flutter test integration_test` refuses to start without a connected
/// device, so the journeys live in libraries that both entry points call:
/// this one for CI and local runs, and `integration_test/app_test.dart` for a
/// device or emulator. Keeping them in one place means a device run can never
/// silently cover more than the run everybody else does.
void main() {
  group('role transitions', role_transitions.main);
  group('engagement', engagement.main);
  group('navigation', navigation.main);
  group('account', account.main);
  group('admin console', admin_console.main);
  group('curator studio', curator_studio.main);
  group('scrapbook', scrapbook.main);
  group('shopper', shopper.main);
}
