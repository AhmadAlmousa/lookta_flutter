import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../account/application/account_providers.dart';
import '../../../admin/application/admin_providers.dart';
import '../../../admin/presentation/admin_widgets.dart';
import '../../../curator/domain/curator_models.dart';
import '../../domain/product_detail.dart';

/// Actions the signed-in person may take on a product they are responsible for.
///
/// Renders nothing for a shopper, which is almost every viewer. The role comes
/// from the server-resolved profile rather than from anything cached: a stale
/// role would put a destructive control in front of somebody who cannot use
/// it, and they would learn that only from a refusal.
class ProductRoleActions extends ConsumerWidget {
  /// Creates the owner and administrator action bar.
  const ProductRoleActions({required this.product, super.key});

  /// The product being viewed.
  final ProductDetail product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(accountProfileProvider).asData?.value;
    if (profile == null || !profile.isActive) {
      return const SizedBox.shrink();
    }
    final isOwner = profile.id == product.curator?.id;
    if (!isOwner && !profile.canAdminister) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 26),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            profile.canAdminister
                ? context.l10n.roleActionsAdminTitle
                : context.l10n.roleActionsOwnerTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.roleActionsBody,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (isOwner)
                OutlinedButton.icon(
                  onPressed: () => context.push('/curator/products'),
                  icon: const Icon(Icons.inventory_2_outlined, size: 18),
                  label: Text(context.l10n.myProducts),
                ),
              if (profile.canAdminister) ...[
                OutlinedButton.icon(
                  onPressed: () => context.push('/admin/review/${product.id}'),
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text(context.l10n.openInConsole),
                ),
                _UnpublishButton(product: product),
                _DeleteButton(product: product),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _UnpublishButton extends ConsumerWidget {
  const _UnpublishButton({required this.product});

  final ProductDetail product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: () async {
        final repository = ref.read(adminRepositoryProvider);
        if (repository == null) {
          return;
        }
        final confirmed = await confirmAction(
          context,
          title: context.l10n.reviewUnpublish,
          body: context.l10n.unpublishConfirmBody,
          confirmLabel: context.l10n.reviewUnpublish,
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) {
          return;
        }
        await runAdminAction(
          context,
          ref,
          () => repository.setPublication(
            productId: product.id,
            status: ProductWorkflowStatus.unpublished,
          ),
          successMessage: context.l10n.unpublishDone,
        );
      },
      icon: const Icon(Icons.visibility_off_outlined, size: 18),
      label: Text(context.l10n.reviewUnpublish),
    );
  }
}

/// Deletes the product, or explains why it cannot be.
///
/// `delete_product` refuses once a product carries outbound attribution and
/// says to unpublish instead, so the refusal is worth surfacing rather than
/// pre-empting: only the server knows whether a click was ever recorded.
class _DeleteButton extends ConsumerWidget {
  const _DeleteButton({required this.product});

  final ProductDetail product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      onPressed: () async {
        final repository = ref.read(adminRepositoryProvider);
        if (repository == null) {
          return;
        }
        final confirmed = await confirmAction(
          context,
          title: context.l10n.reviewDelete,
          body: context.l10n.deleteProductConfirmBody,
          confirmLabel: context.l10n.reviewDelete,
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) {
          return;
        }
        final removed = await runAdminAction(
          context,
          ref,
          () => repository.deleteProduct(product.id),
        );
        if (removed && context.mounted) {
          context.go('/');
        }
      },
      icon: const Icon(Icons.delete_outline_rounded, size: 18),
      label: Text(context.l10n.reviewDelete),
    );
  }
}
