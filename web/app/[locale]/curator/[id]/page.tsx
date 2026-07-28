import type { Metadata } from 'next'
import { notFound } from 'next/navigation'

import { EditorialPage } from '@/components/editorial-page'
import { getEditorialPage } from '@/lib/catalog'
import { isLocale } from '@/lib/i18n'
import { market } from '@/lib/market-server'

type Properties = { params: Promise<{ locale: string; id: string }> }

export async function generateMetadata({ params }: Properties): Promise<Metadata> {
  const { locale, id } = await params
  if (!isLocale(locale)) return {}
  const page = await getEditorialPage('curator', id, locale)
  if (!page) return {}
  return {
    title: page.title,
    description: page.description,
    alternates: {
      canonical: `/${locale}/curator/${id}`,
      languages: { ar: `/ar/curator/${id}`, en: `/en/curator/${id}` },
    },
  }
}

export default async function CuratorPage({ params }: Properties) {
  const { locale, id } = await params
  if (!isLocale(locale)) notFound()
  const page = await getEditorialPage('curator', id, locale, await market())
  if (!page) notFound()
  return (
    <EditorialPage
      page={page}
      locale={locale}
      eyebrow={locale === 'ar' ? 'ملف المحرر' : 'Curator folio'}
    />
  )
}
