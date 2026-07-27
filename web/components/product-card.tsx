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
}: {
  product: PublicProduct
  locale: Locale
  priority?: boolean
}) {
  const copy = dictionary(locale)
  return (
    <article className="product-card">
      <Link
        className="product-card-image"
        href={`/${locale}/product/${product.slug}`}
        aria-label={product.title}
      >
        <img
          alt=""
          src={product.hero_image_url || '/lookta-folio-hero.png'}
          loading={priority ? 'eager' : 'lazy'}
          style={cropImageStyle(readCrop(product.hero_crop))}
        />
        <span className="folio-number" aria-hidden="true">
          {product.curator_rating ?? '—'}
        </span>
      </Link>
      <div className="product-card-copy">
        <div className="product-card-heading">
          <h3>
            <Link href={`/${locale}/product/${product.slug}`}>
              {product.title}
            </Link>
          </h3>
          <p className="price">{price(product, locale)}</p>
        </div>
        <p>{product.description}</p>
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
        </dl>
      </div>
    </article>
  )
}
