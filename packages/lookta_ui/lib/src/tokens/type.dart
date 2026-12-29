import 'package:material_ui/material_ui.dart';

/// Lookta's type scale, set in Alexandria for Arabic and Latin alike.
///
/// Arabic takes more line height than Latin at the same size and is never
/// letter-spaced, because spacing breaks the joins.
@immutable
class LooktaType extends ThemeExtension<LooktaType> {
  /// Creates a scale from resolved styles.
  const LooktaType({
    required this.cover,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
  });

  /// Builds the scale for one script, coloured [ink].
  factory LooktaType.forLanguage(String languageCode, {required Color ink}) {
    final arabic = languageCode == 'ar';
    TextStyle style(
      double arSize,
      double arLine,
      double size,
      double line,
      int weight, [
      double tracking = 0,
    ]) {
      final fontSize = arabic ? arSize : size;
      return TextStyle(
        fontFamily: family,
        fontSize: fontSize,
        height: (arabic ? arLine : line) / fontSize,
        fontWeight: FontWeight(weight),
        letterSpacing: arabic ? 0 : tracking,
        leadingDistribution: TextLeadingDistribution.even,
        color: ink,
        decoration: TextDecoration.none,
      );
    }

    return LooktaType(
      cover: style(36, 52, 40, 46, 700, -0.8),
      headline: style(26, 38, 28, 34, 650, -0.4),
      title: style(19, 30, 19, 26, 600, -0.1),
      body: style(16, 28, 16, 25, 400),
      label: style(14, 22, 14, 20, 550),
      caption: style(13, 20, 13, 18, 450),
    );
  }

  /// The bundled family, addressed from outside this package.
  static const family = 'packages/lookta_ui/Alexandria';

  /// One per issue: the cover headline.
  final TextStyle cover;

  /// Story and page titles.
  final TextStyle headline;

  /// Find names and section heads.
  final TextStyle title;

  /// Reading text.
  final TextStyle body;

  /// Controls and short facts.
  final TextStyle label;

  /// Dates, sources and notes. The smallest text in the app.
  final TextStyle caption;

  @override
  LooktaType copyWith({TextStyle? cover}) => LooktaType(
    cover: cover ?? this.cover,
    headline: headline,
    title: title,
    body: body,
    label: label,
    caption: caption,
  );

  @override
  LooktaType lerp(covariant LooktaType? other, double t) {
    if (other == null) return this;
    TextStyle mix(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t) ?? b;
    return LooktaType(
      cover: mix(cover, other.cover),
      headline: mix(headline, other.headline),
      title: mix(title, other.title),
      body: mix(body, other.body),
      label: mix(label, other.label),
      caption: mix(caption, other.caption),
    );
  }
}

/// Adjustments that keep the scale's sizes intact.
extension LooktaTextStyle on TextStyle {
  /// Fixed-width digits, for prices and counts that line up or change.
  ///
  /// Alexandria's default digits are proportional, so this is explicit.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// The same style in another colour.
  TextStyle tint(Color color) => copyWith(color: color);
}
