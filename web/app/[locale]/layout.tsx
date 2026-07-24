import type { Metadata } from 'next'
import { notFound } from 'next/navigation'

import { SiteHeader } from '@/components/site-header'
import { dictionary, isLocale, locales } from '@/lib/i18n'
import { siteUrl } from '@/lib/site'
import '../globals.css'

export function generateStaticParams() {
  return locales.map((locale) => ({ locale }))
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>
}): Promise<Metadata> {
  const { locale } = await params
  if (!isLocale(locale)) return {}
  const copy = dictionary(locale)
  return {
    metadataBase: siteUrl(),
    title: {
      default: locale === 'ar' ? 'لوكتا — مختارات محسوبة' : 'Lookta — considered finds',
      template: `%s · Lookta`,
    },
    description: copy.journal,
    alternates: {
      canonical: `/${locale}`,
      languages: { ar: '/ar', en: '/en' },
    },
    openGraph: {
      type: 'website',
      locale: locale === 'ar' ? 'ar_SA' : 'en_US',
      siteName: 'Lookta',
      images: ['/lookta-folio-hero.png'],
    },
    twitter: {
      card: 'summary_large_image',
      images: ['/lookta-folio-hero.png'],
    },
  }
}

export default async function LocaleLayout({
  children,
  params,
}: Readonly<{
  children: React.ReactNode
  params: Promise<{ locale: string }>
}>) {
  const { locale } = await params
  if (!isLocale(locale)) notFound()
  return (
    <html lang={locale} dir={locale === 'ar' ? 'rtl' : 'ltr'}>
      <body>
        <SiteHeader locale={locale} />
        {children}
        <footer className="site-footer shell">
          <p className="wordmark">
            lookta<span className="wordmark-dot">.</span>
          </p>
          <p>
            {locale === 'ar'
              ? 'نختار. نتحقق. ثم نترك لك القرار.'
              : 'We edit. We verify. You decide.'}
          </p>
        </footer>
      </body>
    </html>
  )
}
