import 'package:json_annotation/json_annotation.dart';

/// A Lookta editorial evaluation on the inclusive zero-to-five scale.
final class CuratorRating {
  /// Creates a rating after validating its supported range.
  CuratorRating(double value) : value = _validate(value);

  /// The editorial rating value.
  final double value;

  static double _validate(double value) {
    if (value < 0 || value > 5) {
      throw RangeError.range(value, 0, 5, 'value');
    }
    final tenth = value * 10;
    if ((tenth - tenth.roundToDouble()).abs() > 0.000001) {
      throw ArgumentError.value(value, 'value', 'must use one decimal place');
    }
    return value;
  }

  @override
  bool operator ==(Object other) =>
      other is CuratorRating && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Serializes [CuratorRating] at JSON transport boundaries.
class CuratorRatingJsonConverter extends JsonConverter<CuratorRating, double> {
  /// Creates a JSON converter for a Curator rating.
  const CuratorRatingJsonConverter();

  @override
  CuratorRating fromJson(double json) => CuratorRating(json);

  @override
  double toJson(CuratorRating object) => object.value;
}
