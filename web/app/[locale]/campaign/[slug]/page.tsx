import type { Metadata } from 'next'
import { notFound } from 'next/navigation'

import { EditorialPage } from '@/components/editorial-page'
import { getEditorialEntity, getProducts } from '@/lib/catalog'
import { isLocale } from '@/lib/i18n'

type Properties = { params: Promise<{ locale: string; slug: string }> }

export async function generateMetadata({ params }: Properties): Promise<Metadata> {
  const { locale, slug } = await params
  if (!isLocale(locale)) return {}
  const entity = await getEditorialEntity('product_campaigns', locale, slug)
  return entity ? { title: entity.title, description: entity.description } : {}
}

export default async function CampaignPage({ params }: Properties) {
  const { locale, slug } = await params
  if (!isLocale(locale)) notFound()
  const entity = await getEditorialEntity('product_campaigns', locale, slug)
  if (!entity) notFound()
  return (
    <EditorialPage
      entity={entity}
      locale={locale}
      products={await getProducts(locale)}
      eyebrow={locale === 'ar' ? 'حملة مختارة' : 'Curated campaign'}
    />
  )
}
