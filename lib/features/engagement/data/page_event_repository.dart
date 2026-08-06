import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import '../../../core/foundation/app_logger.dart';
import '../domain/page_event.dart';

/// Delivers one page view, reporting whether the server accepted it.
typedef PageEventSender = Future<bool> Function(PageEvent event);

/// Records visits to public shopper surfaces without blocking the interface.
///
/// Delivery is best effort: a failed send is queued in Drift and retried the
/// next time a page view is recorded. Every event carries a caller-minted
/// idempotency key, so a replayed queue entry can never count the same visit
/// twice.
class PageEventRepository {
  /// Creates a recorder over the local queue and an optional [sender].
  ///
  /// Without a sender the recorder is inert, which is what the demo build
  /// wants: visits are not queued for a backend that does not exist.
  PageEventRepository(this._database, [this._sender]);

  /// Creates a recorder that delivers through the public page-event RPC.
  factory PageEventRepository.supabase(
    AppDatabase database,
    SupabaseClient client,
  ) {
    return PageEventRepository(database, (event) async {
      try {
        await client.rpc<void>(
          'log_page_event_context',
          params: event.toJson(),
        );
        return true;
      } on Object catch (error, stackTrace) {
        AppLogger.error(
          name: 'lookta.engagement.events',
          message: 'Page event delivery failed',
          error: error,
          stackTrace: stackTrace,
        );
        return false;
      }
    });
  }

  /// Queue namespace, kept distinct from the product-event queue so a flush
  /// never sends a page view to the product RPC.
  static const _queueType = 'page_event';

  /// Attempts after which a queued event stops being retried on each flush.
  static const maximumAttempts = 5;

  final AppDatabase _database;
  final PageEventSender? _sender;

  /// Sends [event], queueing it locally when delivery fails.
  Future<void> record(PageEvent event) async {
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

  PageEvent? _decode(String payload) {
    try {
      return PageEvent.fromJson(jsonDecode(payload));
    } on Object {
      return null;
    }
  }
}
