import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/money.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/drift_models.dart';
import 'admin_widgets.dart';

/// Resolves products whose live values have left the editorial snapshot.
///
/// Accept copies the live values into the frozen columns; Dismiss keeps the
/// snapshot as the curator wrote it. Both clear the flag, and neither touches
/// `editor_revision` — the curator does not write these columns, so moving
/// their edit-conflict token here would only manufacture conflicts.
class AdminSnapshotsPage extends ConsumerWidget {
  /// Creates the drift review queue.
  const AdminSnapshotsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drifted = ref.watch(driftedProductsProvider);
    return AdminPage(
      title: context.l10n.navSnapshots,
      description: context.l10n.snapshotsBody,
      onRefresh: () async => ref.invalidate(driftedProductsProvider),
      child: AdminAsync<List<DriftedProduct>>(
        value: drifted,
        onRetry: () => ref.invalidate(driftedProductsProvider),
        builder: (context, value) => value.isEmpty
            ? LooktaEmptyState(
                icon: Icons.compare_arrows_rounded,
                title: context.l10n.snapshotsEmptyTitle,
                body: context.l10n.snapshotsEmptyBody,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final product in value)
                    _DriftCard(key: ValueKey(product.id), product: product),
                ],
              ),
      ),
    );
  }
}

/// One drifted product: what it was, what it is now, and the two decisions.
///
/// Independently stateful so resolving one card never disables the rest of
/// the queue.
class _DriftCard extends ConsumerStatefulWidget {
  const _DriftCard({required this.product, super.key});

  final DriftedProduct product;

  @override
  ConsumerState<_DriftCard> createState() => _DriftCardState();
}

class _DriftCardState extends ConsumerState<_DriftCard> {
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DriftHeader(product: product),
          const SizedBox(height: 14),
          for (final change in product.changes)
            _ChangeLine(change: change, currency: product.priceCurrency),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _accept,
                icon: const Icon(Icons.download_done_rounded),
                label: Text(context.l10n.driftAccept),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _dismiss,
                icon: const Icon(Icons.close_rounded),
                label: Text(context.l10n.driftDismiss),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _accept() => _resolve(
    (repository) => repository.acceptDrift(widget.product),
    context.l10n.driftAccepted,
  );

  Future<void> _dismiss() => _resolve(
    (repository) => repository.dismissDrift(widget.product.id),
    context.l10n.driftDismissed,
  );

  Future<void> _resolve(
    Future<void> Function(AdminRepository repository) action,
    String successMessage,
  ) async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _busy = true);
    await runAdminAction(
      context,
      ref,
      () => action(repository),
      refresh: () => ref
        ..invalidate(driftedProductsProvider)
        ..invalidate(adminOverviewProvider),
      successMessage: successMessage,
    );
    if (mounted) setState(() => _busy = false);
  }
}

class _DriftHeader extends StatelessWidget {
  const _DriftHeader({required this.product});

  final DriftedProduct product;

  @override
  Widget build(BuildContext context) {
    final detected = product.syncedAt;
    final locale = Localizations.localeOf(context).languageCode;
    return InkWell(
      onTap: () => context.push('/admin/review/${product.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: product.heroUrl == null
                ? ColoredBox(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  )
                : LooktaImage.network(
                    product.heroUrl!,
                    semanticLabel: product.titleAr,
                    borderRadius: BorderRadius.circular(10),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.titleAr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  detected == null
                      ? context.l10n.driftDetectedUnknown
                      : context.l10n.driftDetectedAt(
                          LatinDigits.dateTime(locale, detected),
                        ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

/// One field's movement, in that field's own units.
class _ChangeLine extends StatelessWidget {
  const _ChangeLine({required this.change, required this.currency});

  final DriftChange change;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        context.l10n.driftChangeLine(
          _fieldLabel(context, change.field),
          _value(context, change.from, locale),
          _value(context, change.to, locale),
        ),
        style: change.isPriceDrop
            ? style?.copyWith(
                color: context.semantics.success,
                fontWeight: FontWeight.w600,
              )
            : style,
      ),
    );
  }

  static String _fieldLabel(BuildContext context, DriftField field) =>
      switch (field) {
        DriftField.priceAmount => context.l10n.driftFieldPrice,
        DriftField.positiveFeedbackPercent => context.l10n.driftFieldFeedback,
        DriftField.orders30d => context.l10n.driftFieldOrders,
      };

  String _value(BuildContext context, num? value, String locale) {
    if (value == null) return context.l10n.driftValueUnknown;
    return switch (change.field) {
      DriftField.priceAmount => _price(context, value, locale),
      DriftField.positiveFeedbackPercent => context.l10n.driftPercentValue(
        LatinDigits.decimal(locale, value),
      ),
      DriftField.orders30d => LatinDigits.decimal(locale, value),
    };
  }

  String _price(BuildContext context, num amount, String locale) {
    final code = currency;
    // Amounts arrive as major units on `products`, so they are scaled here
    // rather than being read back as minor units.
    final money = Money(
      minorUnits: (amount * 100).round(),
      currency: code ?? '',
    );
    final formatted = money.format(locale);
    // A price with no currency on the row is shown as a bare number rather
    // than trailing an empty code: the amount is real, the code is missing.
    return code == null || code.isEmpty
        ? formatted
        : context.l10n.currencyPrice(formatted, code);
  }
}
