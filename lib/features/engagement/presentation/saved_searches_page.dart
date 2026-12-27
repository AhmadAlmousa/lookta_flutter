import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../application/engagement_providers.dart';
import '../data/engagement_repository.dart';
import '../domain/engagement_models.dart';
import 'engagement_widgets.dart';

/// Lists the recurring discovery monitors the shopper has saved.
class SavedSearchesPage extends ConsumerWidget {
  /// Creates the saved-searches destination.
  const SavedSearchesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authControllerProvider).asData?.value != null;
    final searches = ref.watch(savedSearchesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/profile'),
        title: Text(context.l10n.savedSearches),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(savedSearchesProvider.future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: LooktaPage(
            maxWidth: 760,
            child: !signedIn
                ? const MonitoringSignInCard(returnTo: '/saved-searches')
                : searches.when(
                    data: (value) => value.isEmpty
                        ? LooktaEmptyState(
                            icon: Icons.saved_search,
                            title: context.l10n.savedSearchesEmptyTitle,
                            body: context.l10n.savedSearchesEmptyBody,
                            actionLabel: context.l10n.search,
                            onAction: () => context.push('/search'),
                          )
                        : Column(
                            children: [
                              for (final search in value) ...[
                                _SavedSearchCard(search: search),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                    error: (error, stackTrace) => LooktaInlineError(
                      message: context.l10n.savedSearchesLoadFailed,
                      onRetry: () => ref.invalidate(savedSearchesProvider),
                    ),
                    loading: () => const Column(
                      children: [
                        LooktaSkeleton(height: 108),
                        SizedBox(height: 12),
                        LooktaSkeleton(height: 108),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _SavedSearchCard extends ConsumerWidget {
  const _SavedSearchCard({required this.search});

  final SavedSearch search;

  Future<void> _mutate(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(EngagementRepository repository) action,
  ) async {
    final repository = ref.read(engagementRepositoryProvider);
    if (repository == null) {
      return;
    }
    try {
      await action(repository);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.engagementActionFailed)),
        );
      }
      return;
    }
    ref.invalidate(savedSearchesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(search.name, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            search.query ?? context.l10n.savedSearchAllProducts,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetaChip(
                label: '${search.countryCode} · ${search.currencyCode}',
              ),
              _MetaChip(
                label: context.l10n.savedSearchDigest(
                  search.digestIntervalHours,
                ),
              ),
              _MetaChip(
                label: search.isActive
                    ? context.l10n.activeStatus
                    : context.l10n.pausedStatus,
                emphasis: !search.isActive,
              ),
              if (search.delivery.sendsToDevice)
                _MetaChip(label: context.l10n.deviceNotifications),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => context.push(search.route),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text(context.l10n.viewAll),
              ),
              TextButton.icon(
                onPressed: () => _mutate(
                  context,
                  ref,
                  (repository) => repository.setSavedSearchActive(
                    search.id,
                    isActive: !search.isActive,
                  ),
                ),
                icon: Icon(
                  search.isActive
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                  size: 18,
                ),
                label: Text(
                  search.isActive
                      ? context.l10n.pauseAction
                      : context.l10n.resumeAction,
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  final confirmed = await confirmDestructiveAction(
                    context,
                    title: search.name,
                    message: context.l10n.savedSearchDeleteConfirm,
                  );
                  if (!confirmed || !context.mounted) {
                    return;
                  }
                  await _mutate(
                    context,
                    ref,
                    (repository) => repository.deleteSavedSearch(search.id),
                  );
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(
                  MaterialLocalizations.of(context).deleteButtonTooltip,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, this.emphasis = false});

  final String label;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: emphasis
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.14)
            : Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
