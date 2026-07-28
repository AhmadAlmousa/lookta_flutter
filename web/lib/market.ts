/**
 * The shopper's display currency and shipping destination.
 *
 * Country and currency are independent, exactly as they are in the Flutter
 * app: the country decides the generated affiliate destination, the currency
 * only decides how amounts are shown. Both mirror
 * `lib/app/settings/market_preferences.dart`.
 */
export const currencies = [
  'SAR',
  'AED',
  'QAR',
  'OMR',
  'BHD',
  'USD',
  'EUR',
  'GBP',
] as const

export const countries = [
  'SA',
  'AE',
  'QA',
  'OM',
  'BH',
  'KW',
  'US',
  'GB',
] as const

export type Market = { currency: string; country: string }

export const marketCookie = 'lookta-market'

export const defaultMarket: Market = { currency: 'SAR', country: 'SA' }

/** Reads a market from `value`, keeping only codes this catalogue supports. */
export function readMarket(value: string | undefined): Market {
  const [currency, country] = (value ?? '').split('-')
  return {
    currency: currencies.includes(currency as (typeof currencies)[number])
      ? currency
      : defaultMarket.currency,
    country: countries.includes(country as (typeof countries)[number])
      ? country
      : defaultMarket.country,
  }
}
