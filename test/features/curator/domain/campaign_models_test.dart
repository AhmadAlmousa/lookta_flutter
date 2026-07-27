import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/curator/domain/campaign_models.dart';

void main() {
  group('CampaignStatus', () {
    test('an unrecognized server status is tolerated, not fatal', () {
      expect(CampaignStatus.fromWire('cancelled'), CampaignStatus.unknown);
      expect(CampaignStatus.fromWire(null), CampaignStatus.unknown);
    });
  });

  group('allowedNextCampaignStatuses', () {
    test('a draft can only be scheduled', () {
      expect(allowedNextCampaignStatuses(CampaignStatus.draft), [
        CampaignStatus.scheduled,
      ]);
    });

    test('a scheduled campaign can be cancelled back or ended early', () {
      expect(allowedNextCampaignStatuses(CampaignStatus.scheduled), [
        CampaignStatus.draft,
        CampaignStatus.archived,
      ]);
    });

    test('a published campaign can only be ended early', () {
      expect(allowedNextCampaignStatuses(CampaignStatus.published), [
        CampaignStatus.archived,
      ]);
    });

    test(
      'publishing is never offered directly: only the schedule job does it',
      () {
        for (final status in CampaignStatus.values) {
          expect(
            allowedNextCampaignStatuses(status),
            isNot(contains(CampaignStatus.published)),
            reason: status.name,
          );
        }
      },
    );

    test('archived is terminal', () {
      expect(allowedNextCampaignStatuses(CampaignStatus.archived), isEmpty);
    });
  });

  group('CuratorCampaign', () {
    Map<String, Object?> row({
      Object? status = 'draft',
      Object? startsAt,
      Object? endsAt,
    }) => <String, Object?>{
      'id': 'c1',
      'slug': 'summer-sale-abc123',
      'default_title': 'Summer sale',
      'default_description': '',
      'status': status,
      'starts_at': startsAt,
      'ends_at': endsAt,
      'published_at': null,
      'archived_at': null,
      'updated_at': '2026-07-28T09:00:00Z',
    };

    test('a draft without both dates cannot be scheduled', () {
      expect(CuratorCampaign.fromRow(row()).canSchedule, isFalse);
      expect(
        CuratorCampaign.fromRow(
          row(startsAt: '2026-08-01T00:00:00Z'),
        ).canSchedule,
        isFalse,
      );
    });

    test('a draft with both dates can be scheduled', () {
      expect(
        CuratorCampaign.fromRow(
          row(startsAt: '2026-08-01T00:00:00Z', endsAt: '2026-08-08T00:00:00Z'),
        ).canSchedule,
        isTrue,
      );
    });

    test('a scheduled campaign is no longer directly editable', () {
      final campaign = CuratorCampaign.fromRow(row(status: 'scheduled'));
      expect(campaign.isEditable, isFalse);
      expect(campaign.canSchedule, isFalse);
    });
  });

  group('CuratorCampaignItem', () {
    test('reads the joined product title without a second lookup', () {
      final item = CuratorCampaignItem.fromRow(<String, Object?>{
        'product_id': 'p1',
        'sort_order': 2,
        'products': <String, Object?>{'title_ar': 'مصباح'},
      });

      expect(item.productId, 'p1');
      expect(item.sortOrder, 2);
      expect(item.productTitleAr, 'مصباح');
    });
  });

  group('campaignSlug', () {
    const validSlug = r'^[a-z0-9]+(?:-[a-z0-9]+)*$';

    test('builds a readable, valid slug from the title', () {
      final slug = campaignSlug('Summer Sale!');
      expect(RegExp(validSlug).hasMatch(slug), isTrue);
      expect(slug, startsWith('summer-sale-'));
    });

    test('two calls in immediate succession still produce distinct slugs', () {
      expect(campaignSlug('Same title'), isNot(campaignSlug('Same title')));
    });

    test('stays valid even for an empty or symbol-only title', () {
      for (final title in <String>['', '★★★', '   ']) {
        final slug = campaignSlug(title);
        expect(RegExp(validSlug).hasMatch(slug), isTrue, reason: title);
      }
    });
  });
}
