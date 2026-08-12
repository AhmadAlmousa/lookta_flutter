-- Let a product be moved to the category it belonged in all along.
--
-- A curator files a product under the wrong category and there was no way
-- back: `save_product_draft` never read `category_id`, so the only remedy was
-- deleting the draft and importing the product again — losing the copy, the
-- gallery framing, the option order and the revision history along with the
-- mistake. `create_product_draft` asks for the category once, at a point where
-- the curator has seen a title and a photograph and nothing else.
--
-- So the patch now carries `category_id`, and the active template is resolved
-- from the category the product is moving *to*. That is what makes the
-- specification structure move with it: the delete already standing below
-- drops every stored value whose field belongs to a template the product no
-- longer follows, so a product reclassified out of Headphones stops answering
-- Headphones' questions in the same statement that reclassifies it.
--
-- Who may do it needs no new rule. `private.can_edit_product` already says a
-- curator may change their own draft or one an administrator returned, and an
-- administrator may change any product at any status.
--
-- A patch that changes the category must not also carry `specs`: the values it
-- would carry were answered against the old template, and the check below
-- refuses a value whose field is not in the active one. The editor sends the
-- reclassification on its own for that reason.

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
  target_category uuid;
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

  -- Reclassification. A product filed under the wrong category is not one to
  -- import again: its copy, its gallery, its options, its owner and its whole
  -- revision history still apply, and only the category and what hangs off it
  -- move. Who may do it needs no rule of its own — `can_edit_product` above
  -- already says a curator may change their own draft or a returned one, and
  -- an administrator may change any product at any status.
  --
  -- Compared as text rather than cast, like the tag identifiers below: a
  -- malformed value becomes a caller-facing refusal here instead of an opaque
  -- `22P02` from the cast itself.
  if p_patch ? 'category_id' then
    if jsonb_typeof(p_patch -> 'category_id') <> 'string'
        or not exists (
          select 1
          from public.categories category
          where category.id::text = p_patch ->> 'category_id'
        ) then
      raise exception using
        errcode = '22023',
        message = 'The chosen category does not exist.';
    end if;
    target_category := (p_patch ->> 'category_id')::uuid;
  else
    target_category := current_product.category_id;
  end if;

  -- An editable draft always follows its category's current active template.
  -- Re-resolving it here is what lets a draft created before the category had
  -- a template ever be submitted, and it keeps a draft from being reviewed
  -- against fields the catalogue has since archived. Reading it from the
  -- *target* category is what makes reclassification carry the specification
  -- structure with it rather than leaving the product answering the questions
  -- its old category asked.
  select id
  into active_template
  from public.templates
  where category_id = target_category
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
    category_id = target_category,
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
    -- Which of a product's option prices becomes its headline. Only these two
    -- are the curator's to set: `price_amount` itself stays derived, because a
    -- typed figure and a set of variant prices would disagree the moment a
    -- seller changed one. Writing either fires `products_refresh_price`.
    price_display = case
      when p_patch ? 'price_display'
        then (p_patch ->> 'price_display')::public.price_display_mode
      else price_display
    end,
    price_variant_id = case
      when p_patch ? 'price_variant_id'
        then (p_patch ->> 'price_variant_id')::uuid
      else price_variant_id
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
