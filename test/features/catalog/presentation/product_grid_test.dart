import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/application/product_detail_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/domain/market_context.dart';
import 'package:lookta/features/catalog/presentation/widgets/product_card.dart';
import 'package:lookta/features/catalog/presentation/widgets/product_grid.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a card link carries its entry attribution and nothing else', () async {
    final product =
        (await DemoCatalogRepository().fetchApprovedProducts()).first;

    expect(
      ProductCard(product: product).destination,
      '/product/${product.slug}',
    );
    expect(
      ProductCard(product: product, placement: 'home_rail').destination,
      '/product/${product.slug}?placement=home_rail',
    );
    expect(
      ProductCard(
        product: product,
        placement: 'campaign',
        campaignId: '2f4d9a51-1d9c-4b3a-9e2f-6f0c5b7a1c33',
      ).destination,
      '/product/${product.slug}?placement=campaign'
      '&campaign=2f4d9a51-1d9c-4b3a-9e2f-6f0c5b7a1c33',
    );
  });

  testWidgets('a market badge never appears without its observation time', (
    tester,
  ) async {
    final product =
        (await DemoCatalogRepository().fetchApprovedProducts()).first;
    final market = LiveMarket.fromJson(<String, Object?>{
      'country_code': 'SA',
      'currency_code': 'SAR',
      'is_available': true,
      'observed_at': '2026-07-26T10:00:00.000Z',
      'shipping_amount': 0,
      'delivery_min_days': 5,
      'delivery_max_days': 9,
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
        ],
        child: _GridHarness(
          width: 420,
          child: SizedBox(
            height: 640,
            child: ProductCard(product: product, market: market),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Free shipping'), findsOneWidget);
    expect(find.text('5–9 days'), findsOneWidget);
    // The save control carries a tooltip of its own, so the badge row is
    // identified by the observation time it must never be shown without.
    final observed = tester
        .widgetList<Tooltip>(find.byType(Tooltip))
        .where((tooltip) => tooltip.message?.startsWith('Checked ') ?? false);
    expect(observed, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card without current market data badges nothing', (
    tester,
  ) async {
    final product =
        (await DemoCatalogRepository().fetchApprovedProducts()).first;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
        ],
        child: _GridHarness(
          width: 420,
          child: SizedBox(height: 640, child: ProductCard(product: product)),
        ),
      ),
    );
    await tester.pump();

    expect(
      tester
          .widgetList<Tooltip>(find.byType(Tooltip))
          .where((tooltip) => tooltip.message?.startsWith('Checked ') ?? false),
      isEmpty,
    );
    expect(find.text('Free shipping'), findsNothing);
  });

  testWidgets('editorial grid uses two, three, and four columns', (
    tester,
  ) async {
    final products = await DemoCatalogRepository().fetchApprovedProducts();
    await tester.binding.setSurfaceSize(const Size(1300, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final (width, expectedColumns) in [
      (420.0, 2),
      (760.0, 3),
      (1120.0, 4),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
          ],
          child: _GridHarness(
            width: width,
            child: ProductGrid(products: products),
          ),
        ),
      );
      await tester.pump();

      final grid = tester.widget<GridView>(
        find.byKey(const ValueKey('product-grid')),
      );
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, expectedColumns);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a badged grid makes room for the badge row', (tester) async {
    final products = await DemoCatalogRepository().fetchApprovedProducts();
    final market = LiveMarket.fromJson(<String, Object?>{
      'country_code': 'SA',
      'currency_code': 'SAR',
      'is_available': true,
      'observed_at': '2026-07-26T10:00:00.000Z',
      'shipping_amount': 0,
      'delivery_min_days': 5,
      'delivery_max_days': 9,
    });
    final key = marketBadgeKey(products);

    Future<double> extentWith(Map<String, LiveMarket> badges) async {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(badges.length),
          overrides: [
            guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
            marketBadgesProvider(key).overrideWith((ref) => badges),
          ],
          child: _GridHarness(
            width: 760,
            child: ProductGrid(products: products),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final grid = tester.widget<GridView>(
        find.byKey(const ValueKey('product-grid')),
      );
      expect(tester.takeException(), isNull);
      return (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .mainAxisExtent!;
    }

    final bare = await extentWith(const <String, LiveMarket>{});
    final badged = await extentWith(<String, LiveMarket>{
      products.first.id: market,
    });

    expect(badged, greaterThan(bare));
    expect(find.text('Free shipping'), findsOneWidget);
  });

  testWidgets('large Arabic text reflows the grid without overflow', (
    tester,
  ) async {
    final products = await DemoCatalogRepository().fetchApprovedProducts();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
        ],
        child: _GridHarness(
          width: 760,
          locale: const Locale('ar'),
          textScaler: const TextScaler.linear(1.6),
          child: ProductGrid(products: products),
        ),
      ),
    );
    await tester.pump();

    final grid = tester.widget<GridView>(
      find.byKey(const ValueKey('product-grid')),
    );
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 2);
    expect(
      tester
          .widget<Directionality>(find.byType(Directionality).first)
          .textDirection,
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a badged grid holds up at large Arabic text', (tester) async {
    final products = await DemoCatalogRepository().fetchApprovedProducts();
    final market = LiveMarket.fromJson(<String, Object?>{
      'country_code': 'SA',
      'currency_code': 'SAR',
      'is_available': true,
      'observed_at': '2026-07-26T10:00:00.000Z',
      'shipping_amount': 0,
      'delivery_min_days': 5,
      'delivery_max_days': 9,
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
          marketBadgesProvider(marketBadgeKey(products)).overrideWith(
            (ref) => <String, LiveMarket>{
              for (final product in products) product.id: market,
            },
          ),
        ],
        child: _GridHarness(
          width: 760,
          locale: const Locale('ar'),
          textScaler: const TextScaler.linear(1.6),
          child: ProductGrid(products: products),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // The badge row is reserved from measured metrics, so a taller script at a
    // larger size has to fit in the space the grid committed to.
    expect(find.text('شحن مجاني'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

class _FakeGuestLikesController extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}

class _GridHarness extends StatelessWidget {
  const _GridHarness({
    required this.width,
    required this.child,
    this.locale = const Locale('en'),
    this.textScaler = TextScaler.noScaling,
  });

  final double width;
  final Widget child;
  final Locale locale;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: LooktaTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: textScaler, disableAnimations: true),
        child: appChild!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );
  }
}
