import Link from 'next/link'

import type { Locale } from '@/lib/i18n'
import { dictionary } from '@/lib/i18n'
import type { PublicEntity, PublicProduct } from '@/lib/catalog'
import { ProductCard } from './product-card'

export function EditorialPage({
  entity,
  locale,
  products,
  eyebrow,
}: {
  entity: PublicEntity
  locale: Locale
  products: PublicProduct[]
  eyebrow: string
}) {
  const copy = dictionary(locale)
  return (
    <main>
      <section className="entity-hero shell">
        <p className="eyebrow">{eyebrow}</p>
        <h1>{entity.title}</h1>
        <p>{entity.description}</p>
      </section>
      <section className="folio-grid shell">
        {products.map((product) => (
          <ProductCard key={product.id} product={product} locale={locale} />
        ))}
      </section>
      <div className="shell back-link">
        <Link href={`/${locale}`}>← {copy.backHome}</Link>
      </div>
    </main>
  )
}
