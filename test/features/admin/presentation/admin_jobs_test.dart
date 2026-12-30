import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/app/app_config.dart';
import 'package:lookta/app/theme/lookta_theme.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/features/admin/application/admin_providers.dart';
import 'package:lookta/features/admin/data/admin_repository.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/domain/job_run.dart';
import 'package:lookta/features/admin/presentation/admin_dashboard.dart';
import 'package:lookta/features/admin/presentation/admin_jobs_page.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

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

  group('Jobs and runs', () {
    testWidgets('opens narrowed to the runs that reported trouble', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(runs: _runs);
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminJobsPage()),
      );
      await tester.pumpAndSettle();

      // The narrowing is sent to the server, not applied to a loaded page:
      // the failure being triaged is often not among the newest rows.
      expect(repository.runQueries.single.attentionOnly, isTrue);
      expect(_runNamed('Discovery score recompute'), findsOneWidget);
      // A succeeded run that still counted failures is kept, because that
      // partly-failed run is the case this screen exists for.
      expect(_runNamed('Affiliate order pull'), findsOneWidget);
      // The clean run is not.
      expect(_runNamed('Catalogue sync and drift detection'), findsNothing);
    });

    testWidgets('turning off the filter asks the server for everything', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(runs: _runs);
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminJobsPage()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(repository.runQueries.last.attentionOnly, isFalse);
      expect(_runNamed('Catalogue sync and drift detection'), findsOneWidget);
    });

    testWidgets('a run this build cannot classify never reads as success', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(
        runs: [
          <String, Object?>{
            ..._runs.first,
            'status': 'abandoned',
            'failed_count': 1,
          },
        ],
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminJobsPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unrecognized status'), findsOneWidget);
      expect(find.text('Succeeded'), findsNothing);
    });

    testWidgets('a job with no client entry point says so instead of offering '
        'a button that cannot work', (tester) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(runs: _runs),
          child: const AdminJobsPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Every cron processor is listed, and each is described rather than
      // given a control: their execute grant is `service_role` only.
      expect(find.text('Currency rate refresh'), findsOneWidget);
      expect(
        find.text('Scheduled only — no client may start it.'),
        findsNWidgets(
          ScheduledJob.values.where((job) => !job.isRerunnable).length,
        ),
      );
      // And the three that can be started carry the dashboard's own buttons.
      for (final label in const [
        'Run AliExpress sync',
        'Pull affiliate orders',
        'Recompute discovery scores',
      ]) {
        expect(find.widgetWithText(FilledButton, label), findsOneWidget);
      }
    });

    testWidgets('every job in the catalogue now records a run, but only a '
        'cron job still carries the never-fired caveat', (tester) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(runs: _runs),
          child: const AdminJobsPage(),
        ),
      );
      await tester.pumpAndSettle();

      // All ten jobs write to job_runs now, including the seven SQL
      // processors the dispatcher backs.
      expect(
        find.text('Records a run here.'),
        findsNWidgets(ScheduledJob.values.length),
      );
      // Only the seven cron-only jobs still need the caveat: a
      // console-started job cannot go untried the way a paused cron schedule
      // can.
      expect(
        find.text(
          'Only when it fires — an absent row means it has not run, not '
          'that it ran clean.',
        ),
        findsNWidgets(
          ScheduledJob.values.where((job) => !job.isRerunnable).length,
        ),
      );
    });

    testWidgets('an empty table says why, and does not imply the schedules '
        'are healthy', (tester) async {
      await tester.pumpWidget(
        _Harness(
          repository: _FakeAdminRepository(),
          child: const AdminJobsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No runs recorded'), findsOneWidget);
      expect(
        find.textContaining('is not evidence that they ran'),
        findsOneWidget,
      );
    });

    testWidgets('an empty filtered view blames the filter, not the jobs', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(runs: [_runs.first]);
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminJobsPage()),
      );
      await tester.pumpAndSettle();

      // A run exists, it just did not fail — so the filter is the reason the
      // list is empty, and saying "nothing has ever run" would be false.
      expect(
        find.text('No run matches these filters. Widen them to see the rest.'),
        findsOneWidget,
      );
      expect(find.textContaining('is not evidence'), findsNothing);
    });

    testWidgets('a run shows the errors it kept and what it recorded', (
      tester,
    ) async {
      final repository = _FakeAdminRepository(runs: _runs);
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminJobsPage()),
      );
      await tester.pumpAndSettle();

      await tester.tap(_runNamed('Affiliate order pull'));
      await tester.pumpAndSettle();

      expect(find.text('Order 9001 had no matching product.'), findsOneWidget);
      // The cursor state is rendered whole, so a key this build has never
      // heard of still reaches the reader.
      expect(find.textContaining('next_offset'), findsOneWidget);
    });

    testWidgets('a retention run names which table each deletion came from', (
      tester,
    ) async {
      // The one job whose run row carries a breakdown rather than the
      // "changed count only" note. A total of six with no table beside it
      // would be the least useful thing this screen could say about a job
      // that deletes rows, which is why `run_scheduled_job` publishes the
      // processor's own object as `cursor_state` — and why rendering it
      // whole, rather than parsing the keys this build knows, is what keeps a
      // window added later from being invisible here.
      final repository = _FakeAdminRepository(
        runs: [
          <String, Object?>{
            ..._runs.first,
            'job_name': 'process_data_retention',
            'failed_count': 1,
            'cursor_state': <String, Object?>{
              'reports': 'per_table',
              'deleted_total': 6,
              'deleted': <String, Object?>{
                'product_live_cache': 3,
                'affiliate_link_cache': 3,
                'job_runs': 0,
              },
              'rules': <String, Object?>{'run_history_days': 30},
            },
          },
        ],
      );
      await tester.pumpWidget(
        _Harness(repository: repository, child: const AdminJobsPage()),
      );
      await tester.pumpAndSettle();

      expect(
        _runNamed('Expired cache and run-history cleanup'),
        findsOneWidget,
      );
      await tester.tap(_runNamed('Expired cache and run-history cleanup'));
      await tester.pumpAndSettle();

      expect(find.textContaining('product_live_cache'), findsOneWidget);
      expect(find.textContaining('run_history_days'), findsOneWidget);
    });
  });
}

/// Finds a job name inside the run list rather than the catalogue below it.
///
/// Both halves of the page name the same jobs on purpose — the list says what
/// ran, the catalogue says what exists — so every run assertion has to say
/// which half it means.
Finder _runNamed(String label) =>
    find.descendant(of: find.byType(ExpansionTile), matching: find.text(label));

/// One run of each shape the three writers actually produce.
final _runs = <Map<String, Object?>>[
  <String, Object?>{
    'id': 'run-a',
    'job_name': 'ali-sync',
    'status': 'succeeded',
    'scanned_count': 40,
    'changed_count': 3,
    'skipped_count': 37,
    'failed_count': 0,
    'error_samples': <Object?>[],
    'cursor_state': null,
    'started_at': '2026-08-05T09:00:00Z',
    'finished_at': '2026-08-05T09:00:12Z',
    'created_at': '2026-08-05T09:00:00Z',
  },
  <String, Object?>{
    'id': 'run-b',
    'job_name': 'ali-orders',
    'status': 'succeeded',
    'scanned_count': 8,
    'changed_count': 6,
    'skipped_count': 0,
    'failed_count': 2,
    'error_samples': <Object?>[
      <String, Object?>{'message': 'Order 9001 had no matching product.'},
    ],
    'cursor_state': <String, Object?>{'next_offset': 24},
    'started_at': '2026-08-05T08:00:00Z',
    'finished_at': '2026-08-05T08:00:30Z',
    'created_at': '2026-08-05T08:00:00Z',
  },
  <String, Object?>{
    'id': 'run-c',
    'job_name': 'recompute_scores',
    'status': 'failed',
    'scanned_count': 12,
    'changed_count': 0,
    'skipped_count': 0,
    'failed_count': 12,
    'error_samples': <Object?>['division by zero'],
    'cursor_state': null,
    'started_at': '2026-08-05T07:00:00Z',
    'finished_at': '2026-08-05T07:00:02Z',
    'created_at': '2026-08-05T07:00:00Z',
  },
];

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
  AppUser? build() => _administrator;
}

class _FakeAdminRepository implements AdminRepository {
  _FakeAdminRepository({
    this.aliSync,
    this.aliOrders,
    this.scoreRun,
    this.aliSyncFailure,
    this.runs = const <Map<String, Object?>>[],
  });

  final JobRunResult? aliSync;
  final JobRunResult? aliOrders;
  final JobRunResult? scoreRun;
  final AppFailure? aliSyncFailure;

  /// `job_runs` rows this read answers with, before filtering.
  final List<Map<String, Object?>> runs;

  /// Filters each read was asked for, so a test can prove the narrowing
  /// reached the server rather than being applied to a loaded page.
  final List<({String? jobName, JobRunStatus? status, bool attentionOnly})>
  runQueries = [];

  @override
  Future<List<JobRun>> fetchJobRuns({
    String? jobName,
    JobRunStatus? status,
    bool attentionOnly = false,
    int limit = AdminRepository.jobRunLimit,
  }) async {
    runQueries.add((
      jobName: jobName,
      status: status,
      attentionOnly: attentionOnly,
    ));
    return runs
        .where((row) {
          if (jobName != null && row['job_name'] != jobName) return false;
          if (status != null && row['status'] != status.wireName) return false;
          if (attentionOnly) {
            final failed = (row['failed_count'] as num?)?.toInt() ?? 0;
            if (row['status'] != 'failed' && failed == 0) return false;
          }
          return true;
        })
        .map(JobRun.fromRow)
        .toList(growable: false);
  }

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
