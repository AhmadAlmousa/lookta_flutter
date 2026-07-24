import Link from 'next/link'

import type { Locale } from '@/lib/i18n'

export function SiteHeader({ locale }: { locale: Locale }) {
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
        <Link href={`/${alternateLocale}`} hrefLang={alternateLocale}>
          {alternateLocale === 'ar' ? 'العربية' : 'English'}
        </Link>
      </nav>
    </header>
  )
}
