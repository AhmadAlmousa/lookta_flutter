import '../../../core/transport/contract_validation.dart';

/// Public shopper surfaces a page view can be counted against.
///
/// The names match the allowlist inside `log_page_event_context` exactly,
/// because the value is passed straight to that function and an unrecognised
/// kind is refused by the server rather than stored.
///
/// Only surfaces a shopper reaches appear here. Curator-workspace and
/// administrator routes are deliberately absent: usage statistics describe the
/// shopper funnel, and an administrator walking their own console would
/// otherwise dominate the counts.
enum PageKind {
  /// The editorial home feed.
  home,

  /// The browse and explore surface.
  browse,

  /// The dedicated search page.
  search,

  /// The shopper's shortlist.
  likes,

  /// The shopper's own profile tab.
  profile,

  /// One product's detail page.
  product,

  /// One category's editorial page.
  category,

  /// One collection's editorial page.
  collection,

  /// One campaign's editorial page.
  campaign,

  /// One curator's public page.
  curator,

  /// The notification inbox.
  notifications,

  /// The saved-search list.
  savedSearches,

  /// The watchlist page.
  watchlists;

  /// Server allowlist value for this surface.
  String get wireName => switch (this) {
    PageKind.home => 'home',
    PageKind.browse => 'browse',
    PageKind.search => 'search',
    PageKind.likes => 'likes',
    PageKind.profile => 'profile',
    PageKind.product => 'product',
    PageKind.category => 'category',
    PageKind.collection => 'collection',
    PageKind.campaign => 'campaign',
    PageKind.curator => 'curator',
    PageKind.notifications => 'notifications',
    PageKind.savedSearches => 'saved_searches',
    PageKind.watchlists => 'watchlists',
  };

  static PageKind? _fromWire(String? value) => switch (value) {
    'home' => PageKind.home,
    'browse' => PageKind.browse,
    'search' => PageKind.search,
    'likes' => PageKind.likes,
    'profile' => PageKind.profile,
    'product' => PageKind.product,
    'category' => PageKind.category,
    'collection' => PageKind.collection,
    'campaign' => PageKind.campaign,
    'curator' => PageKind.curator,
    'notifications' => PageKind.notifications,
    'saved_searches' => PageKind.savedSearches,
    'watchlists' => PageKind.watchlists,
    _ => null,
  };
}

/// One counted visit to a public shopper surface.
///
/// A page view carries a kind and, where the route has one, the identifier of
/// the record it opened. It never carries a search term, a query string, or
/// anything else the shopper typed.
class PageEvent {
  /// Creates a page-view record.
  const PageEvent({
    required this.idempotencyKey,
    required this.kind,
    this.entityId,
    this.anonymousSessionId,
  });

  /// Restores a queued page view from its stored JSON.
  factory PageEvent.fromJson(Object? value) {
    final json = ContractValidation.object(value, 'page event');
    ContractValidation.rejectUnknownFields(json, _fieldNames, 'page event');
    final kind = PageKind._fromWire(
      ContractValidation.nullableString(json, 'p_page_kind'),
    );
    if (kind == null) {
      throw const FormatException('Unknown page kind.');
    }
    return PageEvent(
      idempotencyKey: ContractValidation.requiredUuid(
        json,
        'p_idempotency_key',
      ),
      kind: kind,
      entityId: _nullableUuid(json, 'p_entity_id'),
      anonymousSessionId: _nullableUuid(json, 'p_anonymous_session_id'),
    );
  }

  static const _fieldNames = {
    'p_idempotency_key',
    'p_page_kind',
    'p_entity_id',
    'p_anonymous_session_id',
  };

  static String? _nullableUuid(Map<String, Object?> json, String fieldName) {
    final value = ContractValidation.nullableString(json, fieldName);
    if (value == null) {
      return null;
    }
    if (!ContractValidation.isUuid(value)) {
      throw FormatException('Expected "$fieldName" to be a UUID.');
    }
    return value;
  }

  /// Key that makes replaying this visit safe.
  final String idempotencyKey;

  /// Surface the shopper opened.
  final PageKind kind;

  /// Record the surface opened, when the route carries an identifier.
  ///
  /// Null for the routes addressed by slug, and for the surfaces that have no
  /// record of their own.
  final String? entityId;

  /// Anonymous session, when the shopper is signed out.
  final String? anonymousSessionId;

  /// Serializes to the `log_page_event_context` parameter names.
  Map<String, Object?> toJson() => <String, Object?>{
    'p_idempotency_key': idempotencyKey,
    'p_page_kind': kind.wireName,
    'p_entity_id': entityId,
    'p_anonymous_session_id': anonymousSessionId,
  };
}

/// A resolved page view: the surface a route location describes.
class PageVisit {
  /// Creates a resolved visit.
  const PageVisit(this.kind, [this.entityId]);

  /// Surface the location describes.
  final PageKind kind;

  /// Identifier the location carries, when it carries one.
  final String? entityId;

  /// Key that makes one visit per surface and record per app session.
  String get sessionKey => '${kind.wireName}:${entityId ?? ''}';
}

/// Names the public shopper surface a router [location] path describes.
///
/// Returns null for everything that is not part of the shopper funnel: the
/// curator workspace under `/curator`, the administrator console under
/// `/admin`, the authentication routes, account settings, and any unmatched
/// path. Only the path is read — a query string can hold a search term, and
/// nothing a shopper typed is ever recorded.
PageVisit? resolvePageVisit(String location) {
  final path = location.split('?').first;
  final segments = path.split('/').where((part) => part.isNotEmpty).toList();
  if (segments.isEmpty) {
    return path.isEmpty ? null : const PageVisit(PageKind.home);
  }
  if (segments.length == 1) {
    return switch (segments.first) {
      'browse' => const PageVisit(PageKind.browse),
      'search' => const PageVisit(PageKind.search),
      'likes' => const PageVisit(PageKind.likes),
      'profile' => const PageVisit(PageKind.profile),
      'notifications' => const PageVisit(PageKind.notifications),
      'saved-searches' => const PageVisit(PageKind.savedSearches),
      'watchlists' => const PageVisit(PageKind.watchlists),
      _ => null,
    };
  }
  if (segments.length != 2) {
    return null;
  }
  // These routes are addressed by slug rather than by identifier, so the
  // server records the kind alone. Sending the slug in a uuid column would be
  // rejected outright, and inventing an identifier would be worse.
  final kind = switch (segments.first) {
    'product' => PageKind.product,
    'category' => PageKind.category,
    'collection' => PageKind.collection,
    'campaign' => PageKind.campaign,
    'creator' => PageKind.curator,
    _ => null,
  };
  if (kind == null) {
    return null;
  }
  // The curator page is the one public route addressed by identifier.
  final identifier = segments.last;
  return kind == PageKind.curator && ContractValidation.isUuid(identifier)
      ? PageVisit(kind, identifier)
      : PageVisit(kind);
}
