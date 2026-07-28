import Link from 'next/link'

import type { Locale } from '@/lib/i18n'
import { dictionary } from '@/lib/i18n'
import type { EditorialPageData } from '@/lib/catalog'
import { ProductCard } from './product-card'

export function EditorialPage({
  page,
  locale,
  eyebrow,
  campaignId,
}: {
  page: EditorialPageData
  locale: Locale
  eyebrow: string
  campaignId?: string
}) {
  const copy = dictionary(locale)
  return (
    <main id="content">
      <section className="entity-hero shell">
        <p className="eyebrow">{eyebrow}</p>
        <h1>{page.title}</h1>
        <p>{page.description}</p>
      </section>
      {page.products.length ? (
        <section className="folio-grid shell">
          {page.products.map((product) => (
            <ProductCard
              key={product.id}
              product={product}
              locale={locale}
              campaignId={campaignId}
            />
          ))}
        </section>
      ) : (
        <p className="shell empty-edit">{copy.emptyEdit}</p>
      )}
      <div className="shell back-link">
        <Link href={`/${locale}`}>← {copy.backHome}</Link>
      </div>
    </main>
  )
}
