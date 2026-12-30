import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/catalog/domain/discovery_models.dart';
import 'package:lookta/features/catalog/presentation/widgets/home_grid.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

DiscoverySection _block({
  required String id,
  required BlockPresentation presentation,
  int columnSpan = 12,
  int rowSpan = 1,
  String title = 'Block',
  String kind = 'category',
  String? destination = '/category/home',
  List<CatalogItem> products = const <CatalogItem>[],
}) {
  return DiscoverySection(
    id: id,
    title: title,
    kind: kind,
    products: products,
    presentation: presentation,
    columnSpan: columnSpan,
    rowSpan: rowSpan,
    destination: destination,
  );
}

void main() {
  testWidgets('two half blocks share a row; a rail takes its own', (
    tester,
  ) async {
    final products = await DemoCatalogRepository().fetchApprovedProducts();
    await tester.binding.setSurfaceSize(const Size(1400, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        width: 1200,
        child: SliverHomeGrid(
          sections: [
            _block(
              id: '11111111-1111-4111-8111-111111111111',
              presentation: BlockPresentation.tile,
              columnSpan: 6,
              rowSpan: 2,
              title: 'Left tile',
            ),
            _block(
              id: '22222222-2222-4222-8222-222222222222',
              presentation: BlockPresentation.tile,
              columnSpan: 6,
              rowSpan: 2,
              title: 'Right tile',
            ),
            _block(
              id: '33333333-3333-4333-8333-333333333333',
              presentation: BlockPresentation.rail,
              columnSpan: 6,
              title: 'Trending rail',
              products: products,
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    final left = tester.getRect(find.text('Left tile'));
    final right = tester.getRect(find.text('Right tile'));
    // Side by side: same row, and the second starts after the first.
    expect(left.top, closeTo(right.top, 1));
    expect(right.left, greaterThan(left.left));

    // The rail was authored at six columns and still takes the whole row,
    // because a horizontal scroller inside a half-width box loses the shopper
    // both scroll axes.
    final rail = tester.getRect(find.text('Trending rail'));
    expect(rail.top, greaterThan(left.bottom - 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the same layout stacks to full width on a phone', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        width: 360,
        child: SliverHomeGrid(
          sections: [
            _block(
              id: '11111111-1111-4111-8111-111111111111',
              presentation: BlockPresentation.banner,
              columnSpan: 12,
              rowSpan: 3,
              title: 'Campaign banner',
            ),
            _block(
              id: '22222222-2222-4222-8222-222222222222',
              presentation: BlockPresentation.tile,
              columnSpan: 6,
              rowSpan: 2,
              title: 'Half tile A',
            ),
            _block(
              id: '33333333-3333-4333-8333-333333333333',
              presentation: BlockPresentation.tile,
              columnSpan: 6,
              rowSpan: 2,
              title: 'Half tile B',
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    final banner = tester.getRect(find.text('Campaign banner'));
    final a = tester.getRect(find.text('Half tile A'));
    final b = tester.getRect(find.text('Half tile B'));

    // Twelve columns becomes the whole phone row; two sixes stay a pair,
    // because nothing is ever thinner than half a phone.
    expect(banner.top, lessThan(a.top));
    expect(a.top, closeTo(b.top, 1));
    expect(b.left, greaterThan(a.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tile with no destination is not announced as a button', (
    tester,
  ) async {
    // A block with nothing to open should not offer a tap target it cannot
    // honour, and a screen reader should not promise one either.
    await tester.pumpWidget(
      _Harness(
        width: 900,
        child: SliverHomeGrid(
          sections: [
            _block(
              id: '11111111-1111-4111-8111-111111111111',
              presentation: BlockPresentation.tile,
              columnSpan: 12,
              title: 'Undestined',
              destination: null,
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    final semantics = tester.getSemantics(find.text('Undestined'));
    expect(semantics.getSemanticsData().flagsCollection.isButton, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rail with no products renders nothing rather than a heading', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        width: 900,
        child: SliverHomeGrid(
          sections: [
            _block(
              id: '11111111-1111-4111-8111-111111111111',
              presentation: BlockPresentation.rail,
              title: 'Empty rail',
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Empty rail'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unknown presentation renders as a rail rather than a gap', (
    tester,
  ) async {
    // The vocabulary grows server-side before a client ships. A block naming a
    // presentation this build has never heard of must still show its
    // products. Every name the database currently accepts is implemented, so
    // the unknown case is tested with one that is deliberately not.
    expect(BlockPresentation.fromName('mosaic'), BlockPresentation.rail);
    expect(BlockPresentation.fromName(null), BlockPresentation.rail);
    expect(BlockPresentation.fromName('tile'), BlockPresentation.tile);
    expect(
      BlockPresentation.fromName('spotlight'),
      BlockPresentation.spotlight,
    );
  });

  testWidgets('a composed Home survives large Arabic text without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        width: 390,
        locale: const Locale('ar'),
        textScaler: const TextScaler.linear(1.8),
        child: SliverHomeGrid(
          sections: [
            _block(
              id: '11111111-1111-4111-8111-111111111111',
              presentation: BlockPresentation.banner,
              columnSpan: 12,
              rowSpan: 2,
              title: 'حملة رمضان الكبرى لهذا العام',
            ),
            _block(
              id: '22222222-2222-4222-8222-222222222222',
              presentation: BlockPresentation.tile,
              columnSpan: 4,
              rowSpan: 2,
              title: 'المطبخ',
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<Directionality>(find.byType(Directionality).first)
          .textDirection,
      TextDirection.rtl,
    );
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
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
    return ProviderScope(
      overrides: [guestLikesProvider.overrideWith(_FakeGuestLikes.new)],
      child: MaterialApp(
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
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              child: CustomScrollView(slivers: [child]),
            ),
          ),
        ),
      ),
    );
  }
}

class _FakeGuestLikes extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}
