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
  const page = await getEditorialPage('campaign', slug, locale)
  if (!page) return {}
  return {
    title: page.title,
    description: page.description,
    alternates: {
      canonical: `/${locale}/campaign/${slug}`,
      languages: { ar: `/ar/campaign/${slug}`, en: `/en/campaign/${slug}` },
    },
  }
}

export default async function CampaignPage({ params }: Properties) {
  const { locale, slug } = await params
  if (!isLocale(locale)) notFound()
  const page = await getEditorialPage('campaign', slug, locale, await market())
  if (!page) notFound()
  return (
    <EditorialPage
      page={page}
      locale={locale}
      eyebrow={locale === 'ar' ? 'حملة مختارة' : 'Curated campaign'}
      // The campaign identifier travels with each product link so an outbound
      // tap keeps its attribution. `affiliate-link` re-checks publication and
      // membership itself.
      campaignId={page.id}
    />
  )
}
