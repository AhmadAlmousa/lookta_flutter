'use client'

import { useRouter } from 'next/navigation'

import { dictionary, type Locale } from '@/lib/i18n'
import { countries, currencies, marketCookie, type Market } from '@/lib/market'

/**
 * Display currency and shipping destination, as two native selects.
 *
 * The choice is a cookie the server reads on the next render, because prices
 * are converted by the database read models — the browser never holds a rate.
 */
export function MarketPicker({
  locale,
  market,
}: {
  locale: Locale
  market: Market
}) {
  const copy = dictionary(locale)
  const router = useRouter()
  const countryNames = new Intl.DisplayNames([locale], { type: 'region' })

  function choose(next: Market) {
    document.cookie =
      `${marketCookie}=${next.currency}-${next.country}; path=/; ` +
      'max-age=31536000; samesite=lax'
    router.refresh()
  }

  return (
    <div className="market-picker">
      <label>
        <span className="visually-hidden">{copy.displayCurrency}</span>
        <select
          value={market.currency}
          onChange={(event) =>
            choose({ ...market, currency: event.target.value })}
        >
          {currencies.map((currency) => (
            <option key={currency} value={currency}>{currency}</option>
          ))}
        </select>
      </label>
      <label>
        <span className="visually-hidden">{copy.shippingCountry}</span>
        <select
          value={market.country}
          onChange={(event) =>
            choose({ ...market, country: event.target.value })}
        >
          {countries.map((country) => (
            <option key={country} value={country}>
              {countryNames.of(country) ?? country}
            </option>
          ))}
        </select>
      </label>
    </div>
  )
}
