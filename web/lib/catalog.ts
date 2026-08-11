import type { Locale } from './i18n'
import type { Market } from './market'
import { defaultMarket } from './market'

export interface PublicProduct {
  id: string
  slug: string
  title: string
  description: string
  price_amount: number | null
  price_currency: string | null
  positive_feedback_percent: number | null
  orders_30d: number | null
  curator_rating: number | null
  hero_image_url?: string | null
  hero_storage_path?: string | null
  hero_crop?: unknown
  tags?: Array<{ slug: string; name: string }>
  media?: Array<{
    id: string
    url: string
    storage_path?: string | null
    is_hero: boolean
    crop?: unknown
  }>
}

export interface PublicProductDetail extends PublicProduct {
  editorial_reason?: string | null
  // AliExpress's own shopper rating and how many buyers left one. Detail-only
  // on purpose: a fourth figure on a product card is noise, and this pair only
  // means anything read together.
  avg_evaluation_rating?: number | null
  evaluation_count?: number | null
  pros?: string[] | null
  cons?: string[] | null
  use_cases?: string[] | null
  shop_name?: string | null
  specifications?: Array<{
    key: string
    label: string
    value: string | null
    unit: string | null
  }>
  curator?: { id: string; display_name: string; avatar_url?: string | null }
  category?: { id: string; slug: string; name: string }
}

/** One composed block of the published Home layout. */
export interface HomeBlock {
  id: string
  title: string
  description: string
  /** What the block points at: `category`, `query`, `product`, and so on. */
  kind: string
  /** How it draws: `tile`, `rail`, `grid`, `banner`, and the rest. */
  presentation: string
  column_span: number
  row_span: number
  destination: string | null
  media?: { image_url?: string | null; destination?: string | null } | null
  style?: Record<string, unknown> | null
  products: PublicProduct[]
}

/** The four editorial destinations, in the shape their read models return. */
export interface EditorialPageData {
  id?: string
  title: string
  description: string
  avatar_url?: string | null
  products: PublicProduct[]
  total_count: number
}

export type EditorialKind = 'category' | 'collection' | 'campaign' | 'curator'

interface EntityResponse {
  id?: string
  title: string
  description: string
  avatar_url?: string | null
  page: { items: PublicProduct[]; total_count: number }
}

const demoProducts: Record<Locale, PublicProductDetail[]> = {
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
      avg_evaluation_rating: 4.8,
      evaluation_count: 2526,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
      pros: ['إضاءة لا تُتعب العين', 'مساحة صغيرة على المكتب'],
      cons: ['لا يميل إلى الخلف'],
      tags: [{ slug: 'quiet-light', name: 'ضوء هادئ' }],
      media: [
        {
          id: 'hero',
          url: '/lookta-folio-hero.png',
          is_hero: true,
        },
      ],
      curator: {
        id: '3a34346f-0b98-414b-9874-d3ad745fbc27',
        display_name: 'فريق لقطة',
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
      avg_evaluation_rating: 4.8,
      evaluation_count: 948,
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
      avg_evaluation_rating: 4.9,
      evaluation_count: 3810,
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
      avg_evaluation_rating: 4.8,
      evaluation_count: 2526,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
      pros: ['Light that does not tire the eye', 'Keeps its footprint small'],
      cons: ['The arm does not tilt back'],
      tags: [{ slug: 'quiet-light', name: 'Quiet light' }],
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
      avg_evaluation_rating: 4.8,
      evaluation_count: 948,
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
      avg_evaluation_rating: 4.9,
      evaluation_count: 3810,
      curator_rating: 4.5,
      hero_image_url: '/lookta-folio-hero.png',
    },
  ],
}

const demoCategory: Record<Locale, { slug: string; title: string; description: string }> = {
  ar: {
    slug: 'quiet-desk',
    title: 'مكتب هادئ',
    description: 'أشياء تقلل ضجيج المكتب وتترك مساحة للفكرة.',
  },
  en: {
    slug: 'quiet-desk',
    title: 'Quiet desk',
    description: 'Objects that lower the visual noise and leave room to think.',
  },
}

function supabaseConfig() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
  return url && key ? { url, key } : null
}

/** Whether this deployment reads a real catalogue rather than the fixtures. */
export function isConfigured(): boolean {
  return supabaseConfig() !== null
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

async function hydrateMedia<T extends PublicProduct>(product: T): Promise<T> {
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

export async function getProducts(
  locale: Locale,
  market: Market = defaultMarket,
): Promise<PublicProduct[]> {
  const page = await rpc<{ items: PublicProduct[] }>('catalog_search_locale', {
    p_language_code: locale,
    p_currency_code: market.currency,
    p_sort: 'trending',
    p_limit: 12,
    p_offset: 0,
  })
  // An authoritative empty catalogue stays empty; the fixtures exist for a
  // build with no Supabase configuration at all, not to mask a live gap.
  if (!page) return isConfigured() ? [] : demoProducts[locale]
  return await Promise.all(page.items.map(hydrateMedia))
}

export interface PublicCategory {
  id: string
  slug: string
  name: string
  emoji?: string | null
  product_count: number
}

/**
 * The published Home layout for this market, as composed blocks.
 *
 * Same function the Flutter client reads, and the same resolution behind it:
 * the layout authored for the shopper's country, else the default every
 * unauthored market falls back to, else nothing. An empty array is a Home
 * nobody has composed rather than a failure, and the page keeps its own
 * editorial sections in that case.
 */
export async function getHomeBlocks(
  locale: Locale,
  market: Market = defaultMarket,
): Promise<HomeBlock[]> {
  const home = await rpc<{ sections: HomeBlock[] }>('home_sections_locale', {
    p_language_code: locale,
    p_currency_code: market.currency,
    p_country_code: market.country,
  })
  return home?.sections ?? []
}

/** Visible categories, for the home page's destinations. */
export async function getCategories(
  locale: Locale,
  market: Market = defaultMarket,
): Promise<PublicCategory[]> {
  const sections = await rpc<{ categories: PublicCategory[] }>(
    'home_sections_locale',
    {
      p_language_code: locale,
      p_currency_code: market.currency,
      p_country_code: market.country,
    },
  )
  if (!sections) {
    return isConfigured()
      ? []
      : [{
          id: 'dcae97a2-34fc-4b78-a830-02f8365a7fe2',
          slug: demoCategory[locale].slug,
          name: demoCategory[locale].title,
          product_count: demoProducts[locale].length,
        }]
  }
  return sections.categories.filter((category) => category.product_count > 0)
}

export async function getProduct(
  locale: Locale,
  slug: string,
  market: Market = defaultMarket,
): Promise<PublicProductDetail | null> {
  const product = await rpc<PublicProductDetail>('product_detail_locale', {
    p_slug: slug,
    p_language_code: locale,
    p_currency_code: market.currency,
  })
  if (product) return await hydrateMedia(product)
  return isConfigured()
    ? null
    : demoProducts[locale].find((item) => item.slug === slug) ?? null
}

export async function getRelatedProducts(
  productId: string,
  locale: Locale,
  market: Market = defaultMarket,
): Promise<PublicProduct[]> {
  const items = await rpc<PublicProduct[]>('related_products_locale', {
    p_product_id: productId,
    p_language_code: locale,
    p_currency_code: market.currency,
    p_limit: 4,
  })
  if (!items?.length) return []
  return await Promise.all(items.map(hydrateMedia))
}

const editorialReads: Record<EditorialKind, { rpc: string; parameter: string }> = {
  category: { rpc: 'category_facets_locale', parameter: 'p_category_slug' },
  collection: { rpc: 'collection_public_locale', parameter: 'p_collection_slug' },
  campaign: { rpc: 'campaign_public_locale', parameter: 'p_campaign_slug' },
  curator: { rpc: 'curator_public', parameter: 'p_curator_id' },
}

/**
 * One editorial destination and the products that actually belong to it.
 *
 * Each kind has its own server read model, which is what applies publication
 * windows, visibility, and membership — so a scheduled campaign or a private
 * curator is absent here rather than filtered in the page.
 */
export async function getEditorialPage(
  kind: EditorialKind,
  key: string,
  locale: Locale,
  market: Market = defaultMarket,
): Promise<EditorialPageData | null> {
  const read = editorialReads[kind]
  const entity = await rpc<EntityResponse>(read.rpc, {
    [read.parameter]: key,
    p_language_code: locale,
    p_currency_code: market.currency,
    p_limit: 24,
    p_offset: 0,
  })
  if (!entity) {
    return isConfigured() ? null : demoEditorialPage(kind, key, locale)
  }
  return {
    id: entity.id,
    title: entity.title,
    description: entity.description,
    avatar_url: entity.avatar_url,
    products: await Promise.all(entity.page.items.map(hydrateMedia)),
    total_count: entity.page.total_count,
  }
}

function demoEditorialPage(
  kind: EditorialKind,
  key: string,
  locale: Locale,
): EditorialPageData | null {
  if (kind === 'curator') {
    const curator = demoProducts[locale][0].curator
    if (!curator || curator.id !== key) return null
    return {
      title: curator.display_name,
      description: locale === 'ar'
        ? 'مختارات موثقة بعين تحريرية هادئة.'
        : 'Verified finds, selected with a quieter editorial eye.',
      products: demoProducts[locale],
      total_count: demoProducts[locale].length,
    }
  }
  const category = demoCategory[locale]
  if (kind !== 'category' || key !== category.slug) return null
  return {
    title: category.title,
    description: category.description,
    products: demoProducts[locale],
    total_count: demoProducts[locale].length,
  }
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

/**
 * Public keys for the editorial routes, for the sitemap.
 *
 * Row-level security already limits each table to what an anonymous reader
 * may see; the explicit filters keep an unpublished campaign or a private
 * curator out of the sitemap even so.
 */
export async function getEditorialKeys(
  kind: EditorialKind,
): Promise<string[]> {
  switch (kind) {
    case 'category': {
      const rows = await rest<Array<{ slug: string }>>(
        'categories',
        new URLSearchParams({
          select: 'slug',
          is_visible: 'is.true',
          limit: '200',
        }),
      )
      return rows?.map((row) => row.slug) ?? [demoCategory.en.slug]
    }
    case 'collection': {
      const rows = await rest<Array<{ slug: string }>>(
        'collections',
        new URLSearchParams({
          select: 'slug',
          is_active: 'is.true',
          limit: '200',
        }),
      )
      return rows?.map((row) => row.slug) ?? []
    }
    case 'campaign': {
      const rows = await rest<Array<{ slug: string }>>(
        'product_campaigns',
        new URLSearchParams({
          select: 'slug',
          status: 'eq.published',
          limit: '200',
        }),
      )
      return rows?.map((row) => row.slug) ?? []
    }
    case 'curator': {
      const rows = await rest<Array<{ id: string }>>(
        'profiles',
        new URLSearchParams({
          select: 'id',
          is_public: 'is.true',
          is_active: 'is.true',
          role: 'in.(curator,administrator)',
          limit: '200',
        }),
      )
      return rows?.map((row) => row.id) ?? []
    }
  }
}
