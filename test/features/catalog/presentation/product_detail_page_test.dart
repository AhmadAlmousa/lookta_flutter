import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/application/product_detail_providers.dart';
import 'package:lookta/features/catalog/data/demo_product_detail_repository.dart';
import 'package:lookta/features/catalog/data/product_event_repository.dart';
import 'package:lookta/features/catalog/domain/product_event.dart';
import 'package:lookta/features/catalog/presentation/pages/product_detail_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('detail hides global navigation and keeps a sticky action', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _ProductHarness(
        database: database,
        locale: const Locale('ar'),
        textScaler: const TextScaler.linear(1.6),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('product-sticky-action')), findsOneWidget);

    // The expressive action dock floats 16 pixels above the viewport edge and
    // stays compact instead of turning into a full-height bottom surface.
    final action = tester.getRect(
      find.byKey(const ValueKey('product-sticky-action')),
    );
    expect(844 - action.bottom, 16);
    expect(action.height, lessThan(422));

    // The phone layout is a lazy sliver list, so the sections below the fold
    // are reached rather than assumed to be built.
    await tester.dragUntilVisible(
      find.byKey(const ValueKey('product-sections')),
      find.byType(CustomScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    // Scoped to the trust block, which the expressive boards put below the
    // section tabs: the related rail renders its own cards, which legitimately
    // repeat these labels.
    final details = find.byKey(const ValueKey('product-trust-signals'));
    expect(
      find.descendant(
        of: details,
        matching: find.textContaining('تقييم إيجابي'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: details, matching: find.textContaining('30 يوماً')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: details,
        matching: find.textContaining('تقييم المنسّق'),
      ),
      findsOneWidget,
    );
    // The AliExpress rating reaches the real page through the repository, not
    // only through the widget's own test: it is the fourth signal and the one
    // most easily dropped between the read model and the block. Matched on
    // "/ 5 على" rather than the marketplace name, which the positive-feedback
    // label beside it also carries.
    expect(
      find.descendant(
        of: details,
        matching: find.textContaining('/ 5 على AliExpress'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide detail split mirrors gallery placement in Arabic', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _ProductHarness(database: database, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    final englishGallery = tester.getCenter(
      find.byKey(const ValueKey('product-gallery')),
    );
    final englishDetails = tester.getCenter(
      find.byKey(const ValueKey('product-details')),
    );
    expect(englishGallery.dx, lessThan(englishDetails.dx));

    await tester.pumpWidget(
      _ProductHarness(database: database, locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();
    final arabicGallery = tester.getCenter(
      find.byKey(const ValueKey('product-gallery')),
    );
    final arabicDetails = tester.getCenter(
      find.byKey(const ValueKey('product-details')),
    );
    expect(arabicGallery.dx, greaterThan(arabicDetails.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unconfigured build reports an honest outbound failure', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _ProductHarness(database: database, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    // The demo build has no backend, so the action must surface a failure
    // rather than silently doing nothing or constructing a link locally.
    await tester.tap(find.text('View on AliExpress'));
    await tester.pumpAndSettle();

    expect(
      find.text('We could not open AliExpress. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('campaign entry attribution reaches the outbound action', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final recorded = <ProductEvent>[];

    await tester.pumpWidget(
      _ProductHarness(
        database: database,
        locale: const Locale('en'),
        campaignId: _campaignId,
        recordedEvents: recorded,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('View on AliExpress'));
    await tester.pumpAndSettle();

    final outbound = recorded.where(
      (event) => event.type == ProductEventType.outboundBuyTap,
    );
    check(outbound).single
      ..has('placement', (event) => event.placement).equals('campaign')
      ..has('campaignId', (event) => event.campaignId).equals(_campaignId);
  });

  testWidgets('a deep link cannot invent a campaign attribution', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final recorded = <ProductEvent>[];

    await tester.pumpWidget(
      _ProductHarness(
        database: database,
        locale: const Locale('en'),
        campaignId: 'summer-calm',
        recordedEvents: recorded,
      ),
    );
    await tester.pumpAndSettle();

    // `affiliate-link` and the event RPC both take an identifier, so a slug
    // pasted into the URL is dropped rather than sent and rejected.
    check(recorded).isNotEmpty;
    check(recorded.every((event) => event.campaignId == null)).isTrue;
  });
}

const _campaignId = '2f4d9a51-1d9c-4b3a-9e2f-6f0c5b7a1c33';

class _ProductHarness extends StatelessWidget {
  const _ProductHarness({
    required this.database,
    required this.locale,
    this.textScaler = TextScaler.noScaling,
    this.campaignId,
    this.recordedEvents,
  });

  final AppDatabase database;
  final Locale locale;
  final TextScaler textScaler;
  final String? campaignId;
  final List<ProductEvent>? recordedEvents;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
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
        productDetailRepositoryProvider.overrideWithValue(
          DemoProductDetailRepository(languageCode: locale.languageCode),
        ),
        guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
        if (recordedEvents case final events?)
          productEventRepositoryProvider.overrideWithValue(
            ProductEventRepository(database, (event) async {
              events.add(event);
              return true;
            }),
          ),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        darkTheme: LooktaTheme.dark,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, appChild) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: textScaler, disableAnimations: true),
          child: appChild!,
        ),
        home: ProductDetailPage(
          slug: 'mushroom-table-lamp',
          placement: 'campaign',
          campaignId: campaignId,
        ),
      ),
    );
  }
}

class _FakeGuestLikesController extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}
