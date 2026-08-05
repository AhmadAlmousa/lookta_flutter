/// Scheduled analytics report models (backlog item A10).
///
/// One administrator has at most one schedule, which is why every read here
/// returns a nullable [ReportSubscription] rather than a list: the screen
/// offers a schedule, not a collection of them, and the database now carries
/// a unique constraint saying the same thing.
///
/// Nothing in this library computes a send time. "Every Monday at 09:00 in
/// Asia/Riyadh" is not a fixed interval — the offset moves twice a year — so
/// `next_send_at` is calculated by the server in the subscriber's own
/// timezone and only displayed here.
library;

import '../../../core/transport/contract_validation.dart';

/// How often a scheduled report is sent.
enum ReportFrequency {
  /// Once a week, on a chosen weekday.
  weekly('weekly'),

  /// Once a month, on the first.
  monthly('monthly');

  const ReportFrequency(this.code);

  /// The value the RPC expects.
  final String code;

  /// Reads a server code, defaulting to [weekly].
  static ReportFrequency fromCode(Object? value) {
    return ReportFrequency.values.firstWhere(
      (frequency) => frequency.code == value,
      orElse: () => ReportFrequency.weekly,
    );
  }
}

/// Where a scheduled report is delivered.
enum ReportDelivery {
  /// The notifications list inside the app.
  inApp('in_app'),

  /// A device push.
  device('device'),

  /// Both at once.
  both('both');

  const ReportDelivery(this.code);

  /// The value the RPC expects, matching the `delivery_mode` enum.
  final String code;

  /// Reads a server code, defaulting to [inApp] as the column does.
  static ReportDelivery fromCode(Object? value) {
    return ReportDelivery.values.firstWhere(
      (delivery) => delivery.code == value,
      orElse: () => ReportDelivery.inApp,
    );
  }
}

/// One administrator's scheduled analytics report.
class ReportSubscription {
  /// Creates a subscription.
  const ReportSubscription({
    required this.id,
    required this.frequency,
    required this.weekday,
    required this.hour,
    required this.timezone,
    required this.delivery,
    required this.isActive,
    required this.lastSentAt,
    required this.nextSendAt,
  });

  /// Reads one subscription object.
  factory ReportSubscription.fromJson(Map<String, Object?> json) {
    return ReportSubscription(
      id: ContractValidation.requiredUuid(json, 'id'),
      frequency: ReportFrequency.fromCode(json['frequency']),
      weekday: ContractValidation.nullableNonNegativeInteger(json, 'weekday'),
      hour: ContractValidation.nullableNonNegativeInteger(json, 'hour') ?? 0,
      timezone: ContractValidation.nullableString(json, 'timezone') ?? 'UTC',
      delivery: ReportDelivery.fromCode(json['delivery']),
      isActive: json['is_active'] == true,
      lastSentAt: _nullableDateTime(json['last_sent_at']),
      nextSendAt: _nullableDateTime(json['next_send_at']),
    );
  }

  /// Reads a `analytics_report_subscription` reply, which may hold none.
  ///
  /// A caller who has never subscribed is the ordinary first visit to the
  /// screen, so the absence is a null rather than an error.
  static ReportSubscription? readReply(Object? value) {
    final json = ContractValidation.object(
      value,
      'analytics_report_subscription',
    );
    final subscription = json['subscription'];
    if (subscription is! Map<String, Object?>) return null;
    return ReportSubscription.fromJson(subscription);
  }

  /// The subscription's identifier.
  final String id;

  /// How often the report is sent.
  final ReportFrequency frequency;

  /// The weekday a weekly report is sent on, Sunday being zero.
  ///
  /// Null on a monthly schedule, where it would mean nothing — the server
  /// discards it rather than storing a value the row does not use.
  final int? weekday;

  /// The hour of day, in [timezone].
  final int hour;

  /// The timezone the schedule is expressed in.
  final String timezone;

  /// Where the report is delivered.
  final ReportDelivery delivery;

  /// Whether the schedule is running.
  ///
  /// Cancelling deactivates rather than deletes, so turning the report back
  /// on does not ask for a schedule the administrator already chose.
  final bool isActive;

  /// When the last report went out, or null when none has.
  final DateTime? lastSentAt;

  /// When the next one is due.
  final DateTime? nextSendAt;

  /// Whether a report has ever been sent on this schedule.
  bool get hasSent => lastSentAt != null;
}

DateTime? _nullableDateTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toLocal();
}
