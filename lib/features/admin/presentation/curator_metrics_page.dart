import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Per-curator product totals and approval ratio.
///
/// Every figure here is counted from the product list this console already
/// loads. Views, saves, and outbound taps need the curator statistics RPCs
/// that do not exist yet, so the page says so rather than showing a zero that
/// looks like a measurement.
class CuratorMetricsPage extends ConsumerWidget {
  /// Creates the curator metrics surface.
  const CuratorMetricsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(curatorMetricsProvider);
    return AdminPage(
      title: context.l10n.navCuratorMetrics,
      description: context.l10n.curatorMetricsBody,
      onRefresh: () async => ref.invalidate(adminProductsProvider(null)),
      child: AdminAsync<List<CuratorMetrics>>(
        value: metrics,
        onRetry: () => ref.invalidate(adminProductsProvider(null)),
        builder: (context, value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminCard(
              title: context.l10n.curatorMetricsLimitsTitle,
              child: Text(context.l10n.curatorMetricsLimitsBody),
            ),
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
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    );
  }
}
