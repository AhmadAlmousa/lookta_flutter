import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/transport/media_health_contract.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import 'admin_widgets.dart';

/// Finds broken gallery references without damaging the catalogue.
///
/// Two rules make this safe, and both live on the server. Nothing is ever
/// removed during a scan; and cleanup re-probes every selected reference
/// first, so anything that has recovered or been replaced is skipped.
class MediaHealthPage extends ConsumerStatefulWidget {
  /// Creates the media-health surface.
  const MediaHealthPage({super.key});

  @override
  ConsumerState<MediaHealthPage> createState() => _MediaHealthPageState();
}

class _MediaHealthPageState extends ConsumerState<MediaHealthPage> {
  MediaHealthScan? _scan;
  MediaHealthCleanup? _cleanup;
  final _selected = <String>{};
  var _offset = 0;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final scan = _scan;
    return AdminPage(
      title: context.l10n.navMediaHealth,
      description: context.l10n.mediaHealthBody,
      action: FilledButton.icon(
        onPressed: _busy ? null : () => _runScan(_offset),
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(
          scan == null ? context.l10n.mediaScanStart : context.l10n.rescan,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_cleanup case final result?) _CleanupReport(result: result),
          if (_busy) const LooktaSkeleton(height: 120),
          if (scan == null && !_busy)
            LooktaEmptyState(
              icon: Icons.image_search,
              title: context.l10n.mediaScanIdleTitle,
              body: context.l10n.mediaScanIdleBody,
            ),
          if (scan != null) ...[
            AdminCard(
              title: context.l10n.mediaScanSummaryTitle,
              child: Wrap(
                spacing: 28,
                runSpacing: 12,
                children: [
                  _Figure(
                    label: context.l10n.mediaChecked,
                    value: scan.checked,
                  ),
                  _Figure(
                    label: context.l10n.mediaHealthy,
                    value: scan.healthy,
                    accent: context.semantics.success,
                  ),
                  _Figure(
                    label: context.l10n.mediaMissing,
                    value: scan.missing,
                    accent: Theme.of(context).colorScheme.error,
                  ),
                  _Figure(
                    label: context.l10n.mediaNeedsReview,
                    value: scan.needsReview,
                    accent: context.semantics.warning,
                  ),
                ],
              ),
            ),
            if (_selected.isNotEmpty)
              AdminCard(
                title: context.l10n.mediaCleanupTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.mediaCleanupSelected(_selected.length)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: _busy ? null : _startCleanup,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: Text(context.l10n.mediaCleanupStart),
                    ),
                  ],
                ),
              ),
            for (final item in scan.items)
              _ResultRow(
                item: item,
                selected: _selected.contains(item.mediaId),
                onSelected: (value) => setState(() {
                  if (value) {
                    _selected.add(item.mediaId);
                  } else {
                    _selected.remove(item.mediaId);
                  }
                }),
              ),
            Row(
              children: [
                TextButton(
                  onPressed: _offset == 0 || _busy
                      ? null
                      : () =>
                            _runScan((_offset - scan.limit).clamp(0, _offset)),
                  child: Text(context.l10n.previousPage),
                ),
                const Spacer(),
                TextButton(
                  onPressed: !scan.hasMore || _busy
                      ? null
                      : () => _runScan(_offset + scan.limit),
                  child: Text(context.l10n.nextPage),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _runScan(int offset) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() {
      _busy = true;
      _cleanup = null;
    });
    MediaHealthScan? result;
    await runAdminAction(context, ref, () async {
      result = await repository.scanMedia(offset: offset);
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result case final scan?) {
        _scan = scan;
        _offset = offset;
        _selected
          ..clear()
          // Missing rows are preselected because they are the actionable
          // result, but selecting is not removing: the server re-probes each
          // one before anything is deleted.
          ..addAll(
            scan.items
                .where((item) => item.health == MediaHealth.missing)
                .map((item) => item.mediaId),
          );
      }
    });
  }

  Future<void> _startCleanup() async {
    // Stage one: explain the possible impact on published products.
    final acknowledged = await confirmAction(
      context,
      title: context.l10n.mediaCleanupTitle,
      body: context.l10n.mediaCleanupImpact(_selected.length),
      confirmLabel: context.l10n.continueLabel,
      isDestructive: true,
    );
    if (!acknowledged || !mounted) return;
    // Stage two: the actual go-ahead, separately given.
    final confirmed = await confirmAction(
      context,
      title: context.l10n.mediaCleanupConfirmTitle,
      body: context.l10n.mediaCleanupConfirmBody,
      confirmLabel: context.l10n.mediaCleanupStart,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    MediaHealthCleanup? result;
    await runAdminAction(
      context,
      ref,
      () async {
        result = await repository.cleanUpMedia(_selected.toList());
      },
      refresh: () => ref
        ..invalidate(adminOverviewProvider)
        ..invalidate(adminProductsProvider(null)),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _cleanup = result;
      _selected.clear();
    });
    if (result != null) await _runScan(_offset);
  }
}

class _CleanupReport extends StatelessWidget {
  const _CleanupReport({required this.result});

  final MediaHealthCleanup result;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      title: context.l10n.mediaCleanupReportTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.mediaCleanupTotals(
              result.removed,
              result.recovered,
              result.productIds.length,
            ),
          ),
          if (result.unpublishedProductIds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              context.l10n.mediaCleanupUnpublished(
                result.unpublishedProductIds.length,
              ),
              style: TextStyle(color: context.semantics.warning),
            ),
            for (final productId in result.unpublishedProductIds)
              TextButton(
                onPressed: () => context.push('/admin/review/$productId'),
                child: Text(productId),
              ),
          ],
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.item,
    required this.selected,
    required this.onSelected,
  });

  final MediaHealthItem item;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final accent = switch (item.health) {
      MediaHealth.healthy => context.semantics.success,
      MediaHealth.missing => Theme.of(context).colorScheme.error,
      MediaHealth.needsReview => context.semantics.warning,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: SizedBox(
          width: 56,
          height: 56,
          child: item.sourceUrl == null || item.health == MediaHealth.missing
              ? ColoredBox(
                  color: accent.withValues(alpha: 0.15),
                  child: Icon(Icons.broken_image_outlined, color: accent),
                )
              : LooktaImage.network(
                  item.sourceUrl!,
                  semanticLabel: item.productTitle,
                  borderRadius: BorderRadius.circular(10),
                ),
        ),
        title: Text(item.productTitle),
        subtitle: Text(
          [
            _healthLabel(context, item.health),
            ?item.host,
            if (item.httpStatus case final status?) 'HTTP $status',
            item.reason,
            if (item.isHero) context.l10n.reviewHeroImage,
          ].join(' · '),
          style: TextStyle(color: accent),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: context.l10n.productReviewTitle,
              icon: const Icon(Icons.open_in_new),
              onPressed: () => context.push('/admin/review/${item.productId}'),
            ),
            Checkbox(
              value: selected,
              // Only a definitively missing reference can be cleaned up; an
              // inconclusive one is not offered for removal at all.
              onChanged: item.health == MediaHealth.missing
                  ? (value) => onSelected(value ?? false)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  static String _healthLabel(BuildContext context, MediaHealth health) =>
      switch (health) {
        MediaHealth.healthy => context.l10n.mediaHealthy,
        MediaHealth.missing => context.l10n.mediaMissing,
        MediaHealth.needsReview => context.l10n.mediaNeedsReview,
      };
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.accent});

  final String label;
  final int value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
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
