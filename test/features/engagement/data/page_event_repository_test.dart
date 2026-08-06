import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/engagement/data/page_event_repository.dart';
import 'package:lookta/features/engagement/domain/page_event.dart';

PageEvent _event(String key, {PageKind kind = PageKind.home}) => PageEvent(
  idempotencyKey: key,
  kind: kind,
  anonymousSessionId: '20000000-0000-4000-8000-000000000002',
);

const _keyOne = '30000000-0000-4000-8000-000000000001';
const _keyTwo = '30000000-0000-4000-8000-000000000002';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('a build without a backend queues nothing', () async {
    final repository = PageEventRepository(database);

    await repository.record(_event(_keyOne));

    check(await database.readPendingEvents()).isEmpty();
  });

  test('a failed send is queued instead of being lost', () async {
    final repository = PageEventRepository(database, (_) async => false);

    await repository.record(_event(_keyOne));

    final queued = await database.readPendingEvents();
    check(queued).length.equals(1);
    check(queued.single.id).equals(_keyOne);
    check(queued.single.type).equals('page_event');
  });

  test('a later successful send drains the queue', () async {
    var online = false;
    final sent = <String>[];
    final repository = PageEventRepository(database, (event) async {
      if (!online) {
        return false;
      }
      sent.add(event.idempotencyKey);
      return true;
    });

    await repository.record(_event(_keyOne));
    check(await database.readPendingEvents()).length.equals(1);

    online = true;
    await repository.record(_event(_keyTwo, kind: PageKind.browse));

    check(sent).deepEquals([_keyTwo, _keyOne]);
    check(await database.readPendingEvents()).isEmpty();
  });

  test('a replayed visit keeps its original idempotency key', () async {
    var attempts = 0;
    final delivered = <String>[];
    final repository = PageEventRepository(database, (event) async {
      attempts += 1;
      if (attempts == 1) {
        return false;
      }
      delivered.add(event.idempotencyKey);
      return true;
    });

    await repository.record(_event(_keyOne));
    await repository.flush();

    // The server upsert recognises the retry as the same visit only because
    // the key survived the queue, so this is what stops a double count.
    check(delivered).deepEquals([_keyOne]);
  });

  test('a product event is left for its own repository', () async {
    await database.queueEvent(
      id: _keyOne,
      type: 'product_event',
      payload: '{}',
    );
    final sent = <String>[];
    final repository = PageEventRepository(database, (event) async {
      sent.add(event.idempotencyKey);
      return true;
    });

    await repository.flush();

    check(sent).isEmpty();
    check(await database.readPendingEvents()).length.equals(1);
  });

  test(
    'a repeated failure increments attempts rather than duplicating',
    () async {
      final repository = PageEventRepository(database, (_) async => false);

      await repository.record(_event(_keyOne));
      await repository.flush();
      await repository.flush();

      final queued = await database.readPendingEvents();
      check(queued).length.equals(1);
      check(queued.single.attempts).equals(2);
    },
  );
}
