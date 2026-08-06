/// System health models for `public.system_health()` (phase 9).
///
/// Thirteen operational checks in five groups, run inside the database
/// against the live catalogue rather than against the declarative schema
/// files. The contract is closed at every level — see
/// `contracts/schemas/system_health.schema.json` — so parsing here follows
/// the same strict shape [MediaHealthScan] uses: every object is checked for
/// its exact field set, while individual scalar values still fall back
/// defensively rather than aborting the whole report over one bad reading.
///
/// Every server enum tolerates a value this build has never heard of, and
/// none of the three does so the same way. [SystemHealthStatus] defaults an
/// unrecognized status to [SystemHealthStatus.unmeasurable] — never
/// [SystemHealthStatus.ok] — because the defect this screen exists to catch
/// was a silent absence of measurement, and a status this build cannot read
/// is itself unmeasured. [SystemHealthGroup] and [SystemHealthCheckKey] fall
/// back to an `unknown` member that still renders, because a check the
/// client has never heard of is exactly the one an operator most needs to
/// see — dropping it would be worse than mislabelling it.
library;

import '../../../core/transport/contract_validation.dart';

/// Result of one call to `system_health()`.
class SystemHealthReport {
  /// Creates a parsed report.
  const SystemHealthReport({
    required this.generatedAt,
    required this.worstStatus,
    required this.okCount,
    required this.warningCount,
    required this.failedCount,
    required this.unmeasurableCount,
    required this.checks,
  });

  /// Reads a `system_health` reply.
  factory SystemHealthReport.fromJson(Object? value) {
    const fields = <String>{
      'generated_at',
      'worst_status',
      'ok_count',
      'warning_count',
      'failed_count',
      'unmeasurable_count',
      'checks',
    };
    const name = 'system_health';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);

    final checks = json['checks'];
    return SystemHealthReport(
      generatedAt: ContractValidation.requiredDateTime(json, 'generated_at'),
      worstStatus: SystemHealthStatus.fromWire(json['worst_status']),
      okCount:
          ContractValidation.nullableNonNegativeInteger(json, 'ok_count') ?? 0,
      warningCount:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'warning_count',
          ) ??
          0,
      failedCount:
          ContractValidation.nullableNonNegativeInteger(json, 'failed_count') ??
          0,
      unmeasurableCount:
          ContractValidation.nullableNonNegativeInteger(
            json,
            'unmeasurable_count',
          ) ??
          0,
      checks: checks is List<Object?>
          ? List<SystemHealthCheck>.unmodifiable(
              checks.map(SystemHealthCheck.fromJson),
            )
          : List<SystemHealthCheck>.unmodifiable(const <SystemHealthCheck>[]),
    );
  }

  /// When the server ran the checks.
  final DateTime generatedAt;

  /// The most severe status among [checks].
  ///
  /// Trusted from the server rather than recomputed here: it is the one
  /// figure the contract promises is authoritative, ordered
  /// failed > unmeasurable > warning > ok — see
  /// [SystemHealthStatus.severity].
  final SystemHealthStatus worstStatus;

  /// How many checks read `ok`.
  final int okCount;

  /// How many checks read `warning`.
  final int warningCount;

  /// How many checks read `failed`.
  final int failedCount;

  /// How many checks could not be measured at all.
  final int unmeasurableCount;

  /// Every check the server ran, in the order it returned them.
  ///
  /// The contract guarantees exactly thirteen. An empty list here is not a
  /// quiet catalogue — it is the report failing to describe itself, and the
  /// presentation layer renders it as a failure rather than as "nothing to
  /// show".
  final List<SystemHealthCheck> checks;

  /// [checks] belonging to [group], in the order the server returned them.
  List<SystemHealthCheck> checksIn(SystemHealthGroup group) =>
      checks.where((check) => check.group == group).toList(growable: false);
}

/// Severity of one check, or of the report as a whole.
enum SystemHealthStatus {
  /// Measured, and found no problem.
  ok('ok'),

  /// Measured, and found something worth a look.
  warning('warning'),

  /// Measured, and found something wrong.
  failed('failed'),

  /// Could not be measured at all.
  ///
  /// Outranks [warning] on purpose, matching the contract's own ordering:
  /// not knowing is worse than a known soft finding. Also the fallback for
  /// any value this build does not recognize — an unfamiliar status is
  /// exactly as informative as no measurement at all, and must never read as
  /// [ok].
  unmeasurable('unmeasurable');

  const SystemHealthStatus(this.wireName);

  /// Value the server sends.
  final String wireName;

  /// Rank used to compare two statuses: failed > unmeasurable > warning > ok.
  int get severity => switch (this) {
    SystemHealthStatus.ok => 0,
    SystemHealthStatus.warning => 1,
    SystemHealthStatus.unmeasurable => 2,
    SystemHealthStatus.failed => 3,
  };

  /// Reads a server status, defaulting an unrecognized value to
  /// [unmeasurable] — the least reassuring reading, never [ok].
  static SystemHealthStatus fromWire(Object? value) =>
      SystemHealthStatus.values
          .where((status) => status.wireName == value)
          .firstOrNull ??
      SystemHealthStatus.unmeasurable;
}

/// The five groups the contract organizes checks into.
enum SystemHealthGroup {
  /// Row-level security and policy checks.
  authorization('authorization'),

  /// Function and migration hygiene.
  schema('schema'),

  /// `pg_cron` registration and execution.
  schedules('schedules'),

  /// Data freshness the catalogue depends on.
  data('data'),

  /// Provider authorization and configuration.
  providers('providers'),

  /// A group this build does not recognize.
  ///
  /// Still rendered, under its own heading, rather than dropped: a check in
  /// a group the client has never heard of is not a reason to hide it.
  unknown('unknown');

  const SystemHealthGroup(this.wireName);

  /// Value the server sends.
  final String wireName;

  /// Reads a server group, falling back to [unknown].
  static SystemHealthGroup fromWire(Object? value) =>
      SystemHealthGroup.values
          .where((group) => group != unknown && group.wireName == value)
          .firstOrNull ??
      SystemHealthGroup.unknown;
}

/// The thirteen checks the contract names.
enum SystemHealthCheckKey {
  /// Every exposed table enforces row-level security.
  rowLevelSecurity('row_level_security'),

  /// Update policies pair `USING` with `WITH CHECK`.
  policyWithCheck('policy_with_check'),

  /// Functions pin an explicit `search_path`.
  functionSearchPath('function_search_path'),

  /// Function `EXECUTE` grants are least-privilege.
  functionExecuteGrants('function_execute_grants'),

  /// Migrations apply in a consistent, gap-free order.
  migrationOrder('migration_order'),

  /// Foreign key columns carry a supporting index.
  foreignKeyIndexes('foreign_key_indexes'),

  /// Scheduled jobs are registered with `pg_cron`.
  cronSchedules('cron_schedules'),

  /// Scheduled jobs are actually firing.
  cronExecution('cron_execution'),

  /// Recent job runs are not failing.
  jobFailures('job_failures'),

  /// Currency rates are current.
  fxFreshness('fx_freshness'),

  /// Cached market snapshots are current.
  marketCacheFreshness('market_cache_freshness'),

  /// Provider authorizations are not expiring unnoticed.
  providerGrant('provider_grant'),

  /// Enabled providers still have their configuration on file.
  providerConfiguration('provider_configuration'),

  /// A key this build does not recognize.
  ///
  /// The client renders its own localized title and explanation from a known
  /// key, but a check the client has never heard of is exactly the one an
  /// operator needs to see — so it still renders, under its raw wire name,
  /// carrying the server's own [SystemHealthCheck.summary] rather than being
  /// dropped.
  unknown('unknown');

  const SystemHealthCheckKey(this.wireName);

  /// Value the server sends.
  final String wireName;

  /// Reads a server key, falling back to [unknown].
  static SystemHealthCheckKey fromWire(Object? value) =>
      SystemHealthCheckKey.values
          .where((key) => key != unknown && key.wireName == value)
          .firstOrNull ??
      SystemHealthCheckKey.unknown;
}

/// One check's result.
class SystemHealthCheck {
  /// Creates a check result.
  const SystemHealthCheck({
    required this.key,
    required this.rawKey,
    required this.group,
    required this.status,
    required this.summary,
    this.detail,
  });

  /// Reads one entry of `checks`.
  factory SystemHealthCheck.fromJson(Object? value) {
    const fields = <String>{'key', 'group', 'status', 'summary', 'detail'};
    const name = 'system_health check';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);
    return SystemHealthCheck(
      key: SystemHealthCheckKey.fromWire(json['key']),
      rawKey: ContractValidation.nullableString(json, 'key') ?? '',
      group: SystemHealthGroup.fromWire(json['group']),
      status: SystemHealthStatus.fromWire(json['status']),
      summary: ContractValidation.nullableString(json, 'summary') ?? '',
      detail: SystemHealthDetail.fromJson(json['detail']),
    );
  }

  /// Stable identifier. The client renders its own localized title and
  /// explanation from this.
  final SystemHealthCheckKey key;

  /// The wire value [key] was read from, kept for the case [key] is
  /// [SystemHealthCheckKey.unknown] and there is nothing else to show a
  /// reader in its place.
  final String rawKey;

  /// Which of the five groups this check belongs to.
  final SystemHealthGroup group;

  /// What this run found.
  final SystemHealthStatus status;

  /// The server's own operator-facing sentence about what it found.
  ///
  /// English on purpose, per the contract: the specifics it names — a table,
  /// a job — are not translatable anyway, and this is a diagnostics surface.
  final String summary;

  /// The rows behind [status], or `null` when the check has nothing to
  /// enumerate.
  final SystemHealthDetail? detail;
}

/// The rows behind one check's status.
class SystemHealthDetail {
  /// Creates a detail block.
  const SystemHealthDetail({
    required this.observed,
    required this.failing,
    required this.truncated,
    required this.items,
  });

  /// Reads a `detail` object, or `null` for a JSON `null`.
  static SystemHealthDetail? fromJson(Object? value) {
    if (value == null) return null;
    const fields = <String>{'observed', 'failing', 'truncated', 'items'};
    const name = 'system_health detail';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);
    final items = json['items'];
    if (items is List<Object?> && items.length > 10) {
      throw const FormatException(
        'Expected "items" to carry at most ten entries.',
      );
    }
    return SystemHealthDetail(
      observed: ContractValidation.nullableNonNegativeInteger(json, 'observed'),
      failing:
          ContractValidation.nullableNonNegativeInteger(json, 'failing') ?? 0,
      truncated: json['truncated'] == true,
      items: items is List<Object?>
          ? List<SystemHealthItem>.unmodifiable(
              items.whereType<Map<Object?, Object?>>().map(
                SystemHealthItem.fromJson,
              ),
            )
          : List<SystemHealthItem>.unmodifiable(const <SystemHealthItem>[]),
    );
  }

  /// How many subjects the check examined, or `null` when it cannot count
  /// its own population.
  final int? observed;

  /// How many of them failed.
  final int failing;

  /// Whether [failing] exceeds the ten [items] carried here.
  final bool truncated;

  /// Up to ten of the failing subjects.
  final List<SystemHealthItem> items;
}

/// One subject a check found failing.
class SystemHealthItem {
  /// Creates an item.
  const SystemHealthItem({required this.name, this.note});

  /// Reads one entry of `detail.items`.
  factory SystemHealthItem.fromJson(Map<Object?, Object?> value) {
    const fields = <String>{'name', 'note'};
    const name = 'system_health item';
    final json = ContractValidation.object(value, name);
    ContractValidation.requireFields(json, fields, name);
    ContractValidation.rejectUnknownFields(json, fields, name);
    return SystemHealthItem(
      name: ContractValidation.nullableString(json, 'name') ?? '',
      note: ContractValidation.nullableString(json, 'note'),
    );
  }

  /// What failed: a table, a function, a job, a currency pair.
  final String name;

  /// Why it failed, when the name alone does not say it.
  final String? note;
}
