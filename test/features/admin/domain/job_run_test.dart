import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/admin/domain/job_run.dart';

Map<String, Object?> _row({
  String jobName = 'ali-sync',
  String status = 'succeeded',
  int failedCount = 0,
  Object? errorSamples = const <Object?>[],
  Object? cursorState,
  String? startedAt = '2026-08-05T09:00:00Z',
  String? finishedAt = '2026-08-05T09:00:12Z',
}) => <String, Object?>{
  'id': 'run-1',
  'job_name': jobName,
  'status': status,
  'scanned_count': 40,
  'changed_count': 3,
  'skipped_count': 37,
  'failed_count': failedCount,
  'error_samples': errorSamples,
  'cursor_state': cursorState,
  'started_at': startedAt,
  'finished_at': finishedAt,
  'created_at': '2026-08-05T09:00:00Z',
};

void main() {
  group('JobRunStatus', () {
    test('reads all four values queue_status can hold', () {
      check(JobRunStatus.fromWire('queued')).equals(JobRunStatus.queued);
      check(JobRunStatus.fromWire('running')).equals(JobRunStatus.running);
      check(JobRunStatus.fromWire('succeeded')).equals(JobRunStatus.succeeded);
      check(JobRunStatus.fromWire('failed')).equals(JobRunStatus.failed);
    });

    test('defaults an unrecognized value to unknown rather than success', () {
      check(JobRunStatus.fromWire('abandoned')).equals(JobRunStatus.unknown);
      check(JobRunStatus.fromWire(null)).equals(JobRunStatus.unknown);
    });
  });

  group('JobRun', () {
    test('a run that only counted per-item failures still needs attention', () {
      // The case the screen exists for: `ali-orders` reports the run itself as
      // succeeded while counting orders it could not match.
      final run = JobRun.fromRow(_row(failedCount: 2));

      check(run.status).equals(JobRunStatus.succeeded);
      check(run.needsAttention).isTrue();
    });

    test('a clean run needs no attention', () {
      check(JobRun.fromRow(_row()).needsAttention).isFalse();
    });

    test('attention is exactly what the server filter selects', () {
      // `fetchJobRuns` sends `status.eq.failed,failed_count.gt.0`. If this
      // getter ever widens past that rule, "failures only" starts hiding rows
      // it marks — so the two are held together here.
      bool serverWouldSelect(JobRun run) =>
          run.status == JobRunStatus.failed || run.failedCount > 0;

      for (final run in <JobRun>[
        JobRun.fromRow(_row()),
        JobRun.fromRow(_row(failedCount: 2)),
        JobRun.fromRow(_row(status: 'failed')),
        JobRun.fromRow(_row(status: 'running', finishedAt: null)),
        JobRun.fromRow(_row(status: 'abandoned')),
        JobRun.fromRow(_row(errorSamples: <Object?>['boom'])),
      ]) {
        check(
          because: 'attention must match the server filter for ${run.status}',
          run.needsAttention,
        ).equals(serverWouldSelect(run));
      }
    });

    test('a run that started and never finished is stalled', () {
      final run = JobRun.fromRow(_row(status: 'running', finishedAt: null));

      check(run.isStalled).isTrue();
      check(run.duration).isNull();
    });

    test('a finished run reports its duration', () {
      check(
        JobRun.fromRow(_row()).duration,
      ).equals(const Duration(seconds: 12));
    });

    test('reads both error sample shapes the writers produce', () {
      // `ali-sync` appends plain strings; `ali-orders` and `recompute_scores`
      // append `{"message": …}`. Neither may be the only shape understood.
      final run = JobRun.fromRow(
        _row(
          errorSamples: <Object?>[
            'division by zero',
            <String, Object?>{'message': 'Order 9001 had no product.'},
          ],
        ),
      );

      check(
        run.errorSamples,
      ).deepEquals(<String>['division by zero', 'Order 9001 had no product.']);
    });

    test(
      'keeps an unreadable sample as its own JSON rather than dropping it',
      () {
        final run = JobRun.fromRow(
          _row(
            errorSamples: <Object?>[
              <String, Object?>{'unexpected': 'shape'},
            ],
          ),
        );

        check(run.errorSamples).deepEquals(<String>['{"unexpected":"shape"}']);
      },
    );

    test('drops a blank sample, which is evidence of nothing', () {
      final run = JobRun.fromRow(_row(errorSamples: <Object?>['  ', null]));

      check(run.errorSamples).isEmpty();
    });

    test(
      'reads cursor state as an open map, keeping keys it does not know',
      () {
        final run = JobRun.fromRow(
          _row(
            cursorState: <String, Object?>{'next_offset': 24, 'future': true},
          ),
        );

        check(run.cursorState).isNotNull().deepEquals(<String, Object?>{
          'next_offset': 24,
          'future': true,
        });
      },
    );

    test('an absent cursor state reads as null, not an empty map', () {
      check(JobRun.fromRow(_row()).cursorState).isNull();
      check(
        JobRun.fromRow(_row(cursorState: <String, Object?>{})).cursorState,
      ).isNull();
    });
  });

  group('ScheduledJob', () {
    test('every catalogued job writes to job_runs, now the dispatcher backs '
        'the seven SQL processors too', () {
      // All ten: the two Edge Functions, `recompute_scores`, and the seven
      // SQL processors, which now write their own row through the dispatcher
      // their cron line calls.
      //
      // This list is the one thing holding the client to the database's own
      // allow-list in `run_scheduled_job`. A processor the migration added
      // and this enum did not would render its runs as an unrecognized job
      // name — which is exactly how `recompute_scores` was missed once.
      check(
        ScheduledJob.recorded.map((job) => job.wireName).toList(),
      ).deepEquals(<String>[
        'ali-sync',
        'ali-orders',
        'recompute_scores',
        'process_product_campaign_schedule',
        'process_saved_search_deliveries',
        'process_product_watchlists',
        'process_fx_refresh',
        'process_provider_grant_alerts',
        'process_analytics_reports',
        'process_data_retention',
      ]);
    });

    test('every job that can be started from the console also records a '
        'run', () {
      // The reverse does not hold any more: a cron processor now records
      // runs too, but its `execute` grant is still `service_role` only, so a
      // button for one still could not work however it were labelled.
      for (final job in ScheduledJob.values.where((job) => job.isRerunnable)) {
        check(
          because: '${job.wireName} is re-runnable, so it must be recorded',
          job.recordsRuns,
        ).isTrue();
      }
    });

    test('a cron processor now records runs, but is still not re-runnable', () {
      for (final job in ScheduledJob.values.where(
        (job) => job.rerun == JobRerun.cronOnly,
      )) {
        check(
          because:
              '${job.wireName} writes to job_runs through the '
              'dispatcher its cron line calls',
          job.recordsRuns,
        ).isTrue();
        check(job.isRerunnable).isFalse();
      }
    });

    test('finds a catalogued job by the name it records', () {
      check(
        ScheduledJob.fromWire('recompute_scores'),
      ).equals(ScheduledJob.recomputeScores);
      check(ScheduledJob.fromWire('something-new')).isNull();
    });
  });

  group('JobRunFilter', () {
    test('opens narrowed to failures, because that is why it is opened', () {
      const filter = JobRunFilter();

      check(filter.attentionOnly).isTrue();
      check(filter.isNarrowed).isTrue();
    });

    test('clearing a field is distinct from leaving it alone', () {
      // Both fields treat null as a meaningful value, so copyWith cannot use
      // it as "unchanged" — the clear flags are what separate the two.
      const filter = JobRunFilter(jobName: 'ali-sync');

      check(
        filter.copyWith(status: JobRunStatus.failed).jobName,
      ).equals('ali-sync');
      check(filter.copyWith(clearJobName: true).jobName).isNull();
    });

    test('nothing narrowed is not narrowed', () {
      const filter = JobRunFilter(attentionOnly: false);

      check(filter.isNarrowed).isFalse();
    });
  });
}
