import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/domain/app_failure.dart';
import 'package:lookta/core/domain/result.dart';
import 'package:lookta/core/foundation/idempotency_key.dart';
import 'package:lookta/core/foundation/optimistic_mutation.dart';
import 'package:lookta/core/foundation/pagination.dart';
import 'package:lookta/core/foundation/retry_policy.dart';

void main() {
  group('RetryPolicy', () {
    test('retries only failures marked as transient', () async {
      var attempts = 0;
      final delays = <Duration>[];
      final policy = RetryPolicy(
        initialDelay: const Duration(milliseconds: 10),
        maxDelay: const Duration(milliseconds: 100),
        wait: (duration) async => delays.add(duration),
      );

      final result = await policy.execute(() async {
        attempts++;
        if (attempts < 3) {
          throw const AppFailure(
            code: AppFailureCode.network,
            message: 'Temporary failure.',
            retryable: true,
          );
        }
        return 'ready';
      }, shouldRetry: isRetryableFailure);

      check(result).equals('ready');
      check(attempts).equals(3);
      check(delays).deepEquals(const [
        Duration(milliseconds: 10),
        Duration(milliseconds: 20),
      ]);
    });

    test('does not retry a permanent failure', () async {
      var attempts = 0;
      final policy = RetryPolicy(wait: (duration) async {});

      await expectLater(
        policy.execute(() async {
          attempts++;
          throw const AppFailure(
            code: AppFailureCode.validation,
            message: 'Invalid input.',
          );
        }, shouldRetry: isRetryableFailure),
        throwsA(isA<AppFailure>()),
      );

      check(attempts).equals(1);
    });
  });

  group('OptimisticMutation', () {
    test('restores the previous value when the mutation fails', () async {
      final values = <bool>[];

      final result = await OptimisticMutation.run<bool>(
        optimisticValue: true,
        rollbackValue: false,
        update: values.add,
        commit: () async => const Result.failure(
          AppFailure(code: AppFailureCode.network, message: 'Offline.'),
        ),
      );

      check(result).isA<Failure<bool>>();
      check(values).deepEquals([true, false]);
    });
  });

  test('idempotency keys are unique, opaque, and URL safe', () {
    final first = IdempotencyKey.create();
    final second = IdempotencyKey.create(prefix: 'event');

    expect(first, isNot(equals(second)));
    expect(first, matches(r'^lookta-[A-Za-z0-9_-]{22}$'));
    expect(second, matches(r'^event-[A-Za-z0-9_-]{22}$'));
  });

  test('cursor pages make completion explicit', () {
    const page = Page<int>(
      items: [1, 2],
      nextCursor: PaginationCursor('opaque-next'),
    );

    check(page.hasNextPage).isTrue();
    check(page.nextCursor?.value).equals('opaque-next');
  });
}
