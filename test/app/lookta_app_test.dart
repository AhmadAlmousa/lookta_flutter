import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/lookta_app.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('starts Arabic-first and opens the dedicated search route', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());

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

    expect(find.text('أشياء تستحق أن تُلاحظ.'), findsOneWidget);
    expect(find.text('استكشف'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-search-bar')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('catalog-search-field')), findsOneWidget);
    // The app bar names the page; the heading and standfirst that used to
    // repeat it are gone, so the field is what the route lands on.
    expect(find.text('بحث'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await database.close();
  });
}
