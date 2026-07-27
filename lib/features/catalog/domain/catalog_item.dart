import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/curator_rating.dart';
import '../../../core/domain/media_crop.dart';
import '../../../core/domain/money.dart';

part 'catalog_item.freezed.dart';
part 'catalog_item.g.dart';

/// An approved editorial product shown to shoppers.
@freezed
abstract class CatalogItem with _$CatalogItem {
  /// Creates an immutable catalog item.
  const factory CatalogItem({
    required String id,
    required String slug,
    required String titleAr,
    required String titleEn,
    required String noteAr,
    required String noteEn,
    required String categoryAr,
    required String categoryEn,
    required int? priceMinorUnits,
    required int? positiveFeedback,
    required int? thirtyDayOrders,
    @CuratorRatingJsonConverter() required CuratorRating? curatorRating,
    @Default('') String categoryId,
    String? imageUrl,
    String? imageStoragePath,
    @MediaCropJsonConverter() MediaCrop? imageCrop,
    @Default(0) double discoveryScore,
    @Default(<String>[]) List<String> tags,
    @Default('SAR') String currency,
  }) = _CatalogItem;

  /// Deserializes a catalog item from a validated JSON object.
  factory CatalogItem.fromJson(Map<String, Object?> json) =>
      _$CatalogItemFromJson(json);
}

/// Locale-aware presentation helpers that preserve source semantics.
extension CatalogItemPresentation on CatalogItem {
  /// Localized product title.
  String title(String languageCode) => languageCode == 'ar' ? titleAr : titleEn;

  /// Localized editor note.
  String note(String languageCode) => languageCode == 'ar' ? noteAr : noteEn;

  /// Localized category.
  String category(String languageCode) =>
      languageCode == 'ar' ? categoryAr : categoryEn;

  /// Product price as a typed money value.
  Money? get price => priceMinorUnits == null
      ? null
      : Money(minorUnits: priceMinorUnits!, currency: currency);
}
