-- D6: the provider's own rating, and how many buyers stand behind it.
--
-- AliExpress reports an average review score and an evaluation count for a
-- product. Lookta has been importing neither, so the product page could show
-- a shopper the store's positive-feedback percentage and its 30-day order
-- volume but not the one figure a shopper actually looks for. Both are frozen
-- source facts, recorded once at import beside `positive_feedback_percent`
-- and `orders_30d`, and never editable afterwards: a curator may not revise
-- what the provider said.
--
-- **The average is the provider's, never Lookta's.** `curator_rating` is an
-- editorial judgement made by a named person and keeps its own card on the
-- product page; this is an aggregate of strangers on another marketplace.
-- The column comments say so, because a later reader deciding to "merge the
-- two ratings" would be destroying the distinction the product is built on.
--
-- Three things this migration ran into that are worth writing down.
--
--   1. **A defaulted parameter overloads; it does not replace.** Postgres
--      identifies a function by its full argument-type list, so
--      `create or replace` with two extra defaulted arguments would have left
--      the fourteen-argument `create_product_draft` in place beside the new
--      sixteen-argument one. Every existing fourteen-argument call would then
--      keep resolving to the old function — silently, because an exact match
--      beats a defaulted one — and PostgREST would have two candidates for
--      one name. The old signature is therefore dropped first, in that order,
--      exactly as `20260803090000` did when it appended `p_variants`.
--
--   2. **These two columns get a writer, which their neighbours never had.**
--      `create_product_draft` puts `p_positive_feedback_percent` and
--      `p_orders_30d` into `ali_product_snapshots`, **not** into `products`,
--      so no imported product has ever carried either on the row the detail
--      payload reads. The values live on `products` today only because
--      `scripts/seed_catalog.mjs` wrote them there directly — checked, not
--      assumed: of 14 rows, 4 carry feedback and 12 carry orders, and every
--      one of those is seeded.
--
--      The two columns here are written into `products` by the RPC, so a
--      curator-imported product will carry a rating while the two fields
--      beside it stay null. That asymmetry is deliberate for now: routing
--      the older pair onto `products` too would change what
--      `ali_product_snapshots` means as the frozen drift baseline, and that
--      is a separate decision this migration does not make.
--
--   3. **The declarative grant named a function that no longer exists.**
--      `schemas/05_policies_and_grants.sql` still granted the nine-argument
--      `create_product_draft` — the spelling from July, before
--      `p_source_payload` and the frozen source facts were appended. That
--      file is not applied by `supabase db reset`, which is why nothing had
--      caught it; it is corrected alongside this migration.
--
-- Values are clamped on write the way the snapshot columns are — a provider
-- oddity must not fail an otherwise good import — while the column checks
-- stay strict, so any other writer that appears later is refused rather than
-- quietly corrected. Null is preserved as null: "nobody has rated this" and
-- "rated zero" are different claims and only one of them is defamatory.
--
-- Deliberately **not** added to `ali_product_snapshots`,
-- `ali_product_observations` or `ali-sync`'s `DriftField` list. Drift
-- detection over these two figures is a separate decision; a review count
-- that rises every day would make every product look drifted.
--
-- Mirrors supabase/schemas/01_identity_catalog.sql,
-- supabase/schemas/04_functions.sql and
-- supabase/schemas/04_public_discovery.sql.

alter table public.products
  add column avg_evaluation_rating numeric(2, 1) check (
    avg_evaluation_rating is null
    or avg_evaluation_rating between 0 and 5
  ),
  add column evaluation_count integer check (
    evaluation_count is null or evaluation_count >= 0
  );

comment on column public.products.avg_evaluation_rating is
  'AliExpress shopper rating out of 5. It is the provider''s average of '
  'what its own buyers said; it is never Lookta''s Curator rating and must '
  'never be labelled as one.';
comment on column public.products.evaluation_count is
  'How many AliExpress evaluations that provider average is drawn from; '
  'never label this as orders, and never as Lookta reviews.';

drop function if exists public.create_product_draft(
  text, uuid, uuid, text, text, text, text, jsonb, jsonb,
  jsonb, numeric, text, numeric, integer
);

create or replace function public.create_product_draft(
  p_slug text,
  p_category_id uuid,
  p_template_id uuid,
  p_title_ar text,
  p_ali_product_id text,
  p_source_url text,
  p_description_ar text default '',
  p_media jsonb default '[]'::jsonb,
  p_variants jsonb default '[]'::jsonb,
  p_source_payload jsonb default null,
  p_price_amount numeric default null,
  p_price_currency text default null,
  p_positive_feedback_percent numeric default null,
  p_orders_30d integer default null,
  p_avg_evaluation_rating numeric default null,
  p_evaluation_count integer default null
)
returns public.products
language plpgsql
security definer
set search_path = ''
as $$
declare
  created public.products;
begin
  perform private.assert_curator();

  if not private.slug_is_valid(p_slug) then
    raise exception using
      errcode = '22023',
      message = 'The product slug is invalid.';
  end if;

  if p_source_url !~ '^https://([^/@]+\.)?aliexpress\.(com|us)/' then
    raise exception using
      errcode = '22023',
      message = 'The source URL must use an approved AliExpress HTTPS host.';
  end if;

  if jsonb_typeof(p_media) <> 'array'
      or jsonb_array_length(p_media) > 24 then
    raise exception using
      errcode = '22023',
      message = 'Media must be an array containing at most 24 items.';
  end if;

  if jsonb_typeof(p_variants) <> 'array'
      or jsonb_array_length(p_variants) > 100 then
    raise exception using
      errcode = '22023',
      message = 'Variants must be an array containing at most 100 items.';
  end if;

  -- An object or nothing. A snapshot that is an array or a bare string is a
  -- caller bug, and storing it would make the drift comparison unreadable
  -- rather than merely empty.
  if p_source_payload is not null
      and jsonb_typeof(p_source_payload) <> 'object' then
    raise exception using
      errcode = '22023',
      message = 'The source payload must be an object.';
  end if;

  if p_template_id is null then
    select id
    into p_template_id
    from public.templates
    where category_id = p_category_id
      and is_active
      and archived_at is null;
  elsif not exists (
    select 1
    from public.templates
    where id = p_template_id
      and category_id = p_category_id
      and is_active
      and archived_at is null
  ) then
    raise exception using
      errcode = '23514',
      message = 'The selected template is not active for this category.';
  end if;

  insert into public.products (
    owner_id,
    category_id,
    template_id,
    slug,
    title_ar,
    description_ar,
    ali_product_id,
    source_url,
    avg_evaluation_rating,
    evaluation_count
  )
  values (
    (select auth.uid()),
    p_category_id,
    p_template_id,
    p_slug,
    trim(p_title_ar),
    coalesce(p_description_ar, ''),
    trim(p_ali_product_id),
    p_source_url,
    -- Clamped rather than refused, like the snapshot columns below: a
    -- provider oddity must not fail an otherwise good import. Null stays
    -- null, because "no rating yet" and "rated zero" are different claims.
    case
      when p_avg_evaluation_rating is not null
      then least(greatest(p_avg_evaluation_rating, 0), 5)
    end,
    case
      when p_evaluation_count is not null
      then greatest(p_evaluation_count, 0)
    end
  )
  returning * into created;

  insert into public.product_media (
    product_id,
    source_url,
    storage_path,
    sort_order,
    is_hero,
    crop_metadata,
    provenance
  )
  select
    created.id,
    item.source_url,
    item.storage_path,
    item.sort_order,
    item.is_hero,
    item.crop_metadata,
    item.provenance
  from jsonb_to_recordset(p_media) as item(
    source_url text,
    storage_path text,
    sort_order integer,
    is_hero boolean,
    crop_metadata jsonb,
    provenance jsonb
  );

  insert into public.product_variants (
    product_id,
    source_variant_id,
    default_label,
    translated_labels,
    image_url,
    price_amount,
    price_currency,
    source_metadata,
    sort_order,
    is_available
  )
  select
    created.id,
    item.source_variant_id,
    item.default_label,
    coalesce(item.translated_labels, '{}'::jsonb),
    item.image_url,
    item.price_amount,
    item.price_currency,
    coalesce(item.source_metadata, '{}'::jsonb),
    item.sort_order,
    item.is_available
  from jsonb_to_recordset(p_variants) as item(
    source_variant_id text,
    default_label text,
    translated_labels jsonb,
    image_url text,
    price_amount numeric,
    price_currency text,
    source_metadata jsonb,
    sort_order integer,
    is_available boolean
  );

  -- The frozen record of what the provider said when this curator accepted
  -- the product. Skipped entirely when no payload was supplied, so an import
  -- made without a Dropshipping grant creates a product with no baseline
  -- rather than a baseline of nothing that drift would read as real.
  if p_source_payload is not null then
    insert into public.ali_product_snapshots (
      product_id,
      source_payload,
      price_amount,
      price_currency,
      positive_feedback_percent,
      orders_30d,
      accepted_by
    )
    values (
      created.id,
      p_source_payload,
      -- Every one of these columns is constrained, and a provider oddity must
      -- not fail an otherwise good import. Each is therefore dropped to null
      -- rather than refused — and null rather than zero, because a snapshot
      -- claiming 0% positive feedback would libel the store, while an absent
      -- one simply has nothing to compare against.
      case when p_price_amount >= 0 then p_price_amount end,
      case
        when private.is_currency(upper(p_price_currency))
        then upper(p_price_currency)
      end,
      case
        when p_positive_feedback_percent is not null
        then least(greatest(p_positive_feedback_percent, 0), 100)
      end,
      case when p_orders_30d is not null then greatest(p_orders_30d, 0) end,
      (select auth.uid())
    );
  end if;

  insert into public.product_revisions (
    product_id,
    revision,
    actor_id,
    snapshot
  )
  values (
    created.id,
    created.editor_revision,
    (select auth.uid()),
    to_jsonb(created)
  );

  return created;
end;
$$;

revoke all on function public.create_product_draft(
  text, uuid, uuid, text, text, text, text, jsonb, jsonb,
  jsonb, numeric, text, numeric, integer, numeric, integer
) from public, anon;
grant execute on function public.create_product_draft(
  text, uuid, uuid, text, text, text, text, jsonb, jsonb,
  jsonb, numeric, text, numeric, integer, numeric, integer
) to authenticated, service_role;

-- The detail payload is the only read model that gains the two keys. A card
-- carrying a fourth figure is noise, so `product_card_locale`,
-- `catalog_search_locale` and `home_sections_locale` are left alone.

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
