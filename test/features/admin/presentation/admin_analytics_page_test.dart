import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/transport/ai_contract.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/earnings_models.dart';
import 'package:lookta/features/admin/domain/product_analytics.dart';
import 'package:lookta/features/admin/presentation/admin_analytics_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/operations/application/ai_provider.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

const _operator = AppUser(id: 'user-1', email: 'admin@lookta.test');

ProductAnalytics _analytics({
  List<Map<String, Object?>> items = const [],
  bool growthAvailable = false,
  String? growthReason = 'no_observations',
}) => ProductAnalytics.fromJson(<String, Object?>{
  'window_days': 30,
  'since': '2026-07-06T00:00:00Z',
  'growth_period': 'month',
  'sort': 'orders_30d',
  'total': items.length,
  'summary': <String, Object?>{
    'tracked_products': items.length,
    'orders_30d': 42,
    'products_with_orders': items.length,
    'attributed_orders': 0,
    'attributed_units': 0,
    'attribution_available': false,
    'attributed_gmv': const <Object?>[],
    'estimated_value': const <Object?>[
      {'currency_code': 'USD', 'amount': '1234.50'},
    ],
    'latest_observed_at': null,
    'observation_count': 0,
    'growth_available': growthAvailable,
    'growth_unavailable_reason': growthReason,
  },
  'items': items,
});

Map<String, Object?> _row({
  String title = 'Wireless headset',
  Object? growthPercent,
  String? growthReason = 'no_observations',
}) => <String, Object?>{
  'id': '00000000-0000-4000-8000-000000000001',
  'slug': 'wireless-headset',
  'title': title,
  'status': 'approved',
  'category_id': null,
  'category_name': 'Audio',
  'parent_category_id': null,
  'parent_category_name': null,
  'hero_image_url': null,
  'source_shop_name': 'Sound Store',
  'orders_30d': 42,
  'growth_percent': growthPercent,
  'growth_reason': growthReason,
  'observations': 0,
  'last_observed_at': null,
  'price': const <Object?>[
    {'currency_code': 'USD', 'amount': '19.90'},
  ],
  'estimated_value': const <Object?>[],
  'top_ship_to_country': null,
};

CountryAnalytics _countries({bool ordersAvailable = false}) =>
    CountryAnalytics.fromJson(<String, Object?>{
      'window_days': 365,
      'since': '2025-08-05T00:00:00Z',
      'selected_country': null,
      'orders_available': ordersAvailable,
      'totals': <String, Object?>{
        'orders': 0,
        'units': 0,
        'product_count': 0,
        'gmv': const <Object?>[],
        'commission': const <Object?>[],
      },
      'countries': const <Object?>[],
      'top_products': const <Object?>[],
    });

AffiliateFunnel _funnel({
  int impressions = 0,
  int affiliateClicks = 0,
  int orders = 0,
  int settledOrders = 0,
  Object? clickThroughRate,
  bool attributionAvailable = false,
}) => AffiliateFunnel.fromJson(<String, Object?>{
  'window_days': 30,
  'impressions': impressions,
  'affiliate_clicks': affiliateClicks,
  'click_through_rate': clickThroughRate,
  'orders': orders,
  'attributed_orders': 0,
  'attribution_available': attributionAvailable,
  'attributed_commission': const <Object?>[],
  'settled_orders': settledOrders,
  'invalid_orders': 0,
  'estimated_paid_commission': const <Object?>[],
  'estimated_finished_commission': const <Object?>[],
});

Map<String, Object?> _opportunity() => <String, Object?>{
  'id': '00000000-0000-4000-8000-000000000001',
  'slug': 'wireless-headset',
  'title': 'Wireless headset',
  'status': 'approved',
  'hero_image_url': null,
  'score': 40.0,
  'measured_components': 2,
  'orders_30d': 42,
  'clicks': null,
  'orders': null,
  'observations': 0,
  'last_observed_at': null,
  'market_observed_at': null,
  'is_available': true,
  'delivery_min_days': null,
  'delivery_max_days': null,
  'commission_percent': null,
  'price': const <Object?>[],
  'shipping': const <Object?>[],
  'components': const <Object?>[
    {'name': 'demand', 'value': 80.0, 'reason': null},
    {'name': 'momentum', 'value': null, 'reason': 'no_observations'},
  ],
};

OpportunityLeaderboard _leaderboard({List<Object?> items = const []}) =>
    OpportunityLeaderboard.fromJson(<String, Object?>{
      'country_code': 'SA',
      'currency_code': 'SAR',
      'total_components': 6,
      'items': items,
    });

void main() {
  group('Product analytics', () {
    testWidgets('an unmeasured growth is named rather than shown as zero', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics(items: [_row()])));
      await tester.pumpAndSettle();

      expect(find.text('Wireless headset'), findsOneWidget);
      // The load-bearing assertion: no product has a measurable growth
      // figure today, and the row must say so rather than print "0%".
      expect(find.text('0.0%'), findsNothing);
      expect(find.textContaining('Not measured'), findsWidgets);
      // And it names which absence it is: a sync that never ran, rather than
      // a product that never grew.
      expect(
        find.textContaining('the product sync has never run'),
        findsOneWidget,
      );
    });

    testWidgets('a measured growth is shown with its direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(
            items: [_row(growthPercent: 12.5, growthReason: null)],
            growthAvailable: true,
            growthReason: null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+12.5%'), findsOneWidget);
    });

    testWidgets('the estimated value is always labelled an estimate', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics(items: [_row()])));
      await tester.pumpAndSettle();

      expect(find.text('1234.50 USD'), findsOneWidget);
      // It multiplies a price by a provider order count, so it must never
      // read as money anyone actually earned.
      expect(
        find.textContaining('None of this money was settled'),
        findsOneWidget,
      );
    });

    testWidgets('attribution names the missing tracking rather than zero', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics(items: [_row()])));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('one tracking identifier for every product'),
        findsOneWidget,
      );
    });

    testWidgets('an empty catalogue and a filtered-out one differ', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics()));
      await tester.pumpAndSettle();

      expect(find.text('No products yet'), findsOneWidget);
      expect(find.text('Nothing matches these filters'), findsNothing);
    });

    testWidgets('the country view names the job that never ran', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics()));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Countries'));
      await tester.pumpAndSettle();

      expect(find.text('No orders to break down'), findsOneWidget);
      expect(
        find.textContaining('not a market that never bought'),
        findsOneWidget,
      );
    });

    testWidgets('the country view renders totals once an order exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          countries: _countries(ordersAvailable: true),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Countries'));
      await tester.pumpAndSettle();

      // The refusal is conditional on the data, not hard-coded: the same
      // screen shows its totals the moment `ali-orders` has ever run.
      expect(find.text('No orders to break down'), findsNothing);
      expect(find.text('Across every country'), findsOneWidget);
    });

    testWidgets('a partial opportunity score says how much it rests on', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(
            items: [
              <String, Object?>{
                'id': '00000000-0000-4000-8000-000000000001',
                'slug': 'wireless-headset',
                'title': 'Wireless headset',
                'status': 'approved',
                'hero_image_url': null,
                'score': 40.0,
                'measured_components': 2,
                'orders_30d': 42,
                'clicks': null,
                'orders': null,
                'observations': 0,
                'last_observed_at': null,
                'market_observed_at': null,
                'is_available': true,
                'delivery_min_days': null,
                'delivery_max_days': null,
                'commission_percent': null,
                'price': const <Object?>[],
                'shipping': const <Object?>[],
                'components': const <Object?>[
                  {'name': 'demand', 'value': 80.0, 'reason': null},
                  {
                    'name': 'momentum',
                    'value': null,
                    'reason': 'no_observations',
                  },
                  {
                    'name': 'monetization',
                    'value': null,
                    'reason': 'no_commission_source',
                  },
                  {'name': 'conversion', 'value': null, 'reason': 'no_clicks'},
                  {'name': 'market_fit', 'value': 100.0, 'reason': null},
                  {
                    'name': 'stability',
                    'value': null,
                    'reason': 'no_observations',
                  },
                ],
              },
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();

      expect(find.text('40.0'), findsOneWidget);
      // A score out of six where only two components could be measured is a
      // different claim from a score out of six, and the number alone lies.
      expect(find.text('2 of 6 components measured'), findsOneWidget);
      expect(find.text('Scored for SA, priced in SAR.'), findsOneWidget);
    });
  });

  group('Funnel', () {
    testWidgets('an empty funnel says nothing has moved through it', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(analytics: _analytics()));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Funnel'));
      await tester.pumpAndSettle();

      expect(find.text('Nothing has moved through yet'), findsOneWidget);
      // No stage may be drawn at all, because a row of zeroes reads as four
      // measurements that all came back empty.
      expect(find.text('Product views'), findsNothing);
    });

    testWidgets('a measured step is a rate and an unmeasured one is not', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          funnel: _funnel(
            impressions: 100,
            affiliateClicks: 20,
            clickThroughRate: 0.2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Funnel'));
      await tester.pumpAndSettle();

      expect(find.text('20.0% of the step above'), findsOneWidget);
      // Orders are zero under twenty taps, which is a real rate; settled
      // orders sit under zero orders, which is not one. Dividing by nothing
      // is not "0%".
      expect(find.text('0.0% of the step above'), findsOneWidget);
      expect(
        find.text('The step above recorded nothing, so this is not a rate.'),
        findsOneWidget,
      );
    });

    testWidgets('a stage larger than the one above it names the under-count', (
      tester,
    ) async {
      // The live shape: `page_events` gained its first writer long after
      // `affiliate_clicks` had rows, so a window spanning the change records
      // more taps than views.
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          funnel: _funnel(impressions: 2, affiliateClicks: 9),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Funnel'));
      await tester.pumpAndSettle();

      expect(find.textContaining('under-counts'), findsOneWidget);
      // And it must not be dressed up as a conversion of 450%.
      expect(find.textContaining('450.0%'), findsNothing);
    });

    testWidgets('unattributed orders are refused rather than shown as zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(analytics: _analytics(), funnel: _funnel(orders: 3)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Funnel'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('one tracking identifier for every product'),
        findsOneWidget,
      );
      expect(find.text('Attributed orders'), findsNothing);
    });
  });

  group('Funnel in Arabic', () {
    testWidgets('every figure keeps Latin digits', (tester) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          funnel: _funnel(impressions: 1234, affiliateClicks: 617),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'المسار'));
      await tester.pumpAndSettle();

      // The standing decision is Latin digits everywhere, so an Arabic
      // session reads the same numbers the web catalogue prints.
      expect(find.text('1,234'), findsOneWidget);
      expect(find.textContaining('50.0'), findsOneWidget);
      final rendered = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data ?? '')
          .join();
      expect(
        rendered.runes.any(
          (rune) =>
              (rune >= 0x0660 && rune <= 0x0669) ||
              (rune >= 0x06F0 && rune <= 0x06F9),
        ),
        isFalse,
        reason: 'an Arabic-Indic digit reached the funnel',
      );
    });
  });

  group('CSV export', () {
    // One fake for the whole group, because `SharePlus.instance` resolves
    // the platform once and holds it: a per-test replacement would be
    // ignored and the second test would read the first test's file.
    final share = _FakeSharePlatform();
    setUp(() {
      SharePlatform.instance = share;
      share.lastParams = null;
    });

    testWidgets('the product table exports what it shows, blanks and all', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(items: [_row(title: '=HYPERLINK("evil")')]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Export CSV'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export CSV'));
      await tester.pumpAndSettle();

      final text = await share.lastCsv();
      expect(text, contains('Product,Status,Category,Shop'));
      // A title that would otherwise run as a formula is neutralized, and a
      // growth nobody could measure is an empty cell rather than a zero that
      // would sort as "did not grow".
      expect(text, contains('"\'=HYPERLINK(""evil"")"'));
      expect(text, isNot(contains('0.0')));
      expect(text, contains('19.90'));
    });

    testWidgets('the leaderboard exports one column per component', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(items: [_opportunity()]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Export CSV'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export CSV'));
      await tester.pumpAndSettle();

      final text = await share.lastCsv();
      expect(text, contains('Demand,Momentum'));
      // Demand measured 80, momentum measured nothing: the second cell is
      // empty, because a zero would rank an unmeasured component below a
      // measured bad one.
      expect(text.trim().split('\r\n').last, endsWith('80,'));
    });
  });

  group('Funnel on a phone', () {
    testWidgets('it survives a narrow screen at a large text size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          funnel: _funnel(
            impressions: 1200,
            affiliateClicks: 340,
            orders: 12,
            settledOrders: 4,
            clickThroughRate: 0.283,
          ),
          locale: const Locale('ar'),
          textScaler: const TextScaler.linear(1.6),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'المسار'));
      await tester.pumpAndSettle();

      // A stage is a label, a number and a bar on one line, which is exactly
      // the shape that overflows at 1.6x on a 390pt screen. An overflow fails
      // this test on its own; the assertion is that the content is still
      // there rather than clipped away to make room.
      expect(find.text('مشاهدات المنتج'), findsOneWidget);
      expect(find.text('1,200'), findsOneWidget);
    });
  });

  group('Opportunity explanation', () {
    testWidgets('it is asked for rather than run on load', (tester) async {
      final assistant = _FakeAiRepository(
        result: const <String, Object?>{
          'summary': 'It sells and it ships.',
          'strengths': <Object?>['Steady demand'],
          'risks': <Object?>['One supplier'],
        },
      );
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(items: [_opportunity()]),
          ai: assistant,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();

      // A model call per rendered card, unasked, is not what a leaderboard is
      // for.
      expect(assistant.calls, isEmpty);

      await tester.tap(find.text('Explain this score'));
      await tester.pumpAndSettle();

      expect(assistant.calls.single, 'explain_opportunity');
      expect(find.text('It sells and it ships.'), findsOneWidget);
      // Why it ranks and what would make it a mistake are two answers, and
      // the response schema asks for them separately for that reason.
      expect(find.text('• Steady demand'), findsOneWidget);
      expect(find.text('• One supplier'), findsOneWidget);
      // Advisory, and said so: the score stays the server's.
      expect(find.textContaining('advisory'), findsOneWidget);
    });

    testWidgets('an unmeasured component travels with its reason', (
      tester,
    ) async {
      final assistant = _FakeAiRepository(
        result: const <String, Object?>{'summary': 'Read with care.'},
      );
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(items: [_opportunity()]),
          ai: assistant,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explain this score'));
      await tester.pumpAndSettle();

      final components = assistant.lastInput!['components']! as List<Object?>;
      final momentum = components.last! as Map<String, Object?>;
      // The model is told what nobody measured, so it cannot read a missing
      // component as a weak one.
      expect(momentum['value'], isNull);
      expect(momentum['unmeasured_reason'], 'noObservations');
    });

    testWidgets('a refused assistant says so on the card', (tester) async {
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(items: [_opportunity()]),
          ai: _FakeAiRepository(
            result: const <String, Object?>{},
            failure: 'The assistant is not configured.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explain this score'));
      await tester.pumpAndSettle();

      expect(find.text('The assistant is not configured.'), findsOneWidget);
    });

    testWidgets('a build with no AI service refuses rather than throws', (
      tester,
    ) async {
      // No `aiRepositoryProvider` override: the demo build's provider throws
      // on read, and Riverpod rewraps it, so the panel cannot catch it as the
      // `AiException` it started as.
      await tester.pumpWidget(
        _Harness(
          analytics: _analytics(),
          leaderboard: _leaderboard(items: [_opportunity()]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Opportunities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explain this score'));
      await tester.pumpAndSettle();

      expect(
        find.text('AI services are unavailable on this build.'),
        findsOneWidget,
      );
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({
    required this.analytics,
    this.countries,
    this.leaderboard,
    this.funnel,
    this.ai,
    this.locale = const Locale('en'),
    this.textScaler = TextScaler.noScaling,
  });

  final ProductAnalytics analytics;
  final CountryAnalytics? countries;
  final OpportunityLeaderboard? leaderboard;
  final AffiliateFunnel? funnel;
  final AiRepository? ai;
  final Locale locale;
  final TextScaler textScaler;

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
        authControllerProvider.overrideWith(_FakeAuthController.new),
        adminRepositoryProvider.overrideWithValue(_FakeAdminRepository()),
        productAnalyticsProvider.overrideWith((ref) => analytics),
        countryAnalyticsProvider.overrideWith(
          (ref) => countries ?? _countries(),
        ),
        opportunityLeaderboardProvider.overrideWith(
          (ref) => leaderboard ?? _leaderboard(),
        ),
        affiliateFunnelProvider.overrideWith((ref) => funnel ?? _funnel()),
        if (ai case final assistant?)
          aiRepositoryProvider.overrideWithValue(assistant),
      ],
      child: MaterialApp(
        locale: locale,
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
        home: const Scaffold(body: AdminAnalyticsPage()),
      ),
    );
  }
}

class _FakeAuthController extends AuthController {
  @override
  AppUser? build() => _operator;
}

class _FakeAdminRepository implements AdminRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

/// Captures the last share request instead of touching a platform channel.
class _FakeSharePlatform extends SharePlatform with MockPlatformInterfaceMixin {
  ShareParams? lastParams;

  /// The shared file's text, with the byte-order mark stripped.
  Future<String> lastCsv() async {
    final bytes = await lastParams!.files!.single.readAsBytes();
    return utf8.decode(bytes.skip(3).toList());
  }

  @override
  Future<ShareResult> share(ShareParams params) async {
    lastParams = params;
    return const ShareResult('ok', ShareResultStatus.success);
  }
}

/// Records what the panel asked for, so a test can assert it asked at all.
class _FakeAiRepository implements AiRepository {
  _FakeAiRepository({required this.result, this.failure});

  final Map<String, Object?> result;
  final String? failure;

  /// The actions this repository was asked to run, in order.
  final List<String> calls = [];

  final List<Map<String, Object?>> _inputs = [];

  /// The input of the most recent call, or null when there was none.
  Map<String, Object?>? get lastInput => _inputs.isEmpty ? null : _inputs.last;

  @override
  Future<AiAssistResponse> assist({
    required String action,
    required Map<String, Object?> input,
    String? productId,
  }) async {
    calls.add(action);
    _inputs.add(input);
    if (failure case final message?) {
      throw AiException(message);
    }
    return AiAssistResponse(
      action: action,
      result: result,
      humanReviewRequired: true,
    );
  }

  @override
  Future<TranslationResponse> translate({
    required String action,
    required String targetLanguage,
    required Map<String, Object?> content,
    String sourceLanguage = 'auto',
  }) async => throw UnimplementedError('translate is not faked');
}
