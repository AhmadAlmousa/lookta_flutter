import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../curator/domain/curator_models.dart';
import '../../curator/presentation/curator_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import '../domain/operations_models.dart';
import 'admin_widgets.dart';

/// Catalogue-wide status, governance gaps, and the head of the review queue.
class AdminDashboard extends ConsumerWidget {
  /// Creates the administrator dashboard.
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(adminOverviewProvider);
    final queue = ref.watch(reviewQueueProvider);
    final grants = ref.watch(adminProviderGrantsProvider).asData?.value;
    return AdminPage(
      title: context.l10n.adminDashboardTitle,
      description: context.l10n.adminDashboardBody,
      onRefresh: () async {
        ref
          ..invalidate(adminOverviewProvider)
          ..invalidate(reviewQueueProvider)
          ..invalidate(adminProviderGrantsProvider);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Above everything, because the failure it reports is silent
          // everywhere else: a lapsed grant simply makes shipping cost,
          // delivery window and dispatch country null on every product, which
          // looks like a provider that has nothing to say.
          for (final grant in (grants ?? const <ProviderGrant>[]).where(
            (grant) => grant.needsReconnect || grant.isExpiringSoon,
          )) ...[
            _ProviderGrantWarning(grant: grant),
            const SizedBox(height: 20),
          ],
          AdminAsync<AdminOverview>(
            value: overview,
            onRetry: () => ref.invalidate(adminOverviewProvider),
            builder: (context, value) => _Overview(overview: value),
          ),
          const SizedBox(height: 28),
          Text(
            context.l10n.reviewQueueTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          AdminAsync<List<AdminProduct>>(
            value: queue,
            onRetry: () => ref.invalidate(reviewQueueProvider),
            builder: (context, value) => value.isEmpty
                ? LooktaEmptyState(
                    icon: Icons.inbox_outlined,
                    title: context.l10n.reviewQueueEmptyTitle,
                    body: context.l10n.reviewQueueEmptyBody,
                  )
                : Column(
                    children: [
                      for (final product in value.take(8))
                        ReviewQueueTile(product: product),
                      if (value.length > 8)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: () => context.go('/admin/review'),
                            child: Text(
                              context.l10n.reviewQueueMore(value.length - 8),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 28),
          const _JobsSection(),
        ],
      ),
    );
  }
}

/// Manual triggers for the three backend jobs, since none is scheduled yet.
///
/// Decision 22: `ali-orders` and `ali-sync` both need the AliExpress app
/// secret, so neither can move into SQL, and scheduling an Edge Function still
/// needs the service key in Vault. Until that is provisioned, this section is
/// their only caller. `recompute_scores` needs no secret and is an RPC, but it
/// is triggered from here too so all three jobs are pressed in one place.
class _JobsSection extends StatelessWidget {
  const _JobsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.jobsSectionTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              JobTriggerButton(
                label: context.l10n.runAliSyncButton,
                run: (repository) => repository.runAliSync(),
                describeSuccess: (context, result) =>
                    context.l10n.jobAliSyncOutcome(
                      result.scannedCount,
                      result.skippedCount,
                      result.changedCount,
                    ),
              ),
              const SizedBox(height: 16),
              JobTriggerButton(
                label: context.l10n.runAliOrdersButton,
                run: (repository) => repository.runAliOrdersSync(),
                describeSuccess: (context, result) =>
                    context.l10n.jobAliOrdersOutcome(
                      result.scannedCount,
                      result.changedCount,
                    ),
              ),
              const SizedBox(height: 16),
              JobTriggerButton(
                label: context.l10n.runRecomputeScoresButton,
                run: (repository) => repository.recomputeScores(),
                describeSuccess: (context, result) =>
                    context.l10n.jobRecomputeScoresOutcome(
                      result.scannedCount,
                      result.changedCount,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.overview});

  final AdminOverview overview;

  @override
  Widget build(BuildContext context) {
    final gaps = <(String, int, String)>[
      (
        context.l10n.gapCategoryWithoutTemplate,
        overview.categoryWithoutTemplateCount,
        '/admin/templates',
      ),
      (
        context.l10n.gapApprovedWithoutHero,
        overview.approvedWithoutHeroCount,
        '/admin/media-health',
      ),
      (
        context.l10n.gapUnmappedSourceCategories,
        overview.unmappedSourceCategoryCount,
        '/admin/source-categories',
      ),
      (
        context.l10n.gapUnacknowledgedAlerts,
        overview.unacknowledgedAlertCount,
        '/admin/affiliate-alerts',
      ),
      (
        context.l10n.gapDriftedProducts,
        overview.driftedProductCount,
        '/admin/snapshots',
      ),
      // Was '/admin/audit', which records administrator actions and never a
      // job failure. The count comes from `job_runs`, so it now opens the
      // screen that reads that table.
      (context.l10n.gapFailedJobs, overview.failedJobCount, '/admin/jobs'),
      (
        context.l10n.gapDisabledAccounts,
        overview.disabledAccountCount,
        '/admin/users',
      ),
    ].where((gap) => gap.$2 > 0).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The status counts are one glance, not six cards. At the full measure
        // they stacked vertically on a phone and took most of the screen
        // before the console had said anything; compact, four fit across.
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            return Wrap(
              spacing: compact ? 10 : 16,
              runSpacing: compact ? 10 : 16,
              children: [
                for (final status in ProductWorkflowStatus.values)
                  if (status != ProductWorkflowStatus.unknown)
                    AdminMetric(
                      label: statusLabel(context, status),
                      value: '${overview.count(status)}',
                      accent: statusAccent(context, status),
                      compact: compact,
                      // Pending is the only figure that represents somebody
                      // waiting, so it is the only one given emphasis.
                      emphasis:
                          status == ProductWorkflowStatus.pending &&
                          overview.count(status) > 0,
                      onTap: () => context.go(
                        '/admin/products?status=${status.wireName}',
                      ),
                    ),
                AdminMetric(
                  label: context.l10n.statusAll,
                  value: '${overview.totalProducts}',
                  accent: Theme.of(context).colorScheme.primary,
                  compact: compact,
                  onTap: () => context.go('/admin/products'),
                ),
              ],
            );
          },
        ),
        if (overview.oldestPendingAge case final age?) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.oldestPendingWait(age.inHours),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
        const SizedBox(height: 24),
        AdminCard(
          title: context.l10n.governanceGapsTitle,
          child: gaps.isEmpty
              ? Text(
                  context.l10n.governanceGapsNone,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              : Column(
                  children: [
                    for (final (label, count, path) in gaps)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.priority_high_rounded,
                          color: context.semantics.warning,
                        ),
                        title: Text(label),
                        trailing: Text(
                          '$count',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        onTap: () => context.go(path),
                      ),
                  ],
                ),
        ),
        AdminCard(
          title: context.l10n.catalogueShapeTitle,
          child: Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _Figure(
                label: context.l10n.navCategories,
                value: overview.categoryCount,
              ),
              _Figure(
                label: context.l10n.navTemplates,
                value: overview.activeTemplateCount,
              ),
              _Figure(label: context.l10n.navTags, value: overview.tagCount),
              _Figure(
                label: context.l10n.navCollections,
                value: overview.collectionCount,
              ),
              _Figure(
                label: context.l10n.navHomepageSections,
                value: overview.activeHomepageSectionCount,
              ),
              _Figure(
                label: context.l10n.navBroadcasts,
                value: overview.queuedBroadcastCount,
              ),
              for (final entry in overview.activeRoleCounts.entries)
                _Figure(label: entry.key, value: entry.value),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleLarge),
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

/// One pending submission, with who wrote it and how long it has waited.
class ReviewQueueTile extends StatelessWidget {
  /// Creates a queue row.
  const ReviewQueueTile({required this.product, super.key});

  /// Submission awaiting a decision.
  final AdminProduct product;

  @override
  Widget build(BuildContext context) {
    final age = product.waitingFor;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(product.titleAr),
        subtitle: Text(
          [
            product.ownerName,
            product.categoryName,
            if (age != null) context.l10n.waitingForHours(age.inHours),
          ].where((part) => part.isNotEmpty).join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/admin/review/${product.id}'),
      ),
    );
  }
}

/// Says a provider connection is dying, and what dies with it.
class _ProviderGrantWarning extends StatelessWidget {
  const _ProviderGrantWarning({required this.grant});

  final ProviderGrant grant;

  @override
  Widget build(BuildContext context) {
    final expired = grant.needsReconnect;
    final accent = expired
        ? Theme.of(context).colorScheme.error
        : context.semantics.warning;
    final hours = grant.timeToReconnect?.inHours ?? 0;
    return Material(
      color: Color.alphaBlend(
        accent.withValues(alpha: 0.10),
        Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surfaceContainerLow,
      ),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => context.go('/admin/settings'),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.link_off_rounded, color: accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expired
                          ? context.l10n.grantExpiredTitle(grant.name)
                          : context.l10n.grantExpiringTitle(grant.name, hours),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.grantExpiringBody,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
