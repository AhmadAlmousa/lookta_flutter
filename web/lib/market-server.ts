import { cookies } from 'next/headers'

import { marketCookie, readMarket, type Market } from './market'

/**
 * The current request's market.
 *
 * Separate from `market.ts` because the constants there are also read by
 * client components, and `next/headers` may only be imported on the server.
 *
 * The cookie is shopper input on its way into a read model's parameters, so
 * an unrecognized code falls back to the base market rather than reaching the
 * database. Reading it makes every price-bearing route render per request;
 * the reads themselves stay cached for 45 seconds per market.
 */
export async function market(): Promise<Market> {
  return readMarket((await cookies()).get(marketCookie)?.value)
}
