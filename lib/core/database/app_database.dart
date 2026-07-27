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
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Creates a database with a caller-supplied executor, useful in tests.
  AppDatabase(super.executor);

  /// Opens Lookta's platform-appropriate persistent database.
  AppDatabase.defaults() : super(driftDatabase(name: 'lookta_local'));

  @override
  int get schemaVersion => 3;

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

  /// Watches locally liked product identifiers.
  Stream<Set<String>> watchLikedProductIds() {
    return select(
      guestLikes,
    ).watch().map((rows) => rows.map((row) => row.productId).toSet());
  }

  /// Reads locally liked identifiers during startup restoration.
  Future<Set<String>> readLikedProductIds() async {
    final rows = await select(guestLikes).get();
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

  /// Removes local guest likes after an account merge is confirmed.
  Future<void> clearLikedProductIds() => delete(guestLikes).go();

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
