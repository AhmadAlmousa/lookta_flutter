import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';
import 'admin_widgets.dart';

/// What administrators have done, most recent first.
///
/// Written by the workflow functions themselves rather than by the client, so
/// this is a record of what the database accepted, not of what was attempted.
class AuditPage extends ConsumerWidget {
  /// Creates the audit surface.
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(adminAuditProvider);
    return AdminPage(
      title: context.l10n.navAudit,
      description: context.l10n.auditBody,
      onRefresh: () async => ref.invalidate(adminAuditProvider),
      child: AdminAsync<List<AuditEvent>>(
        value: events,
        onRetry: () => ref.invalidate(adminAuditProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.history_toggle_off,
                title: context.l10n.auditEmptyTitle,
                body: context.l10n.auditEmptyBody,
              )
            : Column(
                children: [
                  for (final event in value)
                    ListTile(
                      dense: true,
                      leading: Icon(_iconFor(event.action), size: 20),
                      title: Text(event.action),
                      subtitle: Text(
                        [
                          event.actorName ?? context.l10n.auditUnknownActor,
                          event.entityType,
                          ?event.entityId,
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.lookta.mutedInk,
                        ),
                      ),
                      trailing: Text(
                        event.createdAt.toString().split('.').first,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  static IconData _iconFor(String action) {
    if (action.endsWith('.approve')) return Icons.check_circle_outline;
    if (action.endsWith('.reject') || action.endsWith('.rejected')) {
      return Icons.undo_rounded;
    }
    if (action.endsWith('.delete')) return Icons.delete_outline;
    if (action.endsWith('.unpublished')) return Icons.visibility_off_outlined;
    if (action.startsWith('user.')) return Icons.person_outline;
    if (action.startsWith('product_media.')) return Icons.image_outlined;
    return Icons.bolt_outlined;
  }
}
