import Link from 'next/link'

import { ProductCard } from '@/components/product-card'
import { ProductImage } from '@/components/product-image'
import type { HomeBlock } from '@/lib/catalog'
import { fullWidthPresentations, spanStyle } from '@/lib/homepage-grid'
import type { Locale } from '@/lib/i18n'
import { dictionary } from '@/lib/i18n'

/**
 * The published Home layout, rendered from the same blocks the app draws.
 *
 * The collapse rule is not in this file and not in the stylesheet: every span
 * is computed by `lib/homepage-grid.ts`, which is held to the same contract
 * vectors as the Flutter implementation, and emitted as three custom
 * properties the CSS media queries only choose between. See decision 36.
 */
export function HomeGrid({
  blocks,
  locale,
}: {
  blocks: HomeBlock[]
  locale: Locale
}) {
  if (!blocks.length) return null
  return (
    <div className="home-grid shell">
      {blocks.map((block) => (
        <div
          key={block.id}
          className="home-block"
          style={spanStyle(
            block.column_span,
            fullWidthPresentations.has(block.presentation),
          )}
        >
          <HomeBlockBody block={block} locale={locale} />
        </div>
      ))}
    </div>
  )
}

function HomeBlockBody({
  block,
  locale,
}: {
  block: HomeBlock
  locale: Locale
}) {
  switch (block.presentation) {
    case 'tile':
    case 'banner':
    case 'spotlight':
      return <ArtworkBlock block={block} locale={locale} />
    case 'marquee':
      return <MarqueeBlock block={block} />
    case 'grid':
      return <ProductsBlock block={block} locale={locale} layout="grid" />
    case 'list':
      return <ProductsBlock block={block} locale={locale} layout="list" />
    // A carousel is a rail until its animation exists, and anything this
    // build has never heard of is a rail too: a section beats a gap.
    default:
      return <ProductsBlock block={block} locale={locale} layout="rail" />
  }
}

/** Where tapping a block goes, or null when it is not a link. */
function destinationOf(block: HomeBlock): string | null {
  return block.media?.destination || block.destination || null
}

/** Artwork with the title on it: tile, banner and spotlight alike. */
function ArtworkBlock({
  block,
  locale,
}: {
  block: HomeBlock
  locale: Locale
}) {
  const wide = block.presentation !== 'tile'
  const image =
    block.media?.image_url ?? block.products[0]?.hero_image_url ?? null
  const destination = destinationOf(block)

  const body = (
    <>
      {image ? <img src={image} alt="" loading="lazy" /> : null}
      {/* Never absent behind overlaid text: white type on a photograph nobody
          chose for its contrast is the one failure a palette cannot prevent. */}
      <span className="home-block-scrim" aria-hidden="true" />
      <span className="home-block-copy">
        <strong>{block.title}</strong>
        {wide && block.description ? <span>{block.description}</span> : null}
      </span>
    </>
  )

  const className = `home-artwork${wide ? ' home-artwork-wide' : ''}`
  const style = { '--rows': `${block.row_span}` } as React.CSSProperties

  return destination ? (
    <Link className={className} style={style} href={`/${locale}${destination}`}>
      {body}
    </Link>
  ) : (
    <div className={className} style={style}>
      {body}
    </div>
  )
}

/** A strip of text, for an announcement rather than a product. */
function MarqueeBlock({ block }: { block: HomeBlock }) {
  // Static, exactly as in the app: moving text is unreadable to some people
  // and reduced-motion would disable it for others, leaving a design that
  // works for part of the audience.
  return (
    <p className="home-marquee">
      <span aria-hidden="true">◆</span>
      {block.title}
    </p>
  )
}

function ProductsBlock({
  block,
  locale,
  layout,
}: {
  block: HomeBlock
  locale: Locale
  layout: 'rail' | 'grid' | 'list'
}) {
  if (!block.products.length) return null
  const copy = dictionary(locale)
  const destination = destinationOf(block)
  const showViewAll = block.style?.show_view_all !== false && destination

  return (
    <section className="home-products">
      <header>
        <div>
          <h2>{block.title}</h2>
          {block.description ? <p>{block.description}</p> : null}
        </div>
        {showViewAll ? (
          <Link className="text-cta" href={`/${locale}${destination}`}>
            {copy.explore}
          </Link>
        ) : null}
      </header>
      {layout === 'list' ? (
        <ul className="home-list">
          {block.products.map((product) => (
            <li key={product.id}>
              <Link href={`/${locale}/product/${product.slug}`}>
                {product.hero_image_url ? (
                  <ProductImage
                    src={product.hero_image_url}
                    alt=""
                    crop={product.hero_crop}
                  />
                ) : null}
                <span>{product.title}</span>
              </Link>
            </li>
          ))}
        </ul>
      ) : (
        <div className={layout === 'rail' ? 'home-rail' : 'folio-grid'}>
          {block.products.map((product) => (
            <ProductCard key={product.id} product={product} locale={locale} />
          ))}
        </div>
      )}
    </section>
  )
}
