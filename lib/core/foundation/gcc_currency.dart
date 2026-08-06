/// How each supported currency is written.
///
/// The catalogue used to print the ISO code beside every amount — `123.00 SAR`
/// even in Arabic — because there was no symbol logic anywhere: `LatinDigits`
/// passes `symbol: ''` on purpose and the copy appended the code. That is
/// correct and unambiguous, and it reads like a spreadsheet.
///
/// The Gulf symbols are recent enough that a device font may not carry them,
/// so the three with an official glyph travel with the app as single-glyph
/// fonts (see `assets/fonts/currency/ATTRIBUTION.md`). The rest are written
/// the way they are actually written: an Arabic abbreviation, a familiar sign,
/// or the ISO code for anything unrecognised.
///
/// **On decimal places.** Kuwait, Bahrain and Oman are three-decimal
/// currencies in ISO 4217, and this library deliberately does not act on that.
/// Every price column in the database is `numeric(14, 2)`, the currency
/// conversion in `catalog_search_locale` and its siblings does
/// `round(price_amount * rate, 2)`, and `Money` holds hundredths — so the
/// third digit does not exist anywhere in this pipeline, and the provider
/// quotes two places besides. Rendering `12.350` would not be more precise
/// than `12.35`; it would be a fabricated digit that is always zero. Widening
/// the display means widening the columns, the conversion and the minor-unit
/// convention first, and finding a source that has the digit to put there.
library;

/// One currency's written form.
class GccCurrencySymbol {
  /// Creates a symbol description.
  const GccCurrencySymbol({required this.text, this.fontFamily});

  /// Characters to render for this currency.
  ///
  /// For a glyph currency this is a single character the bundled [fontFamily]
  /// maps, and it is meaningless without that family — the Riyal's is a plain
  /// `#`, because the symbol had no permanent codepoint when its font was cut.
  /// Nothing outside this library produces one of these strings, and every
  /// caller receives the family alongside it.
  final String text;

  /// Bundled family that draws [text], or null where [text] is ordinary type.
  final String? fontFamily;

  /// Whether [text] needs [fontFamily] to mean anything.
  bool get needsFont => fontFamily != null;
}

/// Resolves how a currency is written.
abstract final class GccCurrency {
  /// Everything the app can display, keyed by ISO 4217 code.
  ///
  /// Qatar, Bahrain and Kuwait have no official symbol font and are written
  /// with an Arabic abbreviation. That is their written form, not a gap
  /// waiting for a font.
  static const _symbols = <String, GccCurrencySymbol>{
    'SAR': GccCurrencySymbol(text: '#', fontFamily: 'SaudiRiyalSymbol'),
    'AED': GccCurrencySymbol(text: '⃃', fontFamily: 'UaeDirhamSymbol'),
    'OMR': GccCurrencySymbol(text: '⃄', fontFamily: 'OmaniRialSymbol'),
    'QAR': GccCurrencySymbol(text: 'ر.ق'),
    'BHD': GccCurrencySymbol(text: 'د.ب'),
    'KWD': GccCurrencySymbol(text: 'د.ك'),
    'USD': GccCurrencySymbol(text: r'$'),
    'EUR': GccCurrencySymbol(text: '€'),
    'GBP': GccCurrencySymbol(text: '£'),
  };

  /// How [code] is written, or the code itself for anything unrecognised.
  ///
  /// An unknown code is a real possibility — a market read can quote whatever
  /// the server converted to — and printing the code is both correct and
  /// unambiguous, which a guessed symbol would not be.
  static GccCurrencySymbol symbolFor(String code) {
    final normalized = code.trim().toUpperCase();
    return _symbols[normalized] ?? GccCurrencySymbol(text: normalized);
  }
}
