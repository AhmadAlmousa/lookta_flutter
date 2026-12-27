import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import '../domain/job_run.dart';
import 'admin_widgets.dart';

/// What the scheduled jobs recorded, and which of them can be started again.
///
/// Two halves, because `job_runs` answers only half the operator's question.
/// The run list is the dead-letter view: what ran, what it counted, and what
/// it kept of the errors. The catalogue below it is the part the table cannot
/// supply — every job this build knows of, whether it can be started from the
/// console, and how it is triggered. All nine jobs write a row now, so a
/// failure is no longer invisible — but the catalogue still has to say what
/// the table cannot: a cron job that never *fires* at all also writes
/// nothing, so an empty row for one still cannot be read as "ran clean".
class AdminJobsPage extends ConsumerWidget {
  /// Creates the jobs and runs surface.
  const AdminJobsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runs = ref.watch(jobRunsProvider);
    return AdminPage(
      title: context.l10n.navJobs,
      description: context.l10n.adminJobsBody,
      onRefresh: () async => ref.invalidate(jobRunsProvider),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _RunFilters(),
          const SizedBox(height: 16),
          AdminAsync<List<JobRun>>(
            value: runs,
            onRetry: () => ref.invalidate(jobRunsProvider),
            builder: (context, value) => value.isEmpty
                ? const _NoRuns()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final run in value) _RunTile(run: run)],
                  ),
          ),
          const SizedBox(height: 28),
          Text(
            context.l10n.jobCatalogueTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          const _JobCatalogue(),
        ],
      ),
    );
  }
}

/// Narrows the run list, on the server rather than over a loaded page.
class _RunFilters extends ConsumerWidget {
  const _RunFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(jobRunFilterProvider);
    final controller = ref.read(jobRunFilterProvider.notifier);
    return AdminCard(
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Only the jobs that write rows are offered: filtering to a job that
          // never records one would answer "no runs" in a way that looks like
          // a failure rather than like a job which reports elsewhere.
          _FilterDropdown<String>(
            label: context.l10n.jobFilterJob,
            value: filter.jobName,
            anyLabel: context.l10n.jobFilterAnyJob,
            options: <(String, String)>[
              for (final job in ScheduledJob.recorded)
                (job.wireName, jobLabel(context, job)),
            ],
            onChanged: controller.selectJob,
          ),
          _FilterDropdown<JobRunStatus>(
            label: context.l10n.jobFilterStatus,
            value: filter.status,
            anyLabel: context.l10n.jobFilterAnyStatus,
            options: <(JobRunStatus, String)>[
              for (final status in JobRunStatus.values)
                if (status != JobRunStatus.unknown)
                  (status, statusText(context, status)),
            ],
            onChanged: controller.selectStatus,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                value: filter.attentionOnly,
                onChanged: controller.showAttentionOnly,
              ),
              const SizedBox(width: 8),
              Text(context.l10n.jobFilterFailuresOnly),
            ],
          ),
        ],
      ),
    );
  }
}

/// A dropdown whose null value means "every one of them".
class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.anyLabel,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final String anyLabel;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: DropdownButtonFormField<T?>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: <DropdownMenuItem<T?>>[
          DropdownMenuItem<T?>(child: Text(anyLabel)),
          for (final (optionValue, optionLabel) in options)
            DropdownMenuItem<T?>(
              value: optionValue,
              child: Text(optionLabel, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

/// One recorded run, with its evidence behind a disclosure.
class _RunTile extends StatelessWidget {
  const _RunTile({required this.run});

  final JobRun run;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final accent = _statusAccent(context, run.status);
    final attention = run.needsAttention;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: Icon(_statusIcon(run.status), color: accent),
        title: Row(
          children: [
            Expanded(child: Text(runLabel(context, run))),
            if (attention)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(
                  context.l10n.jobNeedsAttention,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              statusText(context, run.status),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: accent),
            ),
            Text(
              context.l10n.jobRunCounts(
                run.scannedCount,
                run.changedCount,
                run.skippedCount,
                run.failedCount,
              ),
            ),
            Text(
              LatinDigits.dateTime(locale, run.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (run.isStalled)
              Text(
                context.l10n.jobRunStalled,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (run.duration case final elapsed?)
            _DetailLine(
              label: context.l10n.jobRunDuration,
              value: context.l10n.jobRunSeconds(elapsed.inSeconds),
            ),
          if (run.idempotencyKey case final key?)
            _DetailLine(label: context.l10n.jobRunIdempotencyKey, value: key),
          if (run.errorSamples.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.jobRunErrors,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final sample in run.errorSamples)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SelectableText(
                  sample,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
          ],
          if (run.cursorState case final state?) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.jobRunCursorState,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            // Rendered whole rather than key by key: `recompute_scores` puts
            // its dropped-signal accounting here and `ali-orders` its stream
            // cursors, so a reader that understood only today's keys would
            // hide tomorrow's.
            _JsonBlock(value: state),
          ],
        ],
      ),
    );
  }
}

/// Pretty-prints an open JSON object inside a scrollable box.
class _JsonBlock extends StatelessWidget {
  const _JsonBlock({required this.value});

  final Map<String, Object?> value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(
          const JsonEncoder.withIndent('  ').convert(value),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

/// Says why the list is empty without implying the schedules are healthy.
///
/// The two readings are opposite and a filtered read cannot tell them apart,
/// so the table is asked once whether it holds anything at all. Until that
/// answers, the structural sentence is shown: on this project it is the true
/// one, and "no run matches these filters" would send an operator hunting for
/// rows that have never existed.
class _NoRuns extends ConsumerWidget {
  const _NoRuns();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(jobRunFilterProvider);
    final anyRun = ref.watch(anyJobRunProvider).asData?.value ?? false;
    return LooktaEmptyState(
      icon: Icons.history_toggle_off,
      title: context.l10n.jobRunsEmptyTitle,
      body: anyRun && filter.isNarrowed
          ? context.l10n.jobRunsEmptyFilteredBody
          : context.l10n.jobRunsEmptyBody,
    );
  }
}

/// Every job this build knows of, and how each one is started.
class _JobCatalogue extends StatelessWidget {
  const _JobCatalogue();

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.jobCatalogueBody),
          const SizedBox(height: 16),
          for (final job in ScheduledJob.values) _CatalogueRow(job: job),
        ],
      ),
    );
  }
}

class _CatalogueRow extends ConsumerWidget {
  const _CatalogueRow({required this.job});

  final ScheduledJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trigger = _trigger(
      context,
      job,
      onCompleted: () => ref.invalidate(jobRunsProvider),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            jobLabel(context, job),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(
            context.l10n.jobRecordsRuns,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          // Every job records a run now, but only the console-started three
          // are guaranteed to have tried. A cron processor that never fires —
          // a paused or misconfigured schedule — writes nothing either, so
          // its absent row cannot be read as a clean run.
          if (job.rerun == JobRerun.cronOnly)
            Text(
              context.l10n.jobCronRecordsRunsCaveat,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 6),
          trigger ??
              Text(
                context.l10n.jobCronOnly,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
        ],
      ),
    );
  }
}

/// The re-run control for a job, or `null` when it has no client entry point.
///
/// A cron processor's `execute` grant is `service_role` only, so a button for
/// one could not work however it were labelled. Saying so is the honest
/// alternative to offering a control that always refuses. The three that do
/// have an entry point reuse `JobTriggerButton`, the same widget the dashboard
/// presses, so the two surfaces cannot drift in how they report a run.
Widget? _trigger(
  BuildContext context,
  ScheduledJob job, {
  required VoidCallback onCompleted,
}) => switch (job) {
  ScheduledJob.aliSync => JobTriggerButton(
    label: context.l10n.runAliSyncButton,
    onCompleted: onCompleted,
    run: (repository) => repository.runAliSync(),
    describeSuccess: (context, result) => context.l10n.jobAliSyncOutcome(
      result.scannedCount,
      result.skippedCount,
      result.changedCount,
    ),
  ),
  ScheduledJob.aliOrders => JobTriggerButton(
    label: context.l10n.runAliOrdersButton,
    onCompleted: onCompleted,
    run: (repository) => repository.runAliOrdersSync(),
    describeSuccess: (context, result) => context.l10n.jobAliOrdersOutcome(
      result.scannedCount,
      result.changedCount,
    ),
  ),
  ScheduledJob.recomputeScores => JobTriggerButton(
    label: context.l10n.runRecomputeScoresButton,
    onCompleted: onCompleted,
    run: (repository) => repository.recomputeScores(),
    describeSuccess: (context, result) => context.l10n
        .jobRecomputeScoresOutcome(result.scannedCount, result.changedCount),
  ),
  _ => null,
};

/// Words for one catalogued job.
String jobLabel(BuildContext context, ScheduledJob job) => switch (job) {
  ScheduledJob.aliSync => context.l10n.jobNameAliSync,
  ScheduledJob.aliOrders => context.l10n.jobNameAliOrders,
  ScheduledJob.recomputeScores => context.l10n.jobNameRecomputeScores,
  ScheduledJob.campaignSchedule => context.l10n.jobNameCampaignSchedule,
  ScheduledJob.savedSearchDeliveries =>
    context.l10n.jobNameSavedSearchDeliveries,
  ScheduledJob.productWatchlists => context.l10n.jobNameProductWatchlists,
  ScheduledJob.fxRefresh => context.l10n.jobNameFxRefresh,
  ScheduledJob.providerGrantAlerts => context.l10n.jobNameProviderGrantAlerts,
  ScheduledJob.analyticsReports => context.l10n.jobNameAnalyticsReports,
  ScheduledJob.dataRetention => context.l10n.jobNameDataRetention,
};

/// Words for a recorded run's job, falling back to the name the row carries.
///
/// A run written by a job this build has never heard of still renders, under
/// whatever it called itself — dropping it would hide the one run that proves
/// something new is writing to the table.
String runLabel(BuildContext context, JobRun run) {
  final job = ScheduledJob.fromWire(run.jobName);
  return job == null ? run.jobName : jobLabel(context, job);
}

/// Words for one run state.
String statusText(BuildContext context, JobRunStatus status) =>
    switch (status) {
      JobRunStatus.queued => context.l10n.jobStatusQueued,
      JobRunStatus.running => context.l10n.jobStatusRunning,
      JobRunStatus.succeeded => context.l10n.jobStatusSucceeded,
      JobRunStatus.failed => context.l10n.jobStatusFailed,
      JobRunStatus.unknown => context.l10n.jobStatusUnknown,
    };

Color _statusAccent(BuildContext context, JobRunStatus status) =>
    switch (status) {
      JobRunStatus.succeeded => context.semantics.success,
      JobRunStatus.failed => Theme.of(context).colorScheme.error,
      JobRunStatus.queued ||
      JobRunStatus.running => Theme.of(context).colorScheme.primary,
      // Never green: a status this build has never heard of must not read as
      // "nothing to do here".
      JobRunStatus.unknown => Theme.of(context).colorScheme.error,
    };

IconData _statusIcon(JobRunStatus status) => switch (status) {
  JobRunStatus.succeeded => Icons.check_circle_outline,
  JobRunStatus.failed => Icons.error_outline,
  JobRunStatus.queued => Icons.schedule,
  JobRunStatus.running => Icons.autorenew,
  JobRunStatus.unknown => Icons.help_outline,
};
