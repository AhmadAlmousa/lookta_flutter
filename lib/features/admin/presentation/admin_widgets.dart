import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// Renders one asynchronous administrator read with its three other states.
///
/// Every governance surface loads a list the same way, so the skeleton, the
/// retry, and the "nothing here yet" wording live in one place instead of
/// fifteen.
class AdminAsync<T> extends StatelessWidget {
  /// Creates an asynchronous section.
  const AdminAsync({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  /// Current state of the read.
  final AsyncValue<T> value;

  /// Reloads the read.
  final VoidCallback onRetry;

  /// Builds the loaded content.
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncData(:final value) => builder(context, value),
    AsyncError(:final error) => LooktaInlineError(
      message: curatorFailureMessage(context, error),
      onRetry: onRetry,
    ),
    _ => const Column(
      children: [
        LooktaSkeleton(height: 56),
        SizedBox(height: 12),
        LooktaSkeleton(height: 140),
      ],
    ),
  };
}

/// One administrator page: a scrollable, width-limited column with a heading.
class AdminPage extends StatelessWidget {
  /// Creates an administrator page body.
  const AdminPage({
    required this.title,
    required this.child,
    this.description,
    this.onRefresh,
    this.action,
    super.key,
  });

  /// Heading shown above the content.
  final String title;

  /// One line explaining what the surface is for.
  final String? description;

  /// Primary action shown beside the heading.
  final Widget? action;

  /// Pull-to-refresh handler.
  final Future<void> Function()? onRefresh;

  /// Page content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final body = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: LooktaPage(
        maxWidth: 980,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                ?action,
              ],
            ),
            if (description case final text?) ...[
              const SizedBox(height: 8),
              Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
    return onRefresh == null
        ? body
        : RefreshIndicator(onRefresh: onRefresh!, child: body);
  }
}

/// A titled card grouping related governance rows.
class AdminCard extends StatelessWidget {
  /// Creates a card.
  const AdminCard({required this.child, this.title, super.key});

  /// Optional heading.
  final String? title;

  /// Card content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The card is a Material rather than a decorated box so a ListTile inside
    // it can still paint its own background and ink.
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: context.elevation.level1,
      ),
      child: Material(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title case final text?) ...[
                Text(text, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 14),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for confirmation before a change a person cannot simply undo.
///
/// Returns `false` when dismissed, so a stray tap outside the dialog can never
/// read as consent.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool isDestructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          style: isDestructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Runs one administrator mutation, reporting the server's own refusal.
///
/// Returns whether it succeeded, so a caller can close a form only when the
/// change actually landed.
///
/// [refresh] invalidates whatever the change made stale. It is a callback
/// rather than a list of providers because Riverpod does not export the
/// supertype that a provider and a provider family share.
Future<bool> runAdminAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  void Function()? refresh,
  String? successMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on AppFailure catch (failure) {
    if (!context.mounted) return false;
    messenger.showSnackBar(
      SnackBar(
        content: Text(curatorFailureMessage(context, failure)),
        // The server's message is deliberate, operator-facing English text, so
        // it is shown as the detail rather than replacing the localized line.
        showCloseIcon: true,
        duration: const Duration(seconds: 6),
      ),
    );
    return false;
  }
  refresh?.call();
  if (context.mounted && successMessage != null) {
    messenger.showSnackBar(SnackBar(content: Text(successMessage)));
  }
  return true;
}

/// Reports what a bulk run did, product by product.
class BulkReport extends StatelessWidget {
  /// Creates a bulk report.
  const BulkReport({required this.outcomes, super.key});

  /// One entry per product the run touched.
  final List<BulkOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    if (outcomes.isEmpty) return const SizedBox.shrink();
    return AdminCard(
      title: context.l10n.bulkReportTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.bulkTotals(outcomes.applied, outcomes.refused),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 10),
          for (final outcome in outcomes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    outcome.succeeded ? Icons.check_circle : Icons.error,
                    size: 18,
                    color: outcome.succeeded
                        ? context.semantics.success
                        : Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      outcome.reason == null
                          ? outcome.title
                          : '${outcome.title} — ${outcome.reason}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A labelled figure with an accent stripe, used across the dashboard.
class AdminMetric extends StatelessWidget {
  /// Creates a metric tile.
  const AdminMetric({
    required this.label,
    required this.value,
    required this.accent,
    this.onTap,
    this.emphasis = false,
    this.compact = false,
    super.key,
  });

  /// What the figure counts.
  final String label;

  /// The figure itself.
  final String value;

  /// Accent stripe colour, always paired with [label].
  final Color accent;

  /// Opens the surface where the figure is acted on.
  final VoidCallback? onTap;

  /// Whether this figure is the one demanding attention.
  final bool emphasis;

  /// Whether to use the narrow measure a row of status counts needs.
  ///
  /// Six 210px tiles stack into a vertical column on a phone, which turns a
  /// glanceable row of counts into most of a screen's scrolling. The compact
  /// measure fits four across instead, and drops the accent stripe — at this
  /// size it was more of the tile than the number was.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$label: $value',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        child: Container(
          width: compact ? 118 : 210,
          padding: EdgeInsets.all(compact ? 12 : 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(compact ? 18 : 22),
            border: emphasis
                ? Border.all(color: accent.withValues(alpha: 0.7), width: 2)
                : null,
            boxShadow: context.elevation.level1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact) ...[
                Container(
                  width: 32,
                  height: 5,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              Text(
                value,
                style: compact
                    ? Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: accent)
                    : Theme.of(context).textTheme.headlineLarge,
              ),
              SizedBox(height: compact ? 2 : 6),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: compact
                    ? Theme.of(context).textTheme.bodySmall
                    : Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chooses the trailing window every analytics surface reports on.
///
/// One control shared by both surfaces, because two pickers would let the
/// curator metrics and the engagement totals disagree about the period they
/// cover while both looked authoritative.
class AnalyticsWindowPicker extends ConsumerWidget {
  /// Creates the reporting-period picker.
  const AnalyticsWindowPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(analyticsWindowProvider);
    return AdminCard(
      title: context.l10n.analyticsWindow,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final days in AnalyticsWindowController.options)
            ChoiceChip(
              selected: selected == days,
              onSelected: (_) =>
                  ref.read(analyticsWindowProvider.notifier).select(days),
              label: Text(context.l10n.analyticsWindowDays(days)),
            ),
        ],
      ),
    );
  }
}

/// Runs one backend job once and reports what came back.
///
/// The single caller of `runAliSync`/`runAliOrdersSync` in the console, shared
/// by the dashboard's Jobs section and `/admin/jobs`, so a second surface
/// offering a re-run cannot drift from the first in how it reports one.
///
/// Independently stateful: the button owns its own busy flag and its own last
/// outcome, so running one job never disables another beside it.
class JobTriggerButton extends ConsumerStatefulWidget {
  /// Creates a job trigger.
  const JobTriggerButton({
    required this.label,
    required this.run,
    required this.describeSuccess,
    this.onCompleted,
    super.key,
  });

  /// Button label.
  final String label;

  /// Invokes the job through the repository.
  final Future<JobRunResult> Function(AdminRepository repository) run;

  /// Formats a completed run's counts into the reporting sentence.
  final String Function(BuildContext context, JobRunResult result)
  describeSuccess;

  /// Invalidates whatever a completed run made stale.
  ///
  /// Called for a failed run too: a failure appends a `job_runs` row exactly
  /// as a success does, and that row is the one worth reloading.
  final VoidCallback? onCompleted;

  @override
  ConsumerState<JobTriggerButton> createState() => _JobTriggerButtonState();
}

class _JobTriggerButtonState extends ConsumerState<JobTriggerButton> {
  var _busy = false;
  String? _outcome;
  var _outcomeFailed = false;

  Future<void> _run() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    try {
      final result = await widget.run(repository);
      if (!mounted) return;
      setState(() {
        _outcomeFailed = !result.succeeded;
        _outcome = _outcomeFailed
            ? context.l10n.jobFailed(result.failedCount, result.scannedCount)
            : widget.describeSuccess(context, result);
      });
      widget.onCompleted?.call();
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _outcomeFailed = true;
        _outcome = curatorFailureMessage(context, failure);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton(
          onPressed: _busy ? null : _run,
          child: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.label),
        ),
        if (_outcome case final text?) ...[
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(
              color: _outcomeFailed
                  ? Theme.of(context).colorScheme.error
                  : context.semantics.success,
            ),
          ),
        ],
      ],
    );
  }
}

/// A labelled breakdown of counts, largest first.
class AdminBreakdown extends StatelessWidget {
  /// Creates a breakdown card.
  const AdminBreakdown({required this.title, required this.counts, super.key});

  /// Section heading.
  final String title;

  /// Counts keyed by whatever the section groups by.
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return AdminCard(
      title: title,
      child: entries.isEmpty
          ? Text(context.l10n.engagementNoBreakdown)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(entry.key)),
                        Text(
                          '${entry.value}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
