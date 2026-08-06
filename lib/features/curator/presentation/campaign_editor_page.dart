import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../operations/presentation/role_workspace_page.dart';
import '../application/curator_providers.dart';
import '../data/curator_repository.dart';
import '../domain/campaign_models.dart';
import '../domain/curator_models.dart';
import 'curator_widgets.dart';

/// Edits one owned campaign: its schedule, description, and placed products.
class CampaignEditorPage extends ConsumerWidget {
  /// Creates the editor for [campaignId].
  const CampaignEditorPage({required this.campaignId, super.key});

  /// Campaign being edited.
  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ownedCampaignProvider(campaignId));
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/curator/campaigns'),
        title: Text(context.l10n.campaignsTitle),
      ),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 860,
          child: switch (data) {
            AsyncData(:final value) => _CampaignForm(
              key: ValueKey(
                '${value.campaign.id}#${value.campaign.status.wireName}#'
                '${value.items.length}',
              ),
              data: value,
            ),
            AsyncError() => LooktaInlineError(
              message: context.l10n.campaignLoadFailed,
              onRetry: () => ref.invalidate(ownedCampaignProvider(campaignId)),
            ),
            _ => const LooktaSkeleton(expand: true, height: 320),
          },
        ),
      ),
    );
  }
}

class _CampaignForm extends ConsumerStatefulWidget {
  const _CampaignForm({required this.data, super.key});

  final CampaignEditorData data;

  @override
  ConsumerState<_CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends ConsumerState<_CampaignForm> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DateTime? _startsAt;
  late DateTime? _endsAt;
  var _busy = false;

  CuratorCampaign get _campaign => widget.data.campaign;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: _campaign.title);
    _description = TextEditingController(text: _campaign.description);
    _startsAt = _campaign.startsAt;
    _endsAt = _campaign.endsAt;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = (isStart ? _startsAt : _endsAt) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      if (isStart) {
        _startsAt = DateTime(picked.year, picked.month, picked.day);
      } else {
        _endsAt = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
      }
    });
  }

  Future<void> _run(
    Future<void> Function(CuratorRepository repository) action, {
    required String successMessage,
  }) async {
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action(repository);
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(curatorFailureMessage(context, failure))),
        );
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    }
    ref
      ..invalidate(ownedCampaignProvider(_campaign.id))
      ..invalidate(ownedCampaignsProvider);
  }

  Future<void> _save() => _run(
    (repository) => repository.updateCampaign(
      campaignId: _campaign.id,
      title: _title.text.trim(),
      description: _description.text.trim(),
      startsAt: _startsAt,
      endsAt: _endsAt,
    ),
    successMessage: context.l10n.campaignSaved,
  );

  Future<void> _setStatus(CampaignStatus status) => _run(
    (repository) =>
        repository.setCampaignStatus(campaignId: _campaign.id, status: status),
    successMessage: context.l10n.campaignStatusUpdated,
  );

  @override
  Widget build(BuildContext context) {
    final campaign = _campaign;
    final editable = campaign.isEditable;
    final locale = Localizations.localeOf(context).toString();
    String dateLabel(DateTime moment) => LatinDigits.date(locale, moment);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                campaign.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            CampaignStatusPill(status: campaign.status),
          ],
        ),
        const SizedBox(height: 20),
        if (!editable)
          LooktaEmptyState(
            icon: Icons.lock_outline_rounded,
            title: context.l10n.campaignLockedTitle,
            body: context.l10n.campaignLockedBody,
          )
        else ...[
          TextFormField(
            controller: _title,
            maxLength: 160,
            decoration: InputDecoration(
              labelText: context.l10n.campaignTitleLabel,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: context.l10n.campaignDescriptionLabel,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _pickDate(isStart: true),
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  _startsAt == null
                      ? context.l10n.campaignStartsAtLabel
                      : '${context.l10n.campaignStartsAtLabel}: '
                            '${dateLabel(_startsAt!)}',
                ),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _pickDate(isStart: false),
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  _endsAt == null
                      ? context.l10n.campaignEndsAtLabel
                      : '${context.l10n.campaignEndsAtLabel}: '
                            '${dateLabel(_endsAt!)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(context.l10n.save),
          ),
        ],
        const SizedBox(height: 28),
        _StatusActions(
          campaign: campaign,
          busy: _busy,
          onSetStatus: _setStatus,
        ),
        const SizedBox(height: 28),
        _CampaignPerformance(campaignId: campaign.id),
        const SizedBox(height: 28),
        _CampaignItems(
          campaign: campaign,
          items: widget.data.items,
          busy: _busy,
          onBusyChanged: (value) => setState(() => _busy = value),
        ),
      ],
    );
  }
}

class _StatusActions extends StatelessWidget {
  const _StatusActions({
    required this.campaign,
    required this.busy,
    required this.onSetStatus,
  });

  final CuratorCampaign campaign;
  final bool busy;
  final ValueChanged<CampaignStatus> onSetStatus;

  String _actionLabel(BuildContext context, CampaignStatus target) =>
      switch (target) {
        CampaignStatus.scheduled => context.l10n.scheduleCampaign,
        CampaignStatus.draft => context.l10n.cancelCampaignSchedule,
        CampaignStatus.archived => context.l10n.endCampaignEarly,
        CampaignStatus.published || CampaignStatus.unknown => target.wireName,
      };

  @override
  Widget build(BuildContext context) {
    final next = allowedNextCampaignStatuses(campaign.status);
    if (next.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final target in next)
          OutlinedButton(
            onPressed:
                busy ||
                    (target == CampaignStatus.scheduled &&
                        !campaign.canSchedule)
                ? null
                : () => onSetStatus(target),
            child: Text(_actionLabel(context, target)),
          ),
        if (next.contains(CampaignStatus.scheduled) && !campaign.canSchedule)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              context.l10n.campaignScheduleRequiresDates,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.lookta.warning),
            ),
          ),
      ],
    );
  }
}

/// What this campaign drew and, once orders are matched, what it earned.
///
/// The attribution model is spelled out in words underneath rather than left
/// for the reader to infer, and it stays on the page even when the figures
/// are empty: knowing how an order would be credited is what makes the
/// zeros legible.
class _CampaignPerformance extends ConsumerWidget {
  const _CampaignPerformance({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final performance = ref
        .watch(campaignPerformanceProvider(campaignId))
        .asData
        ?.value;
    if (performance == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.campaignPerformanceTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const PerformanceWindowChip(),
          ],
        ),
        const SizedBox(height: 12),
        if (performance.isEmpty)
          LooktaEmptyState(
            icon: Icons.insights_outlined,
            title: context.l10n.curatorPerformanceEmptyTitle,
            body: context.l10n.campaignPerformanceEmptyBody,
          )
        else
          _CampaignFigures(performance: performance),
        const SizedBox(height: 12),
        Text(
          context.l10n.campaignPerformanceAttribution,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
        ),
      ],
    );
  }
}

class _CampaignFigures extends StatelessWidget {
  const _CampaignFigures({required this.performance});

  final CampaignPerformance performance;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        WorkspaceMetricCard(
          label: context.l10n.statClicks,
          value: '${performance.clicks}',
          accent: context.lookta.coral,
        ),
        WorkspaceMetricCard(
          label: context.l10n.statAttributedOrders,
          value: '${performance.attributedOrders}',
          accent: context.lookta.mutedInk,
        ),
        WorkspaceMetricCard(
          label: context.l10n.statConversionRate,
          value: conversionRateLabel(context, performance.conversionRate),
          accent: context.lookta.mutedInk,
        ),
        CuratorMoneyCard(
          label: context.l10n.statEstimatedCommission,
          figures: performance.estimatedCommission,
          accent: context.lookta.mutedInk,
        ),
      ],
    );
  }
}

class _CampaignItems extends ConsumerWidget {
  const _CampaignItems({
    required this.campaign,
    required this.items,
    required this.busy,
    required this.onBusyChanged,
  });

  final CuratorCampaign campaign;
  final List<CuratorCampaignItem> items;
  final bool busy;
  final ValueChanged<bool> onBusyChanged;

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(CuratorRepository repository) action,
  ) async {
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null) {
      return;
    }
    onBusyChanged(true);
    try {
      await action(repository);
      ref.invalidate(ownedCampaignProvider(campaign.id));
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(curatorFailureMessage(context, failure))),
        );
      }
    } finally {
      onBusyChanged(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products =
        ref.watch(ownedProductsProvider).asData?.value ??
        const <CuratorProduct>[];
    final placedIds = items.map((item) => item.productId).toSet();
    final eligible = products
        .where(
          (product) =>
              product.status == ProductWorkflowStatus.approved &&
              !placedIds.contains(product.id),
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.campaignItemsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Text(
            context.l10n.campaignItemsEmpty,
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          for (final item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.productTitleAr),
              trailing: campaign.isEditable
                  ? IconButton(
                      onPressed: busy
                          ? null
                          : () => _run(
                              context,
                              ref,
                              (repository) => repository.removeCampaignItem(
                                campaignId: campaign.id,
                                productId: item.productId,
                              ),
                            ),
                      icon: const Icon(Icons.remove_circle_outline),
                      tooltip: context.l10n.campaignRemoveProduct,
                    )
                  : null,
            ),
        if (campaign.isEditable) ...[
          const SizedBox(height: 12),
          if (eligible.isEmpty)
            Text(
              context.l10n.campaignNoEligibleProducts,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.lookta.mutedInk),
            )
          else
            DropdownMenu<String>(
              enabled: !busy,
              label: Text(context.l10n.campaignAddProduct),
              dropdownMenuEntries: [
                for (final product in eligible)
                  DropdownMenuEntry(value: product.id, label: product.titleAr),
              ],
              onSelected: (productId) {
                if (productId == null) {
                  return;
                }
                _run(
                  context,
                  ref,
                  (repository) => repository.addCampaignItem(
                    campaignId: campaign.id,
                    productId: productId,
                    sortOrder: items.length,
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}
