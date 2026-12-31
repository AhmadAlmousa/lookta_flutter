import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('AppDatabase guest likes', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() => database.close());

    test('adds and removes product identifiers idempotently', () async {
      await database.setLiked('product-1', liked: true);
      await database.setLiked('product-1', liked: true);

      check(
        await database.watchLikedProductIds().first,
      ).deepEquals({'product-1'});

      await database.setLiked('product-1', liked: false);
      check(await database.watchLikedProductIds().first).isEmpty;
    });
  });

  group('AppDatabase bounded local state', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() => database.close());

    test('keeps eight unique recent searches in newest-first order', () async {
      for (var index = 0; index < 14; index++) {
        await database.saveRecentSearch('search $index');
      }
      await database.saveRecentSearch('search 4');

      final searches = await database.readRecentSearches();

      check(searches).length.equals(8);
      check(searches.first).equals('search 4');
      expect(searches, isNot(contains('search 0')));
      expect(searches, isNot(contains('search 1')));
    });

    test('expires cached reads and tracks queued delivery retries', () async {
      await database.cacheReadModel(
        key: 'fresh',
        payload: '{"id":"fresh"}',
        expiresAt: DateTime.now().add(const Duration(minutes: 1)),
      );
      await database.cacheReadModel(
        key: 'expired',
        payload: '{"id":"expired"}',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      );
      await database.queueEvent(
        id: 'event-1',
        type: 'product_view',
        payload: '{"product_id":"fresh"}',
      );
      await database.recordEventFailure('event-1');
      await database.queueMutation(
        id: 'mutation-1',
        operation: 'save_product',
        payload: '{"product_id":"fresh","liked":true}',
        rollbackPayload: '{"product_id":"fresh","liked":false}',
      );
      await database.recordMutationFailure('mutation-1');

      check(await database.readCachedModel('fresh')).equals('{"id":"fresh"}');
      check(await database.readCachedModel('expired')).isNull;
      final events = await database.readPendingEvents();
      check(events).length.equals(1);
      check(events.single.attempts).equals(1);
      final mutations = await database.readPendingMutations();
      check(mutations).length.equals(1);
      check(mutations.single.rollbackPayload).contains('false');
      check(mutations.single.attempts).equals(1);
    });
  });

  test(
    'a phone on version 3 keeps its saves and gains the scrapbook',
    () async {
      final stored = sqlite3.openInMemory()
        ..execute('''
        CREATE TABLE guest_likes (
          product_id TEXT NOT NULL PRIMARY KEY,
          saved_at INTEGER NOT NULL
        );
        INSERT INTO guest_likes VALUES ('older', 1), ('newer', 2);
        PRAGMA user_version = 3;
      ''');
      final database = AppDatabase(NativeDatabase.opened(stored));
      addTearDown(database.close);

      check([
        ...await database.readLikedProductIds(),
      ]).deepEquals(['newer', 'older']);
      await database.putNote('', 'newer', 'Still here');
      check(await database.readNotes('')).deepEquals({'newer': 'Still here'});
      check(await database.readBoards('')).isEmpty;
      check(await database.readOpened('')).isEmpty;
      check(await database.readKeptFinds()).isEmpty;
    },
  );
}
