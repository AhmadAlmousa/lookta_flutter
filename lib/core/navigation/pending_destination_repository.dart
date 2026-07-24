import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import 'internal_destination.dart';

/// Persists one safe internal destination across an interrupted app launch.
class PendingDestinationRepository {
  /// Creates a repository backed by device-local storage.
  const PendingDestinationRepository(this._database);

  static const _key = 'navigation.pending_destination';

  final AppDatabase _database;

  /// Returns the saved safe destination, if one exists.
  Future<String?> read() async =>
      validInternalDestination(await _database.readPreference(_key));

  /// Saves [destination] when it is an internal route and rejects all others.
  Future<void> save(String destination) async {
    final validDestination = validInternalDestination(destination);
    if (validDestination == null) {
      return;
    }
    await _database.writePreference(_key, validDestination);
  }

  /// Removes the stored destination after navigation succeeds.
  Future<void> clear() => _database.removePreference(_key);
}

/// Provides persisted navigation recovery state.
final pendingDestinationRepositoryProvider =
    Provider<PendingDestinationRepository>(
      (ref) => PendingDestinationRepository(ref.watch(appDatabaseProvider)),
    );
