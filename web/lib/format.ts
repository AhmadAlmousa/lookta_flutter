/**
 * Formatters that always render Latin digits, whatever the locale.
 *
 * Lookta is Arabic-first, and Arabic has two numbering systems: Latin digits
 * (`1234`) and Arabic-Indic digits (`١٢٣٤`). The product decision is **Latin
 * digits everywhere**, so a price on this catalogue and the same price in the
 * app read identically.
 *
 * Both surfaces satisfy that today by accident, and they would break it in
 * opposite directions from the same input. `Intl` renders `ar` with Latin
 * digits but `ar-SA` with Arabic-Indic; Dart's `intl` renders `ar-SA` with
 * Latin digits but `ar_EG` with Arabic-Indic. A country subtag reaching a
 * formatter — from a market picker that learns to compose language with
 * shipping country, or from an `Accept-Language` header — is enough to split
 * the two catalogues, and neither side would fail a test.
 *
 * The `-u-nu-latn` extension pins the numbering system explicitly, so the rule
 * survives whatever locale arrives. `lib/core/foundation/latin_digits.dart` is
 * the other half.
 */

/** Pins [locale] to the Latin numbering system. */
export function latinDigitLocale(locale: string): string {
  return locale.includes('-u-') ? locale : `${locale}-u-nu-latn`
}

/** Formats `amount` as a currency, or `null` when there is nothing to show. */
export function formatPrice(
  locale: string,
  amount: number | null | undefined,
  currency: string | null | undefined,
  options: Intl.NumberFormatOptions = {},
): string | null {
  if (amount === null || amount === undefined || !currency) return null
  return new Intl.NumberFormat(latinDigitLocale(locale), {
    style: 'currency',
    currency,
    ...options,
  }).format(amount)
}

/** Formats a plain count with locale grouping. */
export function formatCount(locale: string, value: number): string {
  return new Intl.NumberFormat(latinDigitLocale(locale)).format(value)
}

/** Formats a date, matching the app's abbreviated form. */
export function formatDate(locale: string, value: Date): string {
  return new Intl.DateTimeFormat(latinDigitLocale(locale), {
    dateStyle: 'medium',
  }).format(value)
}
