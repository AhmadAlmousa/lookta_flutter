import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../admin/application/admin_providers.dart';
import '../../admin/presentation/admin_widgets.dart';
import '../domain/promotion_calendar.dart';

/// One timeline of the coupon and campaign windows about to close.
///
/// Mounted at both `/admin/promotion-calendar` and
/// `/curator/promotion-calendar` from this single definition. It is safe to
/// share because the scoping is the server's: `promotion_expiry_calendar` is
/// `security definer` and narrows a curator to their own rows inside its own
/// body, so the two routes differ in what comes back rather than in what is
/// rendered. The heading states which of the two happened, so an operator is
/// never guessing whether a short list is the whole picture.
class PromotionCalendarPage extends ConsumerStatefulWidget {
  /// Creates the promotion calendar.
  const PromotionCalendarPage({super.key});

  @override
  ConsumerState<PromotionCalendarPage> createState() =>
      _PromotionCalendarPageState();
}

class _PromotionCalendarPageState extends ConsumerState<PromotionCalendarPage> {
  PromotionFilter _filter = PromotionFilter.upcoming;

  @override
  Widget build(BuildContext context) {
    final calendar = ref.watch(promotionCalendarProvider);
    return AdminPage(
      title: context.l10n.navPromotionCalendar,
      description: context.l10n.promotionCalendarBody,
      onRefresh: () async => ref.invalidate(promotionCalendarProvider),
      child: AdminAsync<PromotionCalendar>(
        value: calendar,
        onRetry: () => ref.invalidate(promotionCalendarProvider),
        builder: (context, value) => _CalendarBody(
          calendar: value,
          filter: _filter,
          onFilterChanged: (filter) => setState(() => _filter = filter),
        ),
      ),
    );
  }
}

class _CalendarBody extends StatelessWidget {
  const _CalendarBody({
    required this.calendar,
    required this.filter,
    required this.onFilterChanged,
  });

  final PromotionCalendar calendar;
  final PromotionFilter filter;
  final ValueChanged<PromotionFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Read once so every countdown on this build agrees with every other.
    final now = DateTime.now();
    final visible = calendar.visible(filter, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_scopeLine(context) case final line?) ...[
          Text(
            line,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in PromotionFilter.values)
              ChoiceChip(
                label: Text(_filterLabel(context, option)),
                selected: option == filter,
                onSelected: (_) => onFilterChanged(option),
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Stated whenever no coupon exists, including on a calendar full of
        // campaigns: an operator reading a campaign-only list has to know the
        // coupons are missing by provider policy rather than by accident.
        if (calendar.hasNoCoupons && !calendar.isEmpty) ...[
          _Note(text: l10n.promotionCalendarNoCoupons),
          const SizedBox(height: 16),
        ],
        if (calendar.truncated) ...[
          _Note(text: l10n.promotionTruncated(calendar.entryLimit)),
          const SizedBox(height: 16),
        ],
        if (calendar.isEmpty)
          LooktaEmptyState(
            icon: Icons.event_busy_outlined,
            title: l10n.promotionCalendarEmptyTitle,
            body: l10n.promotionCalendarEmptyBody,
          )
        else if (visible.isEmpty)
          LooktaEmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: l10n.promotionFilterEmptyTitle,
            body: l10n.promotionFilterEmptyBody,
          )
        else
          for (final entry in visible) _EntryCard(entry: entry, now: now),
      ],
    );
  }

  String? _scopeLine(BuildContext context) => switch (calendar.scope) {
    CalendarScope.administrator => context.l10n.promotionScopeAdministrator,
    CalendarScope.own => context.l10n.promotionScopeOwn,
    CalendarScope.unknown => null,
  };

  static String _filterLabel(BuildContext context, PromotionFilter filter) =>
      switch (filter) {
        PromotionFilter.upcoming => context.l10n.promotionFilterUpcoming,
        PromotionFilter.expired => context.l10n.promotionFilterExpired,
        PromotionFilter.all => context.l10n.promotionFilterAll,
      };
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.now});

  final PromotionEntry entry;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final destination = _destination(entry);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: destination == null ? null : () => context.push(destination),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _icon(entry.kind),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _kindLabel(context, entry.kind),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(entry.title, style: theme.textTheme.titleMedium),
                        if (entry.subtitle case final subtitle?)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _Countdown(entry: entry, now: now),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _windowLine(context),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              if (entry.code case final code?) ...[
                const SizedBox(height: 8),
                _CouponCode(code: code),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The end timestamp, plus the market and currency a coupon carries.
  ///
  /// A campaign contributes neither: `product_campaigns` records no country
  /// and no currency at all, so there is nothing to report and nothing is
  /// invented. A coupon whose product has no price currency says so, because
  /// there the field was expected and is genuinely missing.
  String _windowLine(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final end = entry.endsAt;
    final parts = <String>[
      if (end == null)
        l10n.promotionNoEndDate
      else if (end.isAfter(now))
        l10n.promotionWindowEnds(LatinDigits.dateTime(locale, end))
      else
        l10n.promotionWindowEnded(LatinDigits.dateTime(locale, end)),
      if (entry.kind == PromotionKind.coupon) ...[
        entry.countryCode ?? l10n.promotionCountryMissing,
        entry.currencyCode ?? l10n.promotionCurrencyMissing,
      ],
    ];
    return parts.join(' · ');
  }

  /// Where tapping the entry goes, or null when it cannot go anywhere.
  ///
  /// A coupon that outlived its product has no slug, and an unrecognised kind
  /// has no known destination. Both stay untappable rather than pushing a
  /// path that would only fail to resolve.
  static String? _destination(PromotionEntry entry) => switch (entry.kind) {
    PromotionKind.coupon => switch (entry.slug) {
      final slug? => '/product/$slug',
      _ => null,
    },
    PromotionKind.campaign => '/curator/campaigns',
    PromotionKind.unknown => null,
  };

  static IconData _icon(PromotionKind kind) => switch (kind) {
    PromotionKind.coupon => Icons.local_offer_outlined,
    PromotionKind.campaign => Icons.campaign_outlined,
    PromotionKind.unknown => Icons.help_outline_rounded,
  };

  static String _kindLabel(BuildContext context, PromotionKind kind) =>
      switch (kind) {
        PromotionKind.coupon => context.l10n.promotionKindCoupon,
        PromotionKind.campaign => context.l10n.promotionKindCampaign,
        PromotionKind.unknown => context.l10n.promotionKindUnrecognized,
      };
}

/// The right-aligned time remaining, coloured by how urgent it is.
///
/// Its label is keyed by entry, because the words it prints are not unique on
/// the screen: "Expired" is also a filter chip, and "No end date" is repeated
/// in the window line below. The key is the only unambiguous way to address
/// one countdown.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.entry, required this.now});

  final PromotionEntry entry;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final band = entry.band(now);
    final l10n = context.l10n;
    final label = switch (band) {
      ExpiryBand.expired => l10n.promotionExpiredBadge,
      ExpiryBand.undated => l10n.promotionNoEndDate,
      ExpiryBand.soon ||
      ExpiryBand.later => l10n.promotionDaysLeft(entry.daysRemaining(now) ?? 0),
    };
    final color = switch (band) {
      ExpiryBand.expired => Theme.of(context).colorScheme.error,
      ExpiryBand.soon => context.semantics.warning,
      ExpiryBand.later => context.semantics.success,
      ExpiryBand.undated => Theme.of(context).colorScheme.onSurfaceVariant,
    };
    return Text(
      label,
      key: ValueKey('promotion-countdown-${entry.id}'),
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// The coupon code, selectable so it can be copied to a checkout.
class _CouponCode extends StatelessWidget {
  const _CouponCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          context.l10n.promotionCodeLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: SelectableText(
            code,
            style: theme.textTheme.titleSmall?.copyWith(
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
