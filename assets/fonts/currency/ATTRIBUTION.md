# Currency symbol fonts

Three single-glyph fonts, each carrying one official currency symbol that
mainstream device fonts do not yet ship.

| File | Currency | Glyph codepoint the font maps |
|---|---|---|
| `SaudiRiyalSymbol.ttf` | SAR | `U+0023` (`#`) |
| `UaeDirhamSymbol.ttf` | AED | `U+20C3` |
| `OmaniRialSymbol.ttf` | OMR | `U+20C4` |

## Why these are bundled

The symbols are recent: the Saudi Central Bank published the Riyal symbol in
2025, and the Dirham, Rial and their neighbours are still working through
Unicode assignment. A device font that has not been updated renders them as a
missing glyph, so the font travels with the app rather than being assumed.

The Riyal font is the odd one: it maps its glyph onto `#` rather than a
codepoint, because the symbol had no permanent one when the font was cut. That
placeholder must **never** reach a `Text` without the font applied, or a reader
sees a literal hash. `GccCurrency` in `lib/core/foundation/gcc_currency.dart`
is the only thing that produces these characters, and it always pairs each with
its family — no call site chooses.

## Provenance

Obtained from the `gulf_currency` package on pub.dev (version 2.0.0, MIT),
which redistributes them. Only the font files were taken; none of that
package's Dart code is used, and it is not a dependency.

The fonts themselves originate with the issuing central banks, which published
them for free public use precisely so the symbols would be adopted. That
upstream licence text is **not** carried in the pub.dev package, so it is not
reproduced here. If a formal licence file is needed for release, obtain it from
the Saudi Central Bank (SAMA) and the Central Bank of the UAE directly.

## Currencies without a glyph

QAR, BHD and KWD have no official symbol font. `GccCurrency` renders their
conventional Arabic abbreviations instead, in the app's own type. That is not a
gap waiting to be filled — those currencies are written that way.
