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
    test('every job that writes a run row is catalogued as recording one', () {
      // Exactly three write to `job_runs`: the two Edge Functions and
      // `recompute_scores`, which inserts its row `running` before the work.
      check(
        ScheduledJob.recorded.map((job) => job.wireName).toList(),
      ).deepEquals(<String>['ali-sync', 'ali-orders', 'recompute_scores']);
    });

    test('every recorded job can also be started from the console', () {
      for (final job in ScheduledJob.recorded) {
        check(
          because: '${job.wireName} records runs, so it must be re-runnable',
          job.isRerunnable,
        ).isTrue();
      }
    });

    test('a cron processor is neither recorded nor re-runnable', () {
      // Its `execute` grant is `service_role` only, so a button for one could
      // not work however it were labelled.
      for (final job in ScheduledJob.values.where((job) => !job.recordsRuns)) {
        check(job.rerun).equals(JobRerun.cronOnly);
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
