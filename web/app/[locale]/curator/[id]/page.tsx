import type { Metadata } from 'next'
import { notFound } from 'next/navigation'

import { EditorialPage } from '@/components/editorial-page'
import { getCurator, getProducts } from '@/lib/catalog'
import { isLocale } from '@/lib/i18n'

type Properties = { params: Promise<{ locale: string; id: string }> }

export async function generateMetadata({ params }: Properties): Promise<Metadata> {
  const { id } = await params
  const curator = await getCurator(id)
  return curator ? { title: curator.display_name, description: curator.bio } : {}
}

export default async function CuratorPage({ params }: Properties) {
  const { locale, id } = await params
  if (!isLocale(locale)) notFound()
  const curator = await getCurator(id)
  if (!curator) notFound()
  return (
    <EditorialPage
      entity={{
        id: curator.id,
        title: curator.display_name,
        description: curator.bio ||
          (locale === 'ar'
            ? 'مختارات موثقة بعين تحريرية هادئة.'
            : 'Verified finds, selected with a quieter editorial eye.'),
      }}
      locale={locale}
      products={await getProducts(locale)}
      eyebrow={locale === 'ar' ? 'ملف المحرر' : 'Curator folio'}
    />
  )
}
