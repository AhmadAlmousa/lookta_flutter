-- D4: an import records what the provider said, so drift has a baseline.
--
-- `ali_product_snapshots` has existed since 23 July and **nothing has ever
-- written it** — confirmed empty in production. `ali-live` reads it on every
-- product view to decide whether the price has fallen, so the price-drop pill
-- decision 19 specified could never once have fired: there was no snapshot to
-- compare against. The row was always meant to be written at import, which is
-- the only moment a curator accepts a price as the baseline.
--
-- It lands inside `create_product_draft` rather than in the client because
-- that is already the one transaction creating a product, its media and its
-- variants together. A second write from the client could leave a product
-- with no baseline if it failed, and `ali_product_snapshots` is not writable
-- by a curator anyway.
--
-- **The body below is the live definition plus the snapshot insert**, not the
-- one in `schemas/04_functions.sql`. That file had drifted: it names
-- `curator_id` for a column called `owner_id`, drops the `trim()` on the
-- title and the provider identifier, and raises `22023` where production
-- raises `23514`. Rewriting from it would have reverted production to a
-- version that cannot insert a product at all.

drop function if exists public.create_product_draft(
  text, uuid, uuid, text, text, text, text, jsonb, jsonb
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
  p_orders_30d integer default null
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
    source_url
  )
  values (
    (select auth.uid()),
    p_category_id,
    p_template_id,
    p_slug,
    trim(p_title_ar),
    coalesce(p_description_ar, ''),
    trim(p_ali_product_id),
    p_source_url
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
  jsonb, numeric, text, numeric, integer
) from public, anon;
grant execute on function public.create_product_draft(
  text, uuid, uuid, text, text, text, text, jsonb, jsonb,
  jsonb, numeric, text, numeric, integer
) to authenticated, service_role;
