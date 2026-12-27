import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/system_health.dart';
import 'package:lookta/features/admin/presentation/admin_health_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _operator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

Map<String, Object?> _item({
  String name = 'ali_market_snapshots',
  Object? note,
}) => <String, Object?>{'name': name, 'note': note};

Map<String, Object?> _check({
  required String key,
  required String group,
  String status = 'ok',
  String summary = 'Every exposed table carries a policy.',
  Object? detail,
}) => <String, Object?>{
  'key': key,
  'group': group,
  'status': status,
  'summary': summary,
  'detail': detail,
};

SystemHealthReport _report({
  String worstStatus = 'ok',
  List<Object?>? checks,
}) => SystemHealthReport.fromJson(<String, Object?>{
  'generated_at': '2026-08-06T09:00:00Z',
  'worst_status': worstStatus,
  'ok_count': 12,
  'warning_count': 0,
  'failed_count': 1,
  'unmeasurable_count': 0,
  'checks':
      checks ??
      <Object?>[_check(key: 'row_level_security', group: 'authorization')],
});

void main() {
  group('System health', () {
    testWidgets('states the worst status and the four counts', (tester) async {
      await tester.pumpWidget(
        _Harness(
          report: _report(
            worstStatus: 'failed',
            checks: <Object?>[
              _check(
                key: 'fx_freshness',
                group: 'data',
                status: 'failed',
                detail: <String, Object?>{
                  'observed': 3,
                  'failing': 1,
                  'truncated': false,
                  'items': <Object?>[_item()],
                },
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Worst status: Failed'), findsOneWidget);
      expect(
        find.text('12 ok, 0 warning, 1 failed, 0 unmeasurable.'),
        findsOneWidget,
      );
    });

    testWidgets('groups checks under the contract own five headings, in '
        'order', (tester) async {
      await tester.pumpWidget(
        _Harness(
          report: _report(
            checks: <Object?>[
              _check(key: 'row_level_security', group: 'authorization'),
              _check(key: 'function_search_path', group: 'schema'),
              _check(key: 'cron_schedules', group: 'schedules'),
              _check(key: 'fx_freshness', group: 'data'),
              _check(key: 'provider_grant', group: 'providers'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final heading in const [
        'Authorization',
        'Schema',
        'Schedules',
        'Data',
        'Providers',
      ]) {
        expect(find.text(heading), findsOneWidget);
      }
      // The contract's own order, not alphabetical or insertion order into a
      // map: authorization first, providers last.
      final authorizationTop = tester.getTopLeft(find.text('Authorization')).dy;
      final providersTop = tester.getTopLeft(find.text('Providers')).dy;
      expect(authorizationTop, lessThan(providersTop));
    });

    testWidgets('a failing check discloses its items and honestly reports '
        'a truncation', (tester) async {
      await tester.pumpWidget(
        _Harness(
          report: _report(
            worstStatus: 'failed',
            checks: <Object?>[
              _check(
                key: 'fx_freshness',
                group: 'data',
                status: 'failed',
                summary: 'Two currency pairs have not refreshed in 3 days.',
                detail: <String, Object?>{
                  'observed': 41,
                  'failing': 41,
                  'truncated': true,
                  'items': <Object?>[
                    _item(name: 'USD/SAR', note: 'last refreshed 3 days ago'),
                  ],
                },
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Two currency pairs have not refreshed in 3 days.'),
        findsOneWidget,
      );
      expect(find.text('Currency rate freshness'), findsOneWidget);

      await tester.tap(find.text('Currency rate freshness'));
      await tester.pumpAndSettle();

      expect(
        find.text('• USD/SAR — last refreshed 3 days ago'),
        findsOneWidget,
      );
      expect(find.text('Showing 1 of 41.'), findsOneWidget);
    });

    testWidgets('unmeasurable is never presented as ok', (tester) async {
      await tester.pumpWidget(
        _Harness(
          report: _report(
            worstStatus: 'unmeasurable',
            checks: <Object?>[
              _check(
                key: 'fx_freshness',
                group: 'data',
                status: 'unmeasurable',
                summary: 'The refresh job has never written a run.',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Its own word, never "OK".
      expect(find.text('Unmeasurable'), findsOneWidget);
      expect(find.text('OK'), findsNothing);
      expect(
        find.textContaining('The refresh job has never written a run.'),
        findsOneWidget,
      );
    });

    testWidgets('a key this build has never heard of still renders, with '
        'its raw name and the server summary', (tester) async {
      await tester.pumpWidget(
        _Harness(
          report: _report(
            checks: <Object?>[
              _check(
                key: 'a_future_check',
                group: 'authorization',
                summary: 'A check this build has never heard of.',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('a_future_check'), findsOneWidget);
      expect(
        find.text('A check this build has never heard of.'),
        findsOneWidget,
      );
    });

    testWidgets('an empty checks array renders as a failure, not an empty '
        'illustration', (tester) async {
      await tester.pumpWidget(
        _Harness(report: _report(checks: const <Object?>[])),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('No checks returned'), findsOneWidget);
      expect(
        find.textContaining('That is a failure to render as one'),
        findsOneWidget,
      );
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.report});

  final SystemHealthReport report;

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
        systemHealthProvider.overrideWith((ref) => report),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: LooktaTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminHealthPage()),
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
