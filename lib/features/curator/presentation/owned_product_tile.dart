import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.lookta.surface,
        borderRadius: BorderRadius.circular(context.lookta.cardRadius),
        border: Border.all(color: context.lookta.border),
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
              color: context.lookta.mutedInk,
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
                color: context.lookta.warning,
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
                  onPressed: () => context.go('/curator/edit/${product.id}'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(context.l10n.openEditor),
                ),
              if (product.status == ProductWorkflowStatus.approved)
                TextButton.icon(
                  onPressed: () => context.push('/product/${product.slug}'),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(context.l10n.viewPublicPage),
                ),
            ],
          ),
        ],
      ),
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
        color: context.lookta.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.lookta.controlRadius),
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
