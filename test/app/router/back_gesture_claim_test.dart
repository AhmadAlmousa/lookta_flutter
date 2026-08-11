import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/lookta_app.dart';
import 'package:lookta/core/database/app_database.dart';

/// Lookta must never let Android answer back on its behalf.
///
/// Since Android 13 the platform routes the gesture into Flutter only while the
/// framework has claimed it through `SystemNavigator.setFrameworkHandlesBack`.
/// Every `PopScope` in this app is therefore dead code unless that claim is
/// standing: Android finishes the activity itself and no Dart runs.
///
/// The regression this pins is subtle and cost two failed attempts at the same
/// bug. Each shell puts its `PopScope` *above* a nested navigator that holds a
/// single page. That navigator cannot pop and hosts no `PopScope`, so it
/// announces "nothing to handle"; `Navigator`'s own listener forwards that
/// unchanged while the root navigator also cannot pop, and the platform's last
/// word becomes `false`. `popRoute` was correct throughout — it was never
/// called. So the assertion here is on the claim itself rather than on
/// `popRoute`, which is what the previous test could only reach.
void main() {
  testWidgets('the back claim survives moving between shell destinations', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final claims = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          claims.add(call.arguments as bool);
        }
        return null;
      },
    );
    // The claim is suppressed entirely until the app is resumed, so a test
    // that never says so would pass against any implementation.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(
              environmentName: 'test',
              siteUrl: 'https://lookta.example',
              supabaseUrl: '',
              supabasePublishableKey: '',
              enableFirebase: false,
            ),
          ),
          appDatabaseProvider.overrideWithValue(database),
        ],
        child: const LooktaApp(),
      ),
    );
    await tester.pumpAndSettle();
    check(
      claims,
      because: 'the app claims back before it is ever pressed',
    ).isNotEmpty();
    check(
      claims.last,
      because: 'the shopper shell asks before leaving',
    ).isTrue();

    // Switching branch rebuilds a nested navigator, which is the moment the
    // claim used to be dropped.
    final router = GoRouter.of(tester.element(find.byType(Navigator).first));
    router.go('/likes');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    check(
      claims.last,
      because: 'a branch switch must not surrender back',
    ).isTrue();

    // Home holds a continuously running animation, so this settles by frames
    // rather than by quiescence.
    router.go('/');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    check(
      claims.last,
      because: 'returning home must not surrender back',
    ).isTrue();

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await database.close();
  });
}
