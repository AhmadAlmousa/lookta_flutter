import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/domain/curator_rating.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/catalog/presentation/widgets/product_card.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_content_widgets.dart';
import 'package:lookta/shared/widgets/lookta_image.dart';
import 'package:material_ui/material_ui.dart';

final _product = CatalogItem(
  id: '10000000-0000-4000-8000-000000000001',
  slug: 'copper-lamp',
  titleAr: 'مصباح نحاسي',
  titleEn: 'Copper lamp',
  noteAr: 'وصف',
  noteEn: 'Note',
  categoryAr: 'إضاءة',
  categoryEn: 'Lighting',
  priceMinorUnits: 12900,
  positiveFeedback: 96,
  thirtyDayOrders: 240,
  curatorRating: CuratorRating(4.5),
  categoryId: 'c1',
);

void main() {
  testWidgets('the Curator rating reads on the picture, not as a pill', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();

    expect(find.text('4.5 / 5'), findsOneWidget);
    // A pill under the price competed with the two marketplace signals the
    // guardrail requires the Curator rating to stay distinguishable from.
    expect(find.text('Curator rating: 4.5 / 5'), findsNothing);
  });

  testWidgets('the rating keeps its accessible label', (tester) async {
    // Moving it onto the image is a visual change only: a screen reader still
    // has to hear which of the three signals this is.
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Curator rating: 4.5 / 5'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the marketplace signal still reads below the price', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();

    expect(find.textContaining('240'), findsOneWidget);
  });

  testWidgets('the save control stays off the photograph', (tester) async {
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();

    final photo = tester.getRect(find.byType(LooktaImage));
    final save = tester.getRect(find.byType(LooktaSaveButton));
    expect(save.top, greaterThanOrEqualTo(photo.bottom));
  });

  testWidgets('a card fits the height its grid gives it at any text size', (
    tester,
  ) async {
    for (final scale in [1.0, 1.3, 1.6, 2.0]) {
      late double extent;
      await tester.pumpWidget(
        _Harness(
          textScale: scale,
          width: 170,
          height: null,
          onBuild: (context) =>
              extent = productCopyExtent(context: context, badges: const {}),
        ),
      );
      await tester.pumpAndSettle();

      final copy = tester.getSize(find.byType(ProductCard)).height - 170;
      expect(copy, lessThanOrEqualTo(extent), reason: 'text at $scale');
    }
  });

  testWidgets('saving closes the frame and says so', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();
    expect(
      tester.widget<LooktaSaveButton>(find.byType(LooktaSaveButton)).isSaved,
      isFalse,
    );

    await tester.tap(find.byType(LooktaSaveButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<LooktaSaveButton>(find.byType(LooktaSaveButton)).isSaved,
      isTrue,
    );
    expect(find.bySemanticsLabel(RegExp('^Saved: ')), findsOneWidget);
    semantics.dispose();
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    this.textScale = 1,
    this.width = 260,
    this.height = 460,
    this.onBuild,
  });

  final double textScale;
  final double width;

  /// Null lets the card take the height it needs.
  final double? height;
  final ValueChanged<BuildContext>? onBuild;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: Builder(
                  builder: (context) {
                    onBuild?.call(context);
                    return ProductCard(product: _product);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
