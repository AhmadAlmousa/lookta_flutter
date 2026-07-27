import { ProductImage } from '../../../../components/product-image'
import type { Metadata } from 'next'
import Link from 'next/link'
import { notFound } from 'next/navigation'

import { DealButton } from '@/components/deal-button'
import { getProduct, getProductSlugs } from '@/lib/catalog'
import { dictionary, isLocale, locales } from '@/lib/i18n'
import { siteUrl } from '@/lib/site'

type PageProperties = {
  params: Promise<{ locale: string; slug: string }>
}

export const revalidate = 45

export async function generateStaticParams() {
  const slugs = await getProductSlugs()
  return locales.flatMap((locale) =>
    slugs.map((slug) => ({ locale, slug })),
  )
}

export async function generateMetadata({
  params,
}: PageProperties): Promise<Metadata> {
  const { locale, slug } = await params
  if (!isLocale(locale)) return {}
  const product = await getProduct(locale, slug)
  if (!product) return {}
  return {
    title: product.title,
    description: product.description,
    alternates: {
      canonical: `/${locale}/product/${slug}`,
      languages: {
        ar: `/ar/product/${slug}`,
        en: `/en/product/${slug}`,
      },
    },
    openGraph: {
      type: 'website',
      title: product.title,
      description: product.description,
      images: [product.hero_image_url || '/lookta-folio-hero.png'],
    },
  }
}

export default async function ProductPage({ params }: PageProperties) {
  const { locale, slug } = await params
  if (!isLocale(locale)) notFound()
  const product = await getProduct(locale, slug)
  if (!product) notFound()
  const copy = dictionary(locale)
  const productUrl = new URL(`/${locale}/product/${slug}`, siteUrl()).toString()
  const structuredData = {
    '@context': 'https://schema.org',
    '@type': 'Product',
    name: product.title,
    description: product.description,
    image: product.media?.map((item) => new URL(item.url, siteUrl()).toString()) ??
      [new URL(product.hero_image_url || '/lookta-folio-hero.png', siteUrl()).toString()],
    url: productUrl,
    ...(product.price_amount !== null && product.price_currency
      ? {
          offers: {
            '@type': 'Offer',
            price: product.price_amount,
            priceCurrency: product.price_currency,
            url: productUrl,
          },
        }
      : {}),
  }

  return (
    <main>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: JSON.stringify(structuredData).replaceAll('<', '\\u003c'),
        }}
      />
      <div className="product-breadcrumb shell">
        <Link href={`/${locale}`}>{locale === 'ar' ? 'الرئيسية' : 'Home'}</Link>
        <span aria-hidden="true">/</span>
        {product.category ? (
          <Link href={`/${locale}/category/${product.category.slug}`}>
            {product.category.name}
          </Link>
        ) : null}
      </div>

      <article className="product-detail shell">
        <div className="product-gallery">
          {(product.media?.length
            ? product.media
            : [{ id: 'fallback', url: product.hero_image_url || '/lookta-folio-hero.png' }]
          ).map((media) => (
            <ProductImage key={media.id} src={media.url} crop={
              'crop' in media ? media.crop : null
            } />
          ))}
        </div>
        <div className="product-story">
          <p className="eyebrow">
            {product.curator
              ? `${copy.curatedBy} ${product.curator.display_name}`
              : copy.folio}
          </p>
          <h1>{product.title}</h1>
          <p className="product-intro">{product.description}</p>

          <dl className="detail-signals">
            <div>
              <dt>{copy.positiveFeedback}</dt>
              <dd>
                {product.positive_feedback_percent === null
                  ? '—'
                  : `${product.positive_feedback_percent}%`}
              </dd>
            </div>
            <div>
              <dt>{copy.orders}</dt>
              <dd>
                {product.orders_30d === null
                  ? '—'
                  : new Intl.NumberFormat(locale).format(product.orders_30d)}
              </dd>
            </div>
            <div>
              <dt>{copy.curatorRating}</dt>
              <dd>{product.curator_rating ?? '—'} / 5</dd>
            </div>
          </dl>

          <section className="editorial-note">
            <p className="eyebrow">{copy.whySelected}</p>
            <p>{product.editorial_reason || product.description}</p>
          </section>

          <DealButton productId={product.id} locale={locale} />
        </div>
      </article>
    </main>
  )
}
