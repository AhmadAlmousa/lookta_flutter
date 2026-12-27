import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../l10n/l10n.dart';
import '../../engagement/presentation/engagement_widgets.dart';
import '../application/curator_providers.dart';
import '../domain/curator_models.dart';
import 'curator_widgets.dart';

/// One owned product with its status and the single next action it affords.
class OwnedProductTile extends StatelessWidget {
  /// Creates a product row for the curator workspace.
  const OwnedProductTile({required this.product, super.key});

  /// Product to describe.
  final CuratorProduct product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A filled container with no outline, on the same measure as every other
    // grouped surface in the console: an outlined card inside an outlined page
    // drew two rectangles around one product.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.extraLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.titleAr,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              StatusPill(status: product.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.productRevision(product.editorRevision),
            style: theme.textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (product.rejectionNote case final note?
              when note.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _RejectionNote(note: note),
          ],
          if (product.status == ProductWorkflowStatus.pending) ...[
            const SizedBox(height: 10),
            Text(
              context.l10n.awaitingReviewNote,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (product.isEditable && product.submissionBlockers.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              product.submissionBlockers
                  .map((why) => submissionBlockerMessage(context, why))
                  .join(' '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.semantics.warning,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (product.isEditable)
                FilledButton.tonalIcon(
                  onPressed: () => context.push('/curator/edit/${product.id}'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(context.l10n.openEditor),
                ),
              if (product.status == ProductWorkflowStatus.approved)
                TextButton.icon(
                  onPressed: () => context.push('/product/${product.slug}'),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(context.l10n.viewPublicPage),
                ),
              // Only an unpublished draft: a submitted product is the
              // reviewer's to decide on, and an approved one belongs to the
              // catalogue. Both are refused by the database as well.
              if (product.isEditable) _DeleteDraftButton(product: product),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeleteDraftButton extends ConsumerStatefulWidget {
  const _DeleteDraftButton({required this.product});

  final CuratorProduct product;

  @override
  ConsumerState<_DeleteDraftButton> createState() => _DeleteDraftButtonState();
}

class _DeleteDraftButtonState extends ConsumerState<_DeleteDraftButton> {
  var _busy = false;

  Future<void> _delete() async {
    final confirmed = await confirmDestructiveAction(
      context,
      title: widget.product.titleAr,
      message: context.l10n.deleteDraftConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final repository = ref.read(curatorRepositoryProvider);
    if (repository == null) {
      return;
    }
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.deleteDraftDone;
    final failed = context.l10n.deleteDraftFailed;
    try {
      await repository.deleteDraft(widget.product.id);
      ref.invalidate(ownedProductsProvider);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on AppFailure catch (failure) {
      // The server's own wording is more useful than a generic apology: it
      // names the reason, including the outbound attribution that makes a
      // product unremovable.
      messenger.showSnackBar(
        SnackBar(content: Text('$failed ${failure.message}')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _busy ? null : _delete,
      icon: const Icon(Icons.delete_outline_rounded, size: 18),
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      label: Text(context.l10n.deleteDraft),
    );
  }
}

class _RejectionNote extends StatelessWidget {
  const _RejectionNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.shapes.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.administratorFeedback,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          // Selectable because a curator repairs a draft against this text.
          SelectableText(note, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
