import type { Metadata } from 'next'
import Link from 'next/link'
import { notFound } from 'next/navigation'

import { DealButton } from '@/components/deal-button'
import { ProductCard } from '@/components/product-card'
import { ProductImage } from '@/components/product-image'
import { ProductView } from '@/components/product-view'
import { ShareButton } from '@/components/share-button'
import { getProduct, getRelatedProducts } from '@/lib/catalog'
import { formatCount } from '@/lib/format'
import { dictionary, isLocale } from '@/lib/i18n'
import { market } from '@/lib/market-server'
import { siteUrl } from '@/lib/site'

type PageProperties = {
  params: Promise<{ locale: string; slug: string }>
  searchParams: Promise<Record<string, string | string[] | undefined>>
}

const identifierPattern =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i

/** The campaign a product was opened from, when it is a plausible one. */
function campaignFrom(value: string | string[] | undefined): string | undefined {
  return typeof value === 'string' && identifierPattern.test(value)
    ? value
    : undefined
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

export default async function ProductPage({
  params,
  searchParams,
}: PageProperties) {
  const { locale, slug } = await params
  if (!isLocale(locale)) notFound()
  const shopperMarket = await market()
  const product = await getProduct(locale, slug, shopperMarket)
  if (!product) notFound()
  const copy = dictionary(locale)
  const campaignId = campaignFrom((await searchParams).campaign)
  const related = await getRelatedProducts(product.id, locale, shopperMarket)
  const productUrl = new URL(`/${locale}/product/${slug}`, siteUrl()).toString()
  const highlights = product.use_cases?.length
    ? product.use_cases
    : product.pros ?? []
  // `aggregateRating` is deliberately absent, now for two reasons rather than
  // one. The Curator rating is Lookta's own editorial evaluation, not an
  // average of shopper reviews, and publishing it as one would misdescribe it.
  // `avg_evaluation_rating` *is* such an average, so that objection does not
  // apply to it — but emitting it would put AliExpress's stars on Lookta's own
  // search result, against a review corpus Lookta does not host and cannot
  // link to. That is a product decision nobody has made, so it stays absent
  // until someone does.
  const structuredData = {
    '@context': 'https://schema.org',
    '@type': 'Product',
    name: product.title,
    description: product.description,
    image: product.media?.map((item) => new URL(item.url, siteUrl()).toString()) ??
      [new URL(product.hero_image_url || '/lookta-folio-hero.png', siteUrl()).toString()],
    url: productUrl,
    ...(product.shop_name ? { brand: { '@type': 'Brand', name: product.shop_name } } : {}),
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
    <main id="content">
      <ProductView
        productId={product.id}
        campaignId={campaignId}
        market={shopperMarket}
      />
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
          ).map((media, index) => (
            <ProductImage
              key={media.id}
              src={media.url}
              // Only the first image names the product; the rest are further
              // views of the same thing and repeating the name adds nothing.
              alt={index === 0 ? product.title : ''}
              crop={'crop' in media ? media.crop : null}
            />
          ))}
        </div>
        <div className="product-story">
          <p className="eyebrow">
            {product.curator ? (
              <Link href={`/${locale}/curator/${product.curator.id}`}>
                {`${copy.curatedBy} ${product.curator.display_name}`}
              </Link>
            ) : (
              copy.folio
            )}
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
                  : formatCount(locale, product.orders_30d)}
              </dd>
            </div>
            {/* Rendered only when the provider sent something, because a dash
                here would claim AliExpress has no rating for this product when
                what actually happened is that the Dropshipping grant was not
                connected at import. The two cells above are always present, so
                their dash does mean "not reported". */}
            {product.avg_evaluation_rating != null ||
            product.evaluation_count != null ? (
              <div className="marketplace-signal">
                <dt>{copy.marketplaceRating}</dt>
                <dd>
                  {product.avg_evaluation_rating != null
                    ? `${product.avg_evaluation_rating} / 5`
                    : '—'}
                  {product.evaluation_count != null
                    ? ` · ${formatCount(locale, product.evaluation_count)} ${copy.marketplaceReviews}`
                    : ''}
                </dd>
              </div>
            ) : null}
            <div className="curator-signal">
              <dt>{copy.curatorRating}</dt>
              <dd>{product.curator_rating ?? '—'} / 5</dd>
            </div>
          </dl>

          <section className="editorial-note">
            <p className="eyebrow">{copy.whySelected}</p>
            <p>{product.editorial_reason || product.description}</p>
          </section>

          {highlights.length ? (
            <section className="product-block">
              <h2>{copy.highlights}</h2>
              <ul>
                {highlights.slice(0, 3).map((item) => <li key={item}>{item}</li>)}
              </ul>
            </section>
          ) : null}

          {product.pros?.length ? (
            <section className="product-block">
              <h2>{copy.prosTitle}</h2>
              <ul>{product.pros.map((item) => <li key={item}>{item}</li>)}</ul>
            </section>
          ) : null}

          {product.cons?.length ? (
            <section className="product-block">
              <h2>{copy.consTitle}</h2>
              <ul>{product.cons.map((item) => <li key={item}>{item}</li>)}</ul>
            </section>
          ) : null}

          {product.specifications?.length ? (
            <section className="product-block">
              <h2>{copy.specifications}</h2>
              <dl className="specification-list">
                {product.specifications.map((item) => (
                  <div key={item.key}>
                    <dt>{item.label}</dt>
                    <dd>
                      {item.value ?? '—'}
                      {item.unit ? ` ${item.unit}` : ''}
                    </dd>
                  </div>
                ))}
              </dl>
            </section>
          ) : null}

          {product.tags?.length ? (
            <section className="product-block">
              <h2>{copy.tags}</h2>
              <ul className="tag-row">
                {product.tags.map((tag) => <li key={tag.slug}>{tag.name}</li>)}
              </ul>
            </section>
          ) : null}

          {product.shop_name ? (
            <p className="shop-line">
              {locale === 'ar'
                ? `يبيعه ${product.shop_name}`
                : `Sold by ${product.shop_name}`}
            </p>
          ) : null}

          <DealButton
            productId={product.id}
            locale={locale}
            market={shopperMarket}
            campaignId={campaignId}
          />
          <ShareButton locale={locale} title={product.title} url={productUrl} />
        </div>
      </article>

      {related.length ? (
        <section className="related shell">
          <h2>{copy.relatedTitle}</h2>
          <div className="folio-grid">
            {related.map((item) => (
              <ProductCard key={item.id} product={item} locale={locale} />
            ))}
          </div>
        </section>
      ) : null}
    </main>
  )
}
