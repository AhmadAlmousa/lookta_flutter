import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/curator/application/curator_providers.dart';
import 'package:lookta/features/curator/domain/campaign_models.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';
import 'package:lookta/features/curator/presentation/campaign_editor_page.dart';
import 'package:lookta/features/curator/presentation/curator_dashboard.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _curator = AppUser(id: 'curator-1', email: 'curator@lookta.test');

const _emptyPerformance = CuratorPerformance(
  windowDays: 30,
  clicks: 0,
  attributedOrders: 0,
  conversionRate: null,
  attributedGmv: <CuratorMoney>[],
  estimatedCommission: <CuratorMoney>[],
  settledCommission: <CuratorMoney>[],
  topCategories: <CuratorCategoryClicks>[],
);

const _emptyCampaignPerformance = CampaignPerformance(
  days: 30,
  clicks: 0,
  attributedOrders: 0,
  conversionRate: null,
  attributedGmv: <CuratorMoney>[],
  estimatedCommission: <CuratorMoney>[],
  settledCommission: <CuratorMoney>[],
);

final _campaign = CuratorCampaign(
  id: 'campaign-1',
  slug: 'summer',
  title: 'حملة الصيف',
  description: 'وصف',
  status: CampaignStatus.draft,
  updatedAt: DateTime(2026, 8, 1),
);

void main() {
  group('Curator affiliate performance panel', () {
    testWidgets('an empty window says why it is empty, never a bare zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Harness(
          performance: _emptyPerformance,
          child: CuratorDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Affiliate performance'), findsOneWidget);
      expect(
        find.text('Earnings appear here after the next order pull.'),
        findsOneWidget,
      );
      // No figure card at all: an empty window is stated in words rather
      // than as a row of zeros that would read as a measurement.
      expect(find.text('Attributed orders'), findsNothing);
      expect(find.text('Estimated commission (modelled)'), findsNothing);
      expect(find.text('Settled commission'), findsNothing);
    });

    testWidgets('the panel is labelled a model even when it is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Harness(
          performance: _emptyPerformance,
          child: CuratorDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('30-day model'), findsOneWidget);
      expect(find.textContaining('stays an estimate'), findsOneWidget);
    });

    testWidgets('pre-settlement figures are marked modelled or estimated', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          performance: const CuratorPerformance(
            windowDays: 30,
            clicks: 12,
            attributedOrders: 0,
            conversionRate: null,
            attributedGmv: <CuratorMoney>[],
            estimatedCommission: <CuratorMoney>[],
            settledCommission: <CuratorMoney>[],
            topCategories: <CuratorCategoryClicks>[
              CuratorCategoryClicks(
                categoryId: 'c1',
                slug: 'audio',
                name: 'الصوتيات',
                clicks: 4,
              ),
            ],
          ),
          child: const CuratorDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Attributed value (modelled)'), findsOneWidget);
      expect(find.text('Estimated commission (modelled)'), findsOneWidget);
      expect(find.text('Settled commission'), findsOneWidget);
      // Clicks are measured, so they are shown as a figure while every
      // money card names what it is still waiting for.
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Awaiting orders'), findsNWidgets(4));
      // The ranking is a grouped list now, so the category and its clicks are
      // two cells of one row rather than one concatenated line.
      expect(find.text('الصوتيات'), findsOneWidget);
      expect(find.text('4 clicks'), findsOneWidget);
    });

    testWidgets('two currencies render as two figures, never one sum', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          performance: const CuratorPerformance(
            windowDays: 30,
            clicks: 40,
            attributedOrders: 3,
            conversionRate: 0.075,
            attributedGmv: <CuratorMoney>[
              CuratorMoney(currencyCode: 'AED', amount: '410.25'),
              CuratorMoney(currencyCode: 'SAR', amount: '120.50'),
            ],
            estimatedCommission: <CuratorMoney>[],
            settledCommission: <CuratorMoney>[],
            topCategories: <CuratorCategoryClicks>[],
          ),
          child: const CuratorDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AED 410.25'), findsOneWidget);
      expect(find.text('SAR 120.50'), findsOneWidget);
      expect(find.text('7.5%'), findsOneWidget);
    });
  });

  group('Campaign metrics band', () {
    testWidgets('the attribution model is stated in plain words', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          campaignPerformance: _emptyCampaignPerformance,
          child: const CampaignEditorPage(campaignId: 'campaign-1'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Campaign performance'), findsOneWidget);
      expect(
        find.text(
          'Orders use last campaign click for the same product '
          'within 30 days.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('an empty band names why it is empty and stays labelled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          campaignPerformance: _emptyCampaignPerformance,
          child: const CampaignEditorPage(campaignId: 'campaign-1'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Campaign earnings appear here after the next order pull.'),
        findsOneWidget,
      );
      expect(find.text('30-day model'), findsOneWidget);
    });

    testWidgets('recorded clicks show beside an honest empty commission', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          campaignPerformance: const CampaignPerformance(
            days: 30,
            clicks: 14,
            attributedOrders: 0,
            conversionRate: 0,
            attributedGmv: <CuratorMoney>[],
            estimatedCommission: <CuratorMoney>[],
            settledCommission: <CuratorMoney>[],
          ),
          child: const CampaignEditorPage(campaignId: 'campaign-1'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('14'), findsOneWidget);
      expect(find.text('Estimated commission (modelled)'), findsOneWidget);
      expect(find.text('Awaiting orders'), findsOneWidget);
      // The attribution sentence stays put, because it is what makes the
      // zero beside it legible.
      expect(find.textContaining('last campaign click'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.child,
    this.performance = _emptyPerformance,
    this.campaignPerformance = _emptyCampaignPerformance,
  });

  final Widget child;
  final CuratorPerformance performance;
  final CampaignPerformance campaignPerformance;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environmentName: 'test',
            siteUrl: 'https://lookta.test',
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableFirebase: false,
          ),
        ),
        authControllerProvider.overrideWith(() => _FakeAuthController()),
        ownedProductsProvider.overrideWith((ref) => const <CuratorProduct>[]),
        curatorPerformanceProvider.overrideWith((ref) => performance),
        campaignPerformanceProvider.overrideWith(
          (ref, campaignId) => campaignPerformance,
        ),
        ownedCampaignProvider.overrideWith(
          (ref, campaignId) =>
              (campaign: _campaign, items: const <CuratorCampaignItem>[]),
        ),
      ],
      child: MaterialApp(
        theme: LooktaTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _curator;
}
