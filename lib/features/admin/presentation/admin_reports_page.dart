import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../application/admin_providers.dart';
import '../domain/report_subscription.dart';
import 'admin_widgets.dart';

/// A recurring digest of the catalogue, delivered on a schedule.
///
/// The schedule itself is the whole feature: one per administrator, weekly on
/// a chosen day or monthly on the first, at an hour in a timezone they pick.
/// Nothing here computes when that falls — "09:00 in Asia/Riyadh" moves
/// against UTC twice a year, so the next send is calculated on the server and
/// only shown here.
///
/// The screen is honest about what the report will contain. Every earnings
/// figure in this database is unmeasured, so the digest carries catalogue
/// counts and says so, rather than promising money it cannot report.
class AdminReportsPage extends ConsumerStatefulWidget {
  /// Creates the scheduled reports surface.
  const AdminReportsPage({super.key});

  @override
  ConsumerState<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends ConsumerState<AdminReportsPage> {
  ReportFrequency _frequency = ReportFrequency.weekly;
  int _weekday = 1;
  int _hour = 9;
  ReportDelivery _delivery = ReportDelivery.inApp;
  bool _saving = false;
  String? _error;
  bool _seeded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subscription = ref.watch(reportSubscriptionProvider);
    return AdminPage(
      title: l10n.navReports,
      description: l10n.reportsBody,
      onRefresh: () async => ref.invalidate(reportSubscriptionProvider),
      child: AdminAsync<ReportSubscription?>(
        value: subscription,
        onRetry: () => ref.invalidate(reportSubscriptionProvider),
        builder: (context, value) {
          _seedFrom(value);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Status(subscription: value),
              const SizedBox(height: 12),
              _Schedule(
                frequency: _frequency,
                weekday: _weekday,
                hour: _hour,
                delivery: _delivery,
                saving: _saving,
                error: _error,
                onFrequency: (frequency) =>
                    setState(() => _frequency = frequency),
                onWeekday: (weekday) => setState(() => _weekday = weekday),
                onHour: (hour) => setState(() => _hour = hour),
                onDelivery: (delivery) => setState(() => _delivery = delivery),
                onSave: _save,
                onCancel: value == null || !value.isActive ? null : _cancel,
              ),
              const SizedBox(height: 12),
              _Contents(),
            ],
          );
        },
      ),
    );
  }

  /// Fills the form from the saved schedule, once.
  ///
  /// Once rather than on every build: re-seeding would throw away a change
  /// the administrator is part-way through making every time the provider
  /// re-emits.
  void _seedFrom(ReportSubscription? value) {
    if (_seeded || value == null) return;
    _seeded = true;
    _frequency = value.frequency;
    _weekday = value.weekday ?? 1;
    _hour = value.hour;
    _delivery = value.delivery;
  }

  Future<void> _save() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await repository.saveReportSubscription(
        frequency: _frequency,
        hour: _hour,
        // The device's own zone, so the hour the administrator picked is the
        // hour they will actually receive it in.
        timezone: DateTime.now().timeZoneName == 'UTC'
            ? 'UTC'
            : _timezoneName(),
        weekday: _frequency == ReportFrequency.weekly ? _weekday : null,
        delivery: _delivery,
      );
      ref.invalidate(reportSubscriptionProvider);
    } on AppFailure catch (failure) {
      setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _cancel() async {
    final repository = ref.read(adminRepositoryProvider);
    if (repository == null) return;
    setState(() => _saving = true);
    try {
      await repository.cancelReportSubscription();
      ref.invalidate(reportSubscriptionProvider);
    } on AppFailure catch (failure) {
      setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The IANA zone name this device is in.
  ///
  /// `DateTime.timeZoneName` gives an abbreviation on some platforms, which
  /// the server's timezone database will refuse, so an unrecognised name
  /// falls back to UTC rather than failing the save.
  static String _timezoneName() {
    final name = DateTime.now().timeZoneName;
    return name.contains('/') ? name : 'UTC';
  }
}

/// Whether a schedule exists, and when it next fires.
class _Status extends StatelessWidget {
  const _Status({required this.subscription});

  final ReportSubscription? subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final value = subscription;
    return AdminCard(
      title: l10n.reportsStatus,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (value == null)
            Text(l10n.reportsNoneYet, style: theme.textTheme.bodyMedium)
          else ...[
            Wrap(
              spacing: 24,
              runSpacing: 16,
              children: [
                AdminMetric(
                  label: l10n.reportsState,
                  value: value.isActive
                      ? l10n.reportsActive
                      : l10n.reportsPaused,
                  accent: value.isActive
                      ? context.semantics.success
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                AdminMetric(
                  label: l10n.reportsNextSend,
                  value: value.nextSendAt == null
                      ? l10n.reportsNotScheduled
                      : LatinDigits.dateTime(locale, value.nextSendAt!),
                  accent: Theme.of(context).colorScheme.primary,
                ),
                AdminMetric(
                  label: l10n.reportsLastSend,
                  // Distinguished from "never scheduled": a schedule that has
                  // never fired yet is not a schedule that is not running.
                  value: value.lastSentAt == null
                      ? l10n.reportsNeverSent
                      : LatinDigits.dateTime(locale, value.lastSentAt!),
                  accent: value.hasSent
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.reportsTimezone(value.timezone),
              style: theme.textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The schedule form.
class _Schedule extends StatelessWidget {
  const _Schedule({
    required this.frequency,
    required this.weekday,
    required this.hour,
    required this.delivery,
    required this.saving,
    required this.error,
    required this.onFrequency,
    required this.onWeekday,
    required this.onHour,
    required this.onDelivery,
    required this.onSave,
    required this.onCancel,
  });

  final ReportFrequency frequency;
  final int weekday;
  final int hour;
  final ReportDelivery delivery;
  final bool saving;
  final String? error;
  final ValueChanged<ReportFrequency> onFrequency;
  final ValueChanged<int> onWeekday;
  final ValueChanged<int> onHour;
  final ValueChanged<ReportDelivery> onDelivery;
  final Future<void> Function() onSave;
  final Future<void> Function()? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminCard(
      title: l10n.reportsSchedule,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              DropdownMenu<ReportFrequency>(
                initialSelection: frequency,
                label: Text(l10n.reportsFrequency),
                onSelected: (value) =>
                    value == null ? null : onFrequency(value),
                dropdownMenuEntries: [
                  for (final option in ReportFrequency.values)
                    DropdownMenuEntry(
                      value: option,
                      label: _frequencyLabel(context, option),
                    ),
                ],
              ),
              // Offered only for a weekly schedule: a monthly report goes out
              // on the first, and a weekday picker beside it would imply a
              // choice the server discards.
              if (frequency == ReportFrequency.weekly)
                DropdownMenu<int>(
                  initialSelection: weekday,
                  label: Text(l10n.reportsWeekday),
                  onSelected: (value) =>
                      value == null ? null : onWeekday(value),
                  dropdownMenuEntries: [
                    for (var day = 0; day < 7; day++)
                      DropdownMenuEntry(
                        value: day,
                        label: _weekdayLabel(context, day),
                      ),
                  ],
                ),
              DropdownMenu<int>(
                initialSelection: hour,
                label: Text(l10n.reportsHour),
                onSelected: (value) => value == null ? null : onHour(value),
                dropdownMenuEntries: [
                  for (var value = 0; value < 24; value++)
                    DropdownMenuEntry(
                      value: value,
                      label: '${value.toString().padLeft(2, '0')}:00',
                    ),
                ],
              ),
              DropdownMenu<ReportDelivery>(
                initialSelection: delivery,
                label: Text(l10n.reportsDelivery),
                onSelected: (value) => value == null ? null : onDelivery(value),
                dropdownMenuEntries: [
                  for (final option in ReportDelivery.values)
                    DropdownMenuEntry(
                      value: option,
                      label: _deliveryLabel(context, option),
                    ),
                ],
              ),
            ],
          ),
          if (error case final message?) ...[
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton(
                onPressed: saving ? null : onSave,
                child: Text(l10n.reportsSave),
              ),
              const SizedBox(width: 12),
              if (onCancel case final cancel?)
                TextButton(
                  onPressed: saving ? null : cancel,
                  child: Text(l10n.reportsCancel),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _frequencyLabel(
    BuildContext context,
    ReportFrequency frequency,
  ) => switch (frequency) {
    ReportFrequency.weekly => context.l10n.reportsWeekly,
    ReportFrequency.monthly => context.l10n.reportsMonthly,
  };

  static String _deliveryLabel(BuildContext context, ReportDelivery delivery) =>
      switch (delivery) {
        ReportDelivery.inApp => context.l10n.reportsDeliveryInApp,
        ReportDelivery.device => context.l10n.reportsDeliveryDevice,
        ReportDelivery.both => context.l10n.reportsDeliveryBoth,
      };

  static String _weekdayLabel(BuildContext context, int weekday) {
    // Sunday is zero, matching the column's own check constraint and
    // Postgres's `extract(dow)`, rather than Dart's Monday-is-one.
    final reference = DateTime.utc(2026, 8, 2).add(Duration(days: weekday));
    return LatinDigits.weekday(
      Localizations.localeOf(context).languageCode,
      reference,
    );
  }
}

/// What the report will actually contain, stated before it is scheduled.
class _Contents extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminCard(
      title: l10n.reportsContents,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.reportsContentsBody,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          // Said before the administrator subscribes rather than discovered
          // in the first digest: a report that arrived promising earnings and
          // carried none would be the worse surprise.
          Text(
            l10n.reportsContentsGap,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
