-- Hide an image instead of destroying it.
--
-- The editor's gallery offered a trash can, and `save_product_draft` deletes
-- any stored row the patch omits, so one tap took the row, its position and
-- its crop with it. Nothing in the product could undo that: a curator who
-- misjudged an image had to find its address again and reframe it by hand.
--
-- `is_hidden` makes the same judgement reversible. The row stays, the patch
-- carries it, and only the public read models skip it — so putting an image
-- back is the same tap again.
--
-- The hero is never hidden, held in three places because each catches a
-- different mistake: the check constraint refuses the state outright, the
-- writer below coerces `is_hidden` off for whichever row is hero, and the
-- client clears the hero flag as it hides. A hidden hero would publish a
-- product whose first image no shopper may see, and `submit_product` now
-- refuses one for the same reason.

alter table public.product_media
  add column if not exists is_hidden boolean not null default false;

alter table public.product_media
  drop constraint if exists product_media_hero_is_visible;
alter table public.product_media
  add constraint product_media_hero_is_visible
  check (not (is_hero and is_hidden));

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
    -- load. This refused every `storage_path` outright, because nothing
    -- produced new pixels. C10 does, so decision 21's reversal condition is
    -- met and a stored object is accepted here for the first time — but only
    -- the exact object `image-edit` writes for *this* product, and only if it
    -- is really in the bucket. Without both halves a client could attach any
    -- object in storage to a product it owns, or record a row pointing at
    -- nothing, and the gallery would render a broken image with no way to
    -- tell which.
    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'media') as item(
        id uuid,
        storage_path text
      )
      where item.id is null
        and item.storage_path is not null
        and (
          item.storage_path !~ (
            '^' || p_product_id::text
            || '/generated/[0-9a-f-]{36}\.(jpg|jpeg|png|webp)$'
          )
          or not exists (
            select 1
            from storage.objects object
            where object.bucket_id = 'product-media'
              and object.name = item.storage_path
          )
        )
    ) then
      raise exception using
        errcode = '22023',
        message = 'A stored image must be one this product generated.';
    end if;

    -- `product_media` already refuses a row that carries neither or both, but
    -- as a `23514` naming a constraint. Refusing here says which of the two a
    -- new image is missing, at the point the curator can still see it.
    if exists (
      select 1
      from jsonb_to_recordset(p_patch -> 'media') as item(
        id uuid,
        source_url text,
        storage_path text
      )
      where item.id is null
        and num_nonnulls(item.source_url, item.storage_path) <> 1
    ) then
      raise exception using
        errcode = '22023',
        message = 'A new image needs exactly one of a source URL or a '
          || 'generated image.';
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
      -- A hero is never hidden: the check constraint says so, and the editor
      -- clears the hero flag as it hides. Coercing here as well means a
      -- caller that sends both cannot turn a refusal into a broken gallery.
      is_hidden = coalesce(item.is_hidden, false) and not item.is_hero,
      crop_metadata = coalesce(item.crop, '{}'::jsonb)
    from jsonb_to_recordset(p_patch -> 'media')
      as item(
        id uuid,
        sort_order integer,
        is_hero boolean,
        is_hidden boolean,
        crop jsonb
      )
    where media.id = item.id
      and media.product_id = p_product_id;

    -- Provenance separates a curator's own addition from ingested source
    -- evidence, which the editor and the administrator review both rely on.
    insert into public.product_media (
      product_id,
      source_url,
      storage_path,
      sort_order,
      is_hero,
      is_hidden,
      crop_metadata,
      provenance
    )
    select
      p_product_id,
      item.source_url,
      item.storage_path,
      item.sort_order,
      item.is_hero,
      coalesce(item.is_hidden, false) and not item.is_hero,
      coalesce(item.crop, '{}'::jsonb),
      -- The generated origin is written by the server, never carried in the
      -- patch: it is what every later surface reads to mark the image and to
      -- keep the fidelity caution standing, so a client able to set it could
      -- launder a generated photograph into an ordinary one.
      case
        when item.storage_path is not null then jsonb_build_object(
          'origin', 'ai_generated',
          'actor_id', (select auth.uid()),
          'human_fidelity_review_required', true
        )
        else jsonb_build_object(
          'origin', 'curator_added',
          'actor_id', (select auth.uid())
        )
      end
    from jsonb_to_recordset(p_patch -> 'media')
      as item(
        id uuid,
        source_url text,
        storage_path text,
        sort_order integer,
        is_hero boolean,
        is_hidden boolean,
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
      and not is_hidden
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
      and not media.is_hidden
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
        and not media.is_hidden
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
            and not media.is_hidden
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
      and not media.is_hidden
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
