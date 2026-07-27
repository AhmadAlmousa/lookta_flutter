#!/usr/bin/env node
// Generates acceptance seed SQL for the hosted catalogue from real AliExpress
// products, so read models and Edge Functions can be exercised end to end.
//
//   node scripts/seed_catalog.mjs > /tmp/seed_catalog.sql
//
// Reads credentials from supabase/.env.local. Titles are machine-translated to
// Arabic through Azure Translator; the English title is kept when translation
// is unavailable. Curator ratings are seed values, not editorial judgements.
import { createHmac } from 'node:crypto';
import { readFileSync } from 'node:fs';

const env = Object.fromEntries(
  readFileSync('supabase/.env.local', 'utf8')
    .split('\n')
    .filter((line) => line.trim() && !line.startsWith('#'))
    .map((line) => {
      const at = line.indexOf('=');
      return [line.slice(0, at).trim(), line.slice(at + 1).trim()];
    }),
);

const OWNER_ID = process.env.SEED_OWNER_ID ??
  'fb946118-770c-441e-98ff-27060dd0f79e';
const PER_CATEGORY = 3;

const categories = [
  { slug: 'audio', en: 'Audio', ar: 'الصوتيات', emoji: '🎧',
    keywords: 'wireless earbuds' },
  { slug: 'home', en: 'Home', ar: 'المنزل', emoji: '🏠',
    keywords: 'kitchen organizer' },
  { slug: 'accessories', en: 'Accessories', ar: 'الإكسسوارات', emoji: '⌚',
    keywords: 'smart watch band' },
  { slug: 'lighting', en: 'Lighting', ar: 'الإضاءة', emoji: '💡',
    keywords: 'led desk lamp' },
];

async function aliExpress(method, parameters) {
  const request = {
    ...parameters,
    app_key: env.ALIEXPRESS_APP_KEY,
    method,
    sign_method: 'sha256',
    timestamp: Date.now().toString(),
  };
  const base = Object.keys(request)
    .sort((a, b) => a.localeCompare(b, 'en'))
    .map((key) => `${key}${request[key]}`)
    .join('');
  request.sign = createHmac('sha256', env.ALIEXPRESS_APP_SECRET)
    .update(base).digest('hex').toUpperCase();

  const response = await fetch(env.ALIEXPRESS_API_ENDPOINT, {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams(request),
  });
  const body = await response.json();
  if (body.error_response) {
    throw new Error(`${method}: ${body.error_response.msg}`);
  }
  const envelope = body[`${method.replaceAll('.', '_')}_response`];
  return envelope?.resp_result?.result ?? {};
}

async function toArabic(titles) {
  const key = env.AZURE_TRANSLATOR_KEY;
  if (!key || titles.length === 0) return titles;
  const endpoint = env.AZURE_TRANSLATOR_ENDPOINT ??
    'https://api.cognitive.microsofttranslator.com';
  try {
    const response = await fetch(
      `${endpoint}/translate?api-version=3.0&from=en&to=ar`,
      {
        method: 'POST',
        headers: {
          'content-type': 'application/json',
          'Ocp-Apim-Subscription-Key': key,
          'Ocp-Apim-Subscription-Region': env.AZURE_TRANSLATOR_REGION ?? '',
        },
        body: JSON.stringify(titles.map((text) => ({ text }))),
      },
    );
    if (!response.ok) return titles;
    const body = await response.json();
    return titles.map((title, index) => body[index]?.translations?.[0]?.text ??
      title);
  } catch {
    return titles;
  }
}

const quote = (value) =>
  value === null || value === undefined
    ? 'null'
    : `'${String(value).replaceAll("'", "''")}'`;

const percent = (value) => {
  const parsed = Number.parseFloat(String(value ?? '').replace('%', ''));
  return Number.isFinite(parsed) ? parsed.toFixed(1) : 'null';
};

function slugify(title, productId) {
  const base = title.toLowerCase().replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '').split('-').slice(0, 6).join('-');
  return `${base || 'product'}-${productId}`;
}

const lines = ['begin;'];

for (const [categoryIndex, category] of categories.entries()) {
  const result = await aliExpress('aliexpress.affiliate.product.query', {
    page_size: String(PER_CATEGORY),
    page_no: '1',
    keywords: category.keywords,
    target_currency: 'USD',
    target_language: 'EN',
    ship_to_country: 'SA',
    tracking_id: env.ALIEXPRESS_TRACKING_ID,
  });
  const products = result.products?.product ?? [];
  const arabicTitles = await toArabic(products.map((p) => p.product_title));

  lines.push(
    '',
    `-- ${category.en}`,
    `insert into public.categories (slug, default_name, emoji, sort_order)`,
    `values (${quote(category.slug)}, ${quote(category.en)}, ` +
      `${quote(category.emoji)}, ${categoryIndex})`,
    `on conflict (slug) do update set default_name = excluded.default_name, ` +
      `emoji = excluded.emoji, sort_order = excluded.sort_order;`,
    `insert into public.category_translations ` +
      `(category_id, language_code, name)`,
    `select id, v.language_code, v.name from public.categories, ` +
      `(values ('ar', ${quote(category.ar)}), ('en', ${quote(category.en)})) ` +
      `as v(language_code, name) where slug = ${quote(category.slug)}`,
    `on conflict (category_id, language_code) do update ` +
      `set name = excluded.name;`,
  );

  for (const [index, product] of products.entries()) {
    const aliId = String(product.product_id);
    const slug = slugify(product.product_title, aliId);
    const media = (product.product_small_image_urls?.string ?? [])
      .filter((url) => url.startsWith('https://')).slice(0, 8);
    const price = product.target_sale_price ?? product.app_sale_price;
    const rating = (3.8 + ((index + categoryIndex) % 5) * 0.25).toFixed(2);

    lines.push(
      `insert into public.products (owner_id, category_id, slug, status, ` +
        `title_ar, description_ar, price_amount, price_currency, ` +
        `ali_product_id, source_url, source_shop_name, source_category, ` +
        `positive_feedback_percent, orders_30d, curator_rating, approved_at)`,
      `select ${quote(OWNER_ID)}, id, ${quote(slug)}, 'approved', ` +
        `${quote(arabicTitles[index])}, '', ${price}, 'USD', ` +
        `${quote(aliId)}, ` +
        `${quote(`https://www.aliexpress.com/item/${aliId}.html`)}, ` +
        `${quote(product.shop_name)}, ` +
        `${quote(product.second_level_category_name)}, ` +
        `${percent(product.evaluate_rate)}, ` +
        `${product.lastest_volume ?? 0}, ${rating}, now() ` +
        `from public.categories where slug = ${quote(category.slug)}`,
      `on conflict (ali_product_id) do update set status = 'approved', ` +
        `title_ar = excluded.title_ar, price_amount = excluded.price_amount, ` +
        `orders_30d = excluded.orders_30d, approved_at = excluded.approved_at;`,
      // Arabic is only written to the product's own columns. An `ar` row here
      // would shadow them in every public read model, hiding later edits.
      `insert into public.product_translations ` +
        `(product_id, language_code, title)`,
      `select id, 'en', ${quote(product.product_title)} ` +
        `from public.products ` +
        `where ali_product_id = ${quote(aliId)}`,
      `on conflict (product_id, language_code) do update ` +
        `set title = excluded.title;`,
      `delete from public.product_media where product_id = ` +
        `(select id from public.products where ` +
        `ali_product_id = ${quote(aliId)});`,
    );
    media.forEach((url, position) => {
      lines.push(
        `insert into public.product_media ` +
          `(product_id, media_type, source_url, sort_order, is_hero)`,
        `select id, 'image', ${quote(url)}, ${position}, ${position === 0} ` +
          `from public.products where ali_product_id = ${quote(aliId)};`,
      );
    });
  }
}

lines.push('', 'commit;');
console.log(lines.join('\n'));
