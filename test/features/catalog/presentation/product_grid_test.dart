import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/presentation/widgets/product_grid.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

void main() {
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
