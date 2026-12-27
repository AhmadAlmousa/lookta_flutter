import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../domain/drift_models.dart';
import 'admin_widgets.dart';

/// An operational feed of the material changes the catalogue sync detected.
///
/// Distinct from the drift queue: drift asks whether the frozen snapshot
/// should change, an alert says something happened worth acting on. Every row
/// here was also filed as an administrator notification by `ali-sync`, so the
/// bell and this screen describe one set of events rather than two.
class AffiliateAlertsPage extends ConsumerWidget {
  /// Creates the alert feed.
  const AffiliateAlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(affiliateAlertsProvider);
    return AdminPage(
      title: context.l10n.navAffiliateAlerts,
      description: context.l10n.affiliateAlertsBody,
      onRefresh: () async => ref.invalidate(affiliateAlertsProvider),
      child: AdminAsync<List<AffiliateAlert>>(
        value: alerts,
        onRetry: () => ref.invalidate(affiliateAlertsProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.notifications_none_rounded,
                title: context.l10n.affiliateAlertsEmptyTitle,
                body: context.l10n.affiliateAlertsEmptyBody,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final alert in value) _AlertRow(alert: alert)],
              ),
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final AffiliateAlert alert;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final accent = _accent(context, alert.type);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(_icon(alert.type), color: accent),
        title: Text(alert.productTitle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _typeLabel(context, alert.type),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: accent),
            ),
            Text(
              context.l10n.alertChangeLine(
                alert.before ?? context.l10n.alertValueMissing,
                alert.after ?? context.l10n.alertValueMissing,
              ),
            ),
            Text(
              LatinDigits.dateTime(locale, alert.observedAt),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        // A row with no slug cannot navigate: the product was deleted after
        // the alert was raised, and inventing a path would only 404.
        onTap: alert.productSlug.isEmpty
            ? null
            : () => context.push('/product/${alert.productSlug}'),
      ),
    );
  }

  static String _typeLabel(BuildContext context, AffiliateAlertType type) =>
      switch (type) {
        AffiliateAlertType.price => context.l10n.alertTypePrice,
        AffiliateAlertType.commission => context.l10n.alertTypeCommission,
        AffiliateAlertType.promotionExpiry =>
          context.l10n.alertTypePromotionExpiry,
        AffiliateAlertType.availability => context.l10n.alertTypeAvailability,
        AffiliateAlertType.unknown => context.l10n.alertTypeUnknown,
      };

  static IconData _icon(AffiliateAlertType type) => switch (type) {
    AffiliateAlertType.price => Icons.sell_outlined,
    AffiliateAlertType.commission => Icons.percent_rounded,
    AffiliateAlertType.promotionExpiry => Icons.timer_off_outlined,
    AffiliateAlertType.availability => Icons.inventory_outlined,
    AffiliateAlertType.unknown => Icons.help_outline_rounded,
  };

  static Color _accent(BuildContext context, AffiliateAlertType type) =>
      switch (type) {
        AffiliateAlertType.price => Theme.of(context).colorScheme.primary,
        AffiliateAlertType.commission => context.semantics.warning,
        AffiliateAlertType.promotionExpiry => context.semantics.warning,
        AffiliateAlertType.availability => Theme.of(context).colorScheme.error,
        AffiliateAlertType.unknown => Theme.of(
          context,
        ).colorScheme.onSurfaceVariant,
      };
}
