/// Recorded scheduled runs, and what may safely be started again.
library;

import 'dart:convert';

import 'admin_models.dart';

/// One row of `public.job_runs`.
///
/// A plain table read: `job_runs_admin_all` already covers every column and
/// `authenticated` already holds the table grant, so nothing here needs an
/// aggregate RPC. Every field is parsed null-tolerant for the same reason the
/// dashboard's job result is — a run that died before writing a count must
/// still render, because that run is the one being triaged.
class JobRun {
  /// Creates a run record.
  const JobRun({
    required this.id,
    required this.jobName,
    required this.status,
    required this.createdAt,
    this.idempotencyKey,
    this.scannedCount = 0,
    this.changedCount = 0,
    this.skippedCount = 0,
    this.failedCount = 0,
    this.errorSamples = const <String>[],
    this.cursorState,
    this.startedAt,
    this.finishedAt,
  });

  /// Reads a `job_runs` row as PostgREST returns it.
  factory JobRun.fromRow(Map<String, Object?> row) {
    return JobRun(
      id: row['id'] as String? ?? '',
      jobName: row['job_name'] as String? ?? '',
      status: JobRunStatus.fromWire(row['status']),
      idempotencyKey: row['idempotency_key'] as String?,
      scannedCount: _count(row['scanned_count']),
      changedCount: _count(row['changed_count']),
      skippedCount: _count(row['skipped_count']),
      failedCount: _count(row['failed_count']),
      errorSamples: readErrorSamples(row['error_samples']),
      cursorState: _object(row['cursor_state']),
      startedAt: _time(row['started_at']),
      finishedAt: _time(row['finished_at']),
      createdAt: _time(row['created_at']) ?? DateTime.now(),
    );
  }

  /// Row identifier.
  final String id;

  /// Which job wrote this row, as the job named itself.
  final String jobName;

  /// State the job last reported.
  final JobRunStatus status;

  /// Deduplication key, when the job claimed one.
  final String? idempotencyKey;

  /// Rows the run examined.
  final int scannedCount;

  /// Rows the run wrote a change to.
  final int changedCount;

  /// Rows the run left alone because nothing had changed.
  final int skippedCount;

  /// Rows the run could not process.
  final int failedCount;

  /// The errors the run kept, one readable line each.
  final List<String> errorSamples;

  /// Whatever the run recorded as its resume point, or `null`.
  ///
  /// Deliberately an open map rather than a typed cursor: `ali-sync` writes
  /// `next_offset` and a future job will write something else, and a screen
  /// that parsed only the keys it knew would silently hide the one key an
  /// operator needed.
  final Map<String, Object?>? cursorState;

  /// When the run began.
  final DateTime? startedAt;

  /// When the run stopped, whether it succeeded or not.
  final DateTime? finishedAt;

  /// When the row was inserted.
  final DateTime createdAt;

  /// How long the run took, or `null` while it has not finished.
  Duration? get duration {
    final start = startedAt;
    final end = finishedAt;
    if (start == null || end == null) return null;
    final elapsed = end.difference(start);
    return elapsed.isNegative ? null : elapsed;
  }

  /// Whether this run is worth an operator's attention.
  ///
  /// Wider than `status == failed` on purpose: `ali-orders` counts per-order
  /// failures inside a run it still reports as succeeded, so a green row can
  /// carry a `failed_count`, and that partly-failed run is the dead-letter
  /// case this screen exists for.
  ///
  /// It is deliberately no wider than that. This is the same rule
  /// `AdminRepository.fetchJobRuns` sends to PostgREST as
  /// `status.eq.failed,failed_count.gt.0`, and the two must agree exactly —
  /// otherwise "failures only" would hide a row this getter marks, or mark
  /// rows it did not select. A predicate the server cannot express does not
  /// belong here; [isStalled] and an unrecognized status are surfaced on the
  /// row itself instead.
  bool get needsAttention => status == JobRunStatus.failed || failedCount > 0;

  /// Whether the run started and never reported an ending.
  bool get isStalled => !status.isFinished && finishedAt == null;

  /// Reads `error_samples`, which the two writers shape differently.
  ///
  /// `ali-sync` appends plain strings and `ali-orders` appends
  /// `{"message": …}`, so neither shape may be the only one understood. An
  /// entry matching neither is rendered as its own JSON rather than dropped:
  /// an unreadable error is still evidence that one happened.
  static List<String> readErrorSamples(Object? value) {
    if (value is! List<Object?>) return const <String>[];
    return <String>[for (final entry in value) ?_sample(entry)];
  }

  static String? _sample(Object? entry) {
    if (entry == null) return null;
    if (entry is String) {
      return entry.trim().isEmpty ? null : entry.trim();
    }
    if (entry is Map<Object?, Object?>) {
      final message = entry['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return jsonEncode(entry);
  }

  static int _count(Object? value) => (value as num?)?.toInt() ?? 0;

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  static Map<String, Object?>? _object(Object? value) {
    if (value is! Map<Object?, Object?> || value.isEmpty) return null;
    return <String, Object?>{
      for (final entry in value.entries)
        if (entry.key is String) entry.key! as String: entry.value,
    };
  }
}

/// How a scheduled job can be started again, which decides what this screen
/// is allowed to offer.
enum JobRerun {
  /// An Edge Function the console already calls.
  fromConsole,

  /// A `pg_cron` SQL processor whose `execute` grant is `service_role` only,
  /// so no signed-in client can start it at all.
  cronOnly,

  /// A job name this build has never heard of.
  unknown,
}

/// A job that can appear in `job_runs`, and how it is started.
///
/// A closed catalogue rather than a list derived from the rows, because the
/// screen has to describe a job that has *never* run — an operator asking why
/// a nightly refresh produced nothing needs to be told the job leaves no run
/// row, not shown an empty filter.
enum ScheduledJob {
  /// Catalogue refresh and drift detection.
  aliSync('ali-sync', JobRerun.fromConsole, recordsRuns: true),

  /// Affiliate order ingestion.
  aliOrders('ali-orders', JobRerun.fromConsole, recordsRuns: true),

  /// Recomputes every approved product's discovery score.
  ///
  /// An RPC rather than an Edge Function — it reads nothing outside Postgres —
  /// but it is the one SQL function that keeps a run record, because it
  /// inserts its row `running` before the work and updates it after. So it
  /// belongs here on both counts, and a build that forgot it would leave its
  /// runs rendering as an unrecognized job name.
  recomputeScores('recompute_scores', JobRerun.fromConsole, recordsRuns: true),

  /// Publishes and retires scheduled product campaigns.
  campaignSchedule(
    'process_product_campaign_schedule',
    JobRerun.cronOnly,
    recordsRuns: true,
  ),

  /// Sends the saved-search digests.
  savedSearchDeliveries(
    'process_saved_search_deliveries',
    JobRerun.cronOnly,
    recordsRuns: true,
  ),

  /// Sends the product watchlist alerts.
  productWatchlists(
    'process_product_watchlists',
    JobRerun.cronOnly,
    recordsRuns: true,
  ),

  /// Republishes the currency pegs and the two floating rates.
  fxRefresh('process_fx_refresh', JobRerun.cronOnly, recordsRuns: true),

  /// Warns before a provider authorization expires.
  providerGrantAlerts(
    'process_provider_grant_alerts',
    JobRerun.cronOnly,
    recordsRuns: true,
  ),

  /// Delivers the scheduled catalogue digests.
  analyticsReports(
    'process_analytics_reports',
    JobRerun.cronOnly,
    recordsRuns: true,
  ),

  /// Deletes expired cache entries and ageing run history.
  ///
  /// The only job here whose work is deletion, and the only one whose run row
  /// carries a per-table breakdown in `cursor_state` rather than the
  /// "changed count only" note the other six SQL processors share — which is
  /// why the disclosure on a run of this job is worth opening.
  dataRetention('process_data_retention', JobRerun.cronOnly, recordsRuns: true);

  const ScheduledJob(this.wireName, this.rerun, {this.recordsRuns = false});

  /// The name the job writes into `job_runs.job_name`, or would write.
  final String wireName;

  /// How it can be started again.
  final JobRerun rerun;

  /// Whether the job appends to `job_runs` at all.
  ///
  /// All ten do, as of the dispatcher every SQL processor's cron line now
  /// calls: the two Edge Functions, `recompute_scores`, and the seven SQL
  /// processors under their own names. A failure of any of them is visible
  /// here now. What is still invisible is different and worth stating
  /// precisely: a cron job that never *fires* at all also writes nothing, so
  /// an absent run row means "did not run", not "ran clean" — that gap is
  /// `pg_cron`'s own schedule, not this table, and no client read can close
  /// it.
  final bool recordsRuns;

  /// Whether an administrator may start this job from the console.
  bool get isRerunnable => rerun == JobRerun.fromConsole;

  /// Finds the catalogue entry for a recorded `job_name`, or `null`.
  static ScheduledJob? fromWire(String? value) =>
      ScheduledJob.values.where((job) => job.wireName == value).firstOrNull;

  /// Jobs that append to `job_runs`, so a filter over the table can find them.
  static List<ScheduledJob> get recorded => ScheduledJob.values
      .where((job) => job.recordsRuns)
      .toList(growable: false);
}

/// What the run list is currently scoped to.
///
/// Defaults to attention-worthy runs rather than the whole table: this screen
/// is opened because something failed, and an unfiltered firehose buries the
/// row that was being looked for.
class JobRunFilter {
  /// Creates a filter.
  const JobRunFilter({this.jobName, this.status, this.attentionOnly = true});

  /// One job's runs, or every job when `null`.
  final String? jobName;

  /// One recorded status, or every status when `null`.
  ///
  /// [JobRunStatus.unknown] is never a filter value: it has no wire
  /// representation, so there is nothing the server could be asked for.
  final JobRunStatus? status;

  /// Whether to keep only the runs that reported trouble.
  final bool attentionOnly;

  /// Whether anything narrows the view at all.
  bool get isNarrowed => jobName != null || status != null || attentionOnly;

  /// Copies this filter, replacing individual fields.
  ///
  /// Both nullable fields take a sentinel-free "clear" flag rather than a null
  /// argument, because `null` is a meaningful value for each of them.
  JobRunFilter copyWith({
    String? jobName,
    bool clearJobName = false,
    JobRunStatus? status,
    bool clearStatus = false,
    bool? attentionOnly,
  }) => JobRunFilter(
    jobName: clearJobName ? null : jobName ?? this.jobName,
    status: clearStatus ? null : status ?? this.status,
    attentionOnly: attentionOnly ?? this.attentionOnly,
  );

  @override
  bool operator ==(Object other) =>
      other is JobRunFilter &&
      other.jobName == jobName &&
      other.status == status &&
      other.attentionOnly == attentionOnly;

  @override
  int get hashCode => Object.hash(jobName, status, attentionOnly);
}
