import type { MetadataRoute } from 'next'

import { getProductSlugs } from '@/lib/catalog'
import { locales } from '@/lib/i18n'
import { siteUrl } from '@/lib/site'

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const base = siteUrl()
  const productSlugs = await getProductSlugs()
  const now = new Date()
  return [
    ...locales.map((locale) => ({
      url: new URL(`/${locale}`, base).toString(),
      lastModified: now,
      changeFrequency: 'daily' as const,
      priority: 1,
      alternates: {
        languages: {
          ar: new URL('/ar', base).toString(),
          en: new URL('/en', base).toString(),
        },
      },
    })),
    ...productSlugs.flatMap((slug) =>
      locales.map((locale) => ({
        url: new URL(`/${locale}/product/${slug}`, base).toString(),
        lastModified: now,
        changeFrequency: 'daily' as const,
        priority: 0.8,
        alternates: {
          languages: {
            ar: new URL(`/ar/product/${slug}`, base).toString(),
            en: new URL(`/en/product/${slug}`, base).toString(),
          },
        },
      })),
    ),
  ]
}
