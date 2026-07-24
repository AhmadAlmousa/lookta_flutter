import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/lookta_app.dart';
import 'package:lookta/core/database/app_database.dart';

void main() {
  testWidgets('shopper navigation switches from phone bar to mirrored header', (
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
        ],
        child: const LooktaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('compact-shopper-navigation')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('wide-shopper-header')), findsNothing);

    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('compact-shopper-navigation')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('wide-shopper-header')), findsOneWidget);
    final wordmark = tester.getCenter(find.text('لُقطة').first);
    final profile = tester.getCenter(find.text('الحساب').first);
    expect(wordmark.dx, greaterThan(profile.dx));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });
}
