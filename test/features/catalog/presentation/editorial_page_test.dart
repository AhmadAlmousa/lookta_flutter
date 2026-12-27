import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/application/discovery_providers.dart';
import 'package:lookta/features/catalog/data/demo_discovery_repository.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';
import 'package:lookta/features/catalog/presentation/pages/editorial_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('category renders real metadata, count, filters, and products', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _EditorialHarness(
        child: EditorialPage(
          kind: EditorialKind.category,
          identifier: 'lighting',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lighting'), findsWidgets);
    expect(find.text('1 published product'), findsOneWidget);
    expect(find.text('Category filters'), findsOneWidget);
    expect(find.byKey(const ValueKey('product-grid')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unknown editorial identifier has an accessible unavailable state',
    (tester) async {
      await tester.pumpWidget(
        const _EditorialHarness(
          child: EditorialPage(
            kind: EditorialKind.collection,
            identifier: 'hidden',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('This page is not available'), findsOneWidget);
      expect(find.text('Back home'), findsOneWidget);
    },
  );
}

class _EditorialHarness extends StatelessWidget {
  const _EditorialHarness({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        discoveryRepositoryProvider.overrideWithValue(
          DemoDiscoveryRepository(),
        ),
        guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }
}

class _FakeGuestLikesController extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}
