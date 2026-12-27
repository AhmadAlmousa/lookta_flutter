import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/lookta_app.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/theme_controller.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shopper navigation adapts from phone bar to expanded rail', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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
          editorialContentSchemesProvider.overrideWith(
            (ref) => LooktaTheme.fallbackSchemes,
          ),
        ],
        child: const LooktaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('compact-shopper-navigation')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('adaptive-shopper-navigation-rail')),
      findsNothing,
    );

    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('compact-shopper-navigation')),
      findsNothing,
    );
    final railFinder = find.byKey(
      const ValueKey('adaptive-shopper-navigation-rail'),
    );
    expect(railFinder, findsOneWidget);
    expect(tester.widget<NavigationRail>(railFinder).extended, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });
}
