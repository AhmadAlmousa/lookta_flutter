import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/presentation/admin_dashboard.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';

const _administrator = AppUser(id: 'admin-1', email: 'admin@lookta.test');

AdminOverview _overview() => AdminOverview.fromJson(<String, Object?>{
  'product_status_counts': <String, Object?>{'approved': 1},
  'active_role_counts': <String, Object?>{'administrator': 1},
});

void main() {
  group('Jobs section', () {
    testWidgets('running ali-sync reports the checked and changed counts', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(
        aliSync: const JobRunResult(
          jobRunId: 'run-1',
          status: JobRunStatus.succeeded,
          scannedCount: 40,
          skippedCount: 35,
          changedCount: 5,
        ),
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminDashboard()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Run AliExpress sync'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Run AliExpress sync'));
      await tester.pumpAndSettle();

      expect(
        find.text('Checked 40, matched 35, flagged 5 changed.'),
        findsOneWidget,
      );
      // The order-sync button is untouched and still enabled.
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Pull affiliate orders'),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('running ali-orders reports pulled and saved counts', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(
        aliOrders: const JobRunResult(
          jobRunId: 'run-2',
          status: JobRunStatus.succeeded,
          scannedCount: 12,
          changedCount: 9,
        ),
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminDashboard()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pull affiliate orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pull affiliate orders'));
      await tester.pumpAndSettle();

      expect(find.text('Pulled 12, saved 9 orders.'), findsOneWidget);
    });

    testWidgets('recomputing scores reports scored and moved counts', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(
        scoreRun: const JobRunResult(
          jobRunId: 'run-3',
          status: JobRunStatus.succeeded,
          scannedCount: 13,
          changedCount: 1,
          skippedCount: 12,
        ),
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminDashboard()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Recompute discovery scores'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Recompute discovery scores'));
      await tester.pumpAndSettle();

      expect(find.text('Scored 13, 1 moved.'), findsOneWidget);
      // The other two buttons are independently stateful and still enabled.
      for (final label in const [
        'Run AliExpress sync',
        'Pull affiliate orders',
      ]) {
        expect(
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, label))
              .onPressed,
          isNotNull,
        );
      }
    });

    testWidgets('a failed score run reports the failure, not a success', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(
        scoreRun: const JobRunResult(
          jobRunId: 'run-4',
          status: JobRunStatus.failed,
          scannedCount: 13,
          failedCount: 13,
        ),
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminDashboard()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Recompute discovery scores'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Recompute discovery scores'));
      await tester.pumpAndSettle();

      expect(find.text('Failed: 13 of 13 rows failed.'), findsOneWidget);
      expect(find.text('Scored 13, 0 moved.'), findsNothing);
    });

    testWidgets('a transport failure renders the generic mapped message', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(
        aliSyncFailure: const AppFailure(
          code: AppFailureCode.unavailable,
          message: 'boom',
        ),
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminDashboard()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Run AliExpress sync'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Run AliExpress sync'));
      await tester.pumpAndSettle();

      expect(find.text('The change could not be completed.'), findsOneWidget);
    });
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.child, required this.repository});

  final Widget child;
  final AdminRepository repository;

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
        adminRepositoryProvider.overrideWithValue(repository),
        adminOverviewProvider.overrideWith((ref) => _overview()),
        reviewQueueProvider.overrideWith((ref) => const []),
      ],
      child: MaterialApp(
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
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  _FakeAdminRepository({
    this.aliSync,
    this.aliOrders,
    this.scoreRun,
    this.aliSyncFailure,
  });

  final JobRunResult? aliSync;
  final JobRunResult? aliOrders;
  final JobRunResult? scoreRun;
  final AppFailure? aliSyncFailure;

  @override
  Future<JobRunResult> runAliSync() async {
    if (aliSyncFailure case final failure?) throw failure;
    return aliSync!;
  }

  @override
  Future<JobRunResult> runAliOrdersSync() async => aliOrders!;

  @override
  Future<JobRunResult> recomputeScores() async => scoreRun!;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}
