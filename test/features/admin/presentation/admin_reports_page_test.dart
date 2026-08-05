import 'package:checks/checks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/report_subscription.dart';
import 'package:lookta/features/admin/presentation/admin_reports_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

const _operator = AppUser(id: 'user-1', email: 'admin@lookta.test');

Map<String, Object?> _row({
  String frequency = 'weekly',
  Object? weekday = 1,
  int hour = 9,
  String timezone = 'Asia/Riyadh',
  String delivery = 'in_app',
  bool isActive = true,
  Object? lastSentAt,
}) => <String, Object?>{
  'id': '00000000-0000-4000-8000-000000000090',
  'frequency': frequency,
  'weekday': weekday,
  'hour': hour,
  'timezone': timezone,
  'delivery': delivery,
  'is_active': isActive,
  'last_sent_at': lastSentAt,
  'next_send_at': '2026-08-10T06:00:00Z',
};

void main() {
  group('ReportSubscription', () {
    test('a caller with no schedule reads as null rather than an error', () {
      // Never having subscribed is the ordinary first visit to the screen.
      check(
        ReportSubscription.readReply(<String, Object?>{'subscription': null}),
      ).isNull();
    });

    test('a monthly schedule carries no weekday', () {
      final subscription = ReportSubscription.readReply(<String, Object?>{
        'subscription': _row(frequency: 'monthly', weekday: null),
      })!;

      check(subscription.frequency).equals(ReportFrequency.monthly);
      // Null rather than a stale day: the row does not use one, and keeping
      // a value would make it read as though it meant something.
      check(subscription.weekday).isNull();
    });

    test('a schedule that has never fired is not the same as inactive', () {
      final never = ReportSubscription.readReply(<String, Object?>{
        'subscription': _row(),
      })!;

      check(never.hasSent).isFalse();
      check(never.isActive).isTrue();
    });

    test('an unknown delivery mode falls back to the column default', () {
      final subscription = ReportSubscription.readReply(<String, Object?>{
        'subscription': _row(delivery: 'carrier_pigeon'),
      })!;

      check(subscription.delivery).equals(ReportDelivery.inApp);
    });
  });

  group('Scheduled reports', () {
    testWidgets('a first visit offers a schedule rather than an error', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      expect(find.textContaining('no scheduled report yet'), findsOneWidget);
      expect(find.text('Save schedule'), findsOneWidget);
      // Nothing to pause when nothing is running.
      expect(find.text('Pause reports'), findsNothing);
    });

    testWidgets('it states what the report contains before subscribing', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      expect(find.textContaining('Catalogue counts'), findsOneWidget);
      // The load-bearing sentence: a digest that promised earnings and
      // carried none would be the worse surprise.
      expect(
        find.textContaining('It does not include earnings'),
        findsOneWidget,
      );
    });

    testWidgets('an existing schedule shows its next send and timezone', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(subscription: _row()));
      await tester.pumpAndSettle();

      expect(find.text('Running'), findsOneWidget);
      expect(find.text('Not sent yet'), findsOneWidget);
      expect(find.textContaining('Asia/Riyadh'), findsOneWidget);
      expect(find.text('Pause reports'), findsOneWidget);
    });

    testWidgets('a monthly schedule offers no weekday to choose', (
      tester,
    ) async {
      await tester.pumpWidget(
        _Harness(subscription: _row(frequency: 'monthly', weekday: null)),
      );
      await tester.pumpAndSettle();

      // Offering one would imply a choice the server discards.
      expect(find.text('Day'), findsNothing);
      // The rest of the form is still there, so the weekday is absent by
      // choice rather than because the form failed to render.
      expect(find.text('Hour'), findsWidgets);
    });

    testWidgets('a paused schedule says so and offers no second pause', (
      tester,
    ) async {
      await tester.pumpWidget(_Harness(subscription: _row(isActive: false)));
      await tester.pumpAndSettle();

      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Pause reports'), findsNothing);
      // Still savable, because pausing deactivates rather than deletes.
      expect(find.text('Save schedule'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({this.subscription});

  final Map<String, Object?>? subscription;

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
        reportSubscriptionProvider.overrideWith(
          (ref) => ReportSubscription.readReply(<String, Object?>{
            'subscription': subscription,
          }),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminReportsPage()),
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
