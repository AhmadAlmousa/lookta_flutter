import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import '../../../core/foundation/app_logger.dart';
import '../domain/product_event.dart';

/// Delivers one interaction, reporting whether the server accepted it.
typedef ProductEventSender = Future<bool> Function(ProductEvent event);

/// Records shopper interactions without ever blocking the interface.
///
/// Delivery is best effort: a failed send is queued in Drift and retried the
/// next time an event is recorded or the app starts. Every event carries a
/// caller-minted idempotency key, so a replayed queue entry can never create a
/// second server-side record of the same interaction.
class ProductEventRepository {
  /// Creates a recorder over the local queue and an optional [sender].
  ///
  /// Without a sender the recorder is inert, which is what the demo build
  /// wants: interactions are not queued for a backend that does not exist.
  ProductEventRepository(this._database, [this._sender]);

  /// Creates a recorder that delivers through the public event RPC.
  factory ProductEventRepository.supabase(
    AppDatabase database,
    SupabaseClient client,
  ) {
    return ProductEventRepository(database, (event) async {
      try {
        await client.rpc<void>(
          'log_product_event_context',
          params: event.toJson(),
        );
        return true;
      } on Object catch (error, stackTrace) {
        AppLogger.error(
          name: 'lookta.catalog.events',
          message: 'Product event delivery failed',
          error: error,
          stackTrace: stackTrace,
        );
        return false;
      }
    });
  }

  static const _queueType = 'product_event';

  /// Attempts after which a queued event stops being retried on each flush.
  static const maximumAttempts = 5;

  final AppDatabase _database;
  final ProductEventSender? _sender;

  /// Sends [event], queueing it locally when delivery fails.
  Future<void> record(ProductEvent event) async {
    final sender = _sender;
    if (sender == null) {
      return;
    }
    if (await sender(event)) {
      await flush();
      return;
    }
    await _database.queueEvent(
      id: event.idempotencyKey,
      type: _queueType,
      payload: jsonEncode(event.toJson()),
    );
  }

  /// Attempts delivery of everything still queued.
  Future<void> flush() async {
    final sender = _sender;
    if (sender == null) {
      return;
    }
    for (final queued in await _database.readPendingEvents()) {
      if (queued.type != _queueType) {
        continue;
      }
      if (queued.attempts >= maximumAttempts) {
        // The seven-day sweep in AppDatabase eventually clears these. Deleting
        // them here as well would hide a persistent delivery problem.
        continue;
      }

      final event = _decode(queued.payload);
      if (event == null) {
        await _database.removeEvent(queued.id);
        continue;
      }
      if (await sender(event)) {
        await _database.removeEvent(queued.id);
      } else {
        // One failure means the backend is unreachable, so the rest of the
        // queue is left for the next flush instead of failing item by item.
        await _database.recordEventFailure(queued.id);
        return;
      }
    }
  }

  ProductEvent? _decode(String payload) {
    try {
      return ProductEvent.fromJson(jsonDecode(payload));
    } on Object {
      return null;
    }
  }
}
