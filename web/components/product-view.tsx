'use client'

import { useEffect, useRef } from 'react'

import { defaultMarket, type Market } from '@/lib/market'
import { anonymousSessionId, claimOncePerSession } from '@/lib/session'

/**
 * Records that this product page was opened, with whatever campaign brought
 * the shopper here.
 *
 * Until this existed, web-side attribution was **click-only**: the campaign
 * identifier travelled with every product link and reached `affiliate-link`,
 * so an outbound tap was attributed correctly, but the view that preceded it
 * was never written. Every funnel over `product_events` — A3's affiliate
 * funnel and C5's campaign metrics — therefore divided web clicks by app-only
 * views, which understates web views as zero and overstates its conversion
 * rate without bound.
 *
 * Three things decide the shape of this component:
 *
 * - **It is a client component, not a server one.** Every price-bearing route
 *   is cached for 45 seconds per market, so a record written while rendering
 *   would count the cache fill rather than the visit and would miss every hit
 *   served from it.
 * - **It renders nothing and never reports a failure.** An analytics write the
 *   shopper can see is worse than one that is lost. Unlike the app there is no
 *   local queue behind this, so a failed send is genuinely gone — a queue for
 *   a page that may be closed a second later would buy little and store more
 *   about a visitor than this catalogue should.
 * - **The idempotency key is minted once per mount.** React invokes effects
 *   twice in development, and the server upserts on that key, so the second
 *   send resolves to the same row rather than a second view.
 */
export function ProductView({
  productId,
  campaignId,
  market = defaultMarket,
}: {
  productId: string
  campaignId?: string
  market?: Market
}) {
  const idempotencyKey = useRef<string | null>(null)

  useEffect(() => {
    const endpoint = process.env.NEXT_PUBLIC_SUPABASE_URL
    const publishableKey = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
    if (!endpoint || !publishableKey) return
    // Deduplicated on the product alone, not on the campaign: a shopper who
    // arrives twice from two campaigns has still viewed the product once, and
    // the app counts it that way too.
    if (!claimOncePerSession(`view:${productId}`)) return
    idempotencyKey.current ??= crypto.randomUUID()

    void fetch(`${endpoint}/rest/v1/rpc/log_product_event_context`, {
      method: 'POST',
      headers: {
        apikey: publishableKey,
        authorization: `Bearer ${publishableKey}`,
        'content-type': 'application/json',
      },
      // `keepalive` so a shopper who taps straight through to the deal does
      // not cancel the view that explains the click.
      keepalive: true,
      body: JSON.stringify({
        p_idempotency_key: idempotencyKey.current,
        p_product_id: productId,
        p_event_type: 'view',
        p_anonymous_session_id: anonymousSessionId(),
        p_placement: 'web_product_page',
        p_campaign_id: campaignId ?? null,
        p_country_code: market.country,
        p_currency_code: market.currency,
      }),
    }).catch(() => {
      // Deliberately silent: see the note above.
    })
  }, [productId, campaignId, market.country, market.currency])

  return null
}
