import '../../../core/domain/curator_rating.dart';
import '../domain/catalog_item.dart';
import 'catalog_repository.dart';

/// Deterministic catalog used until a Supabase environment is configured.
class DemoCatalogRepository implements CatalogRepository {
  /// Immutable fixtures shared by the complete demo discovery repository.
  static final fixtureProducts = <CatalogItem>[
    CatalogItem(
      id: '10000000-0000-4000-8000-000000000001',
      slug: 'mushroom-table-lamp',
      titleAr: 'مصباح الفطر الهادئ',
      titleEn: 'The quiet mushroom lamp',
      noteAr: 'ضوء دافئ وحجم مناسب لطاولة جانبية بلا ازدحام بصري.',
      noteEn: 'Warm light and a compact silhouette for an uncluttered corner.',
      categoryAr: 'إضاءة',
      categoryEn: 'Lighting',
      priceMinorUnits: 18900,
      positiveFeedback: 96,
      thirtyDayOrders: 428,
      curatorRating: CuratorRating(4.5),
      categoryId: 'demo-lighting',
      discoveryScore: 95,
      tags: const <String>['quiet', 'warm-light'],
    ),
    CatalogItem(
      id: '10000000-0000-4000-8000-000000000002',
      slug: 'sand-studio-headphones',
      titleAr: 'سماعات بلون الرمل',
      titleEn: 'Sand studio headphones',
      noteAr: 'راحة طويلة وتصميم هادئ لا يبدو كقطعة ألعاب.',
      noteEn: 'Long-wear comfort without the usual gaming-tech visual noise.',
      categoryAr: 'صوت',
      categoryEn: 'Audio',
      priceMinorUnits: 24750,
      positiveFeedback: 94,
      thirtyDayOrders: 731,
      curatorRating: CuratorRating(4.3),
      categoryId: 'demo-audio',
      discoveryScore: 92,
      tags: const <String>['quiet', 'work'],
    ),
    CatalogItem(
      id: '10000000-0000-4000-8000-000000000003',
      slug: 'amber-room-scent',
      titleAr: 'عطر الغرفة الكهرماني',
      titleEn: 'Amber room scent',
      noteAr: 'زجاجة جميلة ورائحة خشبية خفيفة للمساء.',
      noteEn: 'A handsome bottle with a restrained woody evening note.',
      categoryAr: 'عناية منزلية',
      categoryEn: 'Home ritual',
      priceMinorUnits: 8200,
      positiveFeedback: 98,
      thirtyDayOrders: 215,
      curatorRating: CuratorRating(4.7),
      categoryId: 'demo-home-ritual',
      discoveryScore: 90,
      tags: const <String>['evening', 'quiet'],
    ),
    CatalogItem(
      id: '10000000-0000-4000-8000-000000000004',
      slug: 'coral-woven-pouch',
      titleAr: 'حقيبة مرجانية منسوجة',
      titleEn: 'Coral woven pouch',
      noteAr: 'لون واضح بحجم عملي للأغراض اليومية الصغيرة.',
      noteEn: 'A confident color in a useful size for everyday small things.',
      categoryAr: 'إكسسوارات',
      categoryEn: 'Accessories',
      priceMinorUnits: 6350,
      positiveFeedback: 95,
      thirtyDayOrders: 509,
      curatorRating: CuratorRating(4.4),
      categoryId: 'demo-accessories',
      discoveryScore: 88,
      tags: const <String>['color', 'travel'],
    ),
  ];

  @override
  Future<List<CatalogItem>> fetchApprovedProducts() async =>
      List.unmodifiable(fixtureProducts);
}
