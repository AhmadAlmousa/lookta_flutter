import Link from 'next/link'

import { MarketPicker } from './market-picker'
import type { Locale } from '@/lib/i18n'
import type { Market } from '@/lib/market'

export function SiteHeader({
  locale,
  market,
}: {
  locale: Locale
  market: Market
}) {
  const alternateLocale = locale === 'ar' ? 'en' : 'ar'
  return (
    <header className="site-header">
      <Link className="wordmark" href={`/${locale}`} aria-label="Lookta home">
        lookta<span className="wordmark-dot">.</span>
      </Link>
      <nav aria-label={locale === 'ar' ? 'التنقل الرئيسي' : 'Main navigation'}>
        <Link href={`/${locale}#folio`}>
          {locale === 'ar' ? 'المختارات' : 'The edit'}
        </Link>
        <MarketPicker locale={locale} market={market} />
        <Link
          href={`/${alternateLocale}`}
          hrefLang={alternateLocale}
          lang={alternateLocale}
        >
          {alternateLocale === 'ar' ? 'العربية' : 'English'}
        </Link>
      </nav>
    </header>
  )
}
