'use client'

import { useState } from 'react'

import { dictionary, type Locale } from '@/lib/i18n'

/**
 * Shares the canonical product link.
 *
 * Uses the browser's own share sheet where there is one and falls back to the
 * clipboard, so no sharing library is needed.
 */
export function ShareButton({
  locale,
  title,
  url,
}: {
  locale: Locale
  title: string
  url: string
}) {
  const copy = dictionary(locale)
  const [status, setStatus] = useState<'idle' | 'copied' | 'error'>('idle')

  async function share() {
    try {
      if (navigator.share) {
        await navigator.share({ title, url })
        setStatus('idle')
        return
      }
      await navigator.clipboard.writeText(url)
      setStatus('copied')
    } catch (error) {
      // A shopper who dismisses the share sheet is not an error.
      if (error instanceof DOMException && error.name === 'AbortError') return
      setStatus('error')
    }
  }

  return (
    <div className="share-action">
      <button className="share-button" type="button" onClick={share}>
        <span aria-hidden="true">↗</span>
        {copy.share}
      </button>
      <p aria-live="polite">
        {status === 'copied'
          ? copy.shareCopied
          : status === 'error'
            ? copy.shareFailed
            : ''}
      </p>
    </div>
  )
}
