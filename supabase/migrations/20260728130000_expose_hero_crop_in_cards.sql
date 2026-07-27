-- Publishes the hero image's crop to the card read models.
--
-- `product_detail_locale` already returned each image's `crop_metadata`. Cards
-- carried only the hero URL, so a curator's framing showed on the product page
-- and not on the card that led to it. Each function below changes by one key.

create or replace function public.product_card_locale(
  p_product_id uuid,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR'
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    'id', product.id,
    'slug', product.slug,
    'title', coalesce(translation.title, product.title_ar),
    'description',
      coalesce(translation.description, product.description_ar),
    'category_id', category.id,
    'category_name',
      coalesce(category_translation.name, category.default_name),
    'price_amount',
      case
        when product.price_currency = p_currency_code
          then product.price_amount
        when fx.rate is not null
          then round(product.price_amount * fx.rate, 2)
        else product.price_amount
      end,
    'price_currency',
      case
        when product.price_currency = p_currency_code or fx.rate is not null
          then p_currency_code
        else product.price_currency
      end,
    'positive_feedback_percent', product.positive_feedback_percent,
    'orders_30d', product.orders_30d,
    'curator_rating',
      coalesce(product.admin_rating_override, product.curator_rating),
    'discovery_score', product.discovery_score,
    'hero_image_url', hero.source_url,
    'hero_storage_path', hero.storage_path,
    'hero_crop', hero.crop_metadata,
    'tags', coalesce(tag.items, '[]'::jsonb)
  )
  from public.products product
  join public.categories category on category.id = product.category_id
  left join public.product_translations translation
    on translation.product_id = product.id
   and translation.language_code = p_language_code
  left join public.category_translations category_translation
    on category_translation.category_id = category.id
   and category_translation.language_code = p_language_code
  left join public.fx_rates fx
    on fx.base_currency = product.price_currency
   and fx.quote_currency = p_currency_code
   and fx.expires_at > now()
  left join lateral (
    select media.source_url, media.storage_path, media.crop_metadata
    from public.product_media media
    where media.product_id = product.id
    order by media.is_hero desc, media.sort_order, media.id
    limit 1
  ) hero on true
  left join lateral (
    select jsonb_agg(tag.slug order by tag.slug) as items
    from public.product_tags membership
    join public.tags tag on tag.id = membership.tag_id
    where membership.product_id = product.id
  ) tag on true
  where product.id = p_product_id
    and product.status = 'approved';
$$;


create or replace function public.products_by_ids_locale(
  p_product_ids uuid[],
  p_language_code text default 'ar'
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'id', product.id,
        'slug', product.slug,
        'title', coalesce(translation.title, product.title_ar),
        'description',
          coalesce(translation.description, product.description_ar),
        'price_amount', product.price_amount,
        'price_currency', product.price_currency,
        'positive_feedback_percent',
          product.positive_feedback_percent,
        'orders_30d', product.orders_30d,
        'curator_rating',
          coalesce(product.admin_rating_override, product.curator_rating),
        'hero_image_url', hero.source_url,
        'hero_storage_path', hero.storage_path,
        'hero_crop', hero.crop_metadata
      )
      order by requested.ordinality
    ),
    '[]'::jsonb
  )
  from unnest(p_product_ids) with ordinality requested(id, ordinality)
  join public.products product
    on product.id = requested.id
   and product.status = 'approved'
  left join public.product_translations translation
    on translation.product_id = product.id
   and translation.language_code = p_language_code
  left join lateral (
    select
      media.source_url,
      media.storage_path,
      media.crop_metadata
    from public.product_media media
    where media.product_id = product.id
    order by media.is_hero desc, media.sort_order, media.id
    limit 1
  ) hero on true;
$$;


create or replace function public.search_products_locale(
  p_query text default null,
  p_language_code text default 'ar',
  p_category_id uuid default null,
  p_limit integer default 24,
  p_before_score numeric default null,
  p_before_id uuid default null
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(result.payload order by result.discovery_score desc, result.id),
    '[]'::jsonb
  )
  from (
    select
      product.id,
      product.discovery_score,
      jsonb_build_object(
        'id', product.id,
        'slug', product.slug,
        'title', coalesce(translation.title, product.title_ar),
        'description',
          coalesce(translation.description, product.description_ar),
        'category_id', product.category_id,
        'category_name',
          coalesce(category_translation.name, category.default_name),
        'price_amount', product.price_amount,
        'price_currency', product.price_currency,
        'positive_feedback_percent',
          product.positive_feedback_percent,
        'orders_30d', product.orders_30d,
        'curator_rating',
          coalesce(product.admin_rating_override, product.curator_rating),
        'discovery_score', product.discovery_score,
        'hero_image_url', hero.source_url,
        'hero_storage_path', hero.storage_path,
        'hero_crop', hero.crop_metadata
      ) as payload
    from public.products product
    join public.categories category on category.id = product.category_id
    left join public.product_translations translation
      on translation.product_id = product.id
     and translation.language_code = p_language_code
    left join public.category_translations category_translation
      on category_translation.category_id = category.id
     and category_translation.language_code = p_language_code
    left join lateral (
      select media.source_url, media.storage_path, media.crop_metadata
      from public.product_media media
      where media.product_id = product.id
      order by media.is_hero desc, media.sort_order, media.id
      limit 1
    ) hero on true
    where product.status = 'approved'
      and (p_category_id is null or product.category_id = p_category_id)
      and (
        nullif(trim(p_query), '') is null
        or position(
          lower(trim(p_query))
          in lower(
            coalesce(translation.title, product.title_ar) || ' ' ||
            coalesce(translation.description, product.description_ar)
          )
        ) > 0
      )
      and (
        p_before_score is null
        or (product.discovery_score, product.id)
          < (p_before_score, p_before_id)
      )
    order by
      product.is_discovery_pinned desc,
      product.discovery_score desc,
      product.id
    limit least(greatest(p_limit, 1), 48)
  ) result;
$$;

-- `product_detail_locale` lives in `04_public_discovery.sql` with the other
-- currency-aware public read models; it needs the `fx_rates` join defined
-- alongside `product_card_locale`.

