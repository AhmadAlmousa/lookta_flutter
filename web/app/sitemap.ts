import type { MetadataRoute } from 'next'

import { getEditorialKeys, getProductSlugs } from '@/lib/catalog'
import { locales } from '@/lib/i18n'
import { siteUrl } from '@/lib/site'

/** Every public route, in both languages, each naming the other as its alternate. */
function localizedEntries(
  path: (locale: string) => string,
  priority: number,
): MetadataRoute.Sitemap {
  const base = siteUrl()
  const now = new Date()
  return locales.map((locale) => ({
    url: new URL(path(locale), base).toString(),
    lastModified: now,
    changeFrequency: 'daily' as const,
    priority,
    alternates: {
      languages: Object.fromEntries(
        locales.map((alternate) => [
          alternate,
          new URL(path(alternate), base).toString(),
        ]),
      ),
    },
  }))
}

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const [products, categories, collections, campaigns, curators] =
    await Promise.all([
      getProductSlugs(),
      getEditorialKeys('category'),
      getEditorialKeys('collection'),
      getEditorialKeys('campaign'),
      getEditorialKeys('curator'),
    ])
  return [
    ...localizedEntries((locale) => `/${locale}`, 1),
    ...products.flatMap((slug) =>
      localizedEntries((locale) => `/${locale}/product/${slug}`, 0.8),
    ),
    ...categories.flatMap((slug) =>
      localizedEntries((locale) => `/${locale}/category/${slug}`, 0.7),
    ),
    ...collections.flatMap((slug) =>
      localizedEntries((locale) => `/${locale}/collection/${slug}`, 0.6),
    ),
    ...campaigns.flatMap((slug) =>
      localizedEntries((locale) => `/${locale}/campaign/${slug}`, 0.6),
    ),
    ...curators.flatMap((id) =>
      localizedEntries((locale) => `/${locale}/curator/${id}`, 0.5),
    ),
  ]
}
