import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/curator_providers.dart';
import '../domain/campaign_models.dart';
import 'curator_widgets.dart';

/// Every campaign the curator owns, independent of the draft lifecycle.
class CampaignsListPage extends ConsumerWidget {
  /// Creates the campaign list.
  const CampaignsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaigns = ref.watch(ownedCampaignsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(ownedCampaignsProvider.future),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: LooktaPage(
          maxWidth: 920,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.campaignsTitle,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _createCampaign(context, ref),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.newCampaign),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.campaignsBody,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              switch (campaigns) {
                AsyncData(:final value) when value.isEmpty => LooktaEmptyState(
                  icon: Icons.campaign_outlined,
                  title: context.l10n.campaignsEmptyTitle,
                  body: context.l10n.campaignsEmptyBody,
                  actionLabel: context.l10n.newCampaign,
                  onAction: () => _createCampaign(context, ref),
                ),
                AsyncData(:final value) => Column(
                  children: [
                    for (final campaign in value)
                      _CampaignTile(campaign: campaign),
                  ],
                ),
                AsyncError() => LooktaInlineError(
                  message: context.l10n.campaignsLoadFailed,
                  onRetry: () => ref.invalidate(ownedCampaignsProvider),
                ),
                _ => const LooktaSkeleton(expand: true, height: 160),
              },
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createCampaign(BuildContext context, WidgetRef ref) async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) => const _NewCampaignDialog(),
    );
    if (title == null || title.trim().isEmpty || !context.mounted) {
      return;
    }
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null) {
      return;
    }
    try {
      final campaign = await repository.createCampaign(title: title.trim());
      ref.invalidate(ownedCampaignsProvider);
      if (context.mounted) {
        context.push('/curator/campaigns/${campaign.id}');
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(curatorFailureMessage(context, failure))),
        );
      }
    }
  }
}

class _NewCampaignDialog extends StatefulWidget {
  const _NewCampaignDialog();

  @override
  State<_NewCampaignDialog> createState() => _NewCampaignDialogState();
}

class _NewCampaignDialogState extends State<_NewCampaignDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(context.l10n.newCampaign),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 160,
        decoration: InputDecoration(labelText: context.l10n.campaignTitleLabel),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations.cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(localizations.okButtonLabel),
        ),
      ],
    );
  }
}

class _CampaignTile extends StatelessWidget {
  const _CampaignTile({required this.campaign});

  final CuratorCampaign campaign;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  campaign.title,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              CampaignStatusPill(status: campaign.status),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => context.push('/curator/campaigns/${campaign.id}'),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(context.l10n.openEditor),
          ),
        ],
      ),
    );
  }
}
