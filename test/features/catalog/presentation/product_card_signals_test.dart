import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';
import 'package:lookta/core/domain/curator_rating.dart';
import 'package:lookta/features/catalog/domain/catalog_item.dart';
import 'package:lookta/features/catalog/presentation/widgets/product_card.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:lookta/shared/widgets/lookta_content_widgets.dart';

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

  testWidgets('the save control puts no container on the photograph', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();

    final save = tester.widget<LooktaSaveButton>(find.byType(LooktaSaveButton));
    expect(save.onImage, isTrue);

    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byType(LooktaSaveButton),
        matching: find.byType(Icon),
      ),
    );
    expect(icon.color, Colors.white);
    expect(icon.shadows, isNotEmpty);
  });

  testWidgets('saving turns the glyph red rather than filling a box', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(LooktaSaveButton));
    await tester.pumpAndSettle();

    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byType(LooktaSaveButton),
        matching: find.byType(Icon),
      ),
    );
    final context = tester.element(find.byType(ProductCard));
    expect(icon.color, context.lookta.coral);
  });
}

class _Harness extends StatelessWidget {
  const _Harness();

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 260,
                height: 460,
                child: ProductCard(product: _product),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
