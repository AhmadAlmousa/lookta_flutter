import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/system_health.dart';

Map<String, Object?> _item({String name = 'products', Object? note}) =>
    <String, Object?>{'name': name, 'note': note};

Map<String, Object?> _detail({
  Object? observed = 40,
  int failing = 1,
  bool truncated = false,
  List<Object?>? items,
}) => <String, Object?>{
  'observed': observed,
  'failing': failing,
  'truncated': truncated,
  'items': items ?? <Object?>[_item()],
};

Map<String, Object?> _check({
  String key = 'row_level_security',
  String group = 'authorization',
  String status = 'ok',
  String summary = 'Every exposed table carries a policy.',
  Object? detail,
}) => <String, Object?>{
  'key': key,
  'group': group,
  'status': status,
  'summary': summary,
  'detail': detail,
};

Map<String, Object?> _report({
  String worstStatus = 'ok',
  List<Object?>? checks,
}) => <String, Object?>{
  'generated_at': '2026-08-06T09:00:00Z',
  'worst_status': worstStatus,
  'ok_count': 13,
  'warning_count': 0,
  'failed_count': 0,
  'unmeasurable_count': 0,
  'checks': checks ?? <Object?>[_check()],
};

void main() {
  group('SystemHealthStatus', () {
    test('reads all four statuses the contract names', () {
      check(SystemHealthStatus.fromWire('ok')).equals(SystemHealthStatus.ok);
      check(
        SystemHealthStatus.fromWire('warning'),
      ).equals(SystemHealthStatus.warning);
      check(
        SystemHealthStatus.fromWire('failed'),
      ).equals(SystemHealthStatus.failed);
      check(
        SystemHealthStatus.fromWire('unmeasurable'),
      ).equals(SystemHealthStatus.unmeasurable);
    });

    test('defaults an unrecognized value to unmeasurable, never ok', () {
      // The rule the whole screen exists to enforce: a status this build
      // cannot read is exactly as informative as no measurement at all, and
      // must never be mistaken for a clean result.
      check(
        SystemHealthStatus.fromWire('quarantined'),
      ).equals(SystemHealthStatus.unmeasurable);
      check(
        SystemHealthStatus.fromWire(null),
      ).equals(SystemHealthStatus.unmeasurable);
      check(
        SystemHealthStatus.fromWire(42),
      ).equals(SystemHealthStatus.unmeasurable);
    });

    test('orders failed above unmeasurable above warning above ok', () {
      check(
        SystemHealthStatus.failed.severity,
      ).isGreaterThan(SystemHealthStatus.unmeasurable.severity);
      check(
        SystemHealthStatus.unmeasurable.severity,
      ).isGreaterThan(SystemHealthStatus.warning.severity);
      check(
        SystemHealthStatus.warning.severity,
      ).isGreaterThan(SystemHealthStatus.ok.severity);
    });
  });

  group('SystemHealthGroup', () {
    test('reads all five groups the contract names', () {
      check(
        SystemHealthGroup.fromWire('authorization'),
      ).equals(SystemHealthGroup.authorization);
      check(
        SystemHealthGroup.fromWire('schema'),
      ).equals(SystemHealthGroup.schema);
      check(
        SystemHealthGroup.fromWire('schedules'),
      ).equals(SystemHealthGroup.schedules);
      check(SystemHealthGroup.fromWire('data')).equals(SystemHealthGroup.data);
      check(
        SystemHealthGroup.fromWire('providers'),
      ).equals(SystemHealthGroup.providers);
    });

    test('a group this build has never heard of still renders, as unknown', () {
      check(
        SystemHealthGroup.fromWire('future-group'),
      ).equals(SystemHealthGroup.unknown);
      check(SystemHealthGroup.fromWire(null)).equals(SystemHealthGroup.unknown);
    });
  });

  group('SystemHealthCheckKey', () {
    test('reads all thirteen keys the contract names', () {
      const wireNames = <String>[
        'row_level_security',
        'policy_with_check',
        'function_search_path',
        'function_execute_grants',
        'migration_order',
        'foreign_key_indexes',
        'cron_schedules',
        'cron_execution',
        'job_failures',
        'fx_freshness',
        'market_cache_freshness',
        'provider_grant',
        'provider_configuration',
      ];
      for (final wireName in wireNames) {
        check(
          because: '$wireName should resolve to a known key',
          SystemHealthCheckKey.fromWire(wireName),
        ).not((key) => key.equals(SystemHealthCheckKey.unknown));
      }
    });

    test('a key this build has never heard of falls back to unknown', () {
      check(
        SystemHealthCheckKey.fromWire('future_check'),
      ).equals(SystemHealthCheckKey.unknown);
    });
  });

  group('SystemHealthReport', () {
    test('parses the whole contract shape', () {
      final report = SystemHealthReport.fromJson(
        _report(
          checks: <Object?>[
            _check(key: 'row_level_security', group: 'authorization'),
            _check(
              key: 'fx_freshness',
              group: 'data',
              status: 'failed',
              detail: _detail(failing: 2),
            ),
          ],
        ),
      );

      check(report.generatedAt).equals(DateTime.parse('2026-08-06T09:00:00Z'));
      check(report.worstStatus).equals(SystemHealthStatus.ok);
      check(report.okCount).equals(13);
      check(report.checks).length.equals(2);
    });

    test('groups checks in the order the server returned them', () {
      final report = SystemHealthReport.fromJson(
        _report(
          checks: <Object?>[
            _check(key: 'row_level_security', group: 'authorization'),
            _check(key: 'policy_with_check', group: 'authorization'),
            _check(key: 'fx_freshness', group: 'data'),
          ],
        ),
      );

      check(
        report
            .checksIn(SystemHealthGroup.authorization)
            .map((c) => c.key)
            .toList(),
      ).deepEquals(<SystemHealthCheckKey>[
        SystemHealthCheckKey.rowLevelSecurity,
        SystemHealthCheckKey.policyWithCheck,
      ]);
      check(report.checksIn(SystemHealthGroup.data)).length.equals(1);
      check(report.checksIn(SystemHealthGroup.providers)).isEmpty();
    });

    test('an empty checks array still parses, so the page can call it out', () {
      // The contract guarantees thirteen, but parsing does not enforce that
      // count — the page decides an empty list is a failure, not the model.
      final report = SystemHealthReport.fromJson(
        _report(checks: const <Object?>[]),
      );

      check(report.checks).isEmpty();
    });

    test('rejects an unexpected top-level property', () {
      final json = _report()..['unexpected'] = true;

      check(() => SystemHealthReport.fromJson(json)).throws<FormatException>();
    });

    test('rejects a missing required property', () {
      final json = _report()..remove('worst_status');

      check(() => SystemHealthReport.fromJson(json)).throws<FormatException>();
    });
  });

  group('SystemHealthCheck', () {
    test('parses a check with a null detail', () {
      final report = SystemHealthReport.fromJson(
        _report(checks: <Object?>[_check(detail: null)]),
      );

      check(report.checks.single.detail).isNull();
    });

    test(
      'an unknown key still renders under its raw wire name and summary',
      () {
        final report = SystemHealthReport.fromJson(
          _report(
            checks: <Object?>[
              _check(
                key: 'future_check',
                summary: 'A check this build has never heard of.',
              ),
            ],
          ),
        );

        final check_ = report.checks.single;
        check(check_.key).equals(SystemHealthCheckKey.unknown);
        check(check_.rawKey).equals('future_check');
        check(check_.summary).equals('A check this build has never heard of.');
      },
    );

    test('rejects a check missing a required field', () {
      final broken = _check()..remove('summary');

      check(
        () => SystemHealthReport.fromJson(_report(checks: <Object?>[broken])),
      ).throws<FormatException>();
    });
  });

  group('SystemHealthDetail', () {
    test('parses observed, failing, truncated, and its items', () {
      final report = SystemHealthReport.fromJson(
        _report(
          checks: <Object?>[
            _check(
              status: 'failed',
              detail: _detail(
                observed: 41,
                failing: 41,
                truncated: true,
                items: <Object?>[
                  _item(name: 'ali_market_snapshots', note: 'stale'),
                ],
              ),
            ),
          ],
        ),
      );

      final detail = report.checks.single.detail!;
      check(detail.observed).equals(41);
      check(detail.failing).equals(41);
      check(detail.truncated).isTrue();
      check(detail.items.single.name).equals('ali_market_snapshots');
      check(detail.items.single.note).equals('stale');
    });

    test(
      'a null observed count means the check cannot size its population',
      () {
        final report = SystemHealthReport.fromJson(
          _report(checks: <Object?>[_check(detail: _detail(observed: null))]),
        );

        check(report.checks.single.detail!.observed).isNull();
      },
    );

    test('rejects more than ten items', () {
      final broken = _check(
        detail: _detail(items: List<Object?>.filled(11, _item())),
      );

      check(
        () => SystemHealthReport.fromJson(_report(checks: <Object?>[broken])),
      ).throws<FormatException>();
    });
  });
}
