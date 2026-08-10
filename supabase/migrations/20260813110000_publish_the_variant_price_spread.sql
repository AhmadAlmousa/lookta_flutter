-- Publish the spread a product's options actually cover.
--
-- `price_amount` is one number, and for a product with six options priced from
-- 194.31 to 309.17 one number is a claim the catalogue cannot support. The
-- detail read now carries `price_low` and `price_high` beside it, converted on
-- exactly the same terms, so the page can say "from" and mean it.
--
-- Both are null when every option costs the same: that product has a price,
-- not a range, and "$76 - $76" would invent a choice the shopper does not
-- have. They are also null for a product with no variants at all, which is
-- most of the catalogue.
--
-- Safe to widen: the shopper detail model reads keys it knows and ignores the
-- rest — `rejectUnknownFields` guards the Edge Function envelopes, not this
-- RPC — so an unpatched client is unaffected rather than broken.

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
    -- The spread, converted on the same terms as the headline. Published only
    -- when the options actually differ: a product whose every option costs the
    -- same has a price, not a range, and rendering "$76 – $76" would invent a
    -- choice the shopper does not have.
    'price_low',
      case
        when product.variant_price_low is null
          or product.variant_price_low = product.variant_price_high
          then null
        when product.price_currency = p_currency_code
          then product.variant_price_low
        when fx.rate is not null
          then round(product.variant_price_low * fx.rate, 2)
        else product.variant_price_low
      end,
    'price_high',
      case
        when product.variant_price_high is null
          or product.variant_price_low = product.variant_price_high
          then null
        when product.price_currency = p_currency_code
          then product.variant_price_high
        when fx.rate is not null
          then round(product.variant_price_high * fx.rate, 2)
        else product.variant_price_high
      end,
    'positive_feedback_percent', product.positive_feedback_percent,
    'orders_30d', product.orders_30d,
    'avg_evaluation_rating', product.avg_evaluation_rating,
    'evaluation_count', product.evaluation_count,
    'curator_rating',
      coalesce(product.admin_rating_override, product.curator_rating),
    'shop_name', product.source_shop_name,
    'category', jsonb_build_object(
      'id', category.id,
      'slug', category.slug,
      'name',
        coalesce(category_translation.name, category.default_name)
    ),
    -- Null when the owner's profile is not publicly readable. Attribution is
    -- the curator's to publish; the product is the catalogue's, so a private
    -- curator must not take an approved product off the public site with it.
    'curator',
      case
        when owner.id is null then null
        else jsonb_build_object(
          'id', owner.id,
          'display_name', owner.display_name,
          'avatar_url', owner.avatar_url
        )
      end,
    'media', coalesce(media.items, '[]'::jsonb),
    'variants', coalesce(variant.items, '[]'::jsonb),
    'specifications', coalesce(specification.items, '[]'::jsonb),
    'tags', coalesce(tag.items, '[]'::jsonb)
  )
  from public.products product
  join public.categories category on category.id = product.category_id
  left join public.profiles owner on owner.id = product.owner_id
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
      -- A hidden image is withheld rather than deleted, so it is the read
      -- model that has to skip it; the row is still there for the editor.
      and not item.is_hidden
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
