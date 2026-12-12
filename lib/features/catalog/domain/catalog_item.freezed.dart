// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CatalogItem {

 String get id; String get slug; String get titleAr; String get titleEn; String get noteAr; String get noteEn; String get categoryAr; String get categoryEn; int? get priceMinorUnits; int? get positiveFeedback; int? get thirtyDayOrders;@CuratorRatingJsonConverter() CuratorRating? get curatorRating; String get categoryId; String? get imageUrl; String? get imageStoragePath;@MediaCropJsonConverter() MediaCrop? get imageCrop; double get discoveryScore; List<String> get tags; String get currency;
/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogItemCopyWith<CatalogItem> get copyWith => _$CatalogItemCopyWithImpl<CatalogItem>(this as CatalogItem, _$identity);

  /// Serializes this CatalogItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CatalogItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.titleAr, _this.titleAr) || other.titleAr == _this.titleAr)&&(identical(other.titleEn, _this.titleEn) || other.titleEn == _this.titleEn)&&(identical(other.noteAr, _this.noteAr) || other.noteAr == _this.noteAr)&&(identical(other.noteEn, _this.noteEn) || other.noteEn == _this.noteEn)&&(identical(other.categoryAr, _this.categoryAr) || other.categoryAr == _this.categoryAr)&&(identical(other.categoryEn, _this.categoryEn) || other.categoryEn == _this.categoryEn)&&(identical(other.priceMinorUnits, _this.priceMinorUnits) || other.priceMinorUnits == _this.priceMinorUnits)&&(identical(other.positiveFeedback, _this.positiveFeedback) || other.positiveFeedback == _this.positiveFeedback)&&(identical(other.thirtyDayOrders, _this.thirtyDayOrders) || other.thirtyDayOrders == _this.thirtyDayOrders)&&(identical(other.curatorRating, _this.curatorRating) || other.curatorRating == _this.curatorRating)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.imageStoragePath, _this.imageStoragePath) || other.imageStoragePath == _this.imageStoragePath)&&(identical(other.imageCrop, _this.imageCrop) || other.imageCrop == _this.imageCrop)&&(identical(other.discoveryScore, _this.discoveryScore) || other.discoveryScore == _this.discoveryScore)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CatalogItem;
  return Object.hashAll([runtimeType,_this.id,_this.slug,_this.titleAr,_this.titleEn,_this.noteAr,_this.noteEn,_this.categoryAr,_this.categoryEn,_this.priceMinorUnits,_this.positiveFeedback,_this.thirtyDayOrders,_this.curatorRating,_this.categoryId,_this.imageUrl,_this.imageStoragePath,_this.imageCrop,_this.discoveryScore,const DeepCollectionEquality().hash(_this.tags),_this.currency]);
}

@override
String toString() {
  final _this = this as CatalogItem;
  return 'CatalogItem(id: ${_this.id}, slug: ${_this.slug}, titleAr: ${_this.titleAr}, titleEn: ${_this.titleEn}, noteAr: ${_this.noteAr}, noteEn: ${_this.noteEn}, categoryAr: ${_this.categoryAr}, categoryEn: ${_this.categoryEn}, priceMinorUnits: ${_this.priceMinorUnits}, positiveFeedback: ${_this.positiveFeedback}, thirtyDayOrders: ${_this.thirtyDayOrders}, curatorRating: ${_this.curatorRating}, categoryId: ${_this.categoryId}, imageUrl: ${_this.imageUrl}, imageStoragePath: ${_this.imageStoragePath}, imageCrop: ${_this.imageCrop}, discoveryScore: ${_this.discoveryScore}, tags: ${_this.tags}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $CatalogItemCopyWith<$Res>  {
  factory $CatalogItemCopyWith(CatalogItem value, $Res Function(CatalogItem) _then) = _$CatalogItemCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String titleAr, String titleEn, String noteAr, String noteEn, String categoryAr, String categoryEn, int? priceMinorUnits, int? positiveFeedback, int? thirtyDayOrders,@CuratorRatingJsonConverter() CuratorRating? curatorRating, String categoryId, String? imageUrl, String? imageStoragePath,@MediaCropJsonConverter() MediaCrop? imageCrop, double discoveryScore, List<String> tags, String currency
});




}
/// @nodoc
class _$CatalogItemCopyWithImpl<$Res>
    implements $CatalogItemCopyWith<$Res> {
  _$CatalogItemCopyWithImpl(this._self, this._then);

  final CatalogItem _self;
  final $Res Function(CatalogItem) _then;

/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? titleAr = null,Object? titleEn = null,Object? noteAr = null,Object? noteEn = null,Object? categoryAr = null,Object? categoryEn = null,Object? priceMinorUnits = freezed,Object? positiveFeedback = freezed,Object? thirtyDayOrders = freezed,Object? curatorRating = freezed,Object? categoryId = null,Object? imageUrl = freezed,Object? imageStoragePath = freezed,Object? imageCrop = freezed,Object? discoveryScore = null,Object? tags = null,Object? currency = null,}) {
  return _then(CatalogItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,titleAr: null == titleAr ? _self.titleAr : titleAr // ignore: cast_nullable_to_non_nullable
as String,titleEn: null == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String,noteAr: null == noteAr ? _self.noteAr : noteAr // ignore: cast_nullable_to_non_nullable
as String,noteEn: null == noteEn ? _self.noteEn : noteEn // ignore: cast_nullable_to_non_nullable
as String,categoryAr: null == categoryAr ? _self.categoryAr : categoryAr // ignore: cast_nullable_to_non_nullable
as String,categoryEn: null == categoryEn ? _self.categoryEn : categoryEn // ignore: cast_nullable_to_non_nullable
as String,priceMinorUnits: freezed == priceMinorUnits ? _self.priceMinorUnits : priceMinorUnits // ignore: cast_nullable_to_non_nullable
as int?,positiveFeedback: freezed == positiveFeedback ? _self.positiveFeedback : positiveFeedback // ignore: cast_nullable_to_non_nullable
as int?,thirtyDayOrders: freezed == thirtyDayOrders ? _self.thirtyDayOrders : thirtyDayOrders // ignore: cast_nullable_to_non_nullable
as int?,curatorRating: freezed == curatorRating ? _self.curatorRating : curatorRating // ignore: cast_nullable_to_non_nullable
as CuratorRating?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,imageStoragePath: freezed == imageStoragePath ? _self.imageStoragePath : imageStoragePath // ignore: cast_nullable_to_non_nullable
as String?,imageCrop: freezed == imageCrop ? _self.imageCrop : imageCrop // ignore: cast_nullable_to_non_nullable
as MediaCrop?,discoveryScore: null == discoveryScore ? _self.discoveryScore : discoveryScore // ignore: cast_nullable_to_non_nullable
as double,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogItem].
extension CatalogItemPatterns on CatalogItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogItem value)  $default,){
final _that = this;
switch (_that) {
case _CatalogItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogItem value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String titleAr,  String titleEn,  String noteAr,  String noteEn,  String categoryAr,  String categoryEn,  int? priceMinorUnits,  int? positiveFeedback,  int? thirtyDayOrders, @CuratorRatingJsonConverter()  CuratorRating? curatorRating,  String categoryId,  String? imageUrl,  String? imageStoragePath, @MediaCropJsonConverter()  MediaCrop? imageCrop,  double discoveryScore,  List<String> tags,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
return $default(_that.id,_that.slug,_that.titleAr,_that.titleEn,_that.noteAr,_that.noteEn,_that.categoryAr,_that.categoryEn,_that.priceMinorUnits,_that.positiveFeedback,_that.thirtyDayOrders,_that.curatorRating,_that.categoryId,_that.imageUrl,_that.imageStoragePath,_that.imageCrop,_that.discoveryScore,_that.tags,_that.currency);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String titleAr,  String titleEn,  String noteAr,  String noteEn,  String categoryAr,  String categoryEn,  int? priceMinorUnits,  int? positiveFeedback,  int? thirtyDayOrders, @CuratorRatingJsonConverter()  CuratorRating? curatorRating,  String categoryId,  String? imageUrl,  String? imageStoragePath, @MediaCropJsonConverter()  MediaCrop? imageCrop,  double discoveryScore,  List<String> tags,  String currency)  $default,) {final _that = this;
switch (_that) {
case _CatalogItem():
return $default(_that.id,_that.slug,_that.titleAr,_that.titleEn,_that.noteAr,_that.noteEn,_that.categoryAr,_that.categoryEn,_that.priceMinorUnits,_that.positiveFeedback,_that.thirtyDayOrders,_that.curatorRating,_that.categoryId,_that.imageUrl,_that.imageStoragePath,_that.imageCrop,_that.discoveryScore,_that.tags,_that.currency);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String titleAr,  String titleEn,  String noteAr,  String noteEn,  String categoryAr,  String categoryEn,  int? priceMinorUnits,  int? positiveFeedback,  int? thirtyDayOrders, @CuratorRatingJsonConverter()  CuratorRating? curatorRating,  String categoryId,  String? imageUrl,  String? imageStoragePath, @MediaCropJsonConverter()  MediaCrop? imageCrop,  double discoveryScore,  List<String> tags,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
return $default(_that.id,_that.slug,_that.titleAr,_that.titleEn,_that.noteAr,_that.noteEn,_that.categoryAr,_that.categoryEn,_that.priceMinorUnits,_that.positiveFeedback,_that.thirtyDayOrders,_that.curatorRating,_that.categoryId,_that.imageUrl,_that.imageStoragePath,_that.imageCrop,_that.discoveryScore,_that.tags,_that.currency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogItem implements CatalogItem {
  const _CatalogItem({required this.id, required this.slug, required this.titleAr, required this.titleEn, required this.noteAr, required this.noteEn, required this.categoryAr, required this.categoryEn, required this.priceMinorUnits, required this.positiveFeedback, required this.thirtyDayOrders, @CuratorRatingJsonConverter() required this.curatorRating, this.categoryId = '', this.imageUrl, this.imageStoragePath, @MediaCropJsonConverter() this.imageCrop, this.discoveryScore = 0,  List<String> tags = const <String>[], this.currency = 'SAR'}): _tags = tags;
  factory _CatalogItem.fromJson(Map<String, dynamic> json) => _$CatalogItemFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String titleAr;
@override final  String titleEn;
@override final  String noteAr;
@override final  String noteEn;
@override final  String categoryAr;
@override final  String categoryEn;
@override final  int? priceMinorUnits;
@override final  int? positiveFeedback;
@override final  int? thirtyDayOrders;
@override@CuratorRatingJsonConverter() final  CuratorRating? curatorRating;
@override@JsonKey() final  String categoryId;
@override final  String? imageUrl;
@override final  String? imageStoragePath;
@override@MediaCropJsonConverter() final  MediaCrop? imageCrop;
@override@JsonKey() final  double discoveryScore;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  String currency;

/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogItemCopyWith<_CatalogItem> get copyWith => __$CatalogItemCopyWithImpl<_CatalogItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogItem&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.titleAr, titleAr) || other.titleAr == titleAr)&&(identical(other.titleEn, titleEn) || other.titleEn == titleEn)&&(identical(other.noteAr, noteAr) || other.noteAr == noteAr)&&(identical(other.noteEn, noteEn) || other.noteEn == noteEn)&&(identical(other.categoryAr, categoryAr) || other.categoryAr == categoryAr)&&(identical(other.categoryEn, categoryEn) || other.categoryEn == categoryEn)&&(identical(other.priceMinorUnits, priceMinorUnits) || other.priceMinorUnits == priceMinorUnits)&&(identical(other.positiveFeedback, positiveFeedback) || other.positiveFeedback == positiveFeedback)&&(identical(other.thirtyDayOrders, thirtyDayOrders) || other.thirtyDayOrders == thirtyDayOrders)&&(identical(other.curatorRating, curatorRating) || other.curatorRating == curatorRating)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.imageStoragePath, imageStoragePath) || other.imageStoragePath == imageStoragePath)&&(identical(other.imageCrop, imageCrop) || other.imageCrop == imageCrop)&&(identical(other.discoveryScore, discoveryScore) || other.discoveryScore == discoveryScore)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,slug,titleAr,titleEn,noteAr,noteEn,categoryAr,categoryEn,priceMinorUnits,positiveFeedback,thirtyDayOrders,curatorRating,categoryId,imageUrl,imageStoragePath,imageCrop,discoveryScore,const DeepCollectionEquality().hash(_tags),currency]);
}

@override
String toString() {
    return 'CatalogItem(id: $id, slug: $slug, titleAr: $titleAr, titleEn: $titleEn, noteAr: $noteAr, noteEn: $noteEn, categoryAr: $categoryAr, categoryEn: $categoryEn, priceMinorUnits: $priceMinorUnits, positiveFeedback: $positiveFeedback, thirtyDayOrders: $thirtyDayOrders, curatorRating: $curatorRating, categoryId: $categoryId, imageUrl: $imageUrl, imageStoragePath: $imageStoragePath, imageCrop: $imageCrop, discoveryScore: $discoveryScore, tags: $tags, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$CatalogItemCopyWith<$Res> implements $CatalogItemCopyWith<$Res> {
  factory _$CatalogItemCopyWith(_CatalogItem value, $Res Function(_CatalogItem) _then) = __$CatalogItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String titleAr, String titleEn, String noteAr, String noteEn, String categoryAr, String categoryEn, int? priceMinorUnits, int? positiveFeedback, int? thirtyDayOrders,@CuratorRatingJsonConverter() CuratorRating? curatorRating, String categoryId, String? imageUrl, String? imageStoragePath,@MediaCropJsonConverter() MediaCrop? imageCrop, double discoveryScore, List<String> tags, String currency
});




}
/// @nodoc
class __$CatalogItemCopyWithImpl<$Res>
    implements _$CatalogItemCopyWith<$Res> {
  __$CatalogItemCopyWithImpl(this._self, this._then);

  final _CatalogItem _self;
  final $Res Function(_CatalogItem) _then;

/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? titleAr = null,Object? titleEn = null,Object? noteAr = null,Object? noteEn = null,Object? categoryAr = null,Object? categoryEn = null,Object? priceMinorUnits = freezed,Object? positiveFeedback = freezed,Object? thirtyDayOrders = freezed,Object? curatorRating = freezed,Object? categoryId = null,Object? imageUrl = freezed,Object? imageStoragePath = freezed,Object? imageCrop = freezed,Object? discoveryScore = null,Object? tags = null,Object? currency = null,}) {
  return _then(_CatalogItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,titleAr: null == titleAr ? _self.titleAr : titleAr // ignore: cast_nullable_to_non_nullable
as String,titleEn: null == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String,noteAr: null == noteAr ? _self.noteAr : noteAr // ignore: cast_nullable_to_non_nullable
as String,noteEn: null == noteEn ? _self.noteEn : noteEn // ignore: cast_nullable_to_non_nullable
as String,categoryAr: null == categoryAr ? _self.categoryAr : categoryAr // ignore: cast_nullable_to_non_nullable
as String,categoryEn: null == categoryEn ? _self.categoryEn : categoryEn // ignore: cast_nullable_to_non_nullable
as String,priceMinorUnits: freezed == priceMinorUnits ? _self.priceMinorUnits : priceMinorUnits // ignore: cast_nullable_to_non_nullable
as int?,positiveFeedback: freezed == positiveFeedback ? _self.positiveFeedback : positiveFeedback // ignore: cast_nullable_to_non_nullable
as int?,thirtyDayOrders: freezed == thirtyDayOrders ? _self.thirtyDayOrders : thirtyDayOrders // ignore: cast_nullable_to_non_nullable
as int?,curatorRating: freezed == curatorRating ? _self.curatorRating : curatorRating // ignore: cast_nullable_to_non_nullable
as CuratorRating?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,imageStoragePath: freezed == imageStoragePath ? _self.imageStoragePath : imageStoragePath // ignore: cast_nullable_to_non_nullable
as String?,imageCrop: freezed == imageCrop ? _self.imageCrop : imageCrop // ignore: cast_nullable_to_non_nullable
as MediaCrop?,discoveryScore: null == discoveryScore ? _self.discoveryScore : discoveryScore // ignore: cast_nullable_to_non_nullable
as double,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
