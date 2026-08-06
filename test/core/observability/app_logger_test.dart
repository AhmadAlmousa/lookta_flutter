import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/foundation/app_logger.dart';
import 'package:lookta/core/observability/diagnostic_redaction.dart';
import 'package:lookta/core/observability/error_reporter.dart';
import 'package:lookta/core/observability/uncaught_failures.dart';

/// Captures what a crash service would have been sent.
class _RecordingReporter implements ErrorReporter {
  final List<({String name, String message, String error, bool fatal})>
  records = [];

  @override
  void recordError({
    required String name,
    required RedactedError error,
    required String message,
    required StackTrace stackTrace,
    required bool fatal,
  }) {
    records.add((
      name: name,
      message: message,
      error: error.toString(),
      fatal: fatal,
    ));
  }
}

void main() {
  late _RecordingReporter reporter;

  setUp(() {
    reporter = _RecordingReporter();
    AppLogger.install(reporter);
  });

  tearDown(AppLogger.reset);

  test('a failure reaches the installed reporter', () {
    AppLogger.error(
      name: 'lookta.catalog.events',
      message: 'Product event delivery failed',
      error: Exception('network'),
      stackTrace: StackTrace.current,
    );

    expect(reporter.records, hasLength(1));
    expect(reporter.records.single.name, 'lookta.catalog.events');
    expect(reporter.records.single.fatal, isFalse);
  });

  test('the message and the error are redacted before they leave', () {
    AppLogger.error(
      name: 'lookta.auth',
      message: 'Sign-in failed for buyer@example.com',
      error: Exception('Bearer abcdef1234567890 was rejected'),
      stackTrace: StackTrace.current,
    );

    final record = reporter.records.single;
    expect(record.message, isNot(contains('buyer@example.com')));
    expect(record.error, isNot(contains('abcdef1234567890')));
  });

  test('nothing is reported once the reporter is removed', () {
    AppLogger.reset();

    AppLogger.error(
      name: 'lookta.startup',
      message: 'Settings could not be restored',
      error: Exception('database'),
      stackTrace: StackTrace.current,
    );

    expect(reporter.records, isEmpty);
  });

  group('uncaught failures', () {
    test('a framework error is reported as fatal and still presented', () {
      var presented = 0;
      final previous = FlutterError.onError;
      FlutterError.onError = (_) => presented++;
      final restore = installUncaughtFailureHandlers();

      FlutterError.reportError(
        FlutterErrorDetails(
          exception: Exception('build failed'),
          context: ErrorDescription('while laying out a product card'),
        ),
      );
      restore();
      FlutterError.onError = previous;

      expect(reporter.records.single.fatal, isTrue);
      expect(
        reporter.records.single.message,
        contains('while laying out a product card'),
      );
      // The framework's own presentation is kept: a report is added to it,
      // never substituted for it.
      expect(presented, 1);
    });

    test('an asynchronous error is reported without being claimed', () {
      final restore = installUncaughtFailureHandlers();

      final handled = PlatformDispatcher.instance.onError!(
        Exception('no listener'),
        StackTrace.current,
      );
      restore();

      expect(reporter.records.single.fatal, isTrue);
      // Claiming it would suppress the platform's own dump.
      expect(handled, isFalse);
    });

    test('restoring puts the previous handler back', () {
      final previous = FlutterError.onError;

      installUncaughtFailureHandlers()();

      expect(FlutterError.onError, same(previous));
    });
  });
}
