import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/admin/domain/admin_models.dart';
import 'package:lookta/features/curator/domain/curator_models.dart';

Map<String, Object?> _productRow({
  String id = 'p1',
  String status = 'approved',
  String? owner = 'Nada',
}) => <String, Object?>{
  'id': id,
  'slug': 'lamp',
  'status': status,
  'title_ar': 'مصباح',
  'owner_id': 'curator-1',
  'curator_rating': '4.5',
  'admin_rating_override': null,
  'price_amount': '110.44',
  'price_currency': 'SAR',
  'is_discovery_pinned': false,
  'snapshot_has_drift': false,
  'submitted_at': '2026-07-28T09:00:00Z',
  'updated_at': '2026-07-28T10:00:00Z',
  if (owner != null) 'profiles': <String, Object?>{'display_name': owner},
  'categories': <String, Object?>{'default_name': 'Lighting'},
};

void main() {
  group('AdminOverview', () {
    test('reads status counts and tolerates an unknown server status', () {
      final overview = AdminOverview.fromJson(<String, Object?>{
        'product_status_counts': <String, Object?>{
          'draft': 1,
          'approved': 12,
          'quarantined': 3,
        },
        'active_role_counts': <String, Object?>{'administrator': 1},
        'oldest_pending_at': '2026-07-28T00:00:00Z',
        'disabled_account_count': 2,
        'category_count': 4,
        'tag_count': 0,
        'active_template_count': 0,
        'category_without_template_count': 4,
        'collection_count': 0,
        'active_homepage_section_count': 0,
        'unmapped_source_category_count': 0,
        'unacknowledged_alert_count': 0,
        'drifted_product_count': 0,
        'queued_broadcast_count': 0,
        'approved_without_hero_count': 0,
        'failed_job_count': 0,
      });

      check(overview.count(ProductWorkflowStatus.approved)).equals(12);
      check(overview.count(ProductWorkflowStatus.draft)).equals(1);
      // A status this build does not know is still counted rather than lost.
      check(overview.count(ProductWorkflowStatus.unknown)).equals(3);
      check(overview.totalProducts).equals(16);
      check(overview.oldestPendingAge).isNotNull();
    });

    test('an empty catalogue reads as zeroes, not as a parse failure', () {
      final overview = AdminOverview.fromJson(<String, Object?>{
        'product_status_counts': <String, Object?>{},
        'active_role_counts': <String, Object?>{},
        'oldest_pending_at': null,
      });

      check(overview.totalProducts).equals(0);
      check(overview.categoryCount).equals(0);
      check(overview.oldestPendingAge).isNull();
    });
  });

  group('AdminProduct', () {
    test('accepts numeric strings, which is what PostgREST returns', () {
      final product = AdminProduct.fromRow(_productRow());

      check(product.curatorRating).equals(4.5);
      check(product.priceAmount).equals(110.44);
      check(product.ownerName).equals('Nada');
      check(product.categoryName).equals('Lighting');
    });

    test('a missing joined profile leaves the name empty, not null', () {
      final product = AdminProduct.fromRow(_productRow(owner: null));

      check(product.ownerName).equals('');
    });

    test('an administrator override supersedes the curator rating', () {
      final row = _productRow()..['admin_rating_override'] = 3;
      final product = AdminProduct.fromRow(row);

      check(product.effectiveRating).equals(3);
    });
  });

  group('AdminProductDetail', () {
    test('names every piece of content the specification expects', () {
      final detail = AdminProductDetail.fromRow(<String, Object?>{
        ..._productRow(),
        'description_ar': '',
        'editorial_reason_ar': 'سبب',
        'pros': <Object?>['جيد'],
        'cons': <Object?>[],
        'use_cases': <Object?>[],
        'ali_product_id': '1005001',
        'source_url': 'https://www.aliexpress.com/item/1005001.html',
        'positive_feedback_percent': '96.4',
        'orders_30d': 240,
        'editor_revision': 3,
      });

      final missing = detail.missingContent(hasMedia: false);

      check(missing).contains('description');
      check(missing).contains('media');
      check(missing).contains('cons');
      check(missing).contains('use_cases');
      // Present content is never reported as missing.
      check(missing).not((it) => it.contains('pros'));
      check(missing).not((it) => it.contains('editorial_reason'));
      check(missing).not((it) => it.contains('positive_feedback'));
      check(detail.positiveFeedbackPercent).equals(96.4);
      check(detail.orders30d).equals(240);
    });
  });

  group('ReviewedSpec', () {
    test('renders every stored value type as readable text', () {
      String read(Object? value) => ReviewedSpec.fromRow(<String, Object?>{
        'canonical_value': value,
        'template_fields': <String, Object?>{
          'default_label': 'Material',
          'is_critical': true,
        },
      }).value;

      check(read('brass')).equals('brass');
      check(read(12)).equals('12');
      check(read(true)).equals('true');
      check(read(<Object?>['a', 'b'])).equals('a, b');
      check(read(null)).equals('');
    });
  });

  group('CuratorMetrics', () {
    test('groups by owner and excludes undecided work from the ratio', () {
      final metrics = CuratorMetrics.of([
        AdminProduct.fromRow(_productRow(id: '1')),
        AdminProduct.fromRow(_productRow(id: '2')),
        AdminProduct.fromRow(_productRow(id: '3', status: 'rejected')),
        AdminProduct.fromRow(_productRow(id: '4', status: 'draft')),
        AdminProduct.fromRow(_productRow(id: '5', status: 'pending')),
      ]);

      check(metrics).length.equals(1);
      final curator = metrics.single;
      check(curator.total).equals(5);
      // Two approved out of three decided; the draft and the pending row are
      // not held against the curator.
      check(curator.approvalRatio).equals(2 / 3);
    });

    test('a curator with nothing decided has no ratio rather than zero', () {
      final metrics = CuratorMetrics.of([
        AdminProduct.fromRow(_productRow(id: '1', status: 'draft')),
      ]);

      check(metrics.single.approvalRatio).isNull();
    });
  });

  group('AppUserRole', () {
    test('an unrecognized server role is shown but never assignable', () {
      check(AppUserRole.fromWire('auditor')).equals(AppUserRole.unknown);
      check(
        AppUserRole.assignable,
      ).not((it) => it.contains(AppUserRole.unknown));
    });
  });

  group('BulkOutcomeTotals', () {
    test('separates what the server accepted from what it refused', () {
      const outcomes = [
        BulkOutcome(productId: '1', title: 'a', succeeded: true),
        BulkOutcome(
          productId: '2',
          title: 'b',
          succeeded: false,
          reason: 'refused',
        ),
      ];

      check(outcomes.applied).equals(1);
      check(outcomes.refused).equals(1);
    });
  });

  group('server analytics parsing', () {
    test('curator metrics prefer the rate the server computed', () {
      // The client can only see decided work in the list it loaded; the
      // server sees every product the curator owns, so its rate wins.
      final metrics = CuratorMetrics.fromRow(<String, Object?>{
        'curator_id': 'c1',
        'curator_name': 'Nada',
        'is_active': true,
        'counts': <String, Object?>{'approved': 3, 'rejected': 1, 'draft': 2},
        'approval_rate': 0.75,
        'views': 40,
        'saves': 6,
        'clicks': 5,
        'followers': 12,
        'last_submitted_at': '2026-07-30T10:00:00Z',
      });

      check(metrics.approvalRatio).equals(0.75);
      check(metrics.count(ProductWorkflowStatus.approved)).equals(3);
      check(metrics.count(ProductWorkflowStatus.draft)).equals(2);
      check(metrics.clicks).equals(5);
      check(metrics.followers).equals(12);
      check(metrics.lastSubmittedAt).isNotNull();
    });

    test('a curator with no decided work has no rate, not a zero', () {
      final metrics = CuratorMetrics.fromRow(<String, Object?>{
        'curator_id': 'c2',
        'curator_name': 'New',
        'counts': <String, Object?>{'draft': 2},
        'approval_rate': null,
      });

      check(metrics.approvalRatio).isNull();
      check(metrics.views).equals(0);
    });

    test('engagement nets saves against unsaves and never goes negative', () {
      final stats = EngagementStats.fromJson(<String, Object?>{
        'window_days': 7,
        'product_event_counts': <String, Object?>{
          'view': 30,
          'save': 2,
          'unsave': 9,
          'outbound_buy_tap': 4,
        },
        'page_view_counts': <String, Object?>{'home': 11},
        'countries': <String, Object?>{'SA': 3, 'AE': 1},
        'placements': <String, Object?>{'home_trending': 4},
        'reach': 12,
        'signed_in_share': 0.25,
        'top_products': <Object?>[
          <String, Object?>{
            'product_id': 'p1',
            'title_ar': 'مصباح',
            'owner_name': 'Nada',
            'views': 30,
            'saves': 0,
            'clicks': 4,
          },
        ],
      });

      check(stats.windowDays).equals(7);
      check(stats.views).equals(30);
      // More unsaves than saves is a real shape; it is not a negative saving.
      check(stats.saves).equals(0);
      check(stats.clicks).equals(4);
      check(stats.clicksByCountry).deepEquals(<String, int>{'SA': 3, 'AE': 1});
      check(stats.topProducts).length.equals(1);
      check(stats.topProducts.first.ownerName).equals('Nada');
      check(stats.isEmpty).isFalse();
    });

    test('an unreadable response reads as an empty window, not a crash', () {
      final stats = EngagementStats.fromJson('unexpected');

      check(stats.isEmpty).isTrue();
      check(stats.reach).equals(0);
      check(stats.signedInShare).isNull();
    });
  });
}
