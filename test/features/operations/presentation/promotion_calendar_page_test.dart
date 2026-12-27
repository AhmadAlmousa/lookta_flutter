import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/app/theme/lookta_tokens.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/operations/domain/promotion_calendar.dart';
import 'package:lookta/features/operations/presentation/promotion_calendar_page.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _operator = AppUser(id: 'user-1', email: 'operator@lookta.test');

Map<String, Object?> _entry({
  required String id,
  required String kind,
  required String title,
  String? slug,
  String? productTitle,
  String? code,
  String? countryCode,
  String? currencyCode,
  Duration? endsIn,
}) => <String, Object?>{
  'id': id,
  'kind': kind,
  'product_id': kind == 'coupon' ? 'product-1' : null,
  'slug': slug,
  'product_title': productTitle,
  'title': title,
  'code': code,
  'starts_at': null,
  'ends_at': endsIn == null
      ? null
      : DateTime.now().add(endsIn).toUtc().toIso8601String(),
  'country_code': countryCode,
  'currency_code': currencyCode,
};

PromotionCalendar _calendar({
  required List<Map<String, Object?>> entries,
  String scope = 'administrator',
  int couponTotal = 0,
  bool truncated = false,
}) => PromotionCalendar.fromJson(<String, Object?>{
  'generated_at': DateTime.now().toUtc().toIso8601String(),
  'scope': scope,
  'entry_limit': 500,
  'truncated': truncated,
  'coupon_total': couponTotal,
  'campaign_total': entries.length - couponTotal,
  'entries': entries,
});

/// The colour of one entry's countdown, addressed by entry rather than by the
/// words it prints — "Expired" is also a filter chip, so a text finder here
/// matches more than one widget.
Color _countdownColor(WidgetTester tester, String entryId) {
  return tester
      .widget<Text>(find.byKey(ValueKey('promotion-countdown-$entryId')))
      .style!
      .color!;
}

void main() {
  group('Promotion calendar', () {
    testWidgets('an empty calendar names the provider limitation', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(calendar: _calendar(entries: const [])));
      await tester.pumpAndSettle();

      expect(find.text('Nothing expires yet'), findsOneWidget);
      expect(
        find.textContaining(
          'the AliExpress promotion API supports no Gulf market',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a campaign-only calendar still says why coupons are absent', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            entries: [
              _entry(
                id: 'c1',
                kind: 'campaign',
                title: 'Ramadan lanterns',
                slug: 'ramadan-lanterns',
                endsIn: const Duration(days: 30),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ramadan lanterns'), findsOneWidget);
      expect(
        find.textContaining('No coupons here, and none are expected'),
        findsOneWidget,
      );
    });

    testWidgets('the countdown bands are coloured by urgency', (tester) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            entries: [
              _entry(
                id: 'c1',
                kind: 'campaign',
                title: 'Closed',
                endsIn: const Duration(days: -2),
              ),
              _entry(
                id: 'c2',
                kind: 'campaign',
                title: 'Urgent',
                endsIn: const Duration(days: 3),
              ),
              _entry(
                id: 'c3',
                kind: 'campaign',
                title: 'Comfortable',
                endsIn: const Duration(days: 30),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Everything, so the closed window is on screen beside the rest.
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();

      final semantics = LooktaTheme.light.extension<LooktaSemanticColors>()!;
      expect(
        _countdownColor(tester, 'c1'),
        LooktaTheme.light.colorScheme.error,
      );
      expect(_countdownColor(tester, 'c2'), semantics.warning);
      expect(_countdownColor(tester, 'c3'), semantics.success);
    });

    testWidgets('an undated entry is labelled rather than counted down', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            entries: [_entry(id: 'c1', kind: 'campaign', title: 'Open ended')],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Two places, deliberately: the countdown, and the window line beneath
      // it. Neither invents a date, and neither counts down from one.
      expect(find.text('No end date'), findsNWidgets(2));
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('promotion-countdown-c1')))
            .data,
        'No end date',
      );
      expect(find.text('0d'), findsNothing);
    });

    testWidgets('a coupon shows its market, currency, and selectable code', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            couponTotal: 1,
            entries: [
              _entry(
                id: 'p1',
                kind: 'coupon',
                title: 'A 10% coupon',
                slug: 'wireless-headset',
                productTitle: 'Wireless headset',
                code: 'SAVE10',
                countryCode: 'SA',
                currencyCode: 'USD',
                endsIn: const Duration(days: 3),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Coupon'), findsOneWidget);
      expect(find.text('Wireless headset'), findsOneWidget);
      expect(find.textContaining('SA · USD'), findsOneWidget);
      expect(find.widgetWithText(SelectableText, 'SAVE10'), findsOneWidget);
    });

    testWidgets('a coupon with no currency says so instead of leaving a gap', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            couponTotal: 1,
            entries: [
              _entry(
                id: 'p1',
                kind: 'coupon',
                title: 'A 10% coupon',
                slug: 'wireless-headset',
                countryCode: 'SA',
                endsIn: const Duration(days: 3),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('No currency recorded'), findsOneWidget);
    });

    testWidgets('the filter chips move between upcoming and expired', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            entries: [
              _entry(
                id: 'c1',
                kind: 'campaign',
                title: 'Closed',
                endsIn: const Duration(days: -2),
              ),
              _entry(
                id: 'c2',
                kind: 'campaign',
                title: 'Open',
                endsIn: const Duration(days: 3),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Upcoming is the default, so the closed window starts off screen.
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Closed'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Expired'));
      await tester.pumpAndSettle();

      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('Open'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();

      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('a filter with nothing in it explains itself', (tester) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(
            entries: [
              _entry(
                id: 'c1',
                kind: 'campaign',
                title: 'Open',
                endsIn: const Duration(days: 3),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Expired'));
      await tester.pumpAndSettle();

      // Distinct from the empty calendar: the data exists, the view is empty.
      expect(find.text('Nothing in this view'), findsOneWidget);
      expect(find.text('Nothing expires yet'), findsNothing);
    });

    testWidgets('the scope line says which caller the list is for', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(
          calendar: _calendar(entries: const [], scope: 'own'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Your own campaigns, and coupons on the products you own.'),
        findsOneWidget,
      );
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.calendar});

  final PromotionCalendar calendar;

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
        promotionCalendarProvider.overrideWith((ref) => calendar),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: PromotionCalendarPage()),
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
