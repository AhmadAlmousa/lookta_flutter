import 'package:integration_test/integration_test.dart';

import 'journeys/account.dart' as account;
import 'journeys/admin_console.dart' as admin_console;
import 'journeys/curator_studio.dart' as curator_studio;
import 'journeys/engagement.dart' as engagement;
import 'journeys/navigation.dart' as navigation;
import 'journeys/role_transitions.dart' as role_transitions;
import 'journeys/scrapbook.dart' as scrapbook;
import 'journeys/shopper.dart' as shopper;

/// Runs every journey on a real device or emulator.
///
/// `flutter test integration_test` needs a connected device, so the same
/// journeys also run headless from `test/journeys_test.dart`, which is what
/// CI executes on a device-less runner. Both entry points call the same
/// journey libraries; neither holds test code of its own.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  role_transitions.main();
  engagement.main();
  navigation.main();
  account.main();
  admin_console.main();
  curator_studio.main();
  scrapbook.main();
  shopper.main();
}
