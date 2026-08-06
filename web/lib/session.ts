const sessionKey = 'lookta-anonymous-session'

/**
 * The browser's anonymous identity, minted once and kept.
 *
 * Mirrors the app's `readAnonymousSession`: every public event contract
 * requires either a signed-in user or an anonymous session, and this catalogue
 * has no sign-in, so it is always the second. Browser-only — every caller is a
 * client component.
 */
export function anonymousSessionId(): string {
  const existing = localStorage.getItem(sessionKey)
  if (existing) return existing
  const created = crypto.randomUUID()
  localStorage.setItem(sessionKey, created)
  return created
}

/**
 * Whether `token` is being claimed for the first time this browser session.
 *
 * A product page revisited by going back and forward is the same view, and the
 * app already counts it once per session in
 * `lib/features/catalog/application/product_detail_providers.dart`. Web views
 * are deduplicated the same way, or the two surfaces would be counting
 * different things under one column.
 */
export function claimOncePerSession(token: string): boolean {
  const key = `lookta-seen:${token}`
  if (sessionStorage.getItem(key)) return false
  sessionStorage.setItem(key, '1')
  return true
}
