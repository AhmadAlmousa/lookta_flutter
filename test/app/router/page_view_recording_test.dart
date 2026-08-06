import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/lookta_app.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/engagement/application/page_event_providers.dart';
import 'package:lookta/features/engagement/data/page_event_repository.dart';
import 'package:lookta/features/engagement/domain/page_event.dart';

/// The router is the only place that sees every arrival, so this is where the
/// funnel rule is held: a shopper surface counts once, and the workspace and
/// the console never count at all.
void main() {
  testWidgets('only the shopper funnel is counted', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final recorded = <PageEvent>[];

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
          pageEventRepositoryProvider.overrideWithValue(
            PageEventRepository(database, (event) async {
              recorded.add(event);
              return true;
            }),
          ),
        ],
        child: const LooktaApp(),
      ),
    );
    await _settle(tester);

    // Arriving at the start of the app is the first page view.
    check(recorded.map((event) => event.kind)).deepEquals([PageKind.home]);

    final router = GoRouter.of(tester.element(find.byType(Navigator).first));

    router.go('/likes');
    await _settle(tester);
    check(
      recorded.map((event) => event.kind),
    ).deepEquals([PageKind.home, PageKind.likes]);

    // Returning to a surface already seen is the same visit.
    router.go('/');
    await _settle(tester);
    router.go('/likes');
    await _settle(tester);
    check(recorded).length.equals(2);

    router.go('/admin');
    await _settle(tester);
    router.go('/curator');
    await _settle(tester);
    check(recorded).length.equals(2);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await database.close();
  });
}

/// Drains the real event loop before settling, so the local database reads the
/// recorder waits on can complete under the test binding's fake clock.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  try {
    await tester.pumpAndSettle(
      const Duration(milliseconds: 50),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
  } on FlutterError {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
