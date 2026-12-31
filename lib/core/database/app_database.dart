import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class GuestLikes extends Table {
  TextColumn get productId => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}

class RecentSearches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get query => text()();
  DateTimeColumn get searchedAt => dateTime()();
}

class CuratorDrafts extends Table {
  TextColumn get productId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}

class PendingEvents extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PendingMutations extends Table {
  TextColumn get id => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  TextColumn get rollbackPayload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedReadModels extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}

/// What a find looked like when the reader last met it.
///
/// Boards and notes outlive a listing, so its name and photograph are kept
/// here. Prices and marketplace figures never are: they go stale.
// ponytail: rows are never pruned. Each is under 1 KB; prune if that changes.
class KeptFinds extends Table {
  TextColumn get productId => text()();
  TextColumn get payload => text()();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}

/// The reader's own named sets of finds. An empty owner is a guest.
@DataClassName('BoardRow')
class Boards extends Table {
  TextColumn get id => text()();
  TextColumn get owner => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Which finds are on which board.
@DataClassName('BoardFindRow')
class BoardFinds extends Table {
  TextColumn get boardId => text()();
  TextColumn get productId => text()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {boardId, productId};
}

/// Private notes, one for each find. An empty owner is a guest.
@DataClassName('FindNoteRow')
class FindNotes extends Table {
  TextColumn get owner => text()();
  TextColumn get productId => text()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {owner, productId};
}

/// Finds the reader opened lately. An empty owner is a guest.
@DataClassName('OpenedFindRow')
class OpenedFinds extends Table {
  TextColumn get owner => text()();
  TextColumn get productId => text()();
  DateTimeColumn get openedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {owner, productId};
}

/// Structured local persistence for guest and recovery state.
@DriftDatabase(
  tables: [
    AppPreferences,
    GuestLikes,
    RecentSearches,
    CuratorDrafts,
    PendingEvents,
    PendingMutations,
    CachedReadModels,
    KeptFinds,
    Boards,
    BoardFinds,
    FindNotes,
    OpenedFinds,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Creates a database with a caller-supplied executor, useful in tests.
  AppDatabase(super.executor);

  /// Opens Lookta's platform-appropriate persistent database.
  AppDatabase.defaults() : super(driftDatabase(name: 'lookta_local'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(pendingEvents);
        await migrator.createTable(cachedReadModels);
      }
      if (from < 3) {
        await migrator.createTable(pendingMutations);
      }
      if (from < 4) {
        await migrator.createTable(keptFinds);
        await migrator.createTable(boards);
        await migrator.createTable(boardFinds);
        await migrator.createTable(findNotes);
        await migrator.createTable(openedFinds);
      }
    },
  );

  /// Returns a persisted value for [key], when one exists.
  Future<String?> readPreference(String key) async {
    final row = await (select(
      appPreferences,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Stores a safe, device-local preference.
  Future<void> writePreference(String key, String value) {
    return into(appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(key: key, value: value),
    );
  }

  /// Removes a safe local preference when it is no longer needed.
  Future<void> removePreference(String key) {
    return (delete(appPreferences)..where((row) => row.key.equals(key))).go();
  }

  /// Watches locally liked product identifiers, newest first.
  Stream<Set<String>> watchLikedProductIds() {
    return (select(guestLikes)
          ..orderBy([(row) => OrderingTerm.desc(row.savedAt)]))
        .watch()
        .map((rows) => rows.map((row) => row.productId).toSet());
  }

  /// Reads locally liked identifiers during startup restoration.
  Future<Set<String>> readLikedProductIds() async {
    final rows = await (select(
      guestLikes,
    )..orderBy([(row) => OrderingTerm.desc(row.savedAt)])).get();
    return rows.map((row) => row.productId).toSet();
  }

  /// Adds or removes a guest like idempotently.
  Future<void> setLiked(String productId, {required bool liked}) async {
    if (!liked) {
      await (delete(
        guestLikes,
      )..where((row) => row.productId.equals(productId))).go();
      return;
    }

    await into(guestLikes).insertOnConflictUpdate(
      GuestLikesCompanion.insert(
        productId: productId,
        savedAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Removes the guest likes an account has confirmed it now holds.
  ///
  /// Only those: a like added while the merge was running has not been sent.
  Future<void> removeLikedProductIds(Iterable<String> productIds) =>
      (delete(guestLikes)..where((row) => row.productId.isIn(productIds))).go();

  /// Keeps what a find looks like, so a board can still show it later.
  Future<void> keepFind(String productId, String payload) =>
      into(keptFinds).insertOnConflictUpdate(
        KeptFindsCompanion.insert(productId: productId, payload: payload),
      );

  /// Reads every kept find by product identifier.
  Future<Map<String, String>> readKeptFinds() async => {
    for (final row in await select(keptFinds).get()) row.productId: row.payload,
  };

  /// Reads one reader's boards, newest first.
  Future<List<BoardRow>> readBoards(String owner) =>
      (select(boards)
            ..where((row) => row.owner.equals(owner))
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .get();

  /// Reads the finds on [boardIds], newest first.
  Future<List<BoardFindRow>> readBoardFinds(Iterable<String> boardIds) =>
      (select(boardFinds)
            ..where((row) => row.boardId.isIn(boardIds))
            ..orderBy([(row) => OrderingTerm.desc(row.addedAt)]))
          .get();

  /// Creates or renames a board.
  Future<void> putBoard(BoardRow board) =>
      into(boards).insertOnConflictUpdate(board);

  /// Removes a board. The finds on it stay saved.
  Future<void> deleteBoard(String id) => transaction(() async {
    await (delete(boardFinds)..where((row) => row.boardId.equals(id))).go();
    await (delete(boards)..where((row) => row.id.equals(id))).go();
  });

  /// Puts a find on a board.
  Future<void> putOnBoard(BoardFindRow row) =>
      into(boardFinds).insertOnConflictUpdate(row);

  /// Takes a find off a board.
  Future<void> takeOffBoard(String boardId, String productId) =>
      (delete(boardFinds)..where(
            (row) =>
                row.boardId.equals(boardId) & row.productId.equals(productId),
          ))
          .go();

  /// Reads one reader's notes by product identifier.
  Future<Map<String, String>> readNotes(String owner) async => {
    for (final row in await (select(
      findNotes,
    )..where((row) => row.owner.equals(owner))).get())
      row.productId: row.body,
  };

  /// Writes a note, or removes it when [body] is empty.
  Future<void> putNote(String owner, String productId, String body) =>
      body.isEmpty
      ? (delete(findNotes)..where(
              (row) =>
                  row.owner.equals(owner) & row.productId.equals(productId),
            ))
            .go()
      : into(findNotes).insertOnConflictUpdate(
          FindNoteRow(owner: owner, productId: productId, body: body),
        );

  /// How many recently opened finds are remembered.
  static const openedLimit = 12;

  /// Reads the finds one reader opened, newest first.
  Future<List<String>> readOpened(String owner) async => [
    for (final row
        in await (select(openedFinds)
              ..where((row) => row.owner.equals(owner))
              ..orderBy([(row) => OrderingTerm.desc(row.openedAt)]))
            .get())
      row.productId,
  ];

  /// Notes that a find was opened, and forgets the oldest over the limit.
  Future<void> recordOpened(String owner, String productId) =>
      transaction(() async {
        await into(openedFinds).insertOnConflictUpdate(
          OpenedFindRow(
            owner: owner,
            productId: productId,
            openedAt: DateTime.now().toUtc(),
          ),
        );
        final stale = (await readOpened(owner)).skip(openedLimit).toList();
        await (delete(openedFinds)..where(
              (row) => row.owner.equals(owner) & row.productId.isIn(stale),
            ))
            .go();
      });

  /// Forgets everything one reader opened.
  Future<void> clearOpened(String owner) =>
      (delete(openedFinds)..where((row) => row.owner.equals(owner))).go();

  /// Hands a guest's boards, notes and history to the account that signed in.
  ///
  /// From then on they belong to that account alone, so the next person to
  /// use the phone does not find them. Where both wrote a note on one find,
  /// the guest's is newer and is kept.
  Future<void> claimGuestScrapbook(String owner) => transaction(() async {
    await (update(boards)..where((row) => row.owner.equals(''))).write(
      BoardsCompanion(owner: Value(owner)),
    );
    for (final note in await (select(
      findNotes,
    )..where((row) => row.owner.equals(''))).get()) {
      await into(findNotes).insertOnConflictUpdate(note.copyWith(owner: owner));
    }
    await (delete(findNotes)..where((row) => row.owner.equals(''))).go();
    for (final opened in await (select(
      openedFinds,
    )..where((row) => row.owner.equals(''))).get()) {
      await into(
        openedFinds,
      ).insertOnConflictUpdate(opened.copyWith(owner: owner));
    }
    await clearOpened('');
  });

  /// Saves [query] at most once and retains the eight newest searches.
  Future<void> saveRecentSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return;
    }

    await transaction(() async {
      await (delete(
        recentSearches,
      )..where((row) => row.query.equals(normalized))).go();
      await into(recentSearches).insert(
        RecentSearchesCompanion.insert(
          query: normalized,
          searchedAt: DateTime.now().toUtc(),
        ),
      );
      final searches =
          await (select(recentSearches)..orderBy([
                (row) => OrderingTerm.desc(row.searchedAt),
                (row) => OrderingTerm.desc(row.id),
              ]))
              .get();
      final stale = searches.skip(8).toList(growable: false);
      if (stale.isNotEmpty) {
        await (delete(
          recentSearches,
        )..where((row) => row.id.isIn(stale.map((row) => row.id)))).go();
      }
    });
  }

  /// Reads recent searches from newest to oldest.
  Future<List<String>> readRecentSearches() async {
    final rows =
        await (select(recentSearches)..orderBy([
              (row) => OrderingTerm.desc(row.searchedAt),
              (row) => OrderingTerm.desc(row.id),
            ]))
            .get();
    return rows.map((row) => row.query).toList(growable: false);
  }

  /// Clears the device's recent-search history.
  Future<void> clearRecentSearches() => delete(recentSearches).go();

  /// Queues an idempotently identified interaction for later delivery.
  Future<void> queueEvent({
    required String id,
    required String type,
    required String payload,
  }) {
    return into(pendingEvents).insertOnConflictUpdate(
      PendingEventsCompanion.insert(
        id: id,
        type: type,
        payload: payload,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Returns queued events in delivery order, excluding entries older than a week.
  Future<List<PendingEvent>> readPendingEvents() async {
    await _removeExpiredData();
    return (select(
      pendingEvents,
    )..orderBy([(row) => OrderingTerm.asc(row.createdAt)])).get();
  }

  /// Increments the retry count for a queued event.
  Future<void> recordEventFailure(String id) {
    return (update(pendingEvents)..where((row) => row.id.equals(id))).write(
      PendingEventsCompanion.custom(
        attempts: pendingEvents.attempts + const Constant(1),
      ),
    );
  }

  /// Removes an event after a successful server acknowledgement.
  Future<void> removeEvent(String id) {
    return (delete(pendingEvents)..where((row) => row.id.equals(id))).go();
  }

  /// Queues an idempotently identified mutation with its local rollback data.
  Future<void> queueMutation({
    required String id,
    required String operation,
    required String payload,
    required String rollbackPayload,
  }) {
    return into(pendingMutations).insertOnConflictUpdate(
      PendingMutationsCompanion.insert(
        id: id,
        operation: operation,
        payload: payload,
        rollbackPayload: rollbackPayload,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Reads pending mutations in delivery order, excluding entries older than a week.
  Future<List<PendingMutation>> readPendingMutations() async {
    await _removeExpiredData();
    return (select(
      pendingMutations,
    )..orderBy([(row) => OrderingTerm.asc(row.createdAt)])).get();
  }

  /// Records a failed delivery attempt for a pending mutation.
  Future<void> recordMutationFailure(String id) {
    return (update(pendingMutations)..where((row) => row.id.equals(id))).write(
      PendingMutationsCompanion.custom(
        attempts: pendingMutations.attempts + const Constant(1),
      ),
    );
  }

  /// Removes a mutation once the server has confirmed it.
  Future<void> removeMutation(String id) {
    return (delete(pendingMutations)..where((row) => row.id.equals(id))).go();
  }

  /// Caches a serialised public read until its explicit [expiresAt] deadline.
  Future<void> cacheReadModel({
    required String key,
    required String payload,
    required DateTime expiresAt,
  }) {
    return into(cachedReadModels).insertOnConflictUpdate(
      CachedReadModelsCompanion.insert(
        cacheKey: key,
        payload: payload,
        cachedAt: DateTime.now().toUtc(),
        expiresAt: expiresAt.toUtc(),
      ),
    );
  }

  /// Returns a cache entry only while it remains fresh.
  Future<String?> readCachedModel(String key) async {
    await _removeExpiredData();
    final row = await (select(
      cachedReadModels,
    )..where((row) => row.cacheKey.equals(key))).getSingleOrNull();
    return row?.payload;
  }

  /// Drops every cached read whose key starts with [keyPrefix].
  ///
  /// Used when the server withdraws a product: nothing cached for it may keep
  /// serving public content the shopper can no longer reach.
  Future<void> removeCachedModels(String keyPrefix) {
    return (delete(
      cachedReadModels,
    )..where((row) => row.cacheKey.like('$keyPrefix%'))).go();
  }

  Future<void> _removeExpiredData() async {
    final now = DateTime.now().toUtc();
    await (delete(
      cachedReadModels,
    )..where((row) => row.expiresAt.isSmallerThanValue(now))).go();
    await (delete(pendingEvents)..where(
          (row) => row.createdAt.isSmallerThanValue(
            now.subtract(const Duration(days: 7)),
          ),
        ))
        .go();
    await (delete(pendingMutations)..where(
          (row) => row.createdAt.isSmallerThanValue(
            now.subtract(const Duration(days: 7)),
          ),
        ))
        .go();
  }
}

/// Provides the app-scoped local database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.defaults();
  ref.onDispose(database.close);
  return database;
});
