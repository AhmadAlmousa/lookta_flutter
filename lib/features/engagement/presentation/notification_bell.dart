import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../auth/application/auth_controller.dart';
import '../application/engagement_providers.dart';

/// Header entry to the inbox, with an unread marker for signed-in shoppers.
///
/// A guest has no inbox, so the bell is hidden rather than shown as an empty
/// destination that always says "sign in".
class NotificationBell extends ConsumerWidget {
  /// Creates the header bell.
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authControllerProvider).asData?.value == null) {
      return const SizedBox.shrink();
    }
    final unread =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;
    return Semantics(
      label: unread == 0 ? null : context.l10n.unreadNotifications(unread),
      child: IconButton(
        tooltip: context.l10n.notifications,
        onPressed: () => context.push('/notifications'),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_none_rounded),
            if (unread > 0)
              PositionedDirectional(
                end: -1,
                top: -1,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: context.lookta.coral,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
