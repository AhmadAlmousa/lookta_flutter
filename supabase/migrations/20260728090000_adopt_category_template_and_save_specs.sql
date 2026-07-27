-- Adopt the category active template on draft create and save, and let a
-- curator write structured specifications through the workflow RPC.
--
-- Mirrors supabase/schemas/04_functions.sql.

create or replace function public.create_product_draft(
  p_slug text,
  p_category_id uuid,
  p_template_id uuid,
  p_title_ar text,
  p_ali_product_id text,
  p_source_url text,
  p_description_ar text default '',
  p_media jsonb default '[]'::jsonb,
  p_variants jsonb default '[]'::jsonb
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

  -- A category has at most one active template, so a draft adopts it instead
  -- of asking the curator to pick one. Without this a draft in a templated
  -- category is created with no template at all, and the required-field check
  -- in `submit_product` can never be satisfied.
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

create or replace function public.save_product_draft(
  p_product_id uuid,
  p_expected_revision integer,
  p_patch jsonb
)
returns public.products
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_product public.products;
  saved public.products;
  active_template uuid;
begin
  perform private.assert_curator();

  if jsonb_typeof(p_patch) <> 'object' then
    raise exception using
      errcode = '22023',
      message = 'Draft changes must be a JSON object.';
  end if;

  select *
  into current_product
  from public.products
  where id = p_product_id
  for update;

  if current_product.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Product not found.';
  end if;

  if not private.can_edit_product(current_product) then
    raise exception using
      errcode = '42501',
      message = 'This product is not editable by the current user.';
  end if;

  if current_product.editor_revision <> p_expected_revision then
    raise exception using
      errcode = '40001',
      message = 'The product changed on another device.',
      detail = format(
        'Expected revision %s but found %s.',
        p_expected_revision,
        current_product.editor_revision
      );
  end if;

  -- An editable draft always follows its category's current active template.
  -- Re-resolving it here is what lets a draft created before the category had
  -- a template ever be submitted, and it keeps a draft from being reviewed
  -- against fields the catalogue has since archived.
  select id
  into active_template
  from public.templates
  where category_id = current_product.category_id
    and is_active
    and archived_at is null;

  -- The public specification read model joins every stored value, so a value
  -- left behind by a template the product no longer follows would still be
  -- published. It is dropped as the template moves rather than on read.
  delete from public.product_specs
  where product_id = p_product_id
    and field_id not in (
      select id from public.template_fields where template_id = active_template
    );

  if p_patch ? 'specs' then
    if jsonb_typeof(p_patch -> 'specs') <> 'array' then
      raise exception using
        errcode = '22023',
        message = 'Specifications must be an array.';
    end if;

    -- A specification reaches the public catalogue and its filters, so a value
    -- of the wrong shape is refused rather than stored and rendered wrongly.
    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'specs')
        as item(field_id uuid, value jsonb)
      left join public.template_fields field
        on field.id = item.field_id
       and field.template_id = active_template
      where field.id is null
        or case field.field_type
             when 'number' then jsonb_typeof(item.value) <> 'number'
             when 'boolean' then jsonb_typeof(item.value) <> 'boolean'
             when 'single_select' then
               not (field.canonical_options @> jsonb_build_array(item.value))
             when 'multi_select' then
               jsonb_typeof(item.value) <> 'array'
               or not (field.canonical_options @> item.value)
             else jsonb_typeof(item.value) <> 'string'
           end
    ) then
      raise exception using
        errcode = '22023',
        message = 'A specification does not match its template field.';
    end if;

    -- The patch carries the complete set for this template, so replacing is
    -- what makes clearing a value possible at all.
    delete from public.product_specs where product_id = p_product_id;

    insert into public.product_specs (product_id, field_id, canonical_value)
    select p_product_id, item.field_id, item.value
    from jsonb_to_recordset(p_patch -> 'specs')
      as item(field_id uuid, value jsonb);
  end if;

  update public.products
  set
    template_id = active_template,
    title_ar = case
      when p_patch ? 'title_ar' then trim(p_patch ->> 'title_ar')
      else title_ar
    end,
    description_ar = case
      when p_patch ? 'description_ar'
        then coalesce(p_patch ->> 'description_ar', '')
      else description_ar
    end,
    editorial_reason_ar = case
      when p_patch ? 'editorial_reason_ar'
        then coalesce(p_patch ->> 'editorial_reason_ar', '')
      else editorial_reason_ar
    end,
    pros = case when p_patch ? 'pros' then p_patch -> 'pros' else pros end,
    cons = case when p_patch ? 'cons' then p_patch -> 'cons' else cons end,
    use_cases = case
      when p_patch ? 'use_cases' then p_patch -> 'use_cases'
      else use_cases
    end,
    curator_rating = case
      when p_patch ? 'curator_rating'
        then (p_patch ->> 'curator_rating')::numeric(2, 1)
      else curator_rating
    end,
    editor_revision = editor_revision + 1
  -- The rejection note and timestamp deliberately survive an edit. Clearing
  -- them here left `status = 'rejected'` with a null note, which the
  -- `products` check constraint rejects, so a returned product could never be
  -- repaired at all. It also kept the administrator's feedback on screen only
  -- until the first save. `submit_product` clears both when the curator
  -- resubmits, which is the moment the rejection stops applying.
  where id = p_product_id
  returning * into saved;

  insert into public.product_revisions (
    product_id,
    revision,
    actor_id,
    snapshot
  )
  values (
    saved.id,
    saved.editor_revision,
    (select auth.uid()),
    to_jsonb(saved)
  );

  return saved;
end;
$$;
