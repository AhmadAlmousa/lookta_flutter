// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogItem _$CatalogItemFromJson(Map<String, dynamic> json) => _CatalogItem(
  id: json['id'] as String,
  slug: json['slug'] as String,
  titleAr: json['titleAr'] as String,
  titleEn: json['titleEn'] as String,
  noteAr: json['noteAr'] as String,
  noteEn: json['noteEn'] as String,
  categoryAr: json['categoryAr'] as String,
  categoryEn: json['categoryEn'] as String,
  priceMinorUnits: (json['priceMinorUnits'] as num?)?.toInt(),
  positiveFeedback: (json['positiveFeedback'] as num?)?.toInt(),
  thirtyDayOrders: (json['thirtyDayOrders'] as num?)?.toInt(),
  curatorRating: _$JsonConverterFromJson<double, CuratorRating>(
    (json['curatorRating'] as num?)?.toDouble(),
    const CuratorRatingJsonConverter().fromJson,
  ),
  categoryId: json['categoryId'] as String? ?? '',
  imageUrl: json['imageUrl'] as String?,
  imageStoragePath: json['imageStoragePath'] as String?,
  imageCrop: const MediaCropJsonConverter().fromJson(json['imageCrop']),
  discoveryScore: (json['discoveryScore'] as num?)?.toDouble() ?? 0,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  currency: json['currency'] as String? ?? 'SAR',
);

Map<String, dynamic> _$CatalogItemToJson(_CatalogItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'titleAr': instance.titleAr,
      'titleEn': instance.titleEn,
      'noteAr': instance.noteAr,
      'noteEn': instance.noteEn,
      'categoryAr': instance.categoryAr,
      'categoryEn': instance.categoryEn,
      'priceMinorUnits': instance.priceMinorUnits,
      'positiveFeedback': instance.positiveFeedback,
      'thirtyDayOrders': instance.thirtyDayOrders,
      'curatorRating': _$JsonConverterToJson<double, CuratorRating>(
        instance.curatorRating,
        const CuratorRatingJsonConverter().toJson,
      ),
      'categoryId': instance.categoryId,
      'imageUrl': instance.imageUrl,
      'imageStoragePath': instance.imageStoragePath,
      'imageCrop': const MediaCropJsonConverter().toJson(instance.imageCrop),
      'discoveryScore': instance.discoveryScore,
      'tags': instance.tags,
      'currency': instance.currency,
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
