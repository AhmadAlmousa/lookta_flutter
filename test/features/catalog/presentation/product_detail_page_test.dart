import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/catalog/presentation/pages/product_detail_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('detail hides global navigation and keeps a sticky action', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _ProductHarness(
        locale: const Locale('ar'),
        textScaler: const TextScaler.linear(1.6),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('product-sticky-action')), findsOneWidget);
    expect(find.textContaining('تقييم إيجابي'), findsOneWidget);
    expect(find.textContaining('30 يوماً'), findsOneWidget);
    expect(find.textContaining('تقييم المنسّق'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide detail split mirrors gallery placement in Arabic', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const _ProductHarness(locale: Locale('en')));
    await tester.pumpAndSettle();
    final englishGallery = tester.getCenter(
      find.byKey(const ValueKey('product-gallery')),
    );
    final englishDetails = tester.getCenter(
      find.byKey(const ValueKey('product-details')),
    );
    expect(englishGallery.dx, lessThan(englishDetails.dx));

    await tester.pumpWidget(const _ProductHarness(locale: Locale('ar')));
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
}

class _ProductHarness extends StatelessWidget {
  const _ProductHarness({
    required this.locale,
    this.textScaler = TextScaler.noScaling,
  });

  final Locale locale;
  final TextScaler textScaler;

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
        catalogRepositoryProvider.overrideWithValue(DemoCatalogRepository()),
        guestLikesProvider.overrideWith(_FakeGuestLikesController.new),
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
        home: const ProductDetailPage(slug: 'mushroom-table-lamp'),
      ),
    );
  }
}

class _FakeGuestLikesController extends GuestLikesController {
  @override
  Future<Set<String>> build() async => <String>{};
}
