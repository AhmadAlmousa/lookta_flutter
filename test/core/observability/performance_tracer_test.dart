import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/observability/performance_tracer.dart';

void main() {
  group('NoopPerformanceTracer', () {
    test('returns the traced result untouched', () async {
      const tracer = NoopPerformanceTracer();

      expect(await tracer.trace('app_startup', () async => 7), 7);
    });
  });

  group('FirebasePerformanceTracer', () {
    test('stops the trace when the traced work succeeds', () async {
      final started = <String>[];
      var stopped = 0;
      final tracer = FirebasePerformanceTracer((name) async {
        started.add(name);
        return () async => stopped++;
      });

      final result = await tracer.trace('app_startup', () async => 'restored');

      expect(result, 'restored');
      expect(started, ['app_startup']);
      expect(stopped, 1);
    });

    test('stops the trace and rethrows when the traced work fails', () async {
      var stopped = 0;
      final tracer = FirebasePerformanceTracer(
        (_) async =>
            () async => stopped++,
      );

      await expectLater(
        tracer.trace<void>('outbound_affiliate_link', () async {
          throw const FormatException('refused');
        }),
        throwsA(isA<FormatException>()),
      );
      expect(stopped, 1);
    });

    test('runs the work anyway when the measurement cannot start', () async {
      final tracer = FirebasePerformanceTracer((_) async {
        throw StateError('Performance collection is disabled.');
      });

      expect(
        await tracer.trace('app_startup', () async => 'restored'),
        'restored',
      );
    });
  });
}
