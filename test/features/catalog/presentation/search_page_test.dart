import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/application/discovery_providers.dart';
import 'package:lookta/features/catalog/data/demo_discovery_repository.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';
import 'package:lookta/features/catalog/presentation/pages/search_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('compact Search restores URL filters and opens the modal sheet', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(500, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _SearchHarness(
        initialLocation: '/search?q=lamp&tag=quiet',
        database: database,
        mediaSize: const Size(500, 1100),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('lamp'), findsOneWidget);
    expect(find.text('1 result · 1 filter'), findsOneWidget);
    expect(find.bySemanticsLabel('Filters · 1'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Filters · 1'));
    await tester.pumpAndSettle();

    expect(find.text('Apply filters'), findsOneWidget);
    expect(find.text('Minimum Curator rating'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide Search keeps filters visible beside results', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _SearchHarness(
        initialLocation: '/search',
        database: database,
        mediaSize: const Size(1400, 1000),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      MediaQuery.sizeOf(tester.element(find.byType(SearchPage))).width,
      1400,
    );
    expect(find.text('Sort'), findsOneWidget);
    expect(find.text('Price range'), findsOneWidget);
    expect(find.byKey(const ValueKey('product-grid')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the price slider spans the results and fills the fields', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _SearchHarness(
        initialLocation: '/search',
        database: database,
        mediaSize: const Size(1400, 1000),
      ),
    );
    await tester.pumpAndSettle();

    final prices =
        ProviderScope.containerOf(tester.element(find.byType(SearchPage)))
            .read(catalogSearchControllerProvider)
            .items
            .map((item) => item.priceMinorUnits)
            .nonNulls;
    final slider = tester.widget<RangeSlider>(find.byType(RangeSlider));
    expect(slider.min, (prices.reduce(min) / 100).floorToDouble());
    expect(slider.max, (prices.reduce(max) / 100).ceilToDouble());
    expect(slider.values, RangeValues(slider.min, slider.max));

    slider.onChanged!(RangeValues(slider.min + 1, slider.max - 1));
    await tester.pump();

    expect(find.text('${(slider.min + 1).round()}'), findsOneWidget);
    expect(find.text('${(slider.max - 1).round()}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('typed words search, and reach the address', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(500, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _SearchHarness(
        initialLocation: '/search',
        database: database,
        mediaSize: const Size(500, 1100),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText).first, 'lamp');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('1 result'), findsOneWidget);
    final page = tester.element(find.byType(SearchPage));
    expect(GoRouter.of(page).state.uri.queryParameters['q'], 'lamp');
  });

  testWidgets('Search restores its persisted scroll position', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.writePreference(
      'catalog.search_state',
      '{"query":"","filters":{},"scroll_offset":240.0}',
    );
    await tester.binding.setSurfaceSize(const Size(500, 620));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _SearchHarness(
        initialLocation: '/search',
        database: database,
        mediaSize: const Size(500, 620),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('catalog-search-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scrollable.position.pixels, 240);
    expect(tester.takeException(), isNull);
  });
}

class _SearchHarness extends StatelessWidget {
  _SearchHarness({
    required String initialLocation,
    required this.database,
    required this.mediaSize,
  }) : _router = GoRouter(
         initialLocation: initialLocation,
         routes: [
           GoRoute(
             path: '/search',
             builder: (context, state) => SearchPage(
               initialQuery: state.uri.queryParameters['q'] ?? '',
               initialFilters: CatalogFilters.fromQueryParameters(
                 state.uri.queryParameters,
               ),
             ),
           ),
         ],
       );

  final GoRouter _router;
  final AppDatabase database;
  final Size mediaSize;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        discoveryRepositoryProvider.overrideWithValue(
          DemoDiscoveryRepository(),
        ),
        appDatabaseProvider.overrideWithValue(database),
        guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
      ],
      child: MaterialApp.router(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(size: mediaSize, disableAnimations: true),
          child: child!,
        ),
        routerConfig: _router,
      ),
    );
  }
}

class _FakeGuestLikesController extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}
