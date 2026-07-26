-- Currency-aware public product detail plus an internal related-products rail.
--
-- `product_detail_locale` gains `p_currency_code` so the product page converts
-- prices through `fx_rates` exactly as `product_card_locale` already does.
-- The old two-argument function is dropped rather than overloaded: two
-- functions differing only by a defaulted trailing argument would make every
-- existing two-argument call ambiguous.

drop function if exists public.product_detail_locale(text, text);

-- Localized, currency-aware product detail for the public product page.
--
-- Replaces the earlier two-argument version. The currency argument was added
-- as a drop-and-replace rather than a defaulted overload because two
-- `product_detail_locale` functions differing only by a defaulted trailing
-- argument make every two-argument call ambiguous.
create or replace function public.product_detail_locale(
  p_slug text,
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
    'description', coalesce(translation.description, product.description_ar),
    'editorial_reason',
      coalesce(translation.editorial_reason, product.editorial_reason_ar),
    'pros', coalesce(translation.pros, product.pros),
    'cons', coalesce(translation.cons, product.cons),
    'use_cases', coalesce(translation.use_cases, product.use_cases),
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
    'shop_name', product.source_shop_name,
    'category', jsonb_build_object(
      'id', category.id,
      'slug', category.slug,
      'name',
        coalesce(category_translation.name, category.default_name)
    ),
    'curator', jsonb_build_object(
      'id', owner.id,
      'display_name', owner.display_name,
      'avatar_url', owner.avatar_url
    ),
    'media', coalesce(media.items, '[]'::jsonb),
    'variants', coalesce(variant.items, '[]'::jsonb),
    'specifications', coalesce(specification.items, '[]'::jsonb),
    'tags', coalesce(tag.items, '[]'::jsonb)
  )
  from public.products product
  join public.categories category on category.id = product.category_id
  join public.profiles owner on owner.id = product.owner_id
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
  -- The frozen `ali_product_snapshots` row is deliberately not joined here.
  -- It is owner/admin-only (it carries the raw provider payload), so an
  -- anonymous caller of this `security invoker` function would silently read
  -- nulls. The price-drop comparison is returned by `ali-live` instead, which
  -- runs with service-role access and already owns live market context.
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'id', item.id,
        'type', item.media_type,
        'url', item.source_url,
        'storage_path', item.storage_path,
        'is_hero', item.is_hero,
        'crop', item.crop_metadata,
        'provenance', item.provenance
      )
      order by item.sort_order, item.id
    ) as items
    from public.product_media item
    where item.product_id = product.id
  ) media on true
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'id', item.id,
        'label', coalesce(
          item.translated_labels ->> p_language_code,
          item.default_label
        ),
        'image_url', item.image_url,
        'price_amount',
          case
            when item.price_amount is null then null
            when item.price_currency = p_currency_code
              then item.price_amount
            when variant_fx.rate is not null
              then round(item.price_amount * variant_fx.rate, 2)
            else item.price_amount
          end,
        'price_currency',
          case
            when item.price_currency = p_currency_code
              or variant_fx.rate is not null
              then p_currency_code
            else item.price_currency
          end,
        'is_available', item.is_available
      )
      order by item.sort_order, item.id
    ) as items
    from public.product_variants item
    left join public.fx_rates variant_fx
      on variant_fx.base_currency = item.price_currency
     and variant_fx.quote_currency = p_currency_code
     and variant_fx.expires_at > now()
    where item.product_id = product.id
  ) variant on true
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'key', field.field_key,
        'label', coalesce(field_translation.label, field.default_label),
        'value', item.canonical_value,
        'unit', field.unit
      )
      order by field.sort_order, field.id
    ) as items
    from public.product_specs item
    join public.template_fields field on field.id = item.field_id
    left join public.template_field_translations field_translation
      on field_translation.field_id = field.id
     and field_translation.language_code = p_language_code
    where item.product_id = product.id
  ) specification on true
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'slug', item.slug,
        'name', coalesce(
          item.translations ->> p_language_code,
          item.default_name
        )
      )
      order by item.default_name
    ) as items
    from public.product_tags membership
    join public.tags item on item.id = membership.tag_id
    where membership.product_id = product.id
  ) tag on true
  where product.slug = p_slug
    and product.status = 'approved';
$$;

-- Approved Lookta products related to `p_product_id`, for the product-page
-- rail. Related products are always internal catalogue entries, never
-- provider recommendations.
create or replace function public.related_products_locale(
  p_product_id uuid,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 8
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    (
      select jsonb_agg(
        public.product_card_locale(
          related.id,
          p_language_code,
          p_currency_code
        )
        order by related.position
      )
      from (
        select
          candidate.id,
          row_number() over (
            order by
              candidate.is_discovery_pinned desc,
              candidate.discovery_score desc,
              candidate.id
          ) as position
        from public.products candidate
        where candidate.status = 'approved'
          and candidate.id <> p_product_id
          and candidate.category_id = (
            select category_id
            from public.products
            where id = p_product_id
              and status = 'approved'
          )
        limit least(greatest(p_limit, 1), 24)
      ) related
    ),
    '[]'::jsonb
  );
$$;

grant execute on function public.product_detail_locale(text, text, text)
to anon, authenticated;
grant execute on function public.related_products_locale(
  uuid,
  text,
  text,
  integer
)
to anon, authenticated;
