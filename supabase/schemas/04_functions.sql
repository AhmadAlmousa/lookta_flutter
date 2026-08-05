create or replace function private.current_role()
returns public.app_role
language sql
stable
security definer
set search_path = ''
as $$
  select role
  from public.profiles
  where id = (select auth.uid())
    and is_active;
$$;

create or replace function private.is_administrator()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(private.current_role() = 'administrator', false);
$$;

create or replace function private.is_curator_or_administrator()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    private.current_role() in ('curator', 'administrator'),
    false
  );
$$;

create or replace function private.can_edit_product(target public.products)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.is_administrator()
    or (
      target.owner_id = (select auth.uid())
      and target.status in ('draft', 'rejected')
      and private.current_role() = 'curator'
    );
$$;

create or replace function private.assert_curator()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not private.is_curator_or_administrator() then
    raise exception using
      errcode = '42501',
      message = 'An active curator or administrator is required.';
  end if;
end;
$$;

create or replace function private.assert_administrator()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not private.is_administrator() then
    raise exception using
      errcode = '42501',
      message = 'An active administrator is required.';
  end if;
end;
$$;

-- Rewritten 29 July 2026 from the live definition, not from the previous
-- contents of this file. This copy had drifted: it named `curator_id` for a
-- column called `owner_id`, dropped the `trim()` production applies to the
-- title and the provider identifier, and raised `22023` where production
-- raises `23514`. It could not have created a product.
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

  -- A tag is a public discovery filter shared across the catalogue, so the
  -- vocabulary stays administrator-governed: a curator chooses from
  -- `public.tags` and cannot invent one from the editor.
  if p_patch ? 'tags' then
    if jsonb_typeof(p_patch -> 'tags') <> 'array'
        or jsonb_array_length(p_patch -> 'tags') > 12 then
      raise exception using
        errcode = '22023',
        message = 'Tags must be an array containing at most 12 items.';
    end if;

    -- Compared as text rather than cast to uuid: a malformed identifier is a
    -- curator-facing refusal here instead of an opaque `22P02` from the cast.
    if (
      select count(distinct value)
      from jsonb_array_elements_text(p_patch -> 'tags') as chosen(value)
    ) <> (
      select count(*)
      from public.tags
      where id::text in (
        select value from jsonb_array_elements_text(p_patch -> 'tags')
      )
    ) then
      raise exception using
        errcode = '22023',
        message = 'A tag does not exist.';
    end if;

    delete from public.product_tags where product_id = p_product_id;

    insert into public.product_tags (product_id, tag_id)
    select p_product_id, tag.id
    from public.tags tag
    where tag.id::text in (
      select value from jsonb_array_elements_text(p_patch -> 'tags')
    );
  end if;

  -- Catalogue copy in a language other than Arabic. Arabic lives in the
  -- product's own columns; a stored `ar` row would shadow them in every public
  -- read model, so one is refused rather than silently preferred later.
  if p_patch ? 'translations' then
    if jsonb_typeof(p_patch -> 'translations') <> 'array'
        or jsonb_array_length(p_patch -> 'translations') > 8 then
      raise exception using
        errcode = '22023',
        message = 'Translations must be an array containing at most 8 items.';
    end if;

    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'translations')
        as item(language_code text, title text)
      where item.language_code is null
        or item.language_code = 'ar'
        or not private.is_language(item.language_code)
        or coalesce(length(trim(item.title)), 0) = 0
        or length(item.title) > 240
    ) then
      raise exception using
        errcode = '22023',
        message =
          'Each translation needs a language other than Arabic and a title.';
    end if;

    -- The patch carries the complete non-Arabic set, so a language the curator
    -- emptied is absent here, which is what removes the stored row.
    delete from public.product_translations
    where product_id = p_product_id
      and language_code <> 'ar';

    insert into public.product_translations (
      product_id,
      language_code,
      title,
      description,
      editorial_reason,
      pros,
      cons,
      use_cases
    )
    select
      p_product_id,
      item.language_code,
      trim(item.title),
      coalesce(item.description, ''),
      coalesce(item.editorial_reason, ''),
      coalesce(item.pros, '[]'::jsonb),
      coalesce(item.cons, '[]'::jsonb),
      coalesce(item.use_cases, '[]'::jsonb)
    from jsonb_to_recordset(p_patch -> 'translations') as item(
      language_code text,
      title text,
      description text,
      editorial_reason text,
      pros jsonb,
      cons jsonb,
      use_cases jsonb
    );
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

  -- `public.product_variants` carried only an administrator write policy, the
  -- same gap `product_media` had before 20260728110000 and `product_tags` had
  -- before 20260729090000, so the order travels with the draft rather than
  -- through a new owner policy: it inherits this function's ownership check,
  -- expected-revision conflict, and transaction.
  --
  -- Identifiers only, and there is deliberately no insert branch. A variant is
  -- imported by `create_product_draft` from what the provider listed, so
  -- `source_variant_id`, `source_metadata` and the price stay untouched here.
  -- A patch able to carry a label or a price would be a way to rewrite source
  -- evidence from a client.
  if p_patch ? 'variants' then
    if jsonb_typeof(p_patch -> 'variants') <> 'array'
        or jsonb_array_length(p_patch -> 'variants') > 100 then
      raise exception using
        errcode = '22023',
        message = 'Variants must be an array containing at most 100 items.';
    end if;

    -- Compared as text rather than cast to uuid: a malformed identifier is a
    -- curator-facing refusal here instead of an opaque `22P02` from the cast.
    -- An identifier the product does not own would otherwise be dropped by the
    -- scoped delete below, losing the option without saying so.
    if exists (
      select 1
      from jsonb_array_elements_text(p_patch -> 'variants') as chosen(value)
      where not exists (
        select 1
        from public.product_variants existing
        where existing.id::text = chosen.value
          and existing.product_id = p_product_id
      )
    ) then
      raise exception using
        errcode = '22023',
        message = 'A variant does not belong to this product.';
    end if;

    -- Position is the order, so the same variant listed twice has no single
    -- answer; refused here rather than settled arbitrarily by the update.
    if (
      select count(*)
      from jsonb_array_elements_text(p_patch -> 'variants')
    ) <> (
      select count(distinct value)
      from jsonb_array_elements_text(p_patch -> 'variants') as chosen(value)
    ) then
      raise exception using
        errcode = '22023',
        message = 'A variant is listed more than once.';
    end if;

    -- The patch carries the complete set, so a variant the curator removed is
    -- absent here, which is what deletes the stored row.
    delete from public.product_variants
    where product_id = p_product_id
      and id::text not in (
        select value from jsonb_array_elements_text(p_patch -> 'variants')
      );

    update public.product_variants as variant
    set sort_order = (listed.place - 1)::integer
    from jsonb_array_elements_text(p_patch -> 'variants')
      with ordinality as listed(value, place)
    where variant.id::text = listed.value
      and variant.product_id = p_product_id;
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

create or replace function public.submit_product(
  p_product_id uuid,
  p_expected_revision integer
)
returns public.products
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_product public.products;
  submitted public.products;
begin
  perform private.assert_curator();

  select *
  into current_product
  from public.products
  where id = p_product_id
  for update;

  if current_product.id is null
      or not private.can_edit_product(current_product) then
    raise exception using
      errcode = '42501',
      message = 'This product cannot be submitted by the current user.';
  end if;

  if current_product.editor_revision <> p_expected_revision then
    raise exception using
      errcode = '40001',
      message = 'The product changed before submission.';
  end if;

  if length(trim(current_product.description_ar)) = 0
      or length(trim(current_product.editorial_reason_ar)) = 0 then
    raise exception using
      errcode = '23514',
      message = 'Description and editorial rationale are required.';
  end if;

  if not exists (
    select 1
    from public.product_media
    where product_id = p_product_id
      and is_hero
  ) then
    raise exception using
      errcode = '23514',
      message = 'A hero image is required.';
  end if;

  if exists (
    select 1
    from public.template_fields field
    where field.template_id = current_product.template_id
      and field.is_required
      and not exists (
        select 1
        from public.product_specs specification
        where specification.product_id = current_product.id
          and specification.field_id = field.id
      )
  ) then
    raise exception using
      errcode = '23514',
      message = 'Required product specifications are incomplete.';
  end if;

  update public.products
  set
    status = 'pending',
    submitted_at = now(),
    rejected_at = null,
    rejection_note = null,
    editor_revision = editor_revision + 1
  where id = p_product_id
  returning * into submitted;

  insert into public.product_revisions (
    product_id,
    revision,
    actor_id,
    snapshot
  )
  values (
    submitted.id,
    submitted.editor_revision,
    (select auth.uid()),
    to_jsonb(submitted)
  );

  return submitted;
end;
$$;

create or replace function public.review_product(
  p_product_id uuid,
  p_decision text,
  p_rejection_note text default null
)
returns public.products
language plpgsql
security definer
set search_path = ''
as $$
declare
  reviewed public.products;
  before_product public.products;
begin
  perform private.assert_administrator();

  if p_decision not in ('approve', 'reject') then
    raise exception using
      errcode = '22023',
      message = 'Decision must be approve or reject.';
  end if;

  if p_decision = 'reject'
      and length(trim(coalesce(p_rejection_note, ''))) = 0 then
    raise exception using
      errcode = '23514',
      message = 'A rejection note is required.';
  end if;

  select *
  into before_product
  from public.products
  where id = p_product_id
    and status = 'pending'
  for update;

  if before_product.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Pending product not found.';
  end if;

  update public.products
  set
    status = case
      when p_decision = 'approve' then 'approved'::public.product_status
      else 'rejected'::public.product_status
    end,
    approved_at = case when p_decision = 'approve' then now() else null end,
    rejected_at = case when p_decision = 'reject' then now() else null end,
    rejection_note = case
      when p_decision = 'reject' then trim(p_rejection_note)
      else null
    end,
    editor_revision = editor_revision + 1
  where id = p_product_id
  returning * into reviewed;

  insert into public.product_revisions (
    product_id,
    revision,
    actor_id,
    snapshot
  )
  values (
    reviewed.id,
    reviewed.editor_revision,
    (select auth.uid()),
    to_jsonb(reviewed)
  );

  insert into public.audit_events (
    actor_id,
    action,
    entity_type,
    entity_id,
    before_value,
    after_value
  )
  values (
    (select auth.uid()),
    'product.' || p_decision,
    'product',
    p_product_id::text,
    to_jsonb(before_product),
    to_jsonb(reviewed)
  );

  return reviewed;
end;
$$;

create or replace function public.set_campaign_status(
  p_campaign_id uuid,
  p_status public.campaign_status
)
returns public.product_campaigns
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_campaign public.product_campaigns;
  updated public.product_campaigns;
begin
  perform private.assert_curator();

  select *
  into current_campaign
  from public.product_campaigns
  where id = p_campaign_id
  for update;

  if current_campaign.id is null
      or (
        current_campaign.owner_id <> (select auth.uid())
        and not private.is_administrator()
      ) then
    raise exception using
      errcode = '42501',
      message = 'This campaign cannot be changed by the current user.';
  end if;

  -- Publishing and archiving-by-schedule stay `process_product_campaign_schedule`'s
  -- job: it flips a campaign live and closes it strictly by `starts_at`/
  -- `ends_at`, so a curator only ever asks for the transitions that job does
  -- not make: scheduling a draft, cancelling back to draft before it goes
  -- live, or ending a scheduled or published campaign early.
  if (current_campaign.status, p_status) not in (
        ('draft', 'scheduled'),
        ('scheduled', 'draft'),
        ('scheduled', 'archived'),
        ('published', 'archived')
      ) then
    raise exception using
      errcode = '23514',
      message = 'That campaign status change is not permitted.';
  end if;

  if p_status = 'scheduled'
      and (
        current_campaign.starts_at is null
        or current_campaign.ends_at is null
      ) then
    raise exception using
      errcode = '23514',
      message = 'A start and end time are required before scheduling.';
  end if;

  update public.product_campaigns
  set
    status = p_status,
    archived_at = case
      when p_status = 'archived' then now()
      else archived_at
    end
  where id = p_campaign_id
  returning * into updated;

  return updated;
end;
$$;

create or replace function public.merge_guest_saved_products(
  p_product_ids uuid[]
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  merged_count integer;
begin
  if (select auth.uid()) is null then
    raise exception using
      errcode = '42501',
      message = 'Authentication is required.';
  end if;

  if coalesce(array_length(p_product_ids, 1), 0) > 200 then
    raise exception using
      errcode = '22023',
      message = 'At most 200 guest saves can be merged at once.';
  end if;

  insert into public.saved_products (user_id, product_id)
  select (select auth.uid()), product.id
  from public.products product
  where product.id = any (p_product_ids)
    and product.status = 'approved'
  on conflict do nothing;

  get diagnostics merged_count = row_count;
  return merged_count;
end;
$$;

create or replace function public.set_product_saved(
  p_product_id uuid,
  p_saved boolean
)
returns boolean
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception using
      errcode = '42501',
      message = 'Authentication is required.';
  end if;

  if p_saved then
    insert into public.saved_products (user_id, product_id)
    select (select auth.uid()), id
    from public.products
    where id = p_product_id
      and status = 'approved'
    on conflict do nothing;
    return found;
  end if;

  delete from public.saved_products
  where user_id = (select auth.uid())
    and product_id = p_product_id;
  return found;
end;
$$;

create or replace function public.log_product_event_context(
  p_idempotency_key uuid,
  p_product_id uuid,
  p_event_type public.product_event_type,
  p_anonymous_session_id uuid default null,
  p_placement text default null,
  p_campaign_id uuid default null,
  p_country_code text default null,
  p_currency_code text default null
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  event_id bigint;
begin
  if p_anonymous_session_id is null and (select auth.uid()) is null then
    raise exception using
      errcode = '22023',
      message = 'An authenticated user or anonymous session is required.';
  end if;

  if p_placement is not null and length(p_placement) > 80 then
    raise exception using
      errcode = '22023',
      message = 'Placement is too long.';
  end if;

  insert into public.product_events (
    idempotency_key,
    user_id,
    anonymous_session_id,
    product_id,
    event_type,
    placement,
    campaign_id,
    country_code,
    currency_code
  )
  select
    p_idempotency_key,
    (select auth.uid()),
    p_anonymous_session_id,
    product.id,
    p_event_type,
    p_placement,
    p_campaign_id,
    p_country_code,
    p_currency_code
  from public.products product
  where product.id = p_product_id
    and product.status = 'approved'
  on conflict (idempotency_key) do update
    set idempotency_key = excluded.idempotency_key
  returning id into event_id;

  if event_id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Approved product not found.';
  end if;

  return event_id;
end;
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

create or replace function public.process_product_campaign_schedule()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  changed_count integer := 0;
  step_count integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  update public.product_campaigns
  set
    status = 'published',
    published_at = coalesce(published_at, now())
  where status = 'scheduled'
    and starts_at <= now()
    and ends_at > now();
  get diagnostics step_count = row_count;
  changed_count := changed_count + step_count;

  update public.product_campaigns
  set
    status = 'archived',
    archived_at = coalesce(archived_at, now())
  where status in ('scheduled', 'published')
    and ends_at <= now();
  get diagnostics step_count = row_count;
  changed_count := changed_count + step_count;

  return changed_count;
end;
$$;

-- Wave 1 analytics reads.
--
-- These answer from `product_events` and `page_events`, which the app has
-- been writing since phase 4, so nothing here waits on affiliate orders or
-- snapshot drift. One counting rule is shared by all three, so a curator and
-- an administrator never read different numbers for the same product:
--   view  = product_events.event_type 'view'
--   save  = 'save' minus 'unsave', floored at zero
--   click = 'outbound_buy_tap'

-- Engagement totals across the catalogue, for administrators.
create or replace function public.admin_stats(p_days integer default 30)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  since timestamptz;
  stats jsonb;
begin
  perform private.assert_administrator();
  since := now() - make_interval(days => greatest(coalesce(p_days, 30), 1));

  select jsonb_build_object(
    'window_days', greatest(coalesce(p_days, 30), 1),
    'since', since,
    'product_event_counts', coalesce((
      select jsonb_object_agg(grouped.event_type, grouped.total)
      from (
        select event_type::text as event_type, count(*) as total
        from public.product_events
        where occurred_at >= since
        group by event_type
      ) grouped
    ), '{}'::jsonb),
    'page_view_counts', coalesce((
      select jsonb_object_agg(grouped.page_kind, grouped.total)
      from (
        select page_kind, count(*) as total
        from public.page_events
        where occurred_at >= since
        group by page_kind
      ) grouped
    ), '{}'::jsonb),
    -- A session is a person as far as this surface is concerned: a signed-in
    -- account counts once, and each anonymous session counts once.
    'reach', (
      select count(distinct coalesce(user_id::text, anonymous_session_id::text))
      from public.product_events
      where occurred_at >= since
    ),
    'signed_in_share', (
      select case
        when count(*) = 0 then null
        else round(
          count(*) filter (where user_id is not null)::numeric
            / count(*)::numeric,
          4
        )
      end
      from public.product_events
      where occurred_at >= since
    ),
    'countries', coalesce((
      select jsonb_object_agg(grouped.country_code, grouped.total)
      from (
        select country_code, count(*) as total
        from public.product_events
        where occurred_at >= since
          and country_code is not null
          and event_type = 'outbound_buy_tap'
        group by country_code
      ) grouped
    ), '{}'::jsonb),
    'placements', coalesce((
      select jsonb_object_agg(grouped.placement, grouped.total)
      from (
        select placement, count(*) as total
        from public.product_events
        where occurred_at >= since
          and placement is not null
          and event_type = 'outbound_buy_tap'
        group by placement
      ) grouped
    ), '{}'::jsonb),
    'top_products', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'product_id', ranked.product_id,
          'title_ar', ranked.title_ar,
          'owner_name', ranked.owner_name,
          'views', ranked.views,
          'saves', ranked.saves,
          'clicks', ranked.clicks
        )
        order by ranked.clicks desc, ranked.views desc, ranked.product_id
      )
      from (
        select
          event.product_id,
          product.title_ar,
          owner.display_name as owner_name,
          count(*) filter (where event.event_type = 'view') as views,
          greatest(
            count(*) filter (where event.event_type = 'save')
              - count(*) filter (where event.event_type = 'unsave'),
            0
          ) as saves,
          count(*) filter (
            where event.event_type = 'outbound_buy_tap'
          ) as clicks
        from public.product_events event
        join public.products product on product.id = event.product_id
        left join public.profiles owner on owner.id = product.owner_id
        where event.occurred_at >= since
        group by event.product_id, product.title_ar, owner.display_name
        order by clicks desc, views desc, event.product_id
        limit 20
      ) ranked
    ), '[]'::jsonb)
  ) into stats;

  return stats;
end;
$$;

comment on function public.admin_stats(integer) is
  'Catalogue-wide engagement totals over a trailing window.';

-- The caller's own products, counted the same way `admin_stats` counts them.
--
-- `security definer` because `product_events` is readable only by the account
-- that generated the event or by an administrator: a curator owns the product,
-- not the events about it, so ownership is checked here instead.
create or replace function public.curator_product_stats(
  p_days integer default 30
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  since timestamptz;
  stats jsonb;
begin
  if caller is null then
    raise exception using
      errcode = '42501',
      message = 'A signed-in curator is required.';
  end if;
  since := now() - make_interval(days => greatest(coalesce(p_days, 30), 1));

  select jsonb_build_object(
    'window_days', greatest(coalesce(p_days, 30), 1),
    'since', since,
    'views', coalesce(sum(totals.views), 0),
    'saves', coalesce(sum(totals.saves), 0),
    'clicks', coalesce(sum(totals.clicks), 0),
    'products', coalesce(
      jsonb_agg(
        jsonb_build_object(
          'product_id', totals.product_id,
          'slug', totals.slug,
          'title_ar', totals.title_ar,
          'views', totals.views,
          'saves', totals.saves,
          'clicks', totals.clicks
        )
        order by totals.clicks desc, totals.views desc, totals.product_id
      ) filter (where totals.views + totals.saves + totals.clicks > 0),
      '[]'::jsonb
    )
  ) into stats
  from (
    select
      product.id as product_id,
      product.slug,
      product.title_ar,
      count(*) filter (where event.event_type = 'view') as views,
      greatest(
        count(*) filter (where event.event_type = 'save')
          - count(*) filter (where event.event_type = 'unsave'),
        0
      ) as saves,
      count(*) filter (where event.event_type = 'outbound_buy_tap') as clicks
    from public.products product
    left join public.product_events event
      on event.product_id = product.id
     and event.occurred_at >= since
    where product.owner_id = caller
    group by product.id, product.slug, product.title_ar
  ) totals;

  return stats;
end;
$$;

comment on function public.curator_product_stats(integer) is
  'Engagement totals for the calling curator''s own products.';

-- What a curator's work earned over a trailing window.
--
-- `security definer` for the same reason `curator_product_stats` is: a
-- curator owns the product, not the affiliate rows written about it, so
-- entitlement is decided here instead of by row-level security.
--
-- The dual behaviour lives in the authorisation check. A null
-- `p_curator_id` means "my own figures", so the ordinary curator call needs
-- no identity at all; naming anyone else is an administrator's privilege and
-- is refused with `42501` for everybody else.
--
-- Two rules run through this function and `campaign_performance` below:
--
--   * Money is grouped by `currency_code` and returned as an array of
--     `{ currency_code, amount }`. Orders settle in the buyer's currency, so
--     one total would be a sum of unlike things.
--   * Amounts are cast to `text`. A `numeric(16, 2)` that reaches a client
--     as a float has already lost the precision it was stored to keep.
--
-- Attribution reports what is recorded, not what is wanted.
-- `affiliate_orders.attributed_click_id` is null on every row today:
-- `affiliate-link` sends AliExpress one static `tracking_id`, so the order
-- feed carries nothing that says which click produced it, and `ali-orders`
-- declines to guess. Every "attributed" figure here therefore reads zero, or
-- an empty array, until per-click attribution exists. That is the intended
-- behaviour rather than a fault: matching an order to a product alone would
-- credit this platform for traffic it never sent. The click side is real
-- today, so a curator sees genuine clicks beside honest zeros.
--
-- Clicks are counted the way `curator_product_stats` counts them — one
-- outbound buy tap, counted once — but from `affiliate_clicks` rather than
-- `product_events`, because only the click registry carries the campaign.
create or replace function public.curator_performance(
  p_days integer default 30,
  p_curator_id uuid default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  target uuid;
  window_days integer := greatest(coalesce(p_days, 30), 1);
  since timestamptz;
  click_total bigint;
  performance jsonb;
begin
  if caller is null then
    raise exception using
      errcode = '42501',
      message = 'A signed-in curator is required.';
  end if;

  target := coalesce(p_curator_id, caller);
  if target <> caller then
    perform private.assert_administrator();
  end if;

  since := now() - make_interval(days => window_days);

  select count(*)
  into click_total
  from public.affiliate_clicks click
  join public.products product on product.id = click.product_id
  where product.owner_id = target
    and click.clicked_at >= since;

  -- `ordered_at` is the provider's own timestamp and is nullable, so the
  -- window falls back to when the row was ingested rather than dropping an
  -- order the provider dated for us.
  with attributed as (
    select
      affiliate_order.currency_code,
      affiliate_order.gross_amount,
      affiliate_order.estimated_commission,
      affiliate_order.settled_commission
    from public.affiliate_orders affiliate_order
    join public.affiliate_clicks click
      on click.id = affiliate_order.attributed_click_id
    join public.products product on product.id = click.product_id
    where product.owner_id = target
      and coalesce(
        affiliate_order.ordered_at,
        affiliate_order.created_at
      ) >= since
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'curator_id', target,
    'clicks', click_total,
    'attributed_orders', (select count(*) from attributed),
    'conversion_rate', case
      when click_total = 0 then null
      else round(
        (select count(*) from attributed)::numeric / click_total::numeric,
        4
      )
    end,
    'attributed_gmv', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', money.currency_code,
          'amount', money.amount::text
        )
        order by money.currency_code
      )
      from (
        select
          attributed.currency_code,
          sum(attributed.gross_amount) as amount
        from attributed
        where attributed.currency_code is not null
          and attributed.gross_amount is not null
        group by attributed.currency_code
      ) money
    ), '[]'::jsonb),
    'estimated_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', money.currency_code,
          'amount', money.amount::text
        )
        order by money.currency_code
      )
      from (
        select
          attributed.currency_code,
          sum(attributed.estimated_commission) as amount
        from attributed
        where attributed.currency_code is not null
          and attributed.estimated_commission is not null
        group by attributed.currency_code
      ) money
    ), '[]'::jsonb),
    'settled_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', money.currency_code,
          'amount', money.amount::text
        )
        order by money.currency_code
      )
      from (
        select
          attributed.currency_code,
          sum(attributed.settled_commission) as amount
        from attributed
        where attributed.currency_code is not null
          and attributed.settled_commission is not null
        group by attributed.currency_code
      ) money
    ), '[]'::jsonb),
    -- Arabic is the catalogue's own language, so the category reads back in
    -- Arabic where a translation exists and falls back to the governed
    -- default name rather than to a bare identifier.
    'top_categories', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'category_id', ranked.category_id,
          'slug', ranked.slug,
          'name_ar', ranked.name_ar,
          'clicks', ranked.clicks
        )
        order by ranked.clicks desc, ranked.name_ar
      )
      from (
        select
          category.id as category_id,
          category.slug,
          coalesce(translation.name, category.default_name) as name_ar,
          count(*) as clicks
        from public.affiliate_clicks click
        join public.products product on product.id = click.product_id
        join public.categories category on category.id = product.category_id
        left join public.category_translations translation
          on translation.category_id = category.id
         and translation.language_code = 'ar'
        where product.owner_id = target
          and click.clicked_at >= since
        group by
          category.id,
          category.slug,
          coalesce(translation.name, category.default_name)
        order by clicks desc, name_ar
        limit 5
      ) ranked
    ), '[]'::jsonb)
  ) into performance;

  return performance;
end;
$$;

comment on function public.curator_performance(integer, uuid) is
  'Affiliate clicks, attributed orders, and commission for one curator.';

-- The same figures for a single campaign.
--
-- Scoped to the campaign's owner and to an administrator. A campaign that
-- does not exist is refused with the same `42501` as one belonging to
-- somebody else, so this read cannot be used to discover which identifiers
-- are real.
create or replace function public.campaign_performance(
  p_campaign_id uuid,
  p_days integer default 30
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  campaign_owner uuid;
  window_days integer := greatest(coalesce(p_days, 30), 1);
  since timestamptz;
  click_total bigint;
  performance jsonb;
begin
  select campaign.owner_id
  into campaign_owner
  from public.product_campaigns campaign
  where campaign.id = p_campaign_id;

  if caller is null
      or campaign_owner is null
      or (campaign_owner <> caller and not private.is_administrator()) then
    raise exception using
      errcode = '42501',
      message = 'This campaign cannot be read by the current user.';
  end if;

  since := now() - make_interval(days => window_days);

  select count(*)
  into click_total
  from public.affiliate_clicks click
  where click.campaign_id = p_campaign_id
    and click.clicked_at >= since;

  with attributed as (
    select
      affiliate_order.currency_code,
      affiliate_order.gross_amount,
      affiliate_order.estimated_commission,
      affiliate_order.settled_commission
    from public.affiliate_orders affiliate_order
    join public.affiliate_clicks click
      on click.id = affiliate_order.attributed_click_id
    where click.campaign_id = p_campaign_id
      and coalesce(
        affiliate_order.ordered_at,
        affiliate_order.created_at
      ) >= since
  )
  select jsonb_build_object(
    'days', window_days,
    'clicks', click_total,
    'attributed_orders', (select count(*) from attributed),
    'attributed_gmv', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', money.currency_code,
          'amount', money.amount::text
        )
        order by money.currency_code
      )
      from (
        select
          attributed.currency_code,
          sum(attributed.gross_amount) as amount
        from attributed
        where attributed.currency_code is not null
          and attributed.gross_amount is not null
        group by attributed.currency_code
      ) money
    ), '[]'::jsonb),
    'estimated_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', money.currency_code,
          'amount', money.amount::text
        )
        order by money.currency_code
      )
      from (
        select
          attributed.currency_code,
          sum(attributed.estimated_commission) as amount
        from attributed
        where attributed.currency_code is not null
          and attributed.estimated_commission is not null
        group by attributed.currency_code
      ) money
    ), '[]'::jsonb),
    'settled_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', money.currency_code,
          'amount', money.amount::text
        )
        order by money.currency_code
      )
      from (
        select
          attributed.currency_code,
          sum(attributed.settled_commission) as amount
        from attributed
        where attributed.currency_code is not null
          and attributed.settled_commission is not null
        group by attributed.currency_code
      ) money
    ), '[]'::jsonb),
    'conversion_rate', case
      when click_total = 0 then null
      else round(
        (select count(*) from attributed)::numeric / click_total::numeric,
        4
      )
    end
  ) into performance;

  return performance;
end;
$$;

comment on function public.campaign_performance(uuid, integer) is
  'Affiliate clicks, attributed orders, and commission for one campaign.';

-- Per-curator productivity and reach, for administrators.
--
-- The approval rate deliberately excludes work still awaiting a decision:
-- counting a pending draft as "not approved" would punish a curator for the
-- queue's length rather than for their own submissions.
create or replace function public.curator_metrics(p_days integer default 30)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  since timestamptz;
  metrics jsonb;
begin
  perform private.assert_administrator();
  since := now() - make_interval(days => greatest(coalesce(p_days, 30), 1));

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'curator_id', metric.curator_id,
        'curator_name', metric.curator_name,
        'is_active', metric.is_active,
        'counts', metric.counts,
        'approval_rate', metric.approval_rate,
        'views', metric.views,
        'saves', metric.saves,
        'clicks', metric.clicks,
        'followers', metric.followers,
        'last_submitted_at', metric.last_submitted_at
      )
      order by metric.clicks desc, metric.curator_name
    ),
    '[]'::jsonb
  ) into metrics
  from (
    select
      curator.id as curator_id,
      curator.display_name as curator_name,
      curator.is_active,
      coalesce((
        select jsonb_object_agg(grouped.status, grouped.total)
        from (
          select product.status::text as status, count(*) as total
          from public.products product
          where product.owner_id = curator.id
          group by product.status
        ) grouped
      ), '{}'::jsonb) as counts,
      (
        select case
          when count(*) filter (
            where product.status in ('approved', 'rejected')
          ) = 0 then null
          else round(
            count(*) filter (where product.status = 'approved')::numeric
              / count(*) filter (
                  where product.status in ('approved', 'rejected')
                )::numeric,
            4
          )
        end
        from public.products product
        where product.owner_id = curator.id
      ) as approval_rate,
      (
        select count(*)
        from public.product_events event
        join public.products product on product.id = event.product_id
        where product.owner_id = curator.id
          and event.occurred_at >= since
          and event.event_type = 'view'
      ) as views,
      (
        select greatest(
          count(*) filter (where event.event_type = 'save')
            - count(*) filter (where event.event_type = 'unsave'),
          0
        )
        from public.product_events event
        join public.products product on product.id = event.product_id
        where product.owner_id = curator.id
          and event.occurred_at >= since
      ) as saves,
      (
        select count(*)
        from public.product_events event
        join public.products product on product.id = event.product_id
        where product.owner_id = curator.id
          and event.occurred_at >= since
          and event.event_type = 'outbound_buy_tap'
      ) as clicks,
      (
        select count(*)
        from public.curator_follows follow
        where follow.curator_id = curator.id
      ) as followers,
      (
        select max(product.submitted_at)
        from public.products product
        where product.owner_id = curator.id
      ) as last_submitted_at
    from public.profiles curator
    where curator.role in ('curator', 'administrator')
      and exists (
        select 1 from public.products product
        where product.owner_id = curator.id
      )
  ) metric;

  return metrics;
end;
$$;

comment on function public.curator_metrics(integer) is
  'Per-curator productivity and reach over a trailing window.';

-- Publishes every supported currency pair into `public.fx_rates`.
--
-- The GCC quotes are hard central-bank pegs, not estimates: SAR has been
-- 3.75/USD since 1986 (SAMA), AED 3.6725 since 1997 (CBUAE), QAR 3.64 (QCB),
-- OMR 0.384497 (CBO) and BHD 0.376 (CBB). Only EUR and GBP float, and their
-- reference rates come from frankfurter.dev, which needs no credential. The
-- pegs are therefore published even when the provider is unreachable, so an
-- outage can never leave the primary market unconverted.
--
-- KWD is deliberately absent. Kuwait pegs the dinar to an undisclosed
-- currency basket rather than to the dollar, so its rate drifts daily and
-- cannot be represented as a constant here.
-- ponytail: add KWD only alongside a basket-rate feed, never as a constant.
--
-- pg_net answers only after the calling transaction commits, so this runs in
-- two phases across two invocations: collect the previous run's response,
-- publish, then dispatch the next request.

create or replace function public.process_fx_refresh()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  pending bigint;
  body text;
  reference jsonb := '{}'::jsonb;
  observed timestamptz := now();
  written integer;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  select state.request_id into pending
  from private.fx_refresh_state state;

  if pending is not null then
    select response.content into body
    from net._http_response response
    where response.id = pending
      and response.status_code = 200
      and response.content_type like 'application/json%';
  end if;

  if body is not null then
    begin
      select coalesce(jsonb_object_agg(rate.key, rate.value), '{}'::jsonb)
      into reference
      from jsonb_each(body::jsonb -> 'rates') as rate
      where rate.key in ('EUR', 'GBP')
        and jsonb_typeof(rate.value) = 'number'
        and (rate.value)::text::numeric > 0;
    exception
      when others then
        -- Unparseable provider text must not stop the pegs publishing.
        reference := '{}'::jsonb;
    end;
  end if;

  with usd_per as (
    select *
    from (
      values
        ('USD', 1::numeric, false),
        ('SAR', 3.75::numeric, false),
        ('AED', 3.6725::numeric, false),
        ('QAR', 3.64::numeric, false),
        ('OMR', 0.384497::numeric, false),
        ('BHD', 0.376::numeric, false)
    ) as peg (currency, units, is_floating)
    union all
    select quoted.key, (quoted.value)::numeric, true
    from jsonb_each_text(reference) as quoted
  ),
  published as (
    insert into public.fx_rates as target (
      base_currency, quote_currency, rate,
      source_name, observed_at, expires_at
    )
    select
      base.currency,
      quote.currency,
      quote.units / base.units,
      case
        when base.is_floating or quote.is_floating then 'frankfurter.dev'
        else 'central_bank_peg'
      end,
      observed,
      observed + interval '26 hours'
    from usd_per base
    cross join usd_per quote
    where base.currency <> quote.currency
    on conflict (base_currency, quote_currency) do update
    set
      rate = excluded.rate,
      source_name = excluded.source_name,
      observed_at = excluded.observed_at,
      expires_at = excluded.expires_at
    returning 1
  )
  select count(*) into written from published;

  update private.fx_refresh_state
  set
    request_id = net.http_get(
      'https://api.frankfurter.dev/v1/latest?base=USD&symbols=EUR,GBP',
      timeout_milliseconds => 10000
    ),
    requested_at = observed;

  return written;
end;
$$;

-- Scheduled monitoring evaluators.
--
-- Both processors are deliberately deduplicated at the database level rather
-- than in application code: `saved_search_deliveries` is keyed by search and
-- product, and `product_watchlist_deliveries` is keyed by item and a change
-- key that encodes the observed value. An unchanged condition therefore
-- cannot produce a second alert, however often the job runs.

create or replace function public.process_saved_search_deliveries()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  search record;
  new_products uuid[];
  created_notification uuid;
  delivered_count integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  for search in
    select
      saved.*,
      coalesce(owner.preferred_language, 'ar') as language_code
    from public.saved_searches saved
    join public.profiles owner on owner.id = saved.user_id
    where saved.is_active
      and owner.is_active
      and saved.next_evaluation_at <= now()
    order by saved.next_evaluation_at
    limit 200
  loop
    created_notification := null;

    select coalesce(array_agg(candidate.id), '{}'::uuid[])
    into new_products
    from (
      select (item ->> 'id')::uuid as id
      from jsonb_array_elements(
        public.catalog_search_locale(
          p_query => search.query,
          p_language_code => search.language_code,
          p_currency_code => search.currency_code,
          p_category_slug => search.filters ->> 'category',
          p_tag_slug => search.filters ->> 'tag',
          -- A monitor reports what is new, so the stored sort is ignored here.
          p_sort => 'newest',
          p_min_price => (search.filters ->> 'minPrice')::numeric,
          p_max_price => (search.filters ->> 'maxPrice')::numeric,
          p_min_curator_rating => (search.filters ->> 'rating')::numeric,
          p_limit => 24
        ) -> 'items'
      ) as item
    ) candidate
    where not exists (
      select 1
      from public.saved_search_deliveries delivery
      where delivery.saved_search_id = search.id
        and delivery.product_id = candidate.id
    );

    if array_length(new_products, 1) > 0 then
      -- A first run would otherwise announce the entire catalogue as "new",
      -- so it only records the baseline and starts reporting from the next.
      if search.last_evaluated_at is not null then
        insert into public.notifications (
          user_id,
          deduplication_key,
          kind,
          title,
          body,
          internal_path
        )
        values (
          search.user_id,
          'saved_search:' || search.id || ':' || new_products[1],
          'saved_search',
          search.name,
          array_length(new_products, 1) || ' new products match this search.',
          '/saved-searches'
        )
        on conflict do nothing
        returning id into created_notification;
      end if;

      insert into public.saved_search_deliveries (
        saved_search_id,
        product_id,
        notification_id
      )
      select search.id, candidate.product_id, created_notification
      from unnest(new_products) as candidate(product_id)
      on conflict do nothing;

      delivered_count := delivered_count + array_length(new_products, 1);
    end if;

    update public.saved_searches
    set
      last_evaluated_at = now(),
      next_evaluation_at =
        now() + make_interval(hours => search.digest_interval_hours),
      updated_at = now()
    where id = search.id;
  end loop;

  return delivered_count;
end;
$$;

create or replace function public.process_product_watchlists()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  watchlist record;
  item record;
  observed jsonb;
  change_key text;
  change_payload jsonb;
  created_notification uuid;
  delivered_count integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  for watchlist in
    select list.*
    from public.product_watchlists list
    join public.profiles owner on owner.id = list.user_id
    where list.is_active
      and owner.is_active
      and list.next_check_at <= now()
    order by list.next_check_at
    limit 200
  loop
    for item in
      select * from public.product_watchlist_items
      where watchlist_id = watchlist.id
    loop
      created_notification := null;

      if item.product_id is not null then
        select jsonb_build_object(
          'price_amount', product.price_amount,
          'price_currency', product.price_currency,
          'is_available', product.status = 'approved',
          'has_promotion', exists (
            select 1
            from public.affiliate_promotions promotion
            where promotion.product_id = product.id
              and promotion.is_active
              and (promotion.ends_at is null or promotion.ends_at > now())
          )
        )
        into observed
        from public.products product
        where product.id = item.product_id;

        continue when observed is null or observed = item.baseline;

        -- A newly watched product has no baseline, so its current state is
        -- recorded silently instead of announced as a change.
        change_key := case
          when item.baseline = '{}'::jsonb then null
          when coalesce(item.baseline ->> 'is_available', '')
            is distinct from (observed ->> 'is_available')
            then 'availability:' || (observed ->> 'is_available')
          when coalesce(item.baseline ->> 'has_promotion', '')
            is distinct from (observed ->> 'has_promotion')
            then 'promotion:' || (observed ->> 'has_promotion')
          when coalesce(item.baseline ->> 'price_amount', '')
            is distinct from (observed ->> 'price_amount')
            then 'price:' || (observed ->> 'price_amount')
          else null
        end;
        change_payload := jsonb_build_object(
          'before', item.baseline,
          'after', observed
        );
      else
        -- One alert per run per category: an hourly check that finds several
        -- new products reports the newest and leaves the rest to the list.
        select jsonb_build_object('product_id', product.id)
        into observed
        from public.products product
        where product.category_id = item.category_id
          and product.status = 'approved'
          and product.approved_at > coalesce(
            (item.baseline ->> 'checked_at')::timestamptz,
            item.created_at
          )
        order by product.approved_at desc
        limit 1;

        change_key := case
          when observed is null then null
          else 'new_product:' || (observed ->> 'product_id')
        end;
        change_payload := coalesce(observed, '{}'::jsonb);
        observed := jsonb_build_object(
          'checked_at', to_char(now(), 'YYYY-MM-DD"T"HH24:MI:SSOF')
        );
      end if;

      if change_key is not null then
        insert into public.notifications (
          user_id,
          deduplication_key,
          kind,
          title,
          body,
          internal_path
        )
        values (
          watchlist.user_id,
          'watchlist:' || item.id || ':' || change_key,
          'watchlist',
          watchlist.name,
          'A watched item changed: ' || split_part(change_key, ':', 1) || '.',
          '/watchlists'
        )
        on conflict do nothing
        returning id into created_notification;

        insert into public.product_watchlist_deliveries (
          item_id,
          change_key,
          change_payload,
          notification_id
        )
        values (item.id, change_key, change_payload, created_notification)
        on conflict do nothing;

        delivered_count := delivered_count + 1;
      end if;

      -- The baseline advances whether or not an alert fired, so a change is
      -- reported once rather than on every subsequent run.
      update public.product_watchlist_items
      set baseline = observed
      where id = item.id;
    end loop;

    update public.product_watchlists
    set
      last_checked_at = now(),
      next_check_at = now() + interval '1 hour',
      updated_at = now()
    where id = watchlist.id;
  end loop;

  return delivered_count;
end;
$$;

create or replace function public.admin_catalog_overview()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  overview jsonb;
begin
  perform private.assert_administrator();

  -- One round trip rather than a dashboard that opens a dozen. Every figure
  -- here is a count an administrator acts on, not a vanity metric.
  select jsonb_build_object(
    'product_status_counts', coalesce((
      select jsonb_object_agg(grouped.status, grouped.total)
      from (
        select status::text as status, count(*) as total
        from public.products
        group by status
      ) grouped
    ), '{}'::jsonb),
    'oldest_pending_at', (
      select min(submitted_at)
      from public.products
      where status = 'pending'
    ),
    'active_role_counts', coalesce((
      select jsonb_object_agg(grouped.role, grouped.total)
      from (
        select role::text as role, count(*) as total
        from public.profiles
        where is_active
        group by role
      ) grouped
    ), '{}'::jsonb),
    'disabled_account_count', (
      select count(*) from public.profiles where not is_active
    ),
    'category_count', (select count(*) from public.categories),
    'tag_count', (select count(*) from public.tags),
    'active_template_count', (
      select count(*)
      from public.templates
      where is_active and archived_at is null
    ),
    -- A category with no active template accepts drafts that can never be
    -- submitted, so this is a governance gap and not a statistic.
    'category_without_template_count', (
      select count(*)
      from public.categories category
      where not exists (
        select 1
        from public.templates template
        where template.category_id = category.id
          and template.is_active
          and template.archived_at is null
      )
    ),
    'collection_count', (select count(*) from public.collections),
    'active_homepage_section_count', (
      select count(*) from public.homepage_sections where is_active
    ),
    'unmapped_source_category_count', (
      select count(*)
      from public.ali_source_categories
      where category_id is null
    ),
    'unacknowledged_alert_count', (
      select count(*)
      from public.affiliate_data_alerts
      where acknowledged_at is null
    ),
    'drifted_product_count', (
      select count(*) from public.products where snapshot_has_drift
    ),
    'queued_broadcast_count', (
      select count(*)
      from public.notification_campaigns
      where status = 'queued'
    ),
    -- An approved product with no hero renders as a gap on every public
    -- surface, so it belongs beside the review queue rather than in a report.
    'approved_without_hero_count', (
      select count(*)
      from public.products product
      where product.status = 'approved'
        and not exists (
          select 1
          from public.product_media media
          where media.product_id = product.id
            and media.is_hero
        )
    ),
    'failed_job_count', (
      select count(*) from public.job_runs where status = 'failed'
    )
  )
  into overview;

  return overview;
end;
$$;

create or replace function public.set_product_publication(
  p_product_id uuid,
  p_status public.product_status,
  p_note text default null
)
returns public.products
language plpgsql
security definer
set search_path = ''
as $$
declare
  before_product public.products;
  updated public.products;
begin
  perform private.assert_administrator();

  select *
  into before_product
  from public.products
  where id = p_product_id
  for update;

  if before_product.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Product not found.';
  end if;

  -- `review_product` owns every decision on a pending submission. This covers
  -- only what happens to a product that has already been published once, so
  -- the two paths cannot disagree about a queue entry.
  if (before_product.status, p_status) not in (
        ('approved', 'unpublished'),
        ('unpublished', 'approved'),
        ('approved', 'rejected'),
        ('unpublished', 'rejected')
      ) then
    raise exception using
      errcode = '23514',
      message = 'That publication change is not permitted.';
  end if;

  if p_status = 'rejected'
      and length(trim(coalesce(p_note, ''))) = 0 then
    raise exception using
      errcode = '23514',
      message = 'A note is required when returning a product to its curator.';
  end if;

  update public.products
  set
    status = p_status,
    -- Re-publishing stamps a fresh approval; unpublishing keeps the original
    -- so the catalogue history still records when the product went live.
    approved_at = case
      when p_status = 'approved' then now()
      when p_status = 'rejected' then null
      else approved_at
    end,
    rejected_at = case when p_status = 'rejected' then now() else null end,
    rejection_note = case
      when p_status = 'rejected' then trim(p_note)
      else null
    end,
    editor_revision = editor_revision + 1
  where id = p_product_id
  returning * into updated;

  insert into public.product_revisions (
    product_id,
    revision,
    actor_id,
    snapshot
  )
  values (
    updated.id,
    updated.editor_revision,
    (select auth.uid()),
    to_jsonb(updated)
  );

  insert into public.audit_events (
    actor_id,
    action,
    entity_type,
    entity_id,
    before_value,
    after_value
  )
  values (
    (select auth.uid()),
    'product.' || p_status::text,
    'product',
    p_product_id::text,
    to_jsonb(before_product),
    to_jsonb(updated)
  );

  return updated;
end;
$$;

create or replace function public.override_curator_rating(
  p_product_id uuid,
  p_rating numeric,
  p_rationale text
)
returns public.products
language plpgsql
security definer
set search_path = ''
as $$
declare
  before_product public.products;
  updated public.products;
begin
  perform private.assert_administrator();

  if p_rating is not null and (p_rating < 0 or p_rating > 5) then
    raise exception using
      errcode = '22023',
      message = 'Curator rating must be between 0 and 5.';
  end if;

  -- Required even when clearing the override: recording why an administrator
  -- disagreed with the curator is the whole point of keeping the field.
  if length(trim(coalesce(p_rationale, ''))) = 0 then
    raise exception using
      errcode = '23514',
      message = 'A rationale is required for a rating override.';
  end if;

  select *
  into before_product
  from public.products
  where id = p_product_id
  for update;

  if before_product.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Product not found.';
  end if;

  -- `editor_revision` is the curator's edit-conflict token. An override does
  -- not touch anything the curator writes, so bumping it would make an open
  -- editor conflict for no reason.
  update public.products
  set
    admin_rating_override = p_rating,
    admin_rating_reason = trim(p_rationale)
  where id = p_product_id
  returning * into updated;

  insert into public.audit_events (
    actor_id,
    action,
    entity_type,
    entity_id,
    before_value,
    after_value
  )
  values (
    (select auth.uid()),
    'product.rating_override',
    'product',
    p_product_id::text,
    jsonb_build_object(
      'curator_rating', before_product.curator_rating,
      'admin_rating_override', before_product.admin_rating_override,
      'admin_rating_reason', before_product.admin_rating_reason
    ),
    jsonb_build_object(
      'curator_rating', updated.curator_rating,
      'admin_rating_override', updated.admin_rating_override,
      'admin_rating_reason', updated.admin_rating_reason
    )
  );

  return updated;
end;
$$;

create or replace function public.delete_product(p_product_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  before_product public.products;
begin
  perform private.assert_administrator();

  select *
  into before_product
  from public.products
  where id = p_product_id
  for update;

  if before_product.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Product not found.';
  end if;

  insert into public.audit_events (
    actor_id,
    action,
    entity_type,
    entity_id,
    before_value
  )
  values (
    (select auth.uid()),
    'product.delete',
    'product',
    p_product_id::text,
    to_jsonb(before_product)
  );

  begin
    delete from public.products where id = p_product_id;
  exception
    -- `affiliate_clicks`, `collection_products`, and `product_campaign_items`
    -- all reference a product with `on delete restrict`. Losing a click row
    -- would silently destroy outbound attribution, so the refusal is reported
    -- with the reversible alternative rather than worked around.
    when foreign_key_violation then
      raise exception using
        errcode = '23503',
        message = 'This product has attribution or placement history. '
          || 'Unpublish it instead of deleting it.';
  end;
end;
$$;

create or replace function public.resolve_media_health(
  p_media_ids uuid[],
  p_actor_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  wanted_ids uuid[] := coalesce(p_media_ids, array[]::uuid[]);
  affected_ids uuid[];
  target_id uuid;
  removed_count integer;
  unpublished_ids uuid[] := array[]::uuid[];
  withdrawn public.products;
  outcome jsonb;
begin
  -- Deliberately not callable by `authenticated`. Removing a reference is only
  -- safe once the server has re-probed it, which is `media-health`'s job, so
  -- this is granted to `service_role` alone and takes its actor as an argument.
  select coalesce(array_agg(distinct media.product_id), array[]::uuid[])
  into affected_ids
  from public.product_media media
  where media.id = any (wanted_ids);

  delete from public.product_media where id = any (wanted_ids);
  get diagnostics removed_count = row_count;

  foreach target_id in array affected_ids loop
    -- Gallery order is renumbered over the survivors so a removal never leaves
    -- a gap, and the hero keeps leading the gallery as every read model
    -- assumes it does.
    with ordered as (
      select
        id,
        (row_number() over (order by is_hero desc, sort_order, id) - 1)
          as position
      from public.product_media
      where product_id = target_id
    )
    update public.product_media media
    set sort_order = ordered.position::integer
    from ordered
    where media.id = ordered.id;

    if not exists (
      select 1
      from public.product_media
      where product_id = target_id
        and is_hero
    ) then
      update public.product_media
      set is_hero = true
      where id = (
        select id
        from public.product_media
        where product_id = target_id
        order by sort_order, id
        limit 1
      );
    end if;

    -- An approved product with an empty gallery is a broken public page, so it
    -- is withdrawn rather than left live. The curator repairs and resubmits.
    if not exists (
      select 1 from public.product_media where product_id = target_id
    ) then
      update public.products
      set
        status = 'unpublished',
        editor_revision = editor_revision + 1
      where id = target_id
        and status = 'approved'
      returning * into withdrawn;

      if withdrawn.id is not null then
        unpublished_ids := unpublished_ids || withdrawn.id;

        insert into public.product_revisions (
          product_id,
          revision,
          actor_id,
          snapshot
        )
        values (
          withdrawn.id,
          withdrawn.editor_revision,
          p_actor_id,
          to_jsonb(withdrawn)
        );
      end if;
    end if;
  end loop;

  outcome := jsonb_build_object(
    'removed_count', removed_count,
    'product_ids', to_jsonb(affected_ids),
    'unpublished_product_ids', to_jsonb(unpublished_ids)
  );

  insert into public.audit_events (
    actor_id,
    action,
    entity_type,
    entity_id,
    after_value
  )
  values (
    p_actor_id,
    'product_media.cleanup',
    'product_media',
    null,
    outcome
  );

  return outcome;
end;
$$;

-- Coupons and campaigns about to expire, soonest first (A9).
--
-- The authorisation is the whole reason this is `plpgsql` rather than a view.
-- `security definer` turns row-level security off for the body, so scoping a
-- caller cannot be left to the policies on either table: it has to be written
-- here. This function serves two roles from one definition, so it must not
-- assert an administrator unconditionally the way the console's other reads
-- do. The rule instead:
--
--   * An administrator sees every coupon and every campaign.
--   * A curator sees only campaigns they own (`product_campaigns.owner_id`)
--     and only coupons cached against products they own. A coupon whose
--     product row is gone has no owner, so the left join yields a null
--     `owner_id`, `owner_id = caller` is null rather than true, and the
--     curator does not see it. That is the intended reading of the null.
--
-- Three shapes the behaviour note did not anticipate, each forced by the
-- schema: `affiliate_promotions` has no `title`, so `benefit` — its only
-- human-readable, `not null` description — is the entry's title; neither
-- table carries a currency, so a coupon reports the currency its product's
-- price is denominated in and a campaign reports null rather than a guess;
-- and `product_id` is nullable, so the join is a left join and an orphaned
-- coupon stays visible to an administrator with a null slug.
--
-- Sorted by `ends_at` with nulls last. An entry with no end date never
-- expires, so it cannot be placed on a timeline; it sorts to the bottom and
-- the interface labels it rather than inventing a countdown for it.
--
-- Nothing here publishes an amount, so no `numeric` is cast and no money
-- crosses this boundary at all.
create or replace function public.promotion_expiry_calendar()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  is_admin boolean;
  entry_limit constant integer := 500;
  coupon_total bigint;
  campaign_total bigint;
  entries jsonb;
begin
  if caller is null then
    raise exception using
      errcode = '42501',
      message = 'A signed-in curator or administrator is required.';
  end if;

  is_admin := private.is_administrator();

  with coupon as (
    select
      promotion.id as id,
      'coupon' as kind,
      promotion.product_id as product_id,
      product.slug as slug,
      product.title_ar as product_title,
      promotion.benefit as title,
      promotion.code as code,
      promotion.starts_at as starts_at,
      promotion.ends_at as ends_at,
      promotion.country_code as country_code,
      product.price_currency as currency_code
    from public.affiliate_promotions promotion
    left join public.products product
      on product.id = promotion.product_id
    -- A withdrawn coupon is not an upcoming expiry, and showing one would
    -- invite an operator to act on an offer the provider already pulled.
    where promotion.is_active
      and (is_admin or product.owner_id = caller)
  ),
  campaign as (
    select
      campaign_row.id as id,
      'campaign' as kind,
      null::uuid as product_id,
      campaign_row.slug as slug,
      null::text as product_title,
      campaign_row.default_title as title,
      null::text as code,
      campaign_row.starts_at as starts_at,
      campaign_row.ends_at as ends_at,
      null::text as country_code,
      null::text as currency_code
    from public.product_campaigns campaign_row
    -- Every status except archived: a draft's window is still something its
    -- owner planned, and the calendar is about windows rather than about
    -- publication. An archived campaign is finished by definition.
    where campaign_row.archived_at is null
      and campaign_row.status <> 'archived'::public.campaign_status
      and (is_admin or campaign_row.owner_id = caller)
  ),
  merged as (
    select * from coupon
    union all
    select * from campaign
  ),
  ordered as (
    select *
    from merged
    order by merged.ends_at asc nulls last, merged.title asc
    limit entry_limit
  )
  select
    (select count(*) from coupon),
    (select count(*) from campaign),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'id', ordered.id,
            'kind', ordered.kind,
            'product_id', ordered.product_id,
            'slug', ordered.slug,
            'product_title', ordered.product_title,
            'title', ordered.title,
            'code', ordered.code,
            'starts_at', ordered.starts_at,
            'ends_at', ordered.ends_at,
            'country_code', ordered.country_code,
            'currency_code', ordered.currency_code
          )
          order by ordered.ends_at asc nulls last, ordered.title asc
        )
        from ordered
      ),
      '[]'::jsonb
    )
  into coupon_total, campaign_total, entries;

  -- The two totals count what this caller may see before the bound is
  -- applied, which is what lets the interface distinguish "no coupon has
  -- ever been cached" from "coupons exist, none of them upcoming". Without
  -- them an empty list has no explanation, and an unexplained empty screen
  -- is the failure this surface exists to avoid.
  return jsonb_build_object(
    'generated_at', now(),
    'scope', case when is_admin then 'administrator' else 'own' end,
    'entry_limit', entry_limit,
    'truncated', (coupon_total + campaign_total) > entry_limit,
    'coupon_total', coupon_total,
    'campaign_total', campaign_total,
    'entries', entries
  );
end;
$$;

comment on function public.promotion_expiry_calendar() is
  'Coupon and campaign expiries, soonest first. An administrator sees every '
  'row; a curator sees only campaigns they own and coupons on products they '
  'own. Scope is decided here because security definer bypasses RLS.';

create or replace function public.clear_provider_key(p_provider_kind text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  config private.provider_configs;
begin
  perform private.assert_administrator();

  select * into config
  from private.provider_configs
  where provider_kind = p_provider_kind;

  -- A grant is revoked by reconnecting, not by clearing: dropping the
  -- Dropshipping tokens here would strand the one operations account.
  if not found or config.credential_kind <> 'api_key' then
    raise exception using
      errcode = '22023',
      message = 'Unknown AI provider.';
  end if;

  update private.provider_configs
  set
    vault_secret_id = null,
    is_enabled = false,
    updated_by = auth.uid(),
    updated_at = now()
  where provider_kind = p_provider_kind;

  if config.vault_secret_id is not null then
    delete from vault.secrets where id = config.vault_secret_id;
  end if;
end;
$$;

-- Reads the decrypted grant. Service role only: this returns a credential.
create or replace function public.read_provider_grant(p_provider_kind text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  config private.provider_configs;
  stored text;
begin
  select * into config
  from private.provider_configs
  where provider_kind = p_provider_kind
    and is_enabled;

  if not found or config.vault_secret_id is null then
    return null;
  end if;

  select secrets.decrypted_secret into stored
  from vault.decrypted_secrets secrets
  where secrets.id = config.vault_secret_id;

  if stored is null then
    return null;
  end if;

  return jsonb_build_object(
    'tokens', stored::jsonb,
    'credential_kind', config.credential_kind,
    'provider_name', config.provider_name,
    'model_name', config.model_name,
    'fallback_provider_name', config.fallback_provider_name,
    'fallback_model_name', config.fallback_model_name,
    'connected_account', config.connected_account,
    'access_expires_at', config.access_expires_at,
    'refresh_expires_at', config.refresh_expires_at
  );
exception
  -- A secret that is not JSON is a mangled credential, not a reason to fail
  -- every product page: the caller treats null as "not configured" and falls
  -- back.
  when invalid_text_representation then
    return null;
end;
$$;

-- Replaces an AI provider's key and model choice.
--
-- Administrator-checked here rather than behind an Edge Function, because
-- writing a key needs no network call: `ali-ds-grant` is a function only
-- because it has to exchange a code with AliExpress first. The key goes from
-- the request straight into Vault, and nothing an administrator can call ever
-- returns it.
create or replace function public.write_provider_key(
  p_provider_kind text,
  p_api_key text default null,
  p_provider_name text default null,
  p_model_name text default null,
  p_fallback_provider_name text default null,
  p_fallback_model_name text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  config private.provider_configs;
  secret uuid;
  supplied text;
begin
  perform private.assert_administrator();

  select * into config
  from private.provider_configs
  where provider_kind = p_provider_kind;

  -- A grant is not a key: refusing here keeps `write_provider_grant`'s
  -- access/refresh pair the only way the Dropshipping row is ever written.
  if not found or config.credential_kind <> 'api_key' then
    raise exception using
      errcode = '22023',
      message = 'Unknown AI provider.';
  end if;

  secret := config.vault_secret_id;
  supplied := nullif(btrim(p_api_key), '');
  -- No key supplied means "keep the stored one", so a model can be changed
  -- without re-pasting a secret the administrator cannot read back.
  if supplied is not null then
    if secret is null then
      secret := vault.create_secret(
        jsonb_build_object('api_key', supplied)::text,
        'provider_key:' || p_provider_kind,
        'API key held for ' || p_provider_kind
      );
    else
      perform vault.update_secret(
        secret,
        jsonb_build_object('api_key', supplied)::text
      );
    end if;
  end if;

  update private.provider_configs
  set
    vault_secret_id = secret,
    provider_name = coalesce(
      nullif(btrim(p_provider_name), ''), provider_name
    ),
    model_name = nullif(btrim(p_model_name), ''),
    fallback_provider_name = nullif(btrim(p_fallback_provider_name), ''),
    fallback_model_name = nullif(btrim(p_fallback_model_name), ''),
    -- Enabled exactly when a key exists, so `read_provider_grant` can never
    -- hand a caller an enabled provider with nothing behind it.
    is_enabled = secret is not null,
    updated_by = auth.uid(),
    updated_at = now()
  where provider_kind = p_provider_kind;
end;
$$;

-- Writes a grant, creating the Vault secret on first connection.
--
-- `p_tokens` carries whatever the provider returned, so a refresh token that
-- rotates and one that does not are both stored the same way and neither
-- needs a code change.
create or replace function public.write_provider_grant(
  p_provider_kind text,
  p_tokens jsonb,
  p_access_expires_at timestamptz,
  p_refresh_expires_at timestamptz,
  p_connected_account text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  existing uuid;
begin
  if p_tokens ->> 'access_token' is null
    or p_tokens ->> 'refresh_token' is null then
    raise exception using
      errcode = '22023',
      message = 'A grant needs both an access token and a refresh token.';
  end if;

  select vault_secret_id into existing
  from private.provider_configs
  where provider_kind = p_provider_kind;

  if existing is null then
    existing := vault.create_secret(
      p_tokens::text,
      'provider_grant:' || p_provider_kind,
      'OAuth grant held for ' || p_provider_kind
    );
  else
    perform vault.update_secret(existing, p_tokens::text);
  end if;

  update private.provider_configs
  set
    vault_secret_id = existing,
    is_enabled = true,
    connected_account = coalesce(p_connected_account, connected_account),
    connected_at = coalesce(connected_at, now()),
    access_expires_at = p_access_expires_at,
    refresh_expires_at = p_refresh_expires_at,
    updated_at = now()
  where provider_kind = p_provider_kind;

  if not found then
    raise exception using
      errcode = '22023',
      message = 'Unknown provider kind.';
  end if;
end;
$$;

-- What an administrator may see: whether a grant exists and when it dies.
-- Never the token itself, which is why this is a separate function from
-- `read_provider_grant` rather than a parameter on it.
create or replace function public.provider_grant_status()
returns table (
  provider_kind text,
  provider_name text,
  credential_kind text,
  is_connected boolean,
  model_name text,
  fallback_provider_name text,
  fallback_model_name text,
  connected_account text,
  connected_at timestamptz,
  access_expires_at timestamptz,
  refresh_expires_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    config.provider_kind,
    config.provider_name,
    config.credential_kind,
    config.is_enabled and config.vault_secret_id is not null,
    config.model_name,
    config.fallback_provider_name,
    config.fallback_model_name,
    config.connected_account,
    config.connected_at,
    config.access_expires_at,
    config.refresh_expires_at
  from private.provider_configs config
  where private.is_administrator()
  order by config.credential_kind, config.provider_kind;
$$;

-- Tells every administrator before a grant expires, rather than after.
--
-- Decision 17's damage was not that the exchange rates expired; it was that
-- nothing said so, and every price rendered null for four days. A dead
-- provider grant is that same failure, so it gets the alert that incident
-- should have had. Deduplicated on the expiry itself, so an approaching
-- deadline is announced once and a renewed grant announces again.
create or replace function public.process_provider_grant_alerts()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  written integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  with expiring as (
    select
      config.provider_kind,
      config.provider_name,
      config.refresh_expires_at
    from private.provider_configs config
    where config.is_enabled
      and config.vault_secret_id is not null
      and config.refresh_expires_at is not null
      and config.refresh_expires_at < now() + interval '24 hours'
  ),
  announced as (
    insert into public.notifications (
      user_id, deduplication_key, kind, title, body, internal_path
    )
    select
      administrator.id,
      'provider_grant:' || expiring.provider_kind || ':'
        || extract(epoch from expiring.refresh_expires_at)::bigint,
      'provider_grant',
      expiring.provider_name,
      case
        when expiring.refresh_expires_at <= now()
          then 'The connection has expired. Product details, shipping and '
            || 'delivery estimates are unavailable until it is reconnected.'
        else 'The connection expires within a day. Reconnect it to keep '
          || 'product details, shipping and delivery estimates live.'
      end,
      '/admin/settings'
    from expiring
    cross join public.profiles administrator
    where administrator.role = 'administrator'
      and administrator.is_active
    on conflict (user_id, deduplication_key) do nothing
    returning 1
  )
  select count(*) into written from announced;

  return written;
end;
$$;

-- Wave 6 affiliate earnings reads.
--
-- Three rules both functions obey:
--
--   Money is never summed across currencies. `affiliate_orders.currency_code`
--   is the currency the buyer settled in, one per row, so every amount comes
--   back as an array of `{currency_code, amount}` objects.
--
--   Money is returned as `text`. A `numeric(16, 2)` sent through JSON becomes
--   a double on the client and loses the cent it was storing exactly.
--
--   An order's moment is `coalesce(ordered_at, created_at)`. `ordered_at`
--   comes from the provider's payment time, which a malformed record can be
--   missing; ingestion time is then the only honest stand-in.
--
-- `affiliate_orders.attributed_click_id` is **permanently null** today:
-- `affiliate-link` sends one static AliExpress tracking id for every product
-- and every shopper, so no per-click match exists to make. `affiliate_funnel`
-- returns `attribution_available` beside the attributed figures, so a zero
-- reads as "not measured" rather than "measured, and it was none".
--
-- One mapping, because the provider's names and this schema's names differ
-- (see supabase/functions/ali-orders/index.ts): `estimated_commission` holds
-- the provider's `estimated_paid_commission`, and `settled_commission` holds
-- its `estimated_finished_commission`, written only at settlement.

-- Affiliate earnings over a trailing window, for administrators.
--
-- `invalid` orders are excluded from every money figure but still counted, so
-- the cancelled ones are visible without inflating what was earned. Orders
-- with no matching catalogue product still count in the totals; they are
-- simply absent from the two ranked lists, which need a product to rank.
create or replace function public.affiliate_earnings(
  p_days integer default 365
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  window_days integer;
  since timestamptz;
  earnings jsonb;
begin
  perform private.assert_administrator();
  window_days := greatest(coalesce(p_days, 365), 1);
  since := now() - make_interval(days => window_days);

  with scoped as (
    select
      affiliate_order.product_id,
      affiliate_order.normalized_status,
      affiliate_order.currency_code,
      affiliate_order.gross_amount,
      affiliate_order.estimated_commission,
      affiliate_order.settled_commission,
      coalesce(
        affiliate_order.ordered_at,
        affiliate_order.created_at
      ) as placed_at
    from public.affiliate_orders affiliate_order
    where coalesce(
      affiliate_order.ordered_at,
      affiliate_order.created_at
    ) >= since
  ),
  counted as (
    select
      count(*) as orders,
      count(*) filter (
        where scoped.normalized_status = 'settled'
      ) as settled_orders,
      count(*) filter (
        where scoped.normalized_status = 'invalid'
      ) as invalid_orders
    from scoped
  ),
  paid_amounts as (
    select scoped.currency_code, sum(scoped.gross_amount) as amount
    from scoped
    where scoped.normalized_status <> 'invalid'
      and scoped.gross_amount is not null
    group by scoped.currency_code
  ),
  estimated_amounts as (
    select scoped.currency_code, sum(scoped.estimated_commission) as amount
    from scoped
    where scoped.normalized_status <> 'invalid'
      and scoped.estimated_commission is not null
    group by scoped.currency_code
  ),
  settled_amounts as (
    select scoped.currency_code, sum(scoped.settled_commission) as amount
    from scoped
    where scoped.settled_commission is not null
    group by scoped.currency_code
  ),
  monthly_orders as (
    select
      to_char(date_trunc('month', scoped.placed_at), 'YYYY-MM') as month,
      count(*) as orders
    from scoped
    group by 1
  ),
  monthly_amounts as (
    select
      to_char(date_trunc('month', scoped.placed_at), 'YYYY-MM') as month,
      scoped.currency_code,
      sum(scoped.estimated_commission) as amount
    from scoped
    where scoped.normalized_status <> 'invalid'
      and scoped.estimated_commission is not null
    group by 1, 2
  ),
  product_orders as (
    select scoped.product_id, count(*) as orders
    from scoped
    where scoped.product_id is not null
    group by scoped.product_id
  ),
  product_amounts as (
    select
      scoped.product_id,
      scoped.currency_code,
      sum(scoped.estimated_commission) as amount
    from scoped
    where scoped.product_id is not null
      and scoped.normalized_status <> 'invalid'
      and scoped.estimated_commission is not null
    group by 1, 2
  ),
  curator_orders as (
    select product.owner_id as curator_id, count(*) as orders
    from scoped
    join public.products product on product.id = scoped.product_id
    where product.owner_id is not null
    group by product.owner_id
  ),
  curator_amounts as (
    select
      product.owner_id as curator_id,
      scoped.currency_code,
      sum(scoped.estimated_commission) as amount
    from scoped
    join public.products product on product.id = scoped.product_id
    where product.owner_id is not null
      and scoped.normalized_status <> 'invalid'
      and scoped.estimated_commission is not null
    group by 1, 2
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'totals', jsonb_build_object(
      'orders', (select counted.orders from counted),
      'settled_orders', (select counted.settled_orders from counted),
      'invalid_orders', (select counted.invalid_orders from counted),
      'paid_amount', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', paid_amounts.currency_code,
            'amount', paid_amounts.amount::text
          )
          order by paid_amounts.currency_code
        )
        from paid_amounts
      ), '[]'::jsonb),
      'estimated_commission', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', estimated_amounts.currency_code,
            'amount', estimated_amounts.amount::text
          )
          order by estimated_amounts.currency_code
        )
        from estimated_amounts
      ), '[]'::jsonb),
      'settled_commission', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', settled_amounts.currency_code,
            'amount', settled_amounts.amount::text
          )
          order by settled_amounts.currency_code
        )
        from settled_amounts
      ), '[]'::jsonb)
    ),
    -- Newest month first: an administrator opens this to read the month that
    -- just closed, not the one a year ago.
    'monthly', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'month', monthly_orders.month,
          'orders', monthly_orders.orders,
          'commission', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', monthly_amounts.currency_code,
                'amount', monthly_amounts.amount::text
              )
              order by monthly_amounts.currency_code
            )
            from monthly_amounts
            where monthly_amounts.month = monthly_orders.month
          ), '[]'::jsonb)
        )
        order by monthly_orders.month desc
      )
      from monthly_orders
    ), '[]'::jsonb),
    -- Ranked by order count, never by commission: commissions are per
    -- currency, so ordering by one would compare two different units.
    'top_products', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'id', ranked.product_id,
          'name', ranked.name,
          'orders', ranked.orders,
          'commission', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', product_amounts.currency_code,
                'amount', product_amounts.amount::text
              )
              order by product_amounts.currency_code
            )
            from product_amounts
            where product_amounts.product_id = ranked.product_id
          ), '[]'::jsonb)
        )
        order by ranked.orders desc, ranked.name, ranked.product_id
      )
      from (
        select
          product_orders.product_id,
          coalesce(product.title_ar, '') as name,
          product_orders.orders
        from product_orders
        left join public.products product
          on product.id = product_orders.product_id
        order by product_orders.orders desc, product_orders.product_id
        limit 20
      ) ranked
    ), '[]'::jsonb),
    'top_curators', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'id', ranked.curator_id,
          'name', ranked.name,
          'orders', ranked.orders,
          'commission', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', curator_amounts.currency_code,
                'amount', curator_amounts.amount::text
              )
              order by curator_amounts.currency_code
            )
            from curator_amounts
            where curator_amounts.curator_id = ranked.curator_id
          ), '[]'::jsonb)
        )
        order by ranked.orders desc, ranked.name, ranked.curator_id
      )
      from (
        select
          curator_orders.curator_id,
          coalesce(curator.display_name, '') as name,
          curator_orders.orders
        from curator_orders
        left join public.profiles curator
          on curator.id = curator_orders.curator_id
        order by curator_orders.orders desc, curator_orders.curator_id
        limit 20
      ) ranked
    ), '[]'::jsonb)
  ) into earnings;

  return earnings;
end;
$$;

comment on function public.affiliate_earnings(integer) is
  'Affiliate order counts and per-currency commission over a window.';

-- The affiliate funnel from impression to settled commission.
--
-- The click-through rate is null rather than zero with no impressions at all:
-- "nobody clicked" and "nobody looked" are different answers, and only the
-- first is a measurement.
create or replace function public.affiliate_funnel(
  p_days integer default 365
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  window_days integer;
  since timestamptz;
  funnel jsonb;
begin
  perform private.assert_administrator();
  window_days := greatest(coalesce(p_days, 365), 1);
  since := now() - make_interval(days => window_days);

  with scoped as (
    select
      affiliate_order.normalized_status,
      affiliate_order.currency_code,
      affiliate_order.estimated_commission,
      affiliate_order.settled_commission,
      affiliate_order.attributed_click_id
    from public.affiliate_orders affiliate_order
    where coalesce(
      affiliate_order.ordered_at,
      affiliate_order.created_at
    ) >= since
  ),
  counted as (
    select
      count(*) as orders,
      count(*) filter (
        where scoped.attributed_click_id is not null
      ) as attributed_orders,
      count(*) filter (
        where scoped.normalized_status = 'settled'
      ) as settled_orders,
      count(*) filter (
        where scoped.normalized_status = 'invalid'
      ) as invalid_orders
    from scoped
  ),
  impressions as (
    select count(*) as total
    from public.product_events event
    where event.occurred_at >= since
      and event.event_type = 'view'
  ),
  clicks as (
    select count(*) as total
    from public.affiliate_clicks click
    where click.clicked_at >= since
  ),
  attributed_amounts as (
    select scoped.currency_code, sum(scoped.estimated_commission) as amount
    from scoped
    where scoped.attributed_click_id is not null
      and scoped.estimated_commission is not null
    group by scoped.currency_code
  ),
  paid_commission_amounts as (
    select scoped.currency_code, sum(scoped.estimated_commission) as amount
    from scoped
    where scoped.normalized_status <> 'invalid'
      and scoped.estimated_commission is not null
    group by scoped.currency_code
  ),
  finished_commission_amounts as (
    select scoped.currency_code, sum(scoped.settled_commission) as amount
    from scoped
    where scoped.settled_commission is not null
    group by scoped.currency_code
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'impressions', (select impressions.total from impressions),
    'affiliate_clicks', (select clicks.total from clicks),
    'click_through_rate', (
      select case
        when impressions.total = 0 then null
        else round(clicks.total::numeric / impressions.total::numeric, 4)
      end
      from impressions
      cross join clicks
    ),
    'orders', (select counted.orders from counted),
    'attributed_orders', (select counted.attributed_orders from counted),
    -- False whenever nothing in the window carries a click, which is every
    -- window today: `affiliate-link` sends one static tracking id, so the
    -- provider has no per-click identity to return. The reader says
    -- "not available" instead of drawing a zero.
    'attribution_available',
      (select counted.attributed_orders from counted) > 0,
    'attributed_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', attributed_amounts.currency_code,
          'amount', attributed_amounts.amount::text
        )
        order by attributed_amounts.currency_code
      )
      from attributed_amounts
    ), '[]'::jsonb),
    'settled_orders', (select counted.settled_orders from counted),
    'invalid_orders', (select counted.invalid_orders from counted),
    'estimated_paid_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', paid_commission_amounts.currency_code,
          'amount', paid_commission_amounts.amount::text
        )
        order by paid_commission_amounts.currency_code
      )
      from paid_commission_amounts
    ), '[]'::jsonb),
    'estimated_finished_commission', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'currency_code', finished_commission_amounts.currency_code,
          'amount', finished_commission_amounts.amount::text
        )
        order by finished_commission_amounts.currency_code
      )
      from finished_commission_amounts
    ), '[]'::jsonb)
  ) into funnel;

  return funnel;
end;
$$;

comment on function public.affiliate_funnel(integer) is
  'Impressions, affiliate clicks, orders and commission over a window.';
