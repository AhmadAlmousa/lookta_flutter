import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// Accounts, their roles, and their active state.
///
/// Every authorization change goes through the `admin-users` Edge Function,
/// which holds the service role, refuses a self-authorization change, and
/// records an audit event. Hiding the control is a courtesy; the refusal is
/// the actual protection.
class AdminUsersPage extends ConsumerWidget {
  /// Creates the users surface.
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(adminUsersProvider);
    final actorId = ref.watch(authControllerProvider).asData?.value?.id;
    return AdminPage(
      title: context.l10n.navUsers,
      description: context.l10n.usersBody,
      onRefresh: () async => ref.invalidate(adminUsersProvider),
      child: AdminAsync<List<AdminUser>>(
        value: users,
        onRetry: () => ref.invalidate(adminUsersProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.group_outlined,
                title: context.l10n.usersEmptyTitle,
                body: context.l10n.usersEmptyBody,
              )
            : Column(
                children: [
                  for (final user in value)
                    _UserRow(user: user, isSelf: user.id == actorId),
                ],
              ),
      ),
    );
  }
}

class _UserRow extends ConsumerWidget {
  const _UserRow({required this.user, required this.isSelf});

  final AdminUser user;
  final bool isSelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName.isEmpty
                            ? context.l10n.unnamedAccount
                            : user.displayName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        isSelf
                            ? '${user.role.wireName} · ${context.l10n.thisIsYou}'
                            : user.role.wireName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.lookta.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!user.isActive)
                  Chip(
                    label: Text(context.l10n.accountDisabled),
                    backgroundColor: context.lookta.danger.withValues(
                      alpha: 0.15,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<AppUserRole>(
                    initialValue: AppUserRole.assignable.contains(user.role)
                        ? user.role
                        : null,
                    // `administrator` is wider than the field; expanding lets
                    // it ellipsize instead of overflowing the row.
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.fieldRole,
                    ),
                    items: [
                      for (final role in AppUserRole.assignable)
                        DropdownMenuItem(
                          value: role,
                          child: Text(role.wireName),
                        ),
                    ],
                    onChanged: isSelf
                        ? null
                        : (role) => _setRole(context, ref, role),
                  ),
                ),
                TextButton.icon(
                  onPressed: isSelf ? null : () => _setActive(context, ref),
                  icon: Icon(
                    user.isActive ? Icons.block : Icons.check_circle_outline,
                  ),
                  label: Text(
                    user.isActive
                        ? context.l10n.deactivate
                        : context.l10n.activate,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _rename(context, ref),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(context.l10n.editDisplayName),
                ),
                TextButton.icon(
                  onPressed: () => _recovery(context, ref),
                  icon: const Icon(Icons.key_outlined),
                  label: Text(context.l10n.recoveryLink),
                ),
                // Offered only where it is the answer to something: a
                // deactivated curator's products keep an owner who can no
                // longer edit them, and closing an account is the usual way
                // that happens.
                if (!user.isActive && user.role != AppUserRole.shopper)
                  TextButton.icon(
                    onPressed: () => _reassign(context, ref),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(context.l10n.reassignProducts),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setRole(
    BuildContext context,
    WidgetRef ref,
    AppUserRole? role,
  ) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null || role == null || role == user.role) return;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.changeRole,
      body: context.l10n.changeRoleConfirm(user.displayName, role.wireName),
      confirmLabel: context.l10n.changeRole,
      isDestructive: role == AppUserRole.administrator,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.administerUser(
        userId: user.id,
        action: 'set_role',
        values: <String, Object?>{'role': role.wireName},
      ),
      refresh: () => ref
        ..invalidate(adminUsersProvider)
        ..invalidate(adminOverviewProvider),
    );
  }

  Future<void> _setActive(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final confirmed = await confirmAction(
      context,
      title: user.isActive ? context.l10n.deactivate : context.l10n.activate,
      body: user.isActive
          ? context.l10n.deactivateConfirm(user.displayName)
          : context.l10n.activateConfirm(user.displayName),
      confirmLabel: user.isActive
          ? context.l10n.deactivate
          : context.l10n.activate,
      isDestructive: user.isActive,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.administerUser(
        userId: user.id,
        action: 'set_active',
        values: <String, Object?>{'is_active': !user.isActive},
      ),
      refresh: () => ref
        ..invalidate(adminUsersProvider)
        ..invalidate(adminOverviewProvider),
    );
  }

  /// Moves every product this account owns to an active curator.
  Future<void> _reassign(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    final everyone = ref.read(adminUsersProvider).asData?.value;
    if (repository == null || everyone == null) return;
    final candidates = everyone
        .where(
          (candidate) =>
              candidate.id != user.id &&
              candidate.isActive &&
              candidate.role != AppUserRole.shopper,
        )
        .toList(growable: false);
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.reassignNoRecipient)));
      return;
    }

    final recipientId = await showDialog<String>(
      context: context,
      builder: (context) => _RecipientDialog(candidates: candidates),
    );
    if (recipientId == null || !context.mounted) return;
    await runAdminAction(
      context,
      ref,
      () => repository.administerUser(
        userId: user.id,
        action: 'reassign_products',
        values: <String, Object?>{'recipient_id': recipientId},
      ),
      refresh: () => ref
        ..invalidate(adminUsersProvider)
        ..invalidate(adminProductsProvider(null)),
      successMessage: context.l10n.reassignDone,
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    final name = TextEditingController(text: user.displayName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.editDisplayName),
        content: TextField(
          controller: name,
          decoration: InputDecoration(labelText: context.l10n.fieldName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      await runAdminAction(
        context,
        ref,
        () => repository.administerUser(
          userId: user.id,
          action: 'update_profile',
          values: <String, Object?>{
            'display_name': name.text.trim(),
            'bio': user.bio,
          },
        ),
        refresh: () => ref.invalidate(adminUsersProvider),
      );
    }
    name.dispose();
  }

  Future<void> _recovery(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    String? link;
    await runAdminAction(context, ref, () async {
      link = await repository.generateRecoveryLink(user.id);
    });
    if (!context.mounted || link == null) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.recoveryLink),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.recoveryLinkHelp),
            const SizedBox(height: 12),
            // Selectable rather than copied automatically: the link signs
            // somebody in, so handing it over should be a deliberate act.
            SelectableText(link!),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }
}

/// Chooses which active curator adopts a departing one's products.
class _RecipientDialog extends StatefulWidget {
  const _RecipientDialog({required this.candidates});

  final List<AdminUser> candidates;

  @override
  State<_RecipientDialog> createState() => _RecipientDialogState();
}

class _RecipientDialogState extends State<_RecipientDialog> {
  late String _selected = widget.candidates.first.id;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.reassignProducts),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.reassignBody),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selected,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.fieldCurator),
            items: [
              for (final candidate in widget.candidates)
                DropdownMenuItem(
                  value: candidate.id,
                  child: Text(
                    candidate.displayName.isEmpty
                        ? context.l10n.unnamedAccount
                        : candidate.displayName,
                  ),
                ),
            ],
            onChanged: (value) =>
                setState(() => _selected = value ?? _selected),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(context.l10n.reassignConfirm),
        ),
      ],
    );
  }
}
