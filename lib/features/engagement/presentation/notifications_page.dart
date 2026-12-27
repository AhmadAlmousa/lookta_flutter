import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../application/engagement_providers.dart';
import '../domain/engagement_models.dart';
import 'engagement_widgets.dart';

/// Durable in-app inbox for product, monitoring, and campaign messages.
class NotificationsPage extends ConsumerStatefulWidget {
  /// Creates the notifications destination.
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  var _markedRead = false;

  /// Marks everything the shopper can see as read, best effort.
  ///
  /// The unread count is only refreshed once the server confirms the write, so
  /// the header dot never clears on an optimistic guess.
  Future<void> _markVisibleRead(List<AppNotification> notifications) async {
    if (_markedRead) {
      return;
    }
    _markedRead = true;
    final unread = notifications
        .where((notification) => notification.isUnread)
        .map((notification) => notification.id)
        .toList(growable: false);
    if (unread.isEmpty) {
      return;
    }
    final repository = ref.read(engagementRepositoryProvider);
    if (repository == null) {
      return;
    }
    try {
      await repository.markNotificationsRead(unread);
    } on Object {
      // Reading the inbox is still useful when the read state does not stick.
      _markedRead = false;
      return;
    }
    ref.invalidate(unreadNotificationCountProvider);
  }

  void _open(AppNotification notification) {
    final path = notification.internalPath;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.notificationDestinationGone)),
      );
      return;
    }
    context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authControllerProvider).asData?.value != null;
    final notifications = ref.watch(notificationsProvider);
    if (notifications.asData?.value case final value?) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _markVisibleRead(value),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const WorkspaceBackButton(fallback: '/'),
        title: Text(context.l10n.notifications),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _markedRead = false;
          ref.invalidate(notificationsProvider);
          await ref.read(notificationsProvider.future);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: LooktaPage(
            maxWidth: 760,
            child: !signedIn
                ? const MonitoringSignInCard(returnTo: '/notifications')
                : notifications.when(
                    data: (value) => value.isEmpty
                        ? LooktaEmptyState(
                            icon: Icons.notifications_none_rounded,
                            title: context.l10n.notificationsEmptyTitle,
                            body: context.l10n.notificationsEmptyBody,
                          )
                        : Column(
                            children: [
                              for (final notification in value) ...[
                                _NotificationTile(
                                  notification: notification,
                                  onTap: () => _open(notification),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                    error: (error, stackTrace) => LooktaInlineError(
                      message: context.l10n.notificationsLoadFailed,
                      onRetry: () => ref.invalidate(notificationsProvider),
                    ),
                    loading: () => const Column(
                      children: [
                        LooktaSkeleton(height: 88),
                        SizedBox(height: 12),
                        LooktaSkeleton(height: 88),
                        SizedBox(height: 12),
                        LooktaSkeleton(height: 88),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = notification.isUnread;
    return Semantics(
      button: true,
      // The unread dot is decorative; the state has to reach a screen reader
      // as words, not as colour.
      label: unread ? context.l10n.unreadNotifications(1) : null,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(context.shapes.medium),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.shapes.medium),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.shapes.medium),
              border: Border.all(
                color: unread
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                width: unread ? 1.6 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _kindIcon(notification.kind),
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        relativeTime(context, notification.createdAt),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                if (unread)
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsetsDirectional.only(start: 10, top: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _kindIcon(String kind) => switch (kind) {
  'new_product' => Icons.auto_awesome_outlined,
  'price_drop' => Icons.trending_down_rounded,
  'campaign' => Icons.campaign_outlined,
  'saved_search' => Icons.saved_search,
  'watchlist' => Icons.visibility_outlined,
  'report' => Icons.insights_outlined,
  'affiliate_alert' => Icons.report_gmailerrorred_outlined,
  _ => Icons.notifications_none_rounded,
};
