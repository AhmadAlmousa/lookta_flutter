-- One AliExpress product is one Lookta product, and saying so.
--
-- `products` is unique on both `slug` and `ali_product_id`, and `draftSlug`
-- always ends the slug with the AliExpress identifier, so re-importing a
-- product violates both. What the curator saw was whichever one Postgres
-- reached first:
--
--   duplicate key value violates unique constraint "products_slug_key"
--
-- which names a column, not a situation. It does not say the product is
-- already in the catalogue, does not say who holds it, and does not say what
-- to do instead — and it explains the most confusing case least, because when
-- another curator owns the existing draft, row-level security means this
-- curator cannot see the thing they just collided with.
--
-- So the collision is now found before the insert rather than reported after
-- it. The lookup reads through row-level security, which is deliberate and is
-- the whole reason the answer is worth giving: it has to see a product this
-- caller cannot.
--
-- The identifier travels in `detail` only when the caller owns the existing
-- product, because that is the only case where it is actionable — the editor
-- route it feeds refuses a product belonging to someone else, and a link that
-- leads to a refusal is worse than no link.
--
-- Everything else here is the previous definition unchanged.
create or replace function public.create_product_draft(
  p_slug text,
  p_category_id uuid,
  p_template_id uuid,
  p_title_ar text,
  p_ali_product_id text,
  p_source_url text,
  p_description_ar text default ''::text,
  p_media jsonb default '[]'::jsonb,
  p_variants jsonb default '[]'::jsonb,
  p_source_payload jsonb default null::jsonb,
  p_price_amount numeric default null::numeric,
  p_price_currency text default null::text,
  p_positive_feedback_percent numeric default null::numeric,
  p_orders_30d integer default null::integer,
  p_avg_evaluation_rating numeric default null::numeric,
  p_evaluation_count integer default null::integer
)
returns public.products
language plpgsql
security definer
set search_path to ''
as $function$
declare
  created public.products;
  existing public.products;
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

  -- Both unique columns are checked together because both mean the same
  -- thing, and answering for only one would leave the other to surface as the
  -- raw constraint message this function exists to replace.
  select *
  into existing
  from public.products
  where ali_product_id = trim(p_ali_product_id)
     or slug = p_slug
  limit 1;

  if found then
    if existing.owner_id = (select auth.uid()) then
      raise exception using
        errcode = '23505',
        message = 'You have already imported this product. Open your existing '
          || 'draft instead of creating a second one.',
        detail = existing.id::text,
        hint = 'product_already_imported_by_caller';
    else
      raise exception using
        errcode = '23505',
        message = 'Another curator has already imported this product. Ask an '
          || 'administrator to reassign it rather than importing it twice.',
        hint = 'product_already_imported';
    end if;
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
$function$;
