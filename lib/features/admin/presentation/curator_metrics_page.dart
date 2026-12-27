import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../../engagement/presentation/engagement_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Per-curator product totals, approval ratio, and reach.
///
/// The workflow counts could be derived from the product list this console
/// already loads, but views, saves, and outbound taps could not: those events
/// are readable only by the account that generated them. The whole row comes
/// from `curator_metrics` so both halves are counted the same way.
class CuratorMetricsPage extends ConsumerWidget {
  /// Creates the curator metrics surface.
  const CuratorMetricsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(curatorMetricsProvider);
    return AdminPage(
      title: context.l10n.navCuratorMetrics,
      description: context.l10n.curatorMetricsBody,
      onRefresh: () async => ref.invalidate(curatorMetricsProvider),
      child: AdminAsync<List<CuratorMetrics>>(
        value: metrics,
        onRetry: () => ref.invalidate(curatorMetricsProvider),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AnalyticsWindowPicker(),
            if (value.isEmpty)
              LooktaEmptyState(
                icon: Icons.insights_outlined,
                title: context.l10n.curatorMetricsEmptyTitle,
                body: context.l10n.curatorMetricsEmptyBody,
              )
            else
              for (final curator in value) _CuratorCard(metrics: curator),
          ],
        ),
      ),
    );
  }
}

class _CuratorCard extends StatelessWidget {
  const _CuratorCard({required this.metrics});

  final CuratorMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final ratio = metrics.approvalRatio;
    final submitted = metrics.lastSubmittedAt;
    return AdminCard(
      title: metrics.curatorName.isEmpty
          ? context.l10n.unnamedAccount
          : metrics.curatorName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _Figure(label: context.l10n.statusAll, value: '${metrics.total}'),
              for (final status in ProductWorkflowStatus.values)
                if (status != ProductWorkflowStatus.unknown)
                  _Figure(
                    label: statusLabel(context, status),
                    value: '${metrics.count(status)}',
                    accent: statusAccent(context, status),
                  ),
              _Figure(
                label: context.l10n.approvalRatio,
                // Null rather than zero when nothing has been decided: a new
                // curator has no ratio, which is not the same as a bad one.
                value: ratio == null
                    ? context.l10n.notYetMeasured
                    : '${(ratio * 100).round()}%',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _Figure(label: context.l10n.statViews, value: '${metrics.views}'),
              _Figure(label: context.l10n.statSaves, value: '${metrics.saves}'),
              _Figure(
                label: context.l10n.statClicks,
                value: '${metrics.clicks}',
                accent: Theme.of(context).colorScheme.primary,
              ),
              _Figure(
                label: context.l10n.statFollowers,
                value: '${metrics.followers}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            submitted == null
                ? context.l10n.neverSubmitted
                : context.l10n.lastSubmittedAt(
                    relativeTime(context, submitted),
                  ),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.accent});

  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: accent),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
