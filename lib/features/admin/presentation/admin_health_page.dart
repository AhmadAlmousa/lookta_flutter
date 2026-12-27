import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/system_health.dart';
import 'admin_widgets.dart';

/// The thirteen operational checks phase 9 requires, grouped and graded.
///
/// `system_health()` is the screen the FX-expiry defect argues for: expired
/// rates were returning null prices for days and nothing noticed, because
/// nothing measured whether they were being refreshed at all. So the one
/// rule that shapes every piece of this page is that "could not be measured"
/// must never look like "measured and fine" — [SystemHealthStatus.unmeasurable]
/// gets its own icon, its own colour, and its own word everywhere a status
/// is shown, never folded into `ok`.
///
/// The contract promises exactly thirteen checks every time, so an empty
/// `checks` array is not a quiet database — it is the report failing to
/// describe itself, and is rendered with the same failure treatment any
/// other broken read gets rather than as an empty state.
class AdminHealthPage extends ConsumerWidget {
  /// Creates the operational health surface.
  const AdminHealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(systemHealthProvider);
    return AdminPage(
      title: context.l10n.navHealth,
      description: context.l10n.adminHealthBody,
      onRefresh: () async => ref.invalidate(systemHealthProvider),
      action: IconButton(
        onPressed: () => ref.invalidate(systemHealthProvider),
        icon: const Icon(Icons.refresh_rounded),
        tooltip: context.l10n.healthRefreshTooltip,
      ),
      child: AdminAsync<SystemHealthReport>(
        value: report,
        onRetry: () => ref.invalidate(systemHealthProvider),
        builder: (context, value) => value.checks.isEmpty
            ? _NoChecks(onRetry: () => ref.invalidate(systemHealthProvider))
            : _HealthReport(report: value),
      ),
    );
  }
}

/// Says the empty report is a failure, not an absence of findings.
class _NoChecks extends StatelessWidget {
  const _NoChecks({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => LooktaInlineError(
    message:
        '${context.l10n.healthEmptyChecksTitle}. '
        '${context.l10n.healthEmptyChecksBody}',
    onRetry: onRetry,
  );
}

/// The summary header, then every group the contract defines, in its order.
class _HealthReport extends StatelessWidget {
  const _HealthReport({required this.report});

  final SystemHealthReport report;

  @override
  Widget build(BuildContext context) {
    // The unknown group is appended last rather than interleaved: it only
    // ever holds a check this build has never heard of, and that belongs
    // after the five the contract names, not shuffled among them.
    final knownGroups = SystemHealthGroup.values.where(
      (group) => group != SystemHealthGroup.unknown,
    );
    final unrecognized = report.checksIn(SystemHealthGroup.unknown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HealthSummary(report: report),
        const SizedBox(height: 16),
        for (final group in knownGroups)
          if (report.checksIn(group) case final checks when checks.isNotEmpty)
            _HealthGroupSection(group: group, checks: checks),
        if (unrecognized.isNotEmpty)
          _HealthGroupSection(
            group: SystemHealthGroup.unknown,
            checks: unrecognized,
          ),
      ],
    );
  }
}

/// The overall verdict: worst status, the four counts, and when it ran.
class _HealthSummary extends StatelessWidget {
  const _HealthSummary({required this.report});

  final SystemHealthReport report;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final accent = _statusAccent(context, report.worstStatus);
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_statusIcon(report.worstStatus), color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.healthWorstStatus(
                    _statusLabel(context, report.worstStatus),
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.healthGeneratedAt(
              LatinDigits.dateTime(locale, report.generatedAt),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.healthCounts(
              report.okCount,
              report.warningCount,
              report.failedCount,
              report.unmeasurableCount,
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the contract's groups, with every check it holds.
class _HealthGroupSection extends StatelessWidget {
  const _HealthGroupSection({required this.group, required this.checks});

  final SystemHealthGroup group;
  final List<SystemHealthCheck> checks;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: _groupTitle(context, group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final check in checks) _CheckTile(check: check)],
      ),
    );
  }
}

/// One check: its localized title, the server's own summary, and — behind a
/// disclosure, the same shape the jobs page uses for `cursor_state` — the
/// rows it found failing.
class _CheckTile extends StatelessWidget {
  const _CheckTile({required this.check});

  final SystemHealthCheck check;

  @override
  Widget build(BuildContext context) {
    final accent = _statusAccent(context, check.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: Icon(_statusIcon(check.status), color: accent),
        title: Text(_checkTitle(context, check)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _statusLabel(context, check.status),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: accent),
            ),
            if (_checkExplanation(context, check.key) case final explanation?)
              Text(explanation, style: Theme.of(context).textTheme.bodySmall),
            Text(check.summary),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (check.detail case final detail?) ..._detail(context, detail),
        ],
      ),
    );
  }
}

/// The rows one failed or measured check found, and whether the list was cut.
List<Widget> _detail(BuildContext context, SystemHealthDetail detail) => [
  if (detail.observed case final observed?)
    Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(context.l10n.healthObserved(observed)),
    ),
  for (final item in detail.items)
    Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        item.note == null ? '• ${item.name}' : '• ${item.name} — ${item.note}',
      ),
    ),
  if (detail.truncated)
    Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        context.l10n.healthItemsTruncated(detail.items.length, detail.failing),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
];

/// Words for one health status.
///
/// [SystemHealthStatus.unmeasurable] never borrows `ok`'s word or colour: the
/// defect this screen exists to catch was a silent absence of measurement,
/// so "could not be measured" has to be legible on its own, not just by its
/// colour — the label is the accessible half of that distinction.
String _statusLabel(BuildContext context, SystemHealthStatus status) =>
    switch (status) {
      SystemHealthStatus.ok => context.l10n.healthStatusOk,
      SystemHealthStatus.warning => context.l10n.healthStatusWarning,
      SystemHealthStatus.failed => context.l10n.healthStatusFailed,
      SystemHealthStatus.unmeasurable => context.l10n.healthStatusUnmeasurable,
    };

Color _statusAccent(BuildContext context, SystemHealthStatus status) =>
    switch (status) {
      SystemHealthStatus.ok => context.semantics.success,
      SystemHealthStatus.warning => context.semantics.warning,
      SystemHealthStatus.failed => Theme.of(context).colorScheme.error,
      // Distinct from all three, including ok: an unmeasured check is not a
      // soft finding, it is the absence of one.
      SystemHealthStatus.unmeasurable => Theme.of(context).colorScheme.primary,
    };

IconData _statusIcon(SystemHealthStatus status) => switch (status) {
  SystemHealthStatus.ok => Icons.check_circle_outline,
  SystemHealthStatus.warning => Icons.warning_amber_rounded,
  SystemHealthStatus.failed => Icons.error_outline,
  // Neither a check mark nor a warning triangle: the shape itself says
  // "nothing was seen" rather than "something soft was seen".
  SystemHealthStatus.unmeasurable => Icons.visibility_off_outlined,
};

/// Localized heading for one of the contract's groups.
String _groupTitle(BuildContext context, SystemHealthGroup group) =>
    switch (group) {
      SystemHealthGroup.authorization => context.l10n.healthGroupAuthorization,
      SystemHealthGroup.schema => context.l10n.healthGroupSchema,
      SystemHealthGroup.schedules => context.l10n.healthGroupSchedules,
      SystemHealthGroup.data => context.l10n.healthGroupData,
      SystemHealthGroup.providers => context.l10n.healthGroupProviders,
      SystemHealthGroup.unknown => context.l10n.healthGroupOther,
    };

/// Localized title for one check.
///
/// A key this build has never heard of still gets a title — its own raw wire
/// name — rather than being dropped: that check is exactly the one an
/// operator most needs to see.
String _checkTitle(
  BuildContext context,
  SystemHealthCheck check,
) => switch (check.key) {
  SystemHealthCheckKey.rowLevelSecurity =>
    context.l10n.healthRowLevelSecurityTitle,
  SystemHealthCheckKey.policyWithCheck =>
    context.l10n.healthPolicyWithCheckTitle,
  SystemHealthCheckKey.functionSearchPath =>
    context.l10n.healthFunctionSearchPathTitle,
  SystemHealthCheckKey.functionExecuteGrants =>
    context.l10n.healthFunctionExecuteGrantsTitle,
  SystemHealthCheckKey.migrationOrder => context.l10n.healthMigrationOrderTitle,
  SystemHealthCheckKey.foreignKeyIndexes =>
    context.l10n.healthForeignKeyIndexesTitle,
  SystemHealthCheckKey.cronSchedules => context.l10n.healthCronSchedulesTitle,
  SystemHealthCheckKey.cronExecution => context.l10n.healthCronExecutionTitle,
  SystemHealthCheckKey.jobFailures => context.l10n.healthJobFailuresTitle,
  SystemHealthCheckKey.fxFreshness => context.l10n.healthFxFreshnessTitle,
  SystemHealthCheckKey.marketCacheFreshness =>
    context.l10n.healthMarketCacheFreshnessTitle,
  SystemHealthCheckKey.providerGrant => context.l10n.healthProviderGrantTitle,
  SystemHealthCheckKey.providerConfiguration =>
    context.l10n.healthProviderConfigurationTitle,
  SystemHealthCheckKey.unknown => context.l10n.healthUnknownCheckTitle(
    check.rawKey,
  ),
};

/// Localized one-line explanation of what a check measures, or `null` for a
/// key this build does not recognize — there is nothing honest to say about
/// a check it has never heard of beyond the server's own [SystemHealthCheck.summary].
String? _checkExplanation(
  BuildContext context,
  SystemHealthCheckKey key,
) => switch (key) {
  SystemHealthCheckKey.rowLevelSecurity =>
    context.l10n.healthRowLevelSecurityExplanation,
  SystemHealthCheckKey.policyWithCheck =>
    context.l10n.healthPolicyWithCheckExplanation,
  SystemHealthCheckKey.functionSearchPath =>
    context.l10n.healthFunctionSearchPathExplanation,
  SystemHealthCheckKey.functionExecuteGrants =>
    context.l10n.healthFunctionExecuteGrantsExplanation,
  SystemHealthCheckKey.migrationOrder =>
    context.l10n.healthMigrationOrderExplanation,
  SystemHealthCheckKey.foreignKeyIndexes =>
    context.l10n.healthForeignKeyIndexesExplanation,
  SystemHealthCheckKey.cronSchedules =>
    context.l10n.healthCronSchedulesExplanation,
  SystemHealthCheckKey.cronExecution =>
    context.l10n.healthCronExecutionExplanation,
  SystemHealthCheckKey.jobFailures => context.l10n.healthJobFailuresExplanation,
  SystemHealthCheckKey.fxFreshness => context.l10n.healthFxFreshnessExplanation,
  SystemHealthCheckKey.marketCacheFreshness =>
    context.l10n.healthMarketCacheFreshnessExplanation,
  SystemHealthCheckKey.providerGrant =>
    context.l10n.healthProviderGrantExplanation,
  SystemHealthCheckKey.providerConfiguration =>
    context.l10n.healthProviderConfigurationExplanation,
  SystemHealthCheckKey.unknown => null,
};
