import { cropImageStyle, readCrop } from '../lib/crop'
import Link from 'next/link'

import type { Locale } from '@/lib/i18n'
import { dictionary } from '@/lib/i18n'
import type { PublicProduct } from '@/lib/catalog'

function price(product: PublicProduct, locale: Locale) {
  if (product.price_amount === null || !product.price_currency) return '—'
  return new Intl.NumberFormat(locale, {
    style: 'currency',
    currency: product.price_currency,
    maximumFractionDigits: 0,
  }).format(product.price_amount)
}

export function ProductCard({
  product,
  locale,
  priority = false,
  campaignId,
}: {
  product: PublicProduct
  locale: Locale
  priority?: boolean
  campaignId?: string
}) {
  const copy = dictionary(locale)
  const href = campaignId
    ? `/${locale}/product/${product.slug}?campaign=${campaignId}`
    : `/${locale}/product/${product.slug}`
  return (
    <article className="product-card">
      <Link className="product-card-image" href={href} aria-label={product.title}>
        <img
          alt=""
          src={product.hero_image_url || '/lookta-folio-hero.png'}
          loading={priority ? 'eager' : 'lazy'}
          style={cropImageStyle(readCrop(product.hero_crop))}
        />
      </Link>
      <div className="product-card-copy">
        <div className="product-card-heading">
          <h3>
            <Link href={href}>{product.title}</Link>
          </h3>
          <p className="price">{price(product, locale)}</p>
        </div>
        <p>{product.description}</p>
        {/* The three signals stay separate and each keeps its own label: a
            marketplace measure, a marketplace count, and Lookta's own
            editorial rating are not interchangeable. */}
        <dl className="signal-row">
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
          <div className="curator-signal">
            <dt>{copy.curatorRating}</dt>
            <dd>
              {product.curator_rating === null
                ? '—'
                : `${new Intl.NumberFormat(locale).format(product.curator_rating)} / 5`}
            </dd>
          </div>
        </dl>
      </div>
    </article>
  )
}
