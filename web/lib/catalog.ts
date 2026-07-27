import type { Locale } from './i18n'

export interface PublicProduct {
  id: string
  slug: string
  title: string
  description: string
  editorial_reason?: string
  price_amount: number | null
  price_currency: string | null
  positive_feedback_percent: number | null
  orders_30d: number | null
  curator_rating: number | null
  hero_image_url?: string | null
  hero_storage_path?: string | null
  hero_crop?: unknown
  media?: Array<{
    id: string
    url: string
    storage_path?: string | null
    is_hero: boolean
    crop?: unknown
  }>
  curator?: { id: string; display_name: string; avatar_url?: string | null }
  category?: { id: string; slug: string; name: string }
}

export interface PublicEntity {
  id: string
  slug?: string
  title: string
  description: string
}

const demoProducts: Record<Locale, PublicProduct[]> = {
  ar: [
    {
      id: '61f8343e-8ffd-4d98-b895-558fcdb83446',
      slug: 'paper-glow-desk-lamp',
      title: 'مصباح مكتب بضوء ورقي هادئ',
      description:
        'ضوء دافئ بحضور هادئ للمكتب أو طاولة القراءة، من دون تفاصيل زائدة.',
      editorial_reason:
        'اخترناه لأن خامته المطفأة وشعاعه المحدود يصنعان ركناً مريحاً للعمل.',
      price_amount: 126,
      price_currency: 'SAR',
      positive_feedback_percent: 96.8,
      orders_30d: 842,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
      media: [
        {
          id: 'hero',
          url: '/lookta-folio-hero.png',
          is_hero: true,
        },
      ],
      curator: {
        id: '3a34346f-0b98-414b-9874-d3ad745fbc27',
        display_name: 'فريق لوكتا',
      },
      category: {
        id: 'dcae97a2-34fc-4b78-a830-02f8365a7fe2',
        slug: 'quiet-desk',
        name: 'مكتب هادئ',
      },
    },
    {
      id: '979cedf5-efc7-45ab-8b1f-828ac1b910ca',
      slug: 'cloud-glass-vase',
      title: 'مزهرية زجاجية بلون الغيم',
      description: 'قطعة صغيرة تضيف ملمساً ضوئياً من دون أن تزدحم بها المساحة.',
      price_amount: 74,
      price_currency: 'SAR',
      positive_feedback_percent: 95.2,
      orders_30d: 316,
      curator_rating: 4.4,
      hero_image_url: '/lookta-folio-hero.png',
    },
    {
      id: '6420dc3c-7793-4091-b3ef-2203415d8899',
      slug: 'linen-cable-pouch',
      title: 'حافظة كابلات من الكتان',
      description: 'تنظيم بسيط للشاحن والسماعات في حقيبة لا تبدو تقنية أكثر من اللازم.',
      price_amount: 39,
      price_currency: 'SAR',
      positive_feedback_percent: 97.4,
      orders_30d: 1270,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
    },
  ],
  en: [
    {
      id: '61f8343e-8ffd-4d98-b895-558fcdb83446',
      slug: 'paper-glow-desk-lamp',
      title: 'Paper-glow desk lamp',
      description:
        'A warm, quiet light for a desk or reading table, without needless detail.',
      editorial_reason:
        'Its matte finish and contained glow make a calmer corner for focused work.',
      price_amount: 126,
      price_currency: 'SAR',
      positive_feedback_percent: 96.8,
      orders_30d: 842,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
      media: [
        {
          id: 'hero',
          url: '/lookta-folio-hero.png',
          is_hero: true,
        },
      ],
      curator: {
        id: '3a34346f-0b98-414b-9874-d3ad745fbc27',
        display_name: 'Lookta editors',
      },
      category: {
        id: 'dcae97a2-34fc-4b78-a830-02f8365a7fe2',
        slug: 'quiet-desk',
        name: 'Quiet desk',
      },
    },
    {
      id: '979cedf5-efc7-45ab-8b1f-828ac1b910ca',
      slug: 'cloud-glass-vase',
      title: 'Cloud glass vase',
      description: 'A small piece that catches the light without crowding the room.',
      price_amount: 74,
      price_currency: 'SAR',
      positive_feedback_percent: 95.2,
      orders_30d: 316,
      curator_rating: 4.4,
      hero_image_url: '/lookta-folio-hero.png',
    },
    {
      id: '6420dc3c-7793-4091-b3ef-2203415d8899',
      slug: 'linen-cable-pouch',
      title: 'Linen cable pouch',
      description:
        'Simple order for chargers and earphones in a pouch that does not look overly technical.',
      price_amount: 39,
      price_currency: 'SAR',
      positive_feedback_percent: 97.4,
      orders_30d: 1270,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
    },
  ],
}

function supabaseConfig() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
  return url && key ? { url, key } : null
}

async function signedMediaUrl(storagePath: string): Promise<string | null> {
  const config = supabaseConfig()
  if (!config) return null
  const encodedPath = storagePath
    .split('/')
    .map(encodeURIComponent)
    .join('/')
  const response = await fetch(
    `${config.url}/storage/v1/object/sign/product-media/${encodedPath}`,
    {
      method: 'POST',
      headers: {
        apikey: config.key,
        authorization: `Bearer ${config.key}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({ expiresIn: 3600 }),
      next: { revalidate: 45, tags: ['catalog-media'] },
    },
  )
  if (!response.ok) return null
  const payload = await response.json() as { signedURL?: string }
  return payload.signedURL
    ? new URL(payload.signedURL, config.url).toString()
    : null
}

async function hydrateMedia(product: PublicProduct): Promise<PublicProduct> {
  const heroImageUrl = product.hero_image_url ??
    (product.hero_storage_path
      ? await signedMediaUrl(product.hero_storage_path)
      : null)
  const media = product.media
    ? (await Promise.all(
        product.media.map(async (item) => {
          const url = item.url ||
            (item.storage_path
              ? await signedMediaUrl(item.storage_path)
              : null)
          return url ? { ...item, url } : null
        }),
      )).filter((item): item is NonNullable<typeof item> => item !== null)
    : undefined
  return { ...product, hero_image_url: heroImageUrl, media }
}

async function rpc<T>(
  name: string,
  body: Record<string, unknown>,
): Promise<T | null> {
  const config = supabaseConfig()
  if (!config) return null
  const response = await fetch(`${config.url}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: {
      apikey: config.key,
      authorization: `Bearer ${config.key}`,
      'content-type': 'application/json',
    },
    body: JSON.stringify(body),
    next: { revalidate: 45, tags: ['catalog'] },
  })
  if (!response.ok) {
    console.error(`Catalog RPC ${name} failed`, response.status)
    return null
  }
  return await response.json() as T
}

async function rest<T>(
  table: string,
  parameters: URLSearchParams,
): Promise<T | null> {
  const config = supabaseConfig()
  if (!config) return null
  const response = await fetch(
    `${config.url}/rest/v1/${table}?${parameters.toString()}`,
    {
      headers: {
        apikey: config.key,
        authorization: `Bearer ${config.key}`,
      },
      next: { revalidate: 45, tags: ['catalog'] },
    },
  )
  if (!response.ok) {
    console.error(`Catalog read ${table} failed`, response.status)
    return null
  }
  return await response.json() as T
}

export async function getProducts(locale: Locale): Promise<PublicProduct[]> {
  const products = await rpc<PublicProduct[]>('search_products_locale', {
    p_query: null,
    p_language_code: locale,
    p_category_id: null,
    p_limit: 24,
    p_before_score: null,
    p_before_id: null,
  })
  return products?.length
    ? await Promise.all(products.map(hydrateMedia))
    : demoProducts[locale]
}

export async function getProduct(
  locale: Locale,
  slug: string,
): Promise<PublicProduct | null> {
  const product = await rpc<PublicProduct>('product_detail_locale', {
    p_slug: slug,
    p_language_code: locale,
  })
  return product
    ? await hydrateMedia(product)
    : demoProducts[locale].find((item) => item.slug === slug) ?? null
}

export async function getProductSlugs(): Promise<string[]> {
  const rows = await rest<Array<{ slug: string }>>(
    'products',
    new URLSearchParams({
      select: 'slug',
      status: 'eq.approved',
      limit: '1000',
    }),
  )
  return rows?.map((row) => row.slug) ??
    demoProducts.en.map((product) => product.slug)
}

export async function getEditorialEntity(
  kind: 'categories' | 'collections' | 'product_campaigns',
  locale: Locale,
  slug: string,
): Promise<PublicEntity | null> {
  const select = kind === 'categories'
    ? 'id,slug,default_name'
    : 'id,slug,default_title,default_description,translations'
  const rows = await rest<Array<Record<string, unknown>>>(
    kind,
    new URLSearchParams({ select, slug: `eq.${slug}`, limit: '1' }),
  )
  const row = rows?.[0]
  if (!row) {
    return slug === 'quiet-desk'
      ? {
          id: 'dcae97a2-34fc-4b78-a830-02f8365a7fe2',
          slug,
          title: locale === 'ar' ? 'مكتب هادئ' : 'Quiet desk',
          description: locale === 'ar'
            ? 'أشياء تقلل ضجيج المكتب وتترك مساحة للفكرة.'
            : 'Objects that lower the visual noise and leave room to think.',
        }
      : null
  }
  const translations = row.translations as Record<
    string,
    { title?: string; description?: string }
  > | undefined
  return {
    id: String(row.id),
    slug: String(row.slug),
    title: translations?.[locale]?.title ??
      String(row.default_title ?? row.default_name ?? ''),
    description: translations?.[locale]?.description ??
      String(row.default_description ?? ''),
  }
}

export async function getCurator(
  id: string,
): Promise<{ id: string; display_name: string; bio: string } | null> {
  const rows = await rest<
    Array<{ id: string; display_name: string; bio: string | null }>
  >(
    'profiles',
    new URLSearchParams({
      select: 'id,display_name,bio',
      id: `eq.${id}`,
      limit: '1',
    }),
  )
  return rows?.[0]
    ? { ...rows[0], bio: rows[0].bio ?? '' }
    : id === '3a34346f-0b98-414b-9874-d3ad745fbc27'
      ? { id, display_name: 'Lookta editors', bio: '' }
      : null
}
