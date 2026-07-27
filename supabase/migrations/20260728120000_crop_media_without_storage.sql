-- Crops product images without ever storing one.
--
-- Provider images are displayed from their own AliExpress URLs. A curator's
-- framing is recorded as fractions in `product_media.crop_metadata` and
-- applied on load, so the original pixels stay the only source. Stored objects
-- are deliberately deferred until a feature genuinely produces new pixels,
-- such as AI text or background removal, so the editor cannot create one and
-- the owner storage-read policy added earlier today is withdrawn.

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

  -- Media travels with the draft rather than through its own endpoint: the
  -- gallery order, the hero, a removal, and a crop are one editorial decision,
  -- and routing them through this function means they inherit the same
  -- ownership check, revision conflict, and transaction.
  if p_patch ? 'media' then
    if jsonb_typeof(p_patch -> 'media') <> 'array'
        or jsonb_array_length(p_patch -> 'media') > 24 then
      raise exception using
        errcode = '22023',
        message = 'Media must be an array containing at most 24 items.';
    end if;

    -- `product_media_one_hero_idx` allows zero heroes, but a draft with none
    -- can never be submitted, so the gap is refused here where the curator can
    -- still see which image they meant.
    if jsonb_array_length(p_patch -> 'media') > 0
        and (
          select count(*)
          from jsonb_to_recordset(p_patch -> 'media') as item(is_hero boolean)
          where item.is_hero
        ) <> 1 then
      raise exception using
        errcode = '23514',
        message = 'Exactly one image must be the hero image.';
    end if;

    -- Lookta displays provider images from their own URLs and never re-hosts
    -- them; a curator's framing is stored as `crop_metadata` and applied on
    -- load. Stored objects wait for a feature that genuinely produces new
    -- pixels, such as background removal, so the editor cannot create one.
    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'media') as item(
        id uuid,
        storage_path text
      )
      where item.id is null
        and item.storage_path is not null
    ) then
      raise exception using
        errcode = '22023',
        message = 'Stored images are not created from the editor.';
    end if;

    -- A crop reaching past the image would render as a stretched edge, so the
    -- rectangle is bounded here rather than trusted on read.
    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'media') as item(crop jsonb)
      where item.crop is not null
        and jsonb_typeof(item.crop) <> 'object'
      union all
      select 1
      from jsonb_to_recordset(p_patch -> 'media') as item(crop jsonb)
      where item.crop is not null
        and item.crop <> '{}'::jsonb
        and not (
          jsonb_typeof(item.crop -> 'x') = 'number'
          and jsonb_typeof(item.crop -> 'y') = 'number'
          and jsonb_typeof(item.crop -> 'width') = 'number'
          and jsonb_typeof(item.crop -> 'height') = 'number'
          and (item.crop ->> 'width')::numeric > 0
          and (item.crop ->> 'height')::numeric > 0
          and (item.crop ->> 'x')::numeric >= 0
          and (item.crop ->> 'y')::numeric >= 0
          and (item.crop ->> 'x')::numeric
            + (item.crop ->> 'width')::numeric <= 1
          and (item.crop ->> 'y')::numeric
            + (item.crop ->> 'height')::numeric <= 1
        )
    ) then
      raise exception using
        errcode = '22023',
        message = 'A crop must be fractions of the image within its bounds.';
    end if;

    -- An identifier the product does not own would otherwise be silently
    -- dropped by the scoped update below, losing the image without saying so.
    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'media') as item(id uuid)
      where item.id is not null
        and not exists (
          select 1
          from public.product_media existing
          where existing.id = item.id
            and existing.product_id = p_product_id
        )
    ) then
      raise exception using
        errcode = '22023',
        message = 'An image does not belong to this product.';
    end if;

    delete from public.product_media
    where product_id = p_product_id
      and not exists (
        select 1
        from jsonb_to_recordset(p_patch -> 'media') as item(id uuid)
        where item.id = public.product_media.id
      );

    -- Cleared in its own statement first: the single-hero index is checked per
    -- row, so moving the hero within one multi-row update can trip it.
    update public.product_media
    set is_hero = false
    where product_id = p_product_id
      and is_hero;

    update public.product_media as media
    set
      sort_order = item.sort_order,
      is_hero = item.is_hero,
      crop_metadata = coalesce(item.crop, '{}'::jsonb)
    from jsonb_to_recordset(p_patch -> 'media')
      as item(id uuid, sort_order integer, is_hero boolean, crop jsonb)
    where media.id = item.id
      and media.product_id = p_product_id;

    -- Provenance separates a curator's own addition from ingested source
    -- evidence, which the editor and the administrator review both rely on.
    insert into public.product_media (
      product_id,
      source_url,
      sort_order,
      is_hero,
      crop_metadata,
      provenance
    )
    select
      p_product_id,
      item.source_url,
      item.sort_order,
      item.is_hero,
      coalesce(item.crop, '{}'::jsonb),
      jsonb_build_object(
        'origin', 'curator_added',
        'actor_id', (select auth.uid())
      )
    from jsonb_to_recordset(p_patch -> 'media')
      as item(
        id uuid,
        source_url text,
        sort_order integer,
        is_hero boolean,
        crop jsonb
      )
    where item.id is null;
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


drop policy if exists "product_media_owner_storage_read" on storage.objects;
