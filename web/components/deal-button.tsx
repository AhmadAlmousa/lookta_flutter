'use client'

import { useState } from 'react'

import type { Locale } from '@/lib/i18n'
import { dictionary } from '@/lib/i18n'
import { defaultMarket, type Market } from '@/lib/market'

function anonymousSessionId(): string {
  const key = 'lookta-anonymous-session'
  const existing = localStorage.getItem(key)
  if (existing) return existing
  const created = crypto.randomUUID()
  localStorage.setItem(key, created)
  return created
}

export function DealButton({
  productId,
  locale,
  campaignId,
  market = defaultMarket,
}: {
  productId: string
  locale: Locale
  campaignId?: string
  market?: Market
}) {
  const copy = dictionary(locale)
  const [status, setStatus] = useState<'idle' | 'loading' | 'error'>('idle')
  const endpoint = process.env.NEXT_PUBLIC_SUPABASE_URL
  const publishableKey = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
  const configured = Boolean(endpoint && publishableKey)

  async function openDeal() {
    if (!endpoint || !publishableKey || status === 'loading') return
    setStatus('loading')
    const target = window.open('about:blank', '_blank', 'noopener,noreferrer')
    try {
      const response = await fetch(`${endpoint}/functions/v1/affiliate-link`, {
        method: 'POST',
        headers: {
          apikey: publishableKey,
          authorization: `Bearer ${publishableKey}`,
          'content-type': 'application/json',
        },
        body: JSON.stringify({
          product_id: productId,
          idempotency_key: crypto.randomUUID(),
          anonymous_session_id: anonymousSessionId(),
          placement: 'web_product_sticky',
          campaign_id: campaignId,
          country_code: market.country,
          currency_code: market.currency,
        }),
      })
      const payload = await response.json() as {
        destination_url?: string
      }
      if (!response.ok || !payload.destination_url) {
        throw new Error('Affiliate destination unavailable')
      }
      if (target) {
        target.location.replace(payload.destination_url)
      } else {
        window.location.assign(payload.destination_url)
      }
      setStatus('idle')
    } catch {
      target?.close()
      setStatus('error')
    }
  }

  return (
    <div className="deal-action">
      <button
        className="deal-button"
        type="button"
        disabled={!configured || status === 'loading'}
        onClick={openDeal}
      >
        <span aria-hidden="true">↗</span>
        {status === 'loading'
          ? (locale === 'ar' ? 'جارٍ تجهيز الرابط…' : 'Preparing link…')
          : copy.openDeal}
      </button>
      <p aria-live="polite">
        {!configured || status === 'error' ? copy.dealUnavailable : ''}
      </p>
    </div>
  )
}
