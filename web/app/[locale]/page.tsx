import Link from 'next/link'
import type { Metadata } from 'next'
import { notFound } from 'next/navigation'

import { ProductCard } from '@/components/product-card'
import { getProducts } from '@/lib/catalog'
import { dictionary, isLocale } from '@/lib/i18n'

export const revalidate = 45

export const metadata: Metadata = {
  title: 'The folio',
}

export default async function HomePage({
  params,
}: {
  params: Promise<{ locale: string }>
}) {
  const { locale } = await params
  if (!isLocale(locale)) notFound()
  const copy = dictionary(locale)
  const products = await getProducts(locale)

  return (
    <main>
      <section className="hero shell">
        <div className="hero-copy">
          <p className="eyebrow">
            {locale === 'ar' ? 'دفتر الأشياء الجميلة والنافعة' : 'A folio of useful beauty'}
          </p>
          <h1>
            {locale === 'ar' ? (
              <>أشياء أقل.<br /><em>اختيار أفضل.</em></>
            ) : (
              <>Fewer things.<br /><em>Better chosen.</em></>
            )}
          </h1>
          <p className="hero-deck">{copy.tagline}</p>
          <Link className="text-cta" href={`/${locale}#folio`}>
            {copy.explore} <span aria-hidden="true">↙</span>
          </Link>
        </div>
        <figure className="hero-art">
          <img src="/lookta-folio-hero.png" alt="" fetchPriority="high" />
          <figcaption>
            <span>01</span>
            {locale === 'ar' ? 'هدوء بصري، وظيفة واضحة' : 'Quiet form, clear purpose'}
          </figcaption>
        </figure>
      </section>

      <section className="mood-strip shell" aria-label={locale === 'ar' ? 'أمزجة' : 'Moods'}>
        <Link href={`/${locale}/category/quiet-desk`}>
          <span aria-hidden="true">✦</span>
          {locale === 'ar' ? 'مكتب هادئ' : 'Quiet desk'}
        </Link>
        <span>{locale === 'ar' ? 'بيت أخف' : 'Lighter home'}</span>
        <span>{locale === 'ar' ? 'رفيق الرحلة' : 'Easy travel'}</span>
      </section>

      <section id="folio" className="folio shell">
        <header className="section-heading">
          <div>
            <p className="eyebrow">No. 01 — 06</p>
            <h2>{copy.folio}</h2>
          </div>
          <p>{copy.journal}</p>
        </header>
        <div className="folio-grid">
          {products.map((product, index) => (
            <ProductCard
              key={product.id}
              product={product}
              locale={locale}
              priority={index < 2}
            />
          ))}
        </div>
      </section>
    </main>
  )
}
