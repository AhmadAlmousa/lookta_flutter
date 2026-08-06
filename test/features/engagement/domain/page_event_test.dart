import 'dart:convert';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/engagement/domain/page_event.dart';

const _key = '30000000-0000-4000-8000-000000000001';
const _session = '20000000-0000-4000-8000-000000000002';
const _curator = '10000000-0000-4000-8000-000000000003';

void main() {
  group('PageEvent', () {
    test('a queued event survives the round trip through storage', () {
      const event = PageEvent(
        idempotencyKey: _key,
        kind: PageKind.savedSearches,
        entityId: _curator,
        anonymousSessionId: _session,
      );

      final restored = PageEvent.fromJson(jsonDecode(jsonEncode(event)));

      check(restored.idempotencyKey).equals(_key);
      check(restored.kind).equals(PageKind.savedSearches);
      check(restored.entityId).equals(_curator);
      check(restored.anonymousSessionId).equals(_session);
    });

    test('the payload names the server parameters exactly', () {
      const event = PageEvent(idempotencyKey: _key, kind: PageKind.home);

      check(event.toJson()).deepEquals(<String, Object?>{
        'p_idempotency_key': _key,
        'p_page_kind': 'home',
        'p_entity_id': null,
        'p_anonymous_session_id': null,
      });
    });

    test('every kind names an allowlisted surface', () {
      // The server refuses a kind it does not recognise, so a name that only
      // exists on this side would be a page view the client silently loses.
      const allowlist = {
        'home',
        'browse',
        'search',
        'likes',
        'profile',
        'product',
        'category',
        'collection',
        'campaign',
        'curator',
        'notifications',
        'saved_searches',
        'watchlists',
      };

      check(
        PageKind.values.map((kind) => kind.wireName).toSet(),
      ).deepEquals(allowlist);
    });

    test('an unknown kind is refused rather than restored', () {
      check(
        () => PageEvent.fromJson(<String, Object?>{
          'p_idempotency_key': _key,
          'p_page_kind': 'admin_console',
          'p_entity_id': null,
          'p_anonymous_session_id': null,
        }),
      ).throws<FormatException>();
    });

    test('a slug in the identifier is refused rather than restored', () {
      check(
        () => PageEvent.fromJson(<String, Object?>{
          'p_idempotency_key': _key,
          'p_page_kind': 'product',
          'p_entity_id': 'a-lovely-lamp',
          'p_anonymous_session_id': null,
        }),
      ).throws<FormatException>();
    });

    test('a payload carrying anything else is refused', () {
      // Nothing a shopper typed may reach this contract, so an extra property
      // is a defect rather than something to ignore.
      check(
        () => PageEvent.fromJson(<String, Object?>{
          'p_idempotency_key': _key,
          'p_page_kind': 'search',
          'p_entity_id': null,
          'p_anonymous_session_id': null,
          'p_query': 'winter coat',
        }),
      ).throws<FormatException>();
    });
  });

  group('resolvePageVisit', () {
    test('every public shopper surface resolves to its kind', () {
      final resolved = <String, PageKind?>{
        for (final location in <String>[
          '/',
          '/browse',
          '/search',
          '/likes',
          '/profile',
          '/product/a-lovely-lamp',
          '/category/lighting',
          '/collection/winter',
          '/campaign/eid',
          '/creator/$_curator',
          '/notifications',
          '/saved-searches',
          '/watchlists',
        ])
          location: resolvePageVisit(location)?.kind,
      };

      check(resolved).deepEquals(<String, PageKind?>{
        '/': PageKind.home,
        '/browse': PageKind.browse,
        '/search': PageKind.search,
        '/likes': PageKind.likes,
        '/profile': PageKind.profile,
        '/product/a-lovely-lamp': PageKind.product,
        '/category/lighting': PageKind.category,
        '/collection/winter': PageKind.collection,
        '/campaign/eid': PageKind.campaign,
        '/creator/$_curator': PageKind.curator,
        '/notifications': PageKind.notifications,
        '/saved-searches': PageKind.savedSearches,
        '/watchlists': PageKind.watchlists,
      });
    });

    test('the workspace and the console are not shopper surfaces', () {
      // Usage statistics describe the shopper funnel. An operator walking
      // their own console would otherwise dominate every count.
      for (final location in <String>[
        '/admin',
        '/admin/review',
        '/admin/analytics/$_curator',
        '/curator',
        '/curator/products',
        '/curator/edit/$_curator',
        '/login',
        '/register',
        '/account',
        '/nowhere',
      ]) {
        check(
          resolvePageVisit(location),
          because: '$location must not be counted',
        ).isNull();
      }
    });

    test('a slug route carries no identifier', () {
      // `entity_id` is a uuid column, so a slug would be rejected outright.
      check(resolvePageVisit('/product/a-lovely-lamp')!.entityId).isNull();
      check(resolvePageVisit('/category/lighting')!.entityId).isNull();
      check(resolvePageVisit('/collection/winter')!.entityId).isNull();
      check(resolvePageVisit('/campaign/eid')!.entityId).isNull();
    });

    test('the curator route carries its identifier', () {
      check(resolvePageVisit('/creator/$_curator')!.entityId).equals(_curator);
      check(resolvePageVisit('/creator/not-a-uuid')!.entityId).isNull();
    });

    test('a query string is never read', () {
      final visit = resolvePageVisit('/search?q=winter%20coat');

      check(visit!.kind).equals(PageKind.search);
      check(visit.entityId).isNull();
      check(visit.sessionKey).equals('search:');
    });
  });
}
