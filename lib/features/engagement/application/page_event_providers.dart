import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_config.dart';
import '../../../core/database/app_database.dart';
import '../../../core/foundation/idempotency_key.dart';
import '../../auth/application/auth_controller.dart';
import '../../catalog/application/product_detail_providers.dart';
import '../data/page_event_repository.dart';
import '../domain/page_event.dart';

/// Provides page-view recording backed by the local delivery queue.
final pageEventRepositoryProvider = Provider<PageEventRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  if (!ref.watch(appConfigProvider).hasSupabase) {
    return PageEventRepository(database);
  }
  try {
    return PageEventRepository.supabase(database, Supabase.instance.client);
  } on StateError {
    return PageEventRepository(database);
  }
});

/// Surfaces already counted as visited during this app session.
final _visitedPagesProvider = Provider<Set<String>>((ref) => <String>{});

/// Records one page view per shopper surface visited.
final pageEventRecorderProvider = Provider<PageEventRecorder>((ref) {
  return PageEventRecorder(
    repository: ref.watch(pageEventRepositoryProvider),
    isSignedIn: ref.watch(authControllerProvider).asData?.value != null,
    readAnonymousSession: () => ref.read(anonymousSessionProvider.future),
    visitedPages: ref.watch(_visitedPagesProvider),
  );
});

/// Counts visits to public shopper surfaces, and to nothing else.
///
/// A location that names a curator-workspace or administrator route records
/// nothing at all: usage statistics describe the shopper funnel, and an
/// operator walking their own console would otherwise dominate the counts.
/// The same silence covers the authentication routes and any unmatched path.
class PageEventRecorder {
  /// Creates a recorder bound to the active shopper context.
  PageEventRecorder({
    required this.repository,
    required this.isSignedIn,
    required this.readAnonymousSession,
    required this.visitedPages,
  });

  /// Delivery boundary for recorded visits.
  final PageEventRepository repository;

  /// Resolves the persisted anonymous identity for signed-out shoppers.
  final Future<String> Function() readAnonymousSession;

  /// Surfaces already counted during this app session.
  final Set<String> visitedPages;

  /// Whether an account session is active.
  final bool isSignedIn;

  /// Records the visit a router [location] describes, if it describes one.
  ///
  /// A surface re-entered with the same record during one app session is the
  /// same visit, so a rebuild, a locale change, and a theme change all resolve
  /// to a location already counted and send nothing.
  Future<void> recordLocation(String location) async {
    final visit = resolvePageVisit(location);
    if (visit == null || !visitedPages.add(visit.sessionKey)) {
      return;
    }
    await repository.record(
      PageEvent(
        idempotencyKey: IdempotencyKey.create(),
        kind: visit.kind,
        entityId: visit.entityId,
        anonymousSessionId: isSignedIn ? null : await readAnonymousSession(),
      ),
    );
  }
}
