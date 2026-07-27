import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:json_annotation/json_annotation.dart';

/// A framing applied to a product image when it is displayed.
///
/// Lookta never re-encodes or re-hosts a provider image. A curator's crop is
/// stored as these four fractions in `product_media.crop_metadata` and applied
/// at render time, so the original AliExpress URL stays the only source of the
/// pixels. Storing images is deliberately deferred until a feature genuinely
/// needs new pixels, such as background removal.
@immutable
class MediaCrop {
  /// Creates a crop from fractions of the displayed image.
  const MediaCrop({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  /// Reads a stored `crop_metadata` object.
  ///
  /// Returns `null` for an absent, malformed, or whole-image crop, so a caller
  /// only ever holds a crop that actually changes the framing.
  static MediaCrop? fromJson(Object? value) {
    if (value is! Map<String, Object?>) {
      return null;
    }
    final left = _fraction(value['x']);
    final top = _fraction(value['y']);
    final width = _fraction(value['width']);
    final height = _fraction(value['height']);
    if (left == null || top == null || width == null || height == null) {
      return null;
    }
    // A rectangle reaching past the image would render as a stretched edge, so
    // an out-of-bounds record is treated as no crop rather than trusted.
    if (width <= 0 || height <= 0 || left + width > 1 || top + height > 1) {
      return null;
    }
    final crop = MediaCrop(left: left, top: top, width: width, height: height);
    return crop.isFull ? null : crop;
  }

  /// Converts a crop rectangle expressed in source pixels.
  ///
  /// Fractions rather than pixels are stored so the same record frames the
  /// image at any display size, and stays right if the provider ever serves a
  /// different resolution for the same URL.
  static MediaCrop? fromRect(Rect rect, Size imageSize) {
    if (imageSize.width <= 0 || imageSize.height <= 0) {
      return null;
    }
    return MediaCrop.fromJson(<String, Object?>{
      'x': (rect.left / imageSize.width).clamp(0.0, 1.0),
      'y': (rect.top / imageSize.height).clamp(0.0, 1.0),
      'width': (rect.width / imageSize.width).clamp(0.0, 1.0),
      'height': (rect.height / imageSize.height).clamp(0.0, 1.0),
    });
  }

  /// This crop as a rectangle in the pixels of an image of [imageSize].
  Rect toRect(Size imageSize) => Rect.fromLTWH(
    left * imageSize.width,
    top * imageSize.height,
    width * imageSize.width,
    height * imageSize.height,
  );

  /// Distance from the left edge, as a fraction of the image width.
  final double left;

  /// Distance from the top edge, as a fraction of the image height.
  final double top;

  /// Visible width, as a fraction of the image width.
  final double width;

  /// Visible height, as a fraction of the image height.
  final double height;

  /// Whether this crop shows the whole image.
  bool get isFull => width >= 1 && height >= 1;

  /// Where the oversized image sits inside its clipping window.
  ///
  /// An [OverflowBox] positions a larger child by alignment, so the visible
  /// slack `1 - width` is what the offset is measured against. A full-width
  /// crop has no slack and is centred.
  Alignment get alignment => Alignment(
    width >= 1 ? 0 : (left / (1 - width)) * 2 - 1,
    height >= 1 ? 0 : (top / (1 - height)) * 2 - 1,
  );

  /// The stored form, as `save_product_draft` expects it.
  Map<String, double> toJson() => <String, double>{
    'x': left,
    'y': top,
    'width': width,
    'height': height,
  };

  @override
  bool operator ==(Object other) =>
      other is MediaCrop &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'MediaCrop($left, $top, $width, $height)';
}

double? _fraction(Object? value) {
  final number = switch (value) {
    final num parsed => parsed.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };
  if (number == null || number.isNaN || number < 0 || number > 1) {
    return null;
  }
  return number;
}

/// Serializes a [MediaCrop] inside a generated model.
///
/// An absent or malformed record decodes to `null`, so a model never carries a
/// framing that would render the image wrongly.
class MediaCropJsonConverter implements JsonConverter<MediaCrop?, Object?> {
  /// Creates the converter.
  const MediaCropJsonConverter();

  @override
  MediaCrop? fromJson(Object? json) => MediaCrop.fromJson(json);

  @override
  Object? toJson(MediaCrop? object) => object?.toJson();
}
