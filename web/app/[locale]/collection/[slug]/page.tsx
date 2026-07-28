import type { Metadata } from 'next'
import { notFound } from 'next/navigation'

import { EditorialPage } from '@/components/editorial-page'
import { getEditorialPage } from '@/lib/catalog'
import { isLocale } from '@/lib/i18n'
import { market } from '@/lib/market-server'

type Properties = { params: Promise<{ locale: string; slug: string }> }

export async function generateMetadata({ params }: Properties): Promise<Metadata> {
  const { locale, slug } = await params
  if (!isLocale(locale)) return {}
  const page = await getEditorialPage('collection', slug, locale)
  if (!page) return {}
  return {
    title: page.title,
    description: page.description,
    alternates: {
      canonical: `/${locale}/collection/${slug}`,
      languages: { ar: `/ar/collection/${slug}`, en: `/en/collection/${slug}` },
    },
  }
}

export default async function CollectionPage({ params }: Properties) {
  const { locale, slug } = await params
  if (!isLocale(locale)) notFound()
  const page = await getEditorialPage(
    'collection',
    slug,
    locale,
    await market(),
  )
  if (!page) notFound()
  return (
    <EditorialPage
      page={page}
      locale={locale}
      eyebrow={locale === 'ar' ? 'مجموعة تحريرية' : 'Editorial collection'}
    />
  )
}
