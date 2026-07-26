import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/catalog/data/product_event_repository.dart';
import 'package:lookta/features/catalog/domain/product_event.dart';

ProductEvent _event(String key) => ProductEvent(
  idempotencyKey: key,
  productId: '10000000-0000-4000-8000-000000000001',
  type: ProductEventType.outboundBuyTap,
  placement: 'product_detail',
  countryCode: 'SA',
  currencyCode: 'SAR',
  anonymousSessionId: '20000000-0000-4000-8000-000000000002',
);

const _keyOne = '30000000-0000-4000-8000-000000000001';
const _keyTwo = '30000000-0000-4000-8000-000000000002';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('a failed send is queued instead of being lost', () async {
    final repository = ProductEventRepository(database, (_) async => false);

    await repository.record(_event(_keyOne));

    final queued = await database.readPendingEvents();
    check(queued).length.equals(1);
    check(queued.single.id).equals(_keyOne);
  });

  test('a later successful send drains the queue', () async {
    var online = false;
    final sent = <String>[];
    final repository = ProductEventRepository(database, (event) async {
      if (!online) {
        return false;
      }
      sent.add(event.idempotencyKey);
      return true;
    });

    await repository.record(_event(_keyOne));
    check(await database.readPendingEvents()).length.equals(1);

    online = true;
    await repository.record(_event(_keyTwo));

    // The new event delivers, then the flush drains the queued one.
    check(sent).deepEquals([_keyTwo, _keyOne]);
    check(await database.readPendingEvents()).isEmpty();
  });

  test('a queued event keeps its idempotency key across a replay', () async {
    var attempts = 0;
    final delivered = <String>[];
    final repository = ProductEventRepository(database, (event) async {
      attempts += 1;
      if (attempts == 1) {
        return false;
      }
      delivered.add(event.idempotencyKey);
      return true;
    });

    await repository.record(_event(_keyOne));
    await repository.flush();

    // Replaying must reuse the original key so the server upsert recognises
    // the retry as the same interaction rather than a second buy tap.
    check(delivered).deepEquals([_keyOne]);
  });

  test(
    'a repeated failure increments attempts rather than duplicating',
    () async {
      final repository = ProductEventRepository(database, (_) async => false);

      await repository.record(_event(_keyOne));
      await repository.flush();
      await repository.flush();

      final queued = await database.readPendingEvents();
      check(queued).length.equals(1);
      check(queued.single.attempts).equals(2);
    },
  );

  test('an undecodable queue entry is dropped, not retried forever', () async {
    await database.queueEvent(
      id: _keyOne,
      type: 'product_event',
      payload: '{"not":"an event"}',
    );
    final repository = ProductEventRepository(database, (_) async => true);

    await repository.flush();

    check(await database.readPendingEvents()).isEmpty();
  });

  test('a build without a backend records nothing at all', () async {
    final repository = ProductEventRepository(database);

    await repository.record(_event(_keyOne));

    check(await database.readPendingEvents()).isEmpty();
  });
}
