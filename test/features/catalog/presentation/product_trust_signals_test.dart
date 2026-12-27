import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';
import 'package:lookta/core/domain/curator_rating.dart';
import 'package:lookta/features/catalog/domain/product_detail.dart';
import 'package:lookta/features/catalog/presentation/widgets/product_content_blocks.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_content_widgets.dart';
import 'package:material_ui/material_ui.dart';

ProductDetail _product({double? marketplaceRating, int? marketplaceReviews}) {
  return ProductDetail(
    id: '10000000-0000-4000-8000-000000000001',
    slug: 'copper-lamp',
    title: 'Copper lamp',
    description: 'Note',
    positiveFeedback: 94,
    thirtyDayOrders: 677,
    marketplaceRating: marketplaceRating,
    marketplaceReviewCount: marketplaceReviews,
    curatorRating: CuratorRating(3.5),
    category: const ProductCategoryRef(
      id: 'c1',
      slug: 'lighting',
      name: 'Lighting',
    ),
    curator: null,
    media: const [],
    variants: const [],
    specifications: const [],
    tags: const [],
    pros: const [],
    cons: const [],
    useCases: const [],
  );
}

void main() {
  testWidgets('the marketplace rating carries its own sample size', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(_product(marketplaceRating: 4.7, marketplaceReviews: 2431)),
    );
    await tester.pumpAndSettle();

    // One signal, not two: an average without the number of buyers behind it
    // is the form of this figure that misleads.
    expect(find.text('4.7 / 5 on AliExpress · 2,431 reviews'), findsOneWidget);
  });

  testWidgets('a rating with no count says only what it knows', (tester) async {
    await tester.pumpWidget(_Harness(_product(marketplaceRating: 4.7)));
    await tester.pumpAndSettle();

    expect(find.text('4.7 / 5 on AliExpress'), findsOneWidget);
    expect(find.textContaining('reviews'), findsNothing);
  });

  testWidgets('a count with no rating still reads as a count', (tester) async {
    await tester.pumpWidget(_Harness(_product(marketplaceReviews: 2431)));
    await tester.pumpAndSettle();

    expect(find.text('2,431 AliExpress reviews'), findsOneWidget);
  });

  testWidgets('an absent rating renders no signal at all', (tester) async {
    // Not a zero and not a dash: the provider grant being unconnected at
    // import is not the same claim as a product nobody has rated.
    await tester.pumpWidget(_Harness(_product()));
    await tester.pumpAndSettle();

    final signals = tester
        .widgetList<LooktaTrustSignal>(find.byType(LooktaTrustSignal))
        .map((signal) => signal.kind);
    expect(signals, isNot(contains(LooktaTrustSignalKind.marketplaceRating)));
    expect(signals, contains(LooktaTrustSignalKind.curatorRating));
  });

  testWidgets('the two zero-to-five ratings never share a colour', (
    tester,
  ) async {
    // The whole point of the separated treatment: a shopper reading 4.7 and
    // 3.5 on one page has to be able to see that they measure different
    // things, and colour is the first thing they read.
    await tester.pumpWidget(
      _Harness(_product(marketplaceRating: 4.7, marketplaceReviews: 2431)),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(ProductTrustSignals));
    expect(
      context.semantics.marketplaceRatingSignal,
      isNot(context.semantics.curatorSignal),
    );

    // And both labels name whose rating each is, so the distinction survives
    // a screen reader, which hears no colour at all.
    expect(find.textContaining('on AliExpress'), findsOneWidget);
    expect(find.textContaining('Curator rating'), findsOneWidget);
  });

  testWidgets('Arabic renders Latin digits in both figures', (tester) async {
    await tester.pumpWidget(
      _Harness(
        _product(marketplaceRating: 4.7, marketplaceReviews: 2431),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('4.7'), findsOneWidget);
    expect(find.textContaining('2,431'), findsOneWidget);
    expect(find.textContaining('٤'), findsNothing);
    expect(find.textContaining('٢'), findsNothing);
  });
}

class _Harness extends StatelessWidget {
  const _Harness(this.product, {this.locale = const Locale('en')});

  final ProductDetail product;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: LooktaTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 380,
            child: ProductTrustSignals(product: product),
          ),
        ),
      ),
    );
  }
}
