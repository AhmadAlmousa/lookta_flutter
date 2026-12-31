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

  -- One AliExpress product is one Lookta product, said before the insert
  -- rather than after it.
  --
  -- `slug` and `ali_product_id` are both unique, and `draftSlug` ends every
  -- slug with the identifier, so a re-import violates both. Left to Postgres,
  -- the curator was told `duplicate key value violates unique constraint
  -- "products_slug_key"` — a column name, not a situation, and least useful
  -- in the very case that needs explaining: when another curator owns the
  -- existing draft, row-level security means this one cannot see what they
  -- collided with. This lookup reads through that policy, which is the whole
  -- reason its answer is worth having.
  --
  -- The identifier travels in `detail` only when the caller owns the product,
  -- because only then is it actionable: the editor route it feeds refuses a
  -- product belonging to someone else, and a link into a refusal is worse
  -- than no link.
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

create or replace function public.log_page_event_context(
  p_idempotency_key uuid,
  p_page_kind text,
  p_entity_id uuid default null,
  p_anonymous_session_id uuid default null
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

  -- `page_kind` is a plain text column, so the allowlist is the only thing
  -- keeping it countable: `admin_stats` groups by this value, and an open
  -- column would fill with typos and one-off names nobody can add up.
  if p_page_kind not in (
    'home',
    'browse',
    'search',
    'likes',
    'profile',
    'product',
    'category',
    'collection',
    'campaign',
    'curator',
    'notifications',
    'saved_searches',
    'watchlists'
  ) then
    raise exception using
      errcode = '22023',
      message = 'Unknown page kind.';
  end if;

  -- `p_entity_id` is stored exactly as it arrives and is deliberately not
  -- joined against any table: a category the shopper opened is worth counting
  -- whether or not that record still exists when the numbers are read.
  insert into public.page_events (
    idempotency_key,
    user_id,
    anonymous_session_id,
    page_kind,
    entity_id
  )
  values (
    p_idempotency_key,
    (select auth.uid()),
    p_anonymous_session_id,
    p_page_kind,
    p_entity_id
  )
  on conflict (idempotency_key) do update
    set idempotency_key = excluded.idempotency_key
  returning id into event_id;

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
  order_count integer;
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

  -- The only history a delete can still destroy. Clicks detach and keep their
  -- own copy of what they were for, and collection and campaign membership is
  -- not history at all — but `affiliate_orders.product_id` is `on delete set
  -- null`, so a product that earned a commission would be unlinked in silence.
  -- Stated as a rule rather than caught as a constraint violation, because a
  -- refusal a curator can act on has to name what is in the way.
  select count(*)
  into order_count
  from public.affiliate_orders affiliate_order
  where affiliate_order.product_id = p_product_id
     or affiliate_order.attributed_click_id in (
       select click.id
       from public.affiliate_clicks click
       where click.product_id = p_product_id
     );

  if order_count > 0 then
    raise exception using
      errcode = '23503',
      message = 'This product has ' || order_count || ' attributed order(s). '
        || 'Unpublish it instead of deleting it.';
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

  delete from public.products where id = p_product_id;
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
  p_model_name text default null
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
-- deadline is announced once and a renewed grant announces again. Once it has
-- expired the notice repeats every week, because a connection that stays dead
-- is worth more than the one reminder it got on the first day.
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

  -- Three stages rather than one. The single 24-hour warning was written for
  -- a credential with a long life; the application is in `test` status, where
  -- the refresh token dies 48 hours after the human grant and **refreshing
  -- does not move that wall** — observed live on 30 July, when a refresh at
  -- T+30h extended the access token and left `refresh_expires_at` exactly at
  -- connect + 48h. So one notice at half-life, deduplicated on the expiry
  -- instant, fired once into an inbox nobody opened and the grant lapsed for
  -- six days. Each stage carries its own deduplication key, so the warning
  -- repeats as the deadline closes instead of being said once.
  with staged as (
    select
      config.provider_kind,
      config.provider_name,
      config.refresh_expires_at,
      case
        when config.refresh_expires_at <= now() then 'expired'
        when config.refresh_expires_at < now() + interval '6 hours'
          then 'urgent'
        else 'soon'
      end as stage,
      -- Whole weeks since the expiry; zero or less until the first has passed.
      floor(
        extract(epoch from now() - config.refresh_expires_at) / 604800
      )::integer as weeks_expired
    from private.provider_configs config
    where config.is_enabled
      and config.vault_secret_id is not null
      and config.refresh_expires_at is not null
      and config.refresh_expires_at < now() + interval '24 hours'
  ),
  announced as (
    insert into public.notifications (
      user_id,
      deduplication_key,
      kind,
      title,
      body,
      internal_path,
      -- Queued for `notify` as well as the inbox. An inbox entry is only seen
      -- by somebody who was already opening the app, which is precisely the
      -- person who did not need telling.
      device_status
    )
    select
      administrator.id,
      'provider_grant:' || staged.provider_kind || ':' || staged.stage || ':'
        || extract(epoch from staged.refresh_expires_at)::bigint
        || case
          when staged.weeks_expired > 0 then ':week-' || staged.weeks_expired
          else ''
        end,
      'provider_grant',
      staged.provider_name,
      case staged.stage
        when 'expired'
          then 'The connection has expired. Product details, shipping and '
            || 'delivery estimates are unavailable until it is reconnected.'
        when 'urgent'
          then 'The connection expires within six hours. Reconnect it now to '
            || 'keep shipping and delivery estimates live.'
        else 'The connection expires within a day. Reconnect it to keep '
          || 'product details, shipping and delivery estimates live.'
      end,
      '/admin/settings',
      'pending'
    from staged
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


-- --- Product analytics reads (A4) ------------------------------------
--
-- Mirrored from 20260807090000_add_product_analytics_reads.sql.

-- A filtered, sorted, paginated product table with demand and growth.
--
-- `p_days` bounds the attribution window in the summary. It deliberately does
-- **not** bound growth: a year-over-year comparison needs a year of history
-- regardless of the window an administrator is reading, so growth always
-- compares the newest observation against the newest one at least
-- `p_growth_period` older than it.
--
-- Sorting by estimated value or price compares the raw number across
-- currencies, which is only meaningful inside one. Every row carries its own
-- currency so the reader can see when a comparison spans two; today all
-- twelve priced products are USD, so the question has not arisen yet.
create or replace function public.admin_analytics_products(
  p_status text default 'all',
  p_category_id uuid default null,
  p_subcategory_id uuid default null,
  p_sort text default 'orders_30d',
  p_growth_period text default 'month',
  p_min_price numeric default null,
  p_max_price numeric default null,
  p_min_orders integer default null,
  p_min_growth numeric default null,
  p_days integer default 30,
  p_limit integer default 50,
  p_offset integer default 0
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
  growth_period text;
  growth_days integer;
  sort_key text;
  status_filter text;
  row_limit integer;
  row_offset integer;
  observation_total bigint;
  analytics jsonb;
begin
  perform private.assert_administrator();
  window_days := greatest(coalesce(p_days, 30), 1);
  since := now() - make_interval(days => window_days);
  -- An unrecognised period falls back to the month rather than raising: this
  -- is a read behind a picker, and a stale client sending a retired value
  -- should still get a table.
  growth_period := case lower(coalesce(p_growth_period, 'month'))
    when 'week' then 'week'
    when 'year' then 'year'
    else 'month'
  end;
  growth_days := case growth_period
    when 'week' then 7
    when 'year' then 365
    else 30
  end;
  sort_key := case lower(coalesce(p_sort, 'orders_30d'))
    when 'growth' then 'growth'
    when 'estimated_value' then 'estimated_value'
    when 'price_low' then 'price_low'
    when 'price_high' then 'price_high'
    else 'orders_30d'
  end;
  status_filter := nullif(lower(coalesce(p_status, 'all')), 'all');
  row_limit := least(greatest(coalesce(p_limit, 50), 1), 200);
  row_offset := greatest(coalesce(p_offset, 0), 0);

  select count(*) into observation_total
  from public.ali_product_observations;

  with observation_counts as (
    select
      observation.product_id,
      count(*) as observations,
      max(observation.observed_at) as last_observed_at
    from public.ali_product_observations observation
    group by observation.product_id
  ),
  latest_observation as (
    select distinct on (observation.product_id)
      observation.product_id,
      observation.observed_at,
      observation.orders_30d
    from public.ali_product_observations observation
    order by observation.product_id, observation.observed_at desc
  ),
  -- The newest reading at least one whole period older than the newest one.
  -- Anchoring on the latest observation rather than on `now()` keeps growth
  -- meaningful when the sync has been paused: it compares two readings that
  -- really are a period apart, instead of silently widening the gap.
  baseline_observation as (
    select distinct on (observation.product_id)
      observation.product_id,
      observation.observed_at,
      observation.orders_30d
    from public.ali_product_observations observation
    join latest_observation
      on latest_observation.product_id = observation.product_id
    where observation.observed_at
      <= latest_observation.observed_at - make_interval(days => growth_days)
    order by observation.product_id, observation.observed_at desc
  ),
  scoped as (
    select
      product.id,
      product.slug,
      product.title_ar,
      product.status::text as status,
      product.category_id,
      product.price_amount,
      product.price_currency,
      product.orders_30d,
      product.source_shop_name,
      category.default_name as category_name,
      category.parent_id as parent_category_id,
      parent.default_name as parent_category_name,
      coalesce(observation_counts.observations, 0) as observations,
      observation_counts.last_observed_at,
      case
        when latest_observation.orders_30d is null then null
        when baseline_observation.orders_30d is null then null
        when baseline_observation.orders_30d = 0 then null
        else round(
          (
            latest_observation.orders_30d - baseline_observation.orders_30d
          )::numeric * 100 / baseline_observation.orders_30d,
          2
        )
      end as growth_percent,
      case
        when coalesce(observation_counts.observations, 0) = 0
          then 'no_observations'
        when coalesce(observation_counts.observations, 0) = 1
          then 'single_observation'
        when baseline_observation.product_id is null then 'no_baseline'
        when latest_observation.orders_30d is null
          or baseline_observation.orders_30d is null
          then 'no_order_readings'
        when baseline_observation.orders_30d = 0 then 'zero_baseline'
        else null
      end as growth_reason,
      case
        when product.price_amount is null or product.orders_30d is null
          then null
        else product.price_amount * product.orders_30d
      end as estimated_value
    from public.products product
    join public.categories category on category.id = product.category_id
    left join public.categories parent on parent.id = category.parent_id
    left join observation_counts
      on observation_counts.product_id = product.id
    left join latest_observation on latest_observation.product_id = product.id
    left join baseline_observation
      on baseline_observation.product_id = product.id
    where (status_filter is null or product.status::text = status_filter)
      -- A parent category matches its children too, so choosing "Audio"
      -- includes the headphones filed underneath it.
      and (
        p_category_id is null
        or product.category_id = p_category_id
        or category.parent_id = p_category_id
      )
      and (p_subcategory_id is null or product.category_id = p_subcategory_id)
      and (p_min_price is null or product.price_amount >= p_min_price)
      and (p_max_price is null or product.price_amount <= p_max_price)
      and (p_min_orders is null or product.orders_30d >= p_min_orders)
  ),
  -- A minimum growth excludes every unmeasured row rather than treating a
  -- null as zero: asking for "at least 5% growth" is asking for a
  -- measurement, and no row has one until the sync has run twice.
  filtered as (
    select scoped.*
    from scoped
    where p_min_growth is null or scoped.growth_percent >= p_min_growth
  ),
  -- Only one of the five keyed terms is ever non-null, so the rest collapse
  -- to a constant and leave the order to the chosen key. The rank is taken
  -- over the whole filtered set before the page is cut, so `ordinality`
  -- survives the offset and the aggregate below can restore this order.
  page as (
    select
      filtered.*,
      row_number() over (
        order by
          case when sort_key = 'growth' then filtered.growth_percent end
            desc nulls last,
          case
            when sort_key = 'estimated_value' then filtered.estimated_value
          end desc nulls last,
          case when sort_key = 'price_high' then filtered.price_amount end
            desc nulls last,
          case when sort_key = 'price_low' then filtered.price_amount end
            asc nulls last,
          case when sort_key = 'orders_30d' then filtered.orders_30d end
            desc nulls last,
          -- Two tiebreaks so a page boundary never reorders between
          -- requests, including when the chosen key is null on every row.
          filtered.title_ar,
          filtered.id
      ) as ordinality
    from filtered
    order by ordinality
    limit row_limit offset row_offset
  ),
  ship_to as (
    select distinct on (grouped.product_id)
      grouped.product_id,
      grouped.country_code
    from (
      select
        affiliate_order.product_id,
        affiliate_order.country_code,
        count(*) as orders
      from public.affiliate_orders affiliate_order
      where affiliate_order.product_id is not null
        and affiliate_order.country_code is not null
        and coalesce(
          affiliate_order.ordered_at,
          affiliate_order.created_at
        ) >= since
      group by affiliate_order.product_id, affiliate_order.country_code
    ) grouped
    order by grouped.product_id, grouped.orders desc, grouped.country_code
  ),
  attributed as (
    select
      count(*) as orders,
      coalesce(sum(affiliate_order.units), 0) as units
    from public.affiliate_orders affiliate_order
    where affiliate_order.attributed_click_id is not null
      and coalesce(
        affiliate_order.ordered_at,
        affiliate_order.created_at
      ) >= since
  ),
  attributed_amounts as (
    select
      affiliate_order.currency_code,
      sum(affiliate_order.gross_amount) as amount
    from public.affiliate_orders affiliate_order
    where affiliate_order.attributed_click_id is not null
      and affiliate_order.gross_amount is not null
      and coalesce(
        affiliate_order.ordered_at,
        affiliate_order.created_at
      ) >= since
    group by affiliate_order.currency_code
  ),
  value_amounts as (
    select
      filtered.price_currency as currency_code,
      sum(filtered.estimated_value) as amount
    from filtered
    where filtered.estimated_value is not null
    group by filtered.price_currency
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'growth_period', growth_period,
    'sort', sort_key,
    'total', (select count(*) from filtered),
    'summary', jsonb_build_object(
      'tracked_products', (select count(*) from filtered),
      'orders_30d', (
        select coalesce(sum(filtered.orders_30d), 0) from filtered
      ),
      'products_with_orders', (
        select count(*) from filtered where filtered.orders_30d is not null
      ),
      'attributed_orders', (select attributed.orders from attributed),
      'attributed_units', (select attributed.units from attributed),
      -- False in every window today, exactly as in `affiliate_funnel`:
      -- `affiliate-link` sends one static tracking id, so no order can be
      -- matched to the click that produced it and the attributed figures
      -- are unmeasured rather than measured at zero.
      'attribution_available',
        (select attributed.orders from attributed) > 0,
      'attributed_gmv', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', attributed_amounts.currency_code,
            'amount', attributed_amounts.amount::text
          )
          order by attributed_amounts.currency_code
        )
        from attributed_amounts
      ), '[]'::jsonb),
      'estimated_value', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', value_amounts.currency_code,
            'amount', value_amounts.amount::text
          )
          order by value_amounts.currency_code
        )
        from value_amounts
      ), '[]'::jsonb),
      'latest_observed_at', (
        select max(filtered.last_observed_at) from filtered
      ),
      'observation_count', observation_total,
      'growth_available', exists(
        select 1 from filtered where filtered.growth_percent is not null
      ),
      -- Distinguishes "the sync has never run" from "it has run, but not yet
      -- twice far enough apart". Both render as "not measured yet", with
      -- different sentences underneath.
      'growth_unavailable_reason', case
        when exists(
          select 1 from filtered where filtered.growth_percent is not null
        ) then null
        when observation_total = 0 then 'no_observations'
        else 'insufficient_history'
      end
    ),
    'items', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'id', page.id,
          'slug', page.slug,
          'title', page.title_ar,
          'status', page.status,
          'category_id', page.category_id,
          'category_name', page.category_name,
          'parent_category_id', page.parent_category_id,
          'parent_category_name', page.parent_category_name,
          'hero_image_url', (
            select coalesce(media.storage_path, media.source_url)
            from public.product_media media
            where media.product_id = page.id
            order by media.is_hero desc, media.sort_order, media.id
            limit 1
          ),
          'source_shop_name', page.source_shop_name,
          'orders_30d', page.orders_30d,
          'growth_percent', page.growth_percent,
          'growth_reason', page.growth_reason,
          'observations', page.observations,
          'last_observed_at', page.last_observed_at,
          -- An array of one, so a price and a catalogue-wide total render
          -- through the same reader. Empty when the product has no price.
          'price', case
            when page.price_amount is null then '[]'::jsonb
            else jsonb_build_array(
              jsonb_build_object(
                'currency_code', page.price_currency,
                'amount', page.price_amount::text
              )
            )
          end,
          'estimated_value', case
            when page.estimated_value is null then '[]'::jsonb
            else jsonb_build_array(
              jsonb_build_object(
                'currency_code', page.price_currency,
                'amount', page.estimated_value::text
              )
            )
          end,
          -- Null on every row until an affiliate order exists: ship-to is a
          -- property of an order, and none has been ingested.
          'top_ship_to_country', (
            select ship_to.country_code
            from ship_to
            where ship_to.product_id = page.id
          )
        )
        order by page.ordinality
      )
      from page
    ), '[]'::jsonb)
  ) into analytics;

  return analytics;
end;
$$;

comment on function public.admin_analytics_products(
  text, uuid, uuid, text, text, numeric, numeric, integer, numeric,
  integer, integer, integer
) is
  'Filtered catalogue products with demand, growth and estimated value.';

-- Where Lookta-attributed orders actually ship.
--
-- Reads `public.affiliate_orders.country_code`, which is empty today because
-- `ali-orders` has never ingested an order. `orders_available` says so, so
-- the screen names the gap instead of drawing an empty bar chart.
--
-- A null country code is grouped rather than dropped: the column is nullable
-- and the money on such an order is still real money.
create or replace function public.admin_analytics_countries(
  p_country text default null,
  p_days integer default 365,
  p_limit integer default 50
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
  country_filter text;
  row_limit integer;
  countries jsonb;
begin
  perform private.assert_administrator();
  window_days := greatest(coalesce(p_days, 365), 1);
  since := now() - make_interval(days => window_days);
  country_filter := nullif(upper(trim(coalesce(p_country, ''))), '');
  row_limit := least(greatest(coalesce(p_limit, 50), 1), 200);

  with scoped as (
    select
      affiliate_order.product_id,
      affiliate_order.country_code,
      affiliate_order.currency_code,
      affiliate_order.normalized_status,
      affiliate_order.units,
      affiliate_order.gross_amount,
      affiliate_order.estimated_commission
    from public.affiliate_orders affiliate_order
    where coalesce(
      affiliate_order.ordered_at,
      affiliate_order.created_at
    ) >= since
  ),
  by_country as (
    select
      scoped.country_code,
      count(*) as orders,
      coalesce(sum(scoped.units), 0) as units,
      count(distinct scoped.product_id) as product_count
    from scoped
    group by scoped.country_code
  ),
  country_amounts as (
    select
      scoped.country_code,
      scoped.currency_code,
      sum(scoped.gross_amount) as amount
    from scoped
    where scoped.normalized_status <> 'invalid'
      and scoped.gross_amount is not null
    group by scoped.country_code, scoped.currency_code
  ),
  selected as (
    select scoped.*
    from scoped
    where country_filter is null or scoped.country_code = country_filter
  ),
  total_amounts as (
    select selected.currency_code, sum(selected.gross_amount) as amount
    from selected
    where selected.normalized_status <> 'invalid'
      and selected.gross_amount is not null
    group by selected.currency_code
  ),
  total_commission as (
    select
      selected.currency_code,
      sum(selected.estimated_commission) as amount
    from selected
    where selected.normalized_status <> 'invalid'
      and selected.estimated_commission is not null
    group by selected.currency_code
  ),
  product_orders as (
    select
      selected.product_id,
      count(*) as orders,
      coalesce(sum(selected.units), 0) as units
    from selected
    where selected.product_id is not null
    group by selected.product_id
  ),
  product_amounts as (
    select
      selected.product_id,
      selected.currency_code,
      sum(selected.gross_amount) as amount
    from selected
    where selected.product_id is not null
      and selected.normalized_status <> 'invalid'
      and selected.gross_amount is not null
    group by selected.product_id, selected.currency_code
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'selected_country', country_filter,
    -- False whenever the window holds no order at all, which is every window
    -- today. The reader names the missing job rather than showing zeroes.
    'orders_available', exists(select 1 from scoped),
    'totals', jsonb_build_object(
      'orders', (select count(*) from selected),
      'units', (select coalesce(sum(selected.units), 0) from selected),
      'product_count', (
        select count(distinct selected.product_id) from selected
      ),
      'gmv', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', total_amounts.currency_code,
            'amount', total_amounts.amount::text
          )
          order by total_amounts.currency_code
        )
        from total_amounts
      ), '[]'::jsonb),
      'commission', coalesce((
        select jsonb_agg(
          jsonb_build_object(
            'currency_code', total_commission.currency_code,
            'amount', total_commission.amount::text
          )
          order by total_commission.currency_code
        )
        from total_commission
      ), '[]'::jsonb)
    ),
    'countries', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'country_code', ranked.country_code,
          'orders', ranked.orders,
          'units', ranked.units,
          'product_count', ranked.product_count,
          'gmv', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', country_amounts.currency_code,
                'amount', country_amounts.amount::text
              )
              order by country_amounts.currency_code
            )
            from country_amounts
            where country_amounts.country_code is not distinct from
              ranked.country_code
          ), '[]'::jsonb)
        )
        order by ranked.orders desc, ranked.country_code
      )
      from (
        select by_country.*
        from by_country
        order by by_country.orders desc, by_country.country_code
        limit row_limit
      ) ranked
    ), '[]'::jsonb),
    'top_products', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'id', ranked.product_id,
          'name', ranked.name,
          'orders', ranked.orders,
          'units', ranked.units,
          'gmv', coalesce((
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
          product_orders.orders,
          product_orders.units
        from product_orders
        left join public.products product
          on product.id = product_orders.product_id
        order by product_orders.orders desc, product_orders.product_id
        limit row_limit
      ) ranked
    ), '[]'::jsonb)
  ) into countries;

  return countries;
end;
$$;

comment on function public.admin_analytics_countries(text, integer, integer) is
  'Attributed affiliate orders and money grouped by ship-to country.';

-- Products ranked by a composite opportunity score.
--
-- The score has six named components and **every one of them is nullable**,
-- because this database can measure at most three of them today:
--
--   demand        `public.products.orders_30d`, relative to the busiest
--                 product in the same result. Measurable now.
--   momentum      Needs two `ali_product_observations` a period apart.
--                 Null until `ali-sync` has run twice.
--   monetization  Needs a commission rate. `ali_market_snapshots
--                 .commission_percent` is null in every row because
--                 `ali-live` never writes it, and nothing else in this
--                 database stores one, so this is null *always* rather than
--                 null *yet*. Its reason code says which.
--   conversion    Affiliate orders against affiliate clicks for the same
--                 product. Null with no clicks: there is no denominator, and
--                 "nobody clicked" is not a conversion rate of zero.
--   market_fit    The newest `ali_market_snapshots` row for the requested
--                 country and currency. Measurable now for the nine live
--                 rows; null for a product with no snapshot in that market.
--   stability     Needs two observations to compare prices. Null with fewer.
--
-- The composite is the mean of whichever components exist, and null when none
-- do. `measured_components` travels beside it so the screen can say "2 of 6
-- measurable" rather than presenting a one-component mean as a verdict.
--
-- `shipping` and `delivery_*` are published because they are real: the spec
-- says they are null for this app key, but item D2 fills
-- `ali_market_snapshots.shipping_amount`, `delivery_min_days` and
-- `delivery_max_days` from Dropshipping and the live rows carry them. They
-- are nullable per row, not absent, so each row renders what it has.
create or replace function public.opportunity_leaderboard(
  p_country text default 'SA',
  p_currency text default 'SAR',
  p_limit integer default 20
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  -- Named apart from the columns they filter: an unqualified `country_code`
  -- inside the CTE below would be ambiguous between this variable and
  -- `ali_market_snapshots.country_code`, which plpgsql rejects outright.
  target_country text;
  target_currency text;
  row_limit integer;
  leaderboard jsonb;
begin
  perform private.assert_administrator();
  target_country := nullif(upper(trim(coalesce(p_country, ''))), '');
  target_currency := nullif(upper(trim(coalesce(p_currency, ''))), '');
  row_limit := least(greatest(coalesce(p_limit, 20), 1), 100);

  with observation_counts as (
    select
      observation.product_id,
      count(*) as observations,
      max(observation.observed_at) as last_observed_at
    from public.ali_product_observations observation
    group by observation.product_id
  ),
  market as (
    select distinct on (snapshot.product_id)
      snapshot.product_id,
      snapshot.country_code,
      snapshot.currency_code,
      snapshot.price_amount,
      snapshot.shipping_amount,
      snapshot.commission_percent,
      snapshot.delivery_min_days,
      snapshot.delivery_max_days,
      snapshot.is_available,
      snapshot.observed_at
    from public.ali_market_snapshots snapshot
    where (target_country is null or snapshot.country_code = target_country)
      and (
        target_currency is null or snapshot.currency_code = target_currency
      )
    order by snapshot.product_id, snapshot.observed_at desc
  ),
  clicks as (
    select click.product_id, count(*) as total
    from public.affiliate_clicks click
    group by click.product_id
  ),
  orders as (
    select affiliate_order.product_id, count(*) as total
    from public.affiliate_orders affiliate_order
    where affiliate_order.product_id is not null
    group by affiliate_order.product_id
  ),
  -- Demand is relative, so the busiest product in the catalogue defines the
  -- top of the scale. With no priced demand at all the scale has no top and
  -- every demand component is null rather than 100.
  demand_ceiling as (
    select max(product.orders_30d) as peak from public.products product
  ),
  scored as (
    select
      product.id,
      product.slug,
      product.title_ar,
      product.status::text as status,
      product.orders_30d,
      product.price_amount,
      product.price_currency,
      coalesce(observation_counts.observations, 0) as observations,
      observation_counts.last_observed_at,
      market.country_code as market_country,
      market.currency_code as market_currency,
      market.price_amount as market_price,
      market.shipping_amount,
      market.commission_percent,
      market.delivery_min_days,
      market.delivery_max_days,
      market.is_available,
      market.observed_at as market_observed_at,
      coalesce(clicks.total, 0) as clicks,
      coalesce(orders.total, 0) as orders,
      case
        when product.orders_30d is null then null
        when coalesce(demand_ceiling.peak, 0) = 0 then null
        else round(
          least(product.orders_30d::numeric / demand_ceiling.peak, 1) * 100,
          2
        )
      end as demand,
      case
        when clicks.total is null or clicks.total = 0 then null
        else round(
          least(coalesce(orders.total, 0)::numeric / clicks.total, 1) * 100,
          2
        )
      end as conversion,
      -- Availability carries most of the weight because an unavailable
      -- product is not an opportunity at any delivery speed. The remaining
      -- 40 points reward a delivery window shorter than 30 days, and are
      -- simply absent when the provider did not return one.
      case
        when market.product_id is null then null
        when market.is_available is not true then 0
        when market.delivery_max_days is null then 60
        else round(
          60 + 40 * greatest(
            0,
            least(30 - market.delivery_max_days, 30)
          )::numeric / 30,
          2
        )
      end as market_fit
    from public.products product
    cross join demand_ceiling
    left join observation_counts
      on observation_counts.product_id = product.id
    left join market on market.product_id = product.id
    left join clicks on clicks.product_id = product.id
    left join orders on orders.product_id = product.id
  ),
  -- Momentum, monetization and stability are declared here as literal nulls
  -- with their reasons, so the component list has a single shape and adding
  -- a real source later changes one expression rather than the payload.
  components as (
    select
      scored.*,
      null::numeric as momentum,
      case
        when scored.observations = 0 then 'no_observations'
        else 'needs_two_observations'
      end as momentum_reason,
      null::numeric as monetization,
      'no_commission_source'::text as monetization_reason,
      null::numeric as stability,
      case
        when scored.observations = 0 then 'no_observations'
        else 'needs_two_observations'
      end as stability_reason,
      case when scored.demand is null then
        case
          when scored.orders_30d is null then 'no_order_reading'
          else 'no_demand_ceiling'
        end
      end as demand_reason,
      case when scored.conversion is null then 'no_clicks' end
        as conversion_reason,
      case when scored.market_fit is null then 'no_market_snapshot' end
        as market_fit_reason
    from scored
  ),
  composed as (
    select
      components.*,
      (
        (case when components.demand is not null then 1 else 0 end)
        + (case when components.momentum is not null then 1 else 0 end)
        + (case when components.monetization is not null then 1 else 0 end)
        + (case when components.conversion is not null then 1 else 0 end)
        + (case when components.market_fit is not null then 1 else 0 end)
        + (case when components.stability is not null then 1 else 0 end)
      ) as measured_components,
      (
        coalesce(components.demand, 0)
        + coalesce(components.momentum, 0)
        + coalesce(components.monetization, 0)
        + coalesce(components.conversion, 0)
        + coalesce(components.market_fit, 0)
        + coalesce(components.stability, 0)
      ) as component_sum
    from components
  ),
  ranked as (
    select
      composed.*,
      case
        when composed.measured_components = 0 then null
        else round(composed.component_sum / composed.measured_components, 2)
      end as score
    from composed
  )
  select jsonb_build_object(
    'country_code', target_country,
    'currency_code', target_currency,
    'total_components', 6,
    'items', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'id', top.id,
          'slug', top.slug,
          'title', top.title_ar,
          'status', top.status,
          'hero_image_url', (
            select coalesce(media.storage_path, media.source_url)
            from public.product_media media
            where media.product_id = top.id
            order by media.is_hero desc, media.sort_order, media.id
            limit 1
          ),
          'score', top.score,
          'measured_components', top.measured_components,
          'orders_30d', top.orders_30d,
          'clicks', top.clicks,
          'orders', top.orders,
          'observations', top.observations,
          'last_observed_at', top.last_observed_at,
          'market_observed_at', top.market_observed_at,
          'is_available', top.is_available,
          'delivery_min_days', top.delivery_min_days,
          'delivery_max_days', top.delivery_max_days,
          -- Null in all nine live rows: `ali-live` inserts this table and
          -- never sets the column. Published anyway so the day it is filled
          -- the reader already renders it.
          'commission_percent', top.commission_percent,
          'price', case
            when coalesce(top.market_price, top.price_amount) is null
              then '[]'::jsonb
            else jsonb_build_array(
              jsonb_build_object(
                'currency_code', case
                  when top.market_price is not null then top.market_currency
                  else top.price_currency
                end,
                'amount', coalesce(top.market_price, top.price_amount)::text
              )
            )
          end,
          'shipping', case
            when top.shipping_amount is null then '[]'::jsonb
            else jsonb_build_array(
              jsonb_build_object(
                'currency_code', top.market_currency,
                'amount', top.shipping_amount::text
              )
            )
          end,
          -- Fixed order and always six entries, so the screen can render
          -- "n of 6" without knowing which ones this database can fill.
          'components', jsonb_build_array(
            jsonb_build_object(
              'name', 'demand',
              'value', top.demand,
              'reason', top.demand_reason
            ),
            jsonb_build_object(
              'name', 'momentum',
              'value', top.momentum,
              'reason', top.momentum_reason
            ),
            jsonb_build_object(
              'name', 'monetization',
              'value', top.monetization,
              'reason', top.monetization_reason
            ),
            jsonb_build_object(
              'name', 'conversion',
              'value', top.conversion,
              'reason', top.conversion_reason
            ),
            jsonb_build_object(
              'name', 'market_fit',
              'value', top.market_fit,
              'reason', top.market_fit_reason
            ),
            jsonb_build_object(
              'name', 'stability',
              'value', top.stability,
              'reason', top.stability_reason
            )
          )
        )
        order by top.ordinality
      )
      from (
        select ranked.*, row_number() over (
          order by
            ranked.score desc nulls last,
            ranked.measured_components desc,
            ranked.orders_30d desc nulls last,
            ranked.title_ar,
            ranked.id
        ) as ordinality
        from ranked
        order by
          ranked.score desc nulls last,
          ranked.measured_components desc,
          ranked.orders_30d desc nulls last,
          ranked.title_ar,
          ranked.id
        limit row_limit
      ) top
    ), '[]'::jsonb)
  ) into leaderboard;

  return leaderboard;
end;
$$;

comment on function public.opportunity_leaderboard(text, text, integer) is
  'Products ranked by a six-component opportunity score, each nullable.';

-- One product's observation history, newest reading last.
--
-- Reads `public.ali_product_observations`, the history table.
-- `ali_product_snapshots` holds one frozen editorial row per product and is
-- deliberately not read here: a single row cannot be a chart.
create or replace function public.admin_product_history(
  p_product_id uuid,
  p_days integer default 30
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
  history jsonb;
begin
  perform private.assert_administrator();
  window_days := greatest(coalesce(p_days, 30), 1);
  since := now() - make_interval(days => window_days);

  with product as (
    select
      target.id,
      target.slug,
      target.title_ar,
      target.status::text as status,
      target.price_amount,
      target.price_currency,
      target.orders_30d,
      target.source_shop_name,
      category.default_name as category_name,
      parent.default_name as parent_category_name
    from public.products target
    join public.categories category on category.id = target.category_id
    left join public.categories parent on parent.id = category.parent_id
    where target.id = p_product_id
  ),
  points as (
    select
      observation.observed_at,
      observation.price_amount,
      observation.price_currency,
      observation.orders_30d,
      observation.availability,
      observation.positive_feedback_percent
    from public.ali_product_observations observation
    where observation.product_id = p_product_id
      and observation.observed_at >= since
    order by observation.observed_at
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'product', (
      select jsonb_build_object(
        'id', product.id,
        'slug', product.slug,
        'title', product.title_ar,
        'status', product.status,
        'category_name', product.category_name,
        'parent_category_name', product.parent_category_name,
        'source_shop_name', product.source_shop_name,
        'orders_30d', product.orders_30d,
        'hero_image_url', (
          select coalesce(media.storage_path, media.source_url)
          from public.product_media media
          where media.product_id = product.id
          order by media.is_hero desc, media.sort_order, media.id
          limit 1
        ),
        'price', case
          when product.price_amount is null then '[]'::jsonb
          else jsonb_build_array(
            jsonb_build_object(
              'currency_code', product.price_currency,
              'amount', product.price_amount::text
            )
          )
        end,
        -- Lowest and highest come from the observations, so both are absent
        -- rather than equal to the current price when nothing was recorded.
        'lowest_price', coalesce((
          select jsonb_agg(
            jsonb_build_object(
              'currency_code', extremes.price_currency,
              'amount', extremes.low::text
            )
            order by extremes.price_currency
          )
          from (
            select
              points.price_currency,
              min(points.price_amount) as low
            from points
            where points.price_amount is not null
            group by points.price_currency
          ) extremes
        ), '[]'::jsonb),
        'highest_price', coalesce((
          select jsonb_agg(
            jsonb_build_object(
              'currency_code', extremes.price_currency,
              'amount', extremes.high::text
            )
            order by extremes.price_currency
          )
          from (
            select
              points.price_currency,
              max(points.price_amount) as high
            from points
            where points.price_amount is not null
            group by points.price_currency
          ) extremes
        ), '[]'::jsonb),
        'latest_observed_orders_30d', (
          select points.orders_30d
          from points
          where points.orders_30d is not null
          order by points.observed_at desc
          limit 1
        )
      )
      from product
    ),
    'points', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'observed_at', points.observed_at,
          'orders_30d', points.orders_30d,
          'availability', points.availability,
          'positive_feedback_percent', points.positive_feedback_percent,
          'price', case
            when points.price_amount is null then '[]'::jsonb
            else jsonb_build_array(
              jsonb_build_object(
                'currency_code', points.price_currency,
                'amount', points.price_amount::text
              )
            )
          end
        )
        order by points.observed_at
      )
      from points
    ), '[]'::jsonb)
  ) into history;

  return history;
end;
$$;

comment on function public.admin_product_history(uuid, integer) is
  'One product''s recorded price and demand observations over a window.';

-- How much history exists for one product.
--
-- This measures history coverage, not product quality. A product with a high
-- score is one this database has watched for a while; it says nothing about
-- whether the product is any good, and the screen repeats the sentence so a
-- reader cannot mistake one for the other.
--
-- Every figure is zero or null today because `ali_product_observations` has
-- no rows: `ali-sync` has never run. `level` is then `none`, which the reader
-- renders as "no history yet" rather than as a bad score.
create or replace function public.admin_product_confidence(
  p_product_id uuid
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  snapshot_count bigint;
  first_observed_at timestamptz;
  last_observed_at timestamptz;
  history_days integer;
  score numeric;
  confidence jsonb;
begin
  perform private.assert_administrator();

  select
    count(*),
    min(observation.observed_at),
    max(observation.observed_at)
  into snapshot_count, first_observed_at, last_observed_at
  from public.ali_product_observations observation
  where observation.product_id = p_product_id;

  history_days := case
    when first_observed_at is null then 0
    else greatest(
      0,
      floor(
        extract(epoch from last_observed_at - first_observed_at) / 86400
      )::integer
    )
  end;

  -- Half the score for readings taken, half for the span they cover: ten
  -- readings in one hour are not the same evidence as ten across a month.
  score := least(snapshot_count, 30)::numeric / 30 * 50
    + least(history_days, 30)::numeric / 30 * 50;

  select jsonb_build_object(
    'product_id', p_product_id,
    'snapshot_count', snapshot_count,
    'history_days', history_days,
    'first_observed_at', first_observed_at,
    'last_observed_at', last_observed_at,
    'score', round(score, 2),
    'level', case
      when snapshot_count = 0 then 'none'
      when score < 34 then 'low'
      when score < 67 then 'medium'
      else 'high'
    end,
    -- Stale means the newest reading is over a week old. With no reading at
    -- all it is true as well: nothing here is current.
    'stale', last_observed_at is null
      or last_observed_at < now() - make_interval(days => 7)
  ) into confidence;

  return confidence;
end;
$$;

comment on function public.admin_product_confidence(uuid) is
  'History coverage for one product, which is not a quality score.';


-- --- Shop analytics (A8) ---------------------------------------------
--
-- Mirrored from 20260807100000_add_shop_analytics.sql.

-- The catalogue grouped by sourcing shop, busiest shop first.
--
-- `p_days` bounds nothing but the "added recently" count: a shop's product
-- count, price spread and demand are properties of the catalogue as it stands,
-- not of a window, and windowing them would make a shop look smaller than it
-- is simply because it was onboarded earlier.
create or replace function public.shop_analytics(
  p_days integer default 30,
  p_limit integer default 100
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
  row_limit integer;
  unnamed_count bigint;
  analytics jsonb;
begin
  perform private.assert_administrator();
  window_days := greatest(coalesce(p_days, 30), 1);
  since := now() - make_interval(days => window_days);
  row_limit := least(greatest(coalesce(p_limit, 100), 1), 500);

  -- Counted rather than grouped: a product whose shop the provider never
  -- named cannot join a shop's figures without inventing a shop, but hiding
  -- it entirely would make the totals disagree with the catalogue.
  select count(*) into unnamed_count
  from public.products product
  where product.source_shop_name is null;

  with scoped as (
    select
      product.source_shop_name as shop_name,
      product.id,
      product.status::text as status,
      product.price_amount,
      product.price_currency,
      product.orders_30d,
      product.positive_feedback_percent,
      product.snapshot_has_drift,
      product.created_at
    from public.products product
    where product.source_shop_name is not null
  ),
  by_shop as (
    select
      scoped.shop_name,
      count(*) as product_count,
      count(*) filter (where scoped.status = 'approved') as approved_count,
      count(*) filter (where scoped.created_at >= since) as added_in_window,
      count(*) filter (where scoped.snapshot_has_drift) as drift_count,
      -- Null rather than zero when no product in the shop carries a reading:
      -- summing nulls to 0 would report a shop nobody buys from the same way
      -- as a shop nobody has measured.
      sum(scoped.orders_30d) as orders_30d,
      count(scoped.orders_30d) as products_with_orders,
      round(avg(scoped.positive_feedback_percent), 2) as feedback_percent,
      count(scoped.positive_feedback_percent) as products_with_feedback
    from scoped
    group by scoped.shop_name
  ),
  price_bounds as (
    select
      scoped.shop_name,
      scoped.price_currency as currency_code,
      min(scoped.price_amount) as low,
      max(scoped.price_amount) as high,
      sum(scoped.price_amount) as total
    from scoped
    where scoped.price_amount is not null
      and scoped.price_currency is not null
    group by scoped.shop_name, scoped.price_currency
  ),
  ranked as (
    select
      by_shop.*,
      row_number() over (
        order by
          by_shop.orders_30d desc nulls last,
          by_shop.product_count desc,
          by_shop.shop_name
      ) as ordinality
    from by_shop
    order by ordinality
    limit row_limit
  )
  select jsonb_build_object(
    'window_days', window_days,
    'since', since,
    'shop_count', (select count(*) from by_shop),
    'truncated', (select count(*) from by_shop) > row_limit,
    'products_without_shop', unnamed_count,
    -- Stated once, at the top, because it is the same refusal for every row
    -- and repeating it per shop would bury it.
    'commission', jsonb_build_object(
      'available', false,
      'reason', 'not_stored',
      'rates', jsonb_build_array(
        jsonb_build_object(
          'name', 'commission_rate',
          'value', null,
          'reason', 'not_stored'
        ),
        jsonb_build_object(
          'name', 'relevant_market_commission_rate',
          'value', null,
          'reason', 'not_stored'
        ),
        jsonb_build_object(
          'name', 'hot_product_commission_rate',
          'value', null,
          'reason', 'not_stored'
        )
      )
    ),
    'shops', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'shop_name', ranked.shop_name,
          'product_count', ranked.product_count,
          'approved_count', ranked.approved_count,
          'added_in_window', ranked.added_in_window,
          'drift_count', ranked.drift_count,
          'orders_30d', ranked.orders_30d,
          'products_with_orders', ranked.products_with_orders,
          'demand_reason', case
            when ranked.products_with_orders > 0 then null
            else 'no_order_readings'
          end,
          'feedback_percent', ranked.feedback_percent,
          'feedback_reason', case
            when ranked.products_with_feedback > 0 then null
            else 'no_observations'
          end,
          'lowest_price', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', price_bounds.currency_code,
                'amount', price_bounds.low::text
              )
              order by price_bounds.currency_code
            )
            from price_bounds
            where price_bounds.shop_name = ranked.shop_name
          ), '[]'::jsonb),
          'highest_price', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', price_bounds.currency_code,
                'amount', price_bounds.high::text
              )
              order by price_bounds.currency_code
            )
            from price_bounds
            where price_bounds.shop_name = ranked.shop_name
          ), '[]'::jsonb),
          'catalogue_value', coalesce((
            select jsonb_agg(
              jsonb_build_object(
                'currency_code', price_bounds.currency_code,
                'amount', price_bounds.total::text
              )
              order by price_bounds.currency_code
            )
            from price_bounds
            where price_bounds.shop_name = ranked.shop_name
          ), '[]'::jsonb)
        )
        order by ranked.ordinality
      )
      from ranked
    ), '[]'::jsonb)
  ) into analytics;

  return analytics;
end;
$$;

comment on function public.shop_analytics(integer, integer) is
  'The catalogue grouped by sourcing shop. Commission rates are never stored.';


-- --- Scheduled analytics reports (A10) --------------------------------
--
-- Mirrored from 20260807120000_add_scheduled_report_subscriptions.sql.
-- The unique constraint on `user_id` and the `cron.schedule` registration
-- live in that migration; only the functions are declarative here.

-- When a schedule next fires, in the subscriber's own timezone.
--
-- `stable` rather than `immutable`: the answer depends on the timezone
-- database, which can change under the function.
create or replace function private.next_report_send_at(
  p_frequency text,
  p_weekday smallint,
  p_hour smallint,
  p_timezone text,
  p_after timestamptz
)
returns timestamptz
language plpgsql
stable
set search_path = ''
as $$
declare
  local_after timestamp;
  candidate timestamp;
begin
  local_after := p_after at time zone p_timezone;

  if p_frequency = 'weekly' then
    candidate := date_trunc('day', local_after)
      + make_interval(hours => p_hour);
    -- Forward to the requested weekday. The modulo keeps this at zero when
    -- today already is that weekday, so an hour still ahead fires today.
    candidate := candidate + make_interval(
      days => ((p_weekday - extract(dow from candidate)::integer) + 7) % 7
    );
    if candidate <= local_after then
      candidate := candidate + interval '7 days';
    end if;
  else
    -- Monthly means the first of the month: a schedule pinned to the 29th
    -- would silently skip February, and a report nobody receives in a month
    -- they expected one is worse than a fixed day.
    candidate := date_trunc('month', local_after)
      + make_interval(hours => p_hour);
    if candidate <= local_after then
      candidate := date_trunc('month', local_after + interval '1 month')
        + make_interval(hours => p_hour);
    end if;
  end if;

  return candidate at time zone p_timezone;
end;
$$;

-- The caller's own schedule, or null when they have none.
create or replace function public.analytics_report_subscription()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  subscription jsonb;
begin
  perform private.assert_administrator();

  select jsonb_build_object(
    'id', row.id,
    'frequency', row.frequency,
    'weekday', row.weekday,
    'hour', row.hour,
    'timezone', row.timezone,
    'delivery', row.delivery::text,
    'is_active', row.is_active,
    'last_sent_at', row.last_sent_at,
    'next_send_at', row.next_send_at
  )
  into subscription
  from public.analytics_report_subscriptions row
  where row.user_id = (select auth.uid());

  -- A caller with no schedule gets an explicit "none" rather than an error:
  -- having never subscribed is the ordinary first visit to the screen.
  return jsonb_build_object('subscription', subscription);
end;
$$;

comment on function public.analytics_report_subscription() is
  'The calling administrator''s own scheduled report, or null.';

-- Creates or replaces the caller's schedule.
create or replace function public.save_analytics_report_subscription(
  p_frequency text,
  p_hour smallint,
  p_timezone text,
  p_weekday smallint default null,
  p_delivery text default 'in_app'
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  frequency text;
  delivery public.delivery_mode;
  weekday smallint;
begin
  perform private.assert_administrator();

  frequency := lower(coalesce(p_frequency, ''));
  if frequency not in ('weekly', 'monthly') then
    raise exception using
      errcode = '22023',
      message = 'Frequency must be weekly or monthly.';
  end if;

  if p_hour is null or p_hour < 0 or p_hour > 23 then
    raise exception using
      errcode = '22023',
      message = 'Hour must be between 0 and 23.';
  end if;

  -- Validated against the server's own timezone database rather than a list
  -- kept here, which would drift the first time a zone is renamed.
  if p_timezone is null or not exists (
    select 1 from pg_catalog.pg_timezone_names zone
    where zone.name = p_timezone
  ) then
    raise exception using
      errcode = '22023',
      message = 'Timezone is not one this server recognises.';
  end if;

  -- A weekday on a monthly schedule is discarded rather than stored: the
  -- table's own check constraint only requires one for weekly, and keeping a
  -- stale value would make the row read as though it meant something.
  weekday := case when frequency = 'weekly' then p_weekday else null end;
  if frequency = 'weekly' and (weekday is null or weekday < 0 or weekday > 6) then
    raise exception using
      errcode = '22023',
      message = 'A weekly schedule needs a weekday between 0 and 6.';
  end if;

  begin
    delivery := coalesce(p_delivery, 'in_app')::public.delivery_mode;
  exception when invalid_text_representation then
    raise exception using
      errcode = '22023',
      message = 'Delivery must be in_app, device, or both.';
  end;

  insert into public.analytics_report_subscriptions (
    user_id,
    frequency,
    weekday,
    hour,
    timezone,
    delivery,
    is_active,
    next_send_at
  )
  values (
    caller,
    frequency,
    weekday,
    p_hour,
    p_timezone,
    delivery,
    true,
    private.next_report_send_at(
      frequency, weekday, p_hour, p_timezone, now()
    )
  )
  on conflict (user_id) do update
  set
    frequency = excluded.frequency,
    weekday = excluded.weekday,
    hour = excluded.hour,
    timezone = excluded.timezone,
    delivery = excluded.delivery,
    is_active = true,
    -- Recomputed on every save, because changing the hour or the zone must
    -- move the next send rather than wait out the one already scheduled.
    next_send_at = excluded.next_send_at,
    updated_at = now();

  return public.analytics_report_subscription();
end;
$$;

comment on function public.save_analytics_report_subscription(
  text, smallint, text, smallint, text
) is
  'Creates or replaces the calling administrator''s scheduled report.';

-- Stops the caller's schedule without forgetting what it was.
--
-- Deactivated rather than deleted so turning the report back on does not ask
-- the administrator to rebuild a schedule they already chose.
create or replace function public.cancel_analytics_report_subscription()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.assert_administrator();

  update public.analytics_report_subscriptions
  set is_active = false, updated_at = now()
  where user_id = (select auth.uid());

  return public.analytics_report_subscription();
end;
$$;

comment on function public.cancel_analytics_report_subscription() is
  'Deactivates the calling administrator''s scheduled report.';

-- Sends every report that has come due, and reschedules it.
--
-- Modelled on `process_saved_search_deliveries`: the same authorisation
-- shape, the same `on conflict do nothing` deduplication, and the same
-- bounded loop so one long run cannot hold the schedule open.
create or replace function public.process_analytics_reports()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  subscription record;
  product_total bigint;
  approved_total bigint;
  pending_total bigint;
  shop_total bigint;
  sent_count integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  -- Counted once for the whole run: every subscriber gets the same
  -- catalogue-wide digest, so counting per subscriber would repeat the same
  -- four scans for no difference in the result.
  select
    count(*),
    count(*) filter (where product.status = 'approved'),
    count(*) filter (where product.status = 'pending'),
    count(distinct product.source_shop_name)
  into product_total, approved_total, pending_total, shop_total
  from public.products product;

  for subscription in
    select report.*
    from public.analytics_report_subscriptions report
    join public.profiles owner on owner.id = report.user_id
    where report.is_active
      and owner.is_active
      and report.next_send_at <= now()
    order by report.next_send_at
    limit 200
  loop
    insert into public.notifications (
      user_id,
      deduplication_key,
      kind,
      title,
      body,
      internal_path
    )
    values (
      subscription.user_id,
      'analytics_report:' || subscription.id || ':'
        || to_char(subscription.next_send_at, 'YYYY-MM-DD"T"HH24'),
      'analytics_report',
      case subscription.frequency
        when 'weekly' then 'Weekly catalogue report'
        else 'Monthly catalogue report'
      end,
      product_total || ' products, ' || approved_total || ' approved, '
        || pending_total || ' awaiting review, across ' || shop_total
        || ' shops. Earnings are not included: no affiliate order has been '
        || 'ingested, so there is nothing measured to report.',
      '/admin/analytics'
    )
    on conflict do nothing;

    update public.analytics_report_subscriptions
    set
      last_sent_at = now(),
      -- Advanced from the send that just happened rather than from `now()`,
      -- so a processor that ran late does not push every later report late
      -- with it.
      next_send_at = private.next_report_send_at(
        subscription.frequency,
        subscription.weekday,
        subscription.hour,
        subscription.timezone,
        subscription.next_send_at
      ),
      updated_at = now()
    where id = subscription.id;

    sent_count := sent_count + 1;
  end loop;

  return sent_count;
end;
$$;

comment on function public.process_analytics_reports() is
  'Sends every scheduled analytics report that has come due.';

-- The guard had to change to be reachable from `pg_cron` at all, and the
-- obvious change would have been a hole. Copying the sibling processors'
-- `current_user not in ('postgres', 'service_role')` would have skipped the
-- assertion for *every* caller, because `current_user` inside a
-- `security definer` function is always the owner — and this function, unlike
-- the six, is granted to `authenticated`. So the exemption is narrow, and it
-- is deliberately two conditions rather than one, because each alone rests on
-- an assumption this repository cannot test from a `postgres` connection:
--
--   * `session_user` survives the `set role` PostgREST performs, so it is
--     `postgres` under cron and `authenticator` under any API call. That is
--     true, and it is not something a test running as `postgres` can prove.
--   * `request.jwt.claims` is set for a PostgREST request and unset under
--     cron. Also true, and also unprovable from here — in the other
--     direction, since an unauthenticated request might not set it at all.
--
-- Requiring both to look like cron means either assumption can be wrong on
-- its own without opening the function, and a session that sets the claims —
-- which is exactly how this project's negative tests are written — asserts
-- like any other caller instead of silently taking the cron path.
--
-- The one thing this must never become is a single condition.
create or replace function public.recompute_scores()
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  run_id uuid;
  run_status public.queue_status := 'succeeded';
  scanned integer := 0;
  changed integer := 0;
  skipped integer := 0;
  failed integer := 0;
  unmeasurable integer := 0;
  max_outbound integer;
  max_views integer;
  max_orders integer;
  has_rating boolean;
  has_recency boolean;
  weight_total numeric;
  used text[];
  dropped jsonb := '{}'::jsonb;
  samples jsonb := '[]'::jsonb;
  failure_message text;
begin
  if session_user <> 'postgres'
    or current_setting('request.jwt.claims', true) is not null
  then
    perform private.assert_administrator();
  end if;

  insert into public.job_runs (job_name, status, started_at)
  values ('recompute_scores', 'running', now())
  returning id into run_id;

  begin
    select count(*)
    into scanned
    from public.products product
    where product.status = 'approved';

    select
      max(private.outbound_interest_7d(product.id)),
      max((
        select count(*)
        from public.product_events event
        where event.product_id = product.id
          and event.event_type = 'view'
          and event.occurred_at >= now() - interval '7 days'
      )),
      max(product.orders_30d),
      bool_or(
        coalesce(product.admin_rating_override, product.curator_rating)
          is not null
      ),
      bool_or(product.approved_at is not null)
    into max_outbound, max_views, max_orders, has_rating, has_recency
    from public.products product
    where product.status = 'approved';

    used := array[]::text[];

    if coalesce(has_rating, false) then
      used := used || 'curator_rating'::text;
    else
      dropped := dropped || jsonb_build_object(
        'curator_rating',
        'No approved product carries a curator rating or an administrator '
        'override, so there is nothing to rank on.'
      );
    end if;

    if coalesce(has_recency, false) then
      used := used || 'approval_recency'::text;
    else
      dropped := dropped || jsonb_build_object(
        'approval_recency',
        'No approved product carries an approval timestamp.'
      );
    end if;

    if coalesce(max_outbound, 0) > 0 then
      used := used || 'outbound_interest'::text;
    else
      dropped := dropped || jsonb_build_object(
        'outbound_interest',
        'No approved product was tapped through to AliExpress in the window.'
      );
    end if;

    if coalesce(max_views, 0) > 0 then
      used := used || 'views'::text;
    else
      dropped := dropped || jsonb_build_object(
        'views',
        'No approved product was viewed in the window.'
      );
    end if;

    if coalesce(max_orders, 0) > 0 then
      used := used || 'orders_30d'::text;
    else
      dropped := dropped || jsonb_build_object(
        'orders_30d',
        'No approved product carries a 30-day order reading.'
      );
    end if;

    weight_total := array_length(used, 1);

    with scored as (
      select
        product.id,
        case
          when weight_total is null then null
          else round((
            (
              case when 'curator_rating' = any(used) then
                coalesce(
                  coalesce(
                    product.admin_rating_override, product.curator_rating
                  ) / 5.0,
                  0
                )
              else 0 end
              + case when 'approval_recency' = any(used) then
                  greatest(
                    0,
                    1 - (
                      extract(
                        epoch from now() - coalesce(product.approved_at, now())
                      ) / (86400 * 90)
                    )
                  )
                else 0 end
              + case when 'outbound_interest' = any(used) then
                  private.outbound_interest_7d(product.id)::numeric
                    / nullif(max_outbound, 0)
                else 0 end
              + case when 'views' = any(used) then
                  (
                    select count(*)
                    from public.product_events event
                    where event.product_id = product.id
                      and event.event_type = 'view'
                      and event.occurred_at >= now() - interval '7 days'
                  )::numeric / nullif(max_views, 0)
                else 0 end
              + case when 'orders_30d' = any(used) then
                  coalesce(product.orders_30d, 0)::numeric
                    / nullif(max_orders, 0)
                else 0 end
            ) / weight_total
          )::numeric, 4)
        end as score
      from public.products product
      where product.status = 'approved'
    ),
    written as (
      update public.products product
      set discovery_score = scored.score
      from scored
      where product.id = scored.id
        and product.discovery_score is distinct from scored.score
        and scored.score is not null
      returning product.id
    )
    select
      (select count(*) from written),
      (select count(*) from scored where scored.score is null)
    into changed, unmeasurable;

    skipped := scanned - changed;
  exception
    when others then
      get stacked diagnostics failure_message = message_text;
      run_status := 'failed';
      samples := jsonb_build_array(
        jsonb_build_object('message', failure_message)
      );
      failed := scanned;
      changed := 0;
      skipped := 0;
      unmeasurable := 0;
  end;

  update public.job_runs
  set
    status = run_status,
    finished_at = now(),
    scanned_count = scanned,
    changed_count = changed,
    skipped_count = skipped,
    failed_count = failed,
    error_samples = samples,
    cursor_state = jsonb_build_object(
      'components_used', to_jsonb(coalesce(used, array[]::text[])),
      'components_dropped', dropped,
      'unmeasurable_product_count', unmeasurable,
      'window_days', 7
    )
  where id = run_id;

  return jsonb_build_object(
    'job_run_id', run_id,
    'status', run_status::text,
    'scanned_count', scanned,
    'changed_count', changed,
    'skipped_count', skipped,
    'failed_count', failed
  );
end;
$$;

-- The one scheduled job phase 10 named and nobody wrote.
--
-- Six processors have been appending to `job_runs` since 6 August, and by
-- 10 August that table was the largest in the database — 1,723 rows against a
-- catalogue of three products — because nothing has ever deleted a row from
-- it. The caches are the same shape: `product_live_cache` and
-- `affiliate_link_cache` are read through an `expires_at` filter, so an
-- expired row is unreachable by every caller and permanent by default.
--
-- **The rule this function obeys is that it deletes only what nothing can
-- read again.** Two kinds of row qualify, and nothing else does:
--
--   * a cache entry that expired long enough ago that no reader could still
--     want it, and
--   * a scheduled-run record old enough to be history, where the history is
--     already denser than any operator will read.
--
-- What it deliberately does not touch, because each is somebody's evidence:
--
--   `audit_events`               who did what, and the only record of it.
--   `affiliate_clicks`           outbound attribution; the analytics reads
--                                default to a 365-day window, and a click
--                                already survives its own product's deletion
--                                on purpose (migration 20260813090000).
--   `product_events`             the view/save/outbound funnel behind every
--   `page_events`                figure on /admin/analytics.
--   `saved_search_deliveries`    deduplication keys. Deleting one does not
--   `product_watchlist_deliveries`  free space, it re-notifies a shopper
--                                about something they were already told.
--   `ali_product_snapshots`      the frozen baseline drift is measured
--                                against; one row per product, never stale.
--   `ali_product_observations`   the history A4's growth column reads, which
--   `ali_market_snapshots`       needs two observations to say anything.
--   `affiliate_orders`           money.
--   `notifications`              a shopper's own inbox.
--
-- That list is longer than the one it prunes, which is the honest proportion:
-- almost nothing in this database is safe to delete on a timer, and a cleanup
-- job that guessed otherwise would be the most destructive thing scheduled
-- here.
--
-- It answers with a `jsonb` breakdown rather than the bare integer its six
-- siblings return. One number would say 900 rows went and never which table
-- they left, and this is the one processor where that question is the whole
-- of the operator's interest; `run_scheduled_job` publishes the breakdown as
-- the run's `cursor_state`.
create or replace function public.process_data_retention()
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  -- Windows are declared once, here, and reported in the run record, so an
  -- operator reading a run never has to open this file to know what it
  -- applied.
  cache_grace_days constant integer := 7;
  run_history_days constant integer := 30;
  failed_run_history_days constant integer := 180;
  runs_kept_per_job constant integer := 50;
  live_cache_removed integer := 0;
  link_cache_removed integer := 0;
  match_cache_removed integer := 0;
  job_runs_removed integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  -- 1. Expired market context. `product_live_cache_public_read` restricts the
  -- table to unexpired rows, and `ali-live` re-fetches on a miss, so a row
  -- past `expires_at` is already invisible to every caller. The grace period
  -- exists only so a row is still readable by hand while somebody is
  -- debugging the fetch that wrote it.
  with removed as (
    delete from public.product_live_cache cached
    where cached.expires_at
      < now() - make_interval(days => cache_grace_days)
    returning 1
  )
  select count(*) into live_cache_removed from removed;

  -- 2. Expired affiliate destinations. `affiliate-link` reads this cache
  -- through the same expiry filter and regenerates on a miss; the click row
  -- that recorded the tap is a different table and is never touched here.
  with removed as (
    delete from public.affiliate_link_cache cached
    where cached.expires_at
      < now() - make_interval(days => cache_grace_days)
    returning 1
  )
  select count(*) into link_cache_removed from removed;

  -- 3. Comparison is retired scope (decision 6) and this cache has never held
  -- a row. It is pruned anyway rather than left out: a table nothing writes
  -- is exactly the one a future reader would forget, and the predicate costs
  -- nothing against an empty relation.
  with removed as (
    delete from public.smart_match_cache cached
    where cached.expires_at
      < now() - make_interval(days => cache_grace_days)
    returning 1
  )
  select count(*) into match_cache_removed from removed;

  -- 4. Run history. Three rules protect a row, and a run survives if any one
  -- of them holds:
  --
  --   * it is recent;
  --   * it reported trouble and is not yet ancient — the dead-letter case
  --     /admin/jobs exists for, which must outlive the ordinary green run;
  --   * it is among the newest runs of its own job, whatever its age. This is
  --     the rule that keeps a quarterly or a manually-triggered job from
  --     ageing out of the screen entirely and reading as "never ran".
  --
  -- A run that never finished is kept unconditionally: `JobRun.isStalled`
  -- surfaces exactly that row, and deleting it would erase the evidence that
  -- something started and stopped answering.
  --
  -- Keyed on `created_at` rather than `started_at` because it is `not null`
  -- and indexed with `job_name`, and the two are the same moment for every
  -- writer this build has.
  with ranked as (
    select
      run.id,
      row_number() over (
        partition by run.job_name order by run.created_at desc
      ) as recency
    from public.job_runs run
  ),
  removed as (
    delete from public.job_runs run
    using ranked
    where ranked.id = run.id
      and run.finished_at is not null
      and ranked.recency > runs_kept_per_job
      and run.created_at < now() - make_interval(days => run_history_days)
      and not (
        (run.status = 'failed' or run.failed_count > 0)
        and run.created_at
          > now() - make_interval(days => failed_run_history_days)
      )
    returning 1
  )
  select count(*) into job_runs_removed from removed;

  return jsonb_build_object(
    'reports', 'per_table',
    'deleted_total',
    live_cache_removed + link_cache_removed + match_cache_removed
      + job_runs_removed,
    'deleted', jsonb_build_object(
      'product_live_cache', live_cache_removed,
      'affiliate_link_cache', link_cache_removed,
      'smart_match_cache', match_cache_removed,
      'job_runs', job_runs_removed
    ),
    'rules', jsonb_build_object(
      'cache_grace_days', cache_grace_days,
      'run_history_days', run_history_days,
      'failed_run_history_days', failed_run_history_days,
      'runs_kept_per_job', runs_kept_per_job
    ),
    'untouched',
    'Audit events, affiliate clicks and orders, product and page events, '
    'delivery deduplication keys, provider snapshots and observations, and '
    'shopper notifications are never deleted by this job.'
  );
end;
$$;

comment on function public.process_data_retention() is
  'Deletes only rows nothing can read again: cache entries expired longer '
  'than the grace period, and scheduled-run records that are old, finished, '
  'not a recorded failure, and not among the newest runs of their own job. '
  'Every other table is left alone by design; the function body lists them '
  'and says why. Answers with a per-table breakdown rather than one count.';

create or replace function public.run_scheduled_job(p_job_name text)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  run_id uuid;
  run_status public.queue_status := 'succeeded';
  detail jsonb;
  changed integer := 0;
  failed integer := 0;
  samples jsonb := '[]'::jsonb;
  failure_message text;
begin
  -- No administrator assertion here, and none is missing. Inside a
  -- `security definer` function `current_user` is always the owner, so the
  -- `current_user not in ('postgres', 'service_role')` guard the six
  -- processors carry can never fire — they are protected by their grants
  -- alone, and so is this. `execute` is `service_role` only; `pg_cron` runs
  -- it as `postgres`, the owner.
  if p_job_name not in (
    'process_product_campaign_schedule',
    'process_saved_search_deliveries',
    'process_product_watchlists',
    'process_fx_refresh',
    'process_provider_grant_alerts',
    'process_analytics_reports',
    'process_data_retention'
  ) then
    raise exception using
      errcode = '22023',
      message = format('Unknown scheduled job: %s', p_job_name);
  end if;

  -- Before the protected block, for the reason `recompute_scores` documents:
  -- the block below is a subtransaction, and rolling it back cannot undo a
  -- row written before it opened.
  insert into public.job_runs (job_name, status, started_at)
  values (p_job_name, 'running', now())
  returning id into run_id;

  begin
    -- Dispatched by name rather than by `execute`: dynamic SQL over a
    -- caller-supplied identifier is how an allow-list becomes decorative.
    case p_job_name
      when 'process_product_campaign_schedule' then
        changed := public.process_product_campaign_schedule();
      when 'process_saved_search_deliveries' then
        changed := public.process_saved_search_deliveries();
      when 'process_product_watchlists' then
        changed := public.process_product_watchlists();
      when 'process_fx_refresh' then
        changed := public.process_fx_refresh();
      when 'process_provider_grant_alerts' then
        changed := public.process_provider_grant_alerts();
      when 'process_analytics_reports' then
        changed := public.process_analytics_reports();
      -- The one processor that reports a breakdown instead of a count,
      -- because it acts on four tables and which one a deletion came from is
      -- the whole of the question an operator opens the run to ask.
      when 'process_data_retention' then
        detail := public.process_data_retention();
        changed := (detail ->> 'deleted_total')::integer;
    end case;
  exception
    when others then
      get stacked diagnostics failure_message = message_text;
      run_status := 'failed';
      -- The `[{ message }]` shape `ali-orders` and `recompute_scores` write,
      -- so one reader renders every job's samples.
      samples := jsonb_build_array(
        jsonb_build_object('message', failure_message)
      );
      failed := 1;
      changed := 0;
      -- A partial breakdown from a run that then raised would describe work
      -- the failed subtransaction has just rolled back.
      detail := null;
  end;

  update public.job_runs
  set
    status = run_status,
    finished_at = now(),
    changed_count = changed,
    failed_count = failed,
    error_samples = samples,
    -- Six of these seven answer with a single number: how many rows they
    -- acted on. They do not report a population, so `scanned_count` and
    -- `skipped_count` stay at their zero default and this says so, rather
    -- than letting a reader take "scanned 0" for a measurement. The seventh
    -- publishes its own breakdown, which replaces the note rather than
    -- joining it — `reports` names which shape the row carries.
    cursor_state = coalesce(
      detail,
      jsonb_build_object(
        'reports', 'changed_only',
        'note',
        'This processor returns only a changed count. scanned_count and '
        'skipped_count are not measured and are not zero measurements.'
      )
    )
  where id = run_id;

  return jsonb_build_object(
    'job_run_id', run_id,
    'status', run_status::text,
    'scanned_count', 0,
    'changed_count', changed,
    'skipped_count', 0,
    'failed_count', failed
  );
end;
$$;

comment on function public.run_scheduled_job(text) is
  'Runs one of the seven SQL cron processors and records it in job_runs. The '
  'run row is opened before the work so a failed run still leaves evidence, '
  'and the processor is dispatched from a closed allow-list by name rather '
  'than by dynamic SQL. Answers with the same job contract ali-sync, '
  'ali-orders and recompute_scores answer with.';

create or replace function private.health_check(
  p_key text,
  p_group text,
  p_status text,
  p_summary text,
  p_observed integer,
  p_failing integer,
  p_items jsonb
)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'key', p_key,
    'group', p_group,
    'status', p_status,
    'summary', p_summary,
    'detail', case
      when p_observed is null and p_failing is null then null
      else jsonb_build_object(
        'observed', p_observed,
        'failing', coalesce(p_failing, 0),
        'truncated', coalesce(jsonb_array_length(p_items), 0) > 10,
        'items', coalesce(
          (
            select jsonb_agg(item)
            from (
              select item
              from jsonb_array_elements(coalesce(p_items, '[]'::jsonb)) as item
              limit 10
            ) capped
          ),
          '[]'::jsonb
        )
      )
    end
  );
$$;

comment on function private.health_check(
  text, text, text, text, integer, integer, jsonb
) is
  'Assembles one system_health check, capping its item list at ten and '
  'setting truncated when there were more.';

-- The schedules this build expects `pg_cron` to be running.
--
-- A function rather than a literal inside `system_health` so that adding a
-- schedule replaces three lines instead of re-emitting that function's whole
-- body into a migration. It is deliberately a hand-maintained list and not a
-- read of `cron.job`: comparing the schedule table against itself would
-- always agree, and the finding this check exists to make is precisely a
-- disagreement between what is scheduled and what this build believes.
create or replace function private.expected_cron_jobs()
returns text[]
language sql
immutable
set search_path = ''
as $$
  select array[
    'lookta-campaign-schedule',
    'lookta-saved-search-deliveries',
    'lookta-watchlist-deliveries',
    'lookta-fx-refresh',
    'lookta-provider-grant-alerts',
    'lookta-analytics-reports',
    'lookta-recompute-scores',
    'lookta-data-retention'
  ];
$$;

-- How often a schedule is expected to fire, for the two cron shapes this
-- project uses. Anything else answers null, and the check that reads it
-- reports the job unmeasurable rather than inventing a window.
create or replace function private.cron_period_minutes(p_schedule text)
returns integer
language sql
immutable
set search_path = ''
as $$
  select case
    when p_schedule ~ '^\*/[0-9]+ \* \* \* \*$'
      then (regexp_replace(p_schedule, '^\*/([0-9]+).*$', '\1'))::integer
    when p_schedule ~ '^[0-9]+ \* \* \* \*$' then 60
    when p_schedule ~ '^[0-9]+ [0-9]+ \* \* \*$' then 1440
    else null
  end;
$$;

create or replace function public.system_health()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  checks jsonb := '[]'::jsonb;
  observed integer;
  failing integer;
  -- Findings that are genuinely wrong, as opposed to not yet knowable. Only
  -- `cron_execution` needs to tell the two apart within one check.
  hard integer;
  items jsonb;
  -- Read from a function rather than written here, so adding a schedule is a
  -- three-line migration instead of a re-emission of this 700-line body. The
  -- check is two-sided — it fails on a schedule this build does not expect as
  -- well as on one it expects and cannot find — so a new cron entry that
  -- forgot to update the list would have turned this check red on its own
  -- first run.
  expected_jobs text[] := private.expected_cron_jobs();
  worst text := 'ok';
begin
  perform private.assert_administrator();

  -- Row-level security -----------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (
      where not c.relrowsecurity
        or not exists (select 1 from pg_policy p where p.polrelid = c.oid)
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', c.relname,
          'note', case
            when not c.relrowsecurity then 'Row-level security is disabled.'
            else 'Row-level security is enabled with no policy, so the table '
                 'is closed to every role but denies nothing explicitly.'
          end
        )
        order by c.relname
      ) filter (
        where not c.relrowsecurity
          or not exists (select 1 from pg_policy p where p.polrelid = c.oid)
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind = 'r';

  checks := checks || private.health_check(
    'row_level_security',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s public tables have no enforceable row-level security.',
        failing, observed
      )
      else format(
        'All %s public tables enforce row-level security with at least one '
        'policy.', observed
      )
    end,
    observed, failing, items
  );

  -- Write policies without a WITH CHECK ------------------------------------
  select
    count(*)::integer,
    count(*) filter (where p.polwithcheck is null)::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', format('%s.%s', p.polrelid::regclass::text, p.polname),
          'note', 'A write policy with no WITH CHECK cannot constrain the row '
                  'being written.'
        )
        order by p.polrelid::regclass::text, p.polname
      ) filter (where p.polwithcheck is null),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_policy p
  join pg_class c on c.oid = p.polrelid
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and p.polcmd in ('w', 'a');

  checks := checks || private.health_check(
    'policy_with_check',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s insert or update policies are missing WITH CHECK.',
        failing, observed
      )
      else format(
        'All %s insert and update policies constrain the written row.',
        observed
      )
    end,
    observed, failing, items
  );

  -- SECURITY DEFINER functions without a pinned search_path ----------------
  select
    count(*)::integer,
    count(*) filter (
      where not exists (
        select 1
        from unnest(coalesce(p.proconfig, array[]::text[])) cfg
        where cfg like 'search\_path=%'
      )
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', p.oid::regprocedure::text,
          'note', 'SECURITY DEFINER with an unpinned search_path resolves '
                  'names against the caller''s path.'
        )
        order by p.oid::regprocedure::text
      ) filter (
        where not exists (
          select 1
          from unnest(coalesce(p.proconfig, array[]::text[])) cfg
          where cfg like 'search\_path=%'
        )
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private') and p.prosecdef;

  checks := checks || private.health_check(
    'function_search_path',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s SECURITY DEFINER functions do not pin search_path.',
        failing, observed
      )
      else format(
        'All %s SECURITY DEFINER functions pin search_path.', observed
      )
    end,
    observed, failing, items
  );

  -- Functions left on the PUBLIC execute default ---------------------------
  select
    count(*)::integer,
    count(*) filter (
      where p.proacl is null
        or exists (
          select 1 from aclexplode(p.proacl) a
          where a.grantee = 0 and a.privilege_type = 'EXECUTE'
        )
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', p.oid::regprocedure::text,
          'note', case
            when p.proacl is null
              then 'No grants at all, which is the PUBLIC execute default.'
            else 'PUBLIC holds execute.'
          end
        )
        order by p.oid::regprocedure::text
      ) filter (
        where p.proacl is null
          or exists (
            select 1 from aclexplode(p.proacl) a
            where a.grantee = 0 and a.privilege_type = 'EXECUTE'
          )
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.prokind in ('f', 'p');

  checks := checks || private.health_check(
    'function_execute_grants',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s public functions still carry the PUBLIC execute default.',
        failing, observed
      )
      else format(
        'All %s public functions have explicit, least-privilege execute '
        'grants.', observed
      )
    end,
    observed, failing, items
  );

  -- Migration order --------------------------------------------------------
  -- What this can honestly check is narrow, and saying so is the point. The
  -- database cannot know which migration files exist locally, so it cannot
  -- detect a missing one. It can detect the failure that actually breaks
  -- ordering: a version that is not a 14-digit timestamp sorts as text
  -- against ones that are, so the next migration may not sort after it.
  select
    count(*)::integer,
    count(*) filter (where m.version !~ '^[0-9]{14}$')::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', m.version,
          'note', 'Not a 14-digit timestamp, so it does not sort predictably '
                  'against the versions that are.'
        )
        order by m.version
      ) filter (where m.version !~ '^[0-9]{14}$'),
      '[]'::jsonb
    )
  into observed, failing, items
  from supabase_migrations.schema_migrations m;

  checks := checks || private.health_check(
    'migration_order',
    'schema',
    case
      when observed = 0 then 'unmeasurable'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No migration history is recorded, so nothing can be said about the '
        'schema''s provenance.'
      when failing > 0 then format(
        '%s of %s recorded migration versions are not sortable timestamps.',
        failing, observed
      )
      else format(
        '%s migrations are recorded, every version a sortable timestamp. '
        'This cannot tell you a migration is missing — only the repository '
        'knows which files should be here.', observed
      )
    end,
    observed, failing, items
  );

  -- Foreign keys with no supporting index ----------------------------------
  with fk as (
    select c.conrelid, c.conname, c.conkey, c.conrelid::regclass::text as tbl
    from pg_constraint c
    join pg_class rel on rel.oid = c.conrelid
    join pg_namespace n on n.oid = rel.relnamespace
    where c.contype = 'f' and n.nspname = 'public'
  ),
  unindexed as (
    select fk.tbl, fk.conname
    from fk
    where not exists (
      select 1 from pg_index i
      where i.indrelid = fk.conrelid
        and (i.indkey::smallint[])[0:array_length(fk.conkey, 1) - 1]
              = fk.conkey
    )
  )
  select
    (select count(*)::integer from fk),
    (select count(*)::integer from unindexed),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name', format('%s.%s', tbl, conname),
            'note', 'No index leads with this key, so a cascade or a join '
                    'over it scans the table.'
          )
          order by tbl, conname
        )
        from unindexed
      ),
      '[]'::jsonb
    )
  into observed, failing, items;

  checks := checks || private.health_check(
    'foreign_key_indexes',
    'schema',
    -- A warning, not a failure: this costs speed, never correctness.
    case when failing > 0 then 'warning' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s foreign keys have no index leading with their columns.',
        failing, observed
      )
      else format('All %s foreign keys are indexed.', observed)
    end,
    observed, failing, items
  );

  -- Every expected schedule exists and is active ---------------------------
  select
    array_length(expected_jobs, 1),
    count(*)::integer,
    coalesce(jsonb_agg(finding order by finding ->> 'name'), '[]'::jsonb)
  into observed, failing, items
  from (
    select jsonb_build_object(
      'name', missing.name,
      'note', 'Expected by this build and not scheduled at all.'
    ) as finding
    from unnest(expected_jobs) as missing(name)
    where not exists (select 1 from cron.job j where j.jobname = missing.name)
    union all
    select jsonb_build_object(
      'name', j.jobname,
      'note', case
        when not j.active then 'Scheduled but inactive, so it never fires.'
        else 'Scheduled here but not expected by this build.'
      end
    )
    from cron.job j
    where not j.active or not (j.jobname = any(expected_jobs))
  ) findings;

  checks := checks || private.health_check(
    'cron_schedules',
    'schedules',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of the %s expected schedules are missing, inactive, or '
        'unrecognized.', failing, observed
      )
      else format('All %s expected schedules exist and are active.', observed)
    end,
    observed, failing, items
  );

  -- Every schedule fired recently enough for its own period ----------------
  with runs as (
    select
      j.jobname,
      private.cron_period_minutes(j.schedule) as period,
      max(d.start_time) as last_start,
      count(*) filter (
        where d.status <> 'succeeded'
          and d.start_time > now() - interval '24 hours'
      ) as recent_failures
    from cron.job j
    left join cron.job_run_details d on d.jobid = j.jobid
    where j.active
    group by j.jobname, j.schedule
  ),
  judged as (
    select
      jobname,
      case
        when period is null then 'unjudgeable'
        -- Not overdue. A schedule that has never fired is a schedule nothing
        -- is yet known about — which is what a job added in the last cycle
        -- looks like — and calling that a failure teaches an operator to
        -- ignore this row.
        when last_start is null then 'never'
        when recent_failures > 0 then 'failing'
        when last_start
          < now() - make_interval(mins => period * 2 + 5) then 'overdue'
        else 'ok'
      end as verdict,
      period,
      last_start,
      recent_failures
    from runs
  )
  select
    (select count(*)::integer from judged),
    (select count(*)::integer from judged where verdict <> 'ok'),
    (
      select count(*)::integer from judged
      where verdict in ('failing', 'overdue')
    ),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name', jobname,
            'note', case verdict
              when 'unjudgeable' then
                'This build cannot derive an expected period from its cron '
                'expression, so nothing is claimed about it.'
              when 'never' then
                'Has never fired, so there is nothing to compare against yet.'
              when 'failing' then format(
                '%s run(s) did not succeed in the last 24 hours.',
                recent_failures
              )
              else format(
                'Last fired %s; expected every %s minutes.',
                to_char(last_start at time zone 'UTC', 'YYYY-MM-DD HH24:MI'),
                period
              )
            end
          )
          order by jobname
        )
        from judged where verdict <> 'ok'
      ),
      '[]'::jsonb
    )
  into observed, failing, hard, items;

  checks := checks || private.health_check(
    'cron_execution',
    'schedules',
    case
      when observed = 0 then 'unmeasurable'
      when hard > 0 then 'failed'
      when failing > 0 then 'unmeasurable'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No active schedule exists, so there is no execution to judge.'
      when hard > 0 then format(
        '%s of %s active schedules are overdue or failing.', hard, observed
      )
      when failing > 0 then format(
        '%s of %s active schedules cannot be judged yet; the rest fired '
        'within their own period.', failing, observed
      )
      else format(
        'All %s active schedules fired within their own period and none '
        'failed in the last 24 hours.', observed
      )
    end,
    observed, failing, items
  );

  -- Durable job records ----------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (
      where r.status = 'failed' or r.failed_count > 0
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', r.job_name,
          'note', format(
            'Run %s: status %s, %s failed.',
            to_char(r.created_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI'),
            r.status, r.failed_count
          )
        )
        order by r.created_at desc
      ) filter (where r.status = 'failed' or r.failed_count > 0),
      '[]'::jsonb
    )
  into observed, failing, items
  from public.job_runs r
  where r.created_at > now() - interval '24 hours';

  checks := checks || private.health_check(
    'job_failures',
    'schedules',
    case
      when failing > 0 then 'failed'
      -- Not `ok`. A window with no run in it is an absence of measurement,
      -- and calling that healthy is the exact mistake the expired FX rates
      -- got away with for days.
      when observed = 0 then 'unmeasurable'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No job recorded a run in the last 24 hours, so there is nothing to '
        'judge. Check the schedules above rather than reading this as clean.'
      when failing > 0 then format(
        '%s of %s recorded runs failed or reported a failure.',
        failing, observed
      )
      else format(
        'All %s runs recorded in the last 24 hours succeeded.', observed
      )
    end,
    observed, failing, items
  );

  -- Currency freshness -----------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (where f.expires_at <= now())::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', format('%s to %s', f.base_currency, f.quote_currency),
          'note', format(
            'Expired %s.',
            to_char(f.expires_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI')
          )
        )
        order by f.base_currency, f.quote_currency
      ) filter (where f.expires_at <= now()),
      '[]'::jsonb
    )
  into observed, failing, items
  from public.fx_rates f;

  checks := checks || private.health_check(
    'fx_freshness',
    'data',
    case
      when observed = 0 then 'failed'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No currency pair is published at all, so every converted price is '
        'null.'
      when failing > 0 then format(
        '%s of %s currency pairs have expired, so their prices convert to '
        'null.', failing, observed
      )
      else format('All %s currency pairs are current.', observed)
    end,
    observed, failing, items
  );

  -- Market cache freshness -------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (where c.expires_at <= now())::integer
  into observed, failing
  from public.product_live_cache c;

  checks := checks || private.health_check(
    'market_cache_freshness',
    'data',
    case
      -- An empty cache is not a defect: it fills on demand and expires by
      -- design. It is an absence of measurement, and says so.
      when observed = 0 then 'unmeasurable'
      when failing = observed then 'warning'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No product has live market data cached, so nothing here can be '
        'called stale. This cache fills when a shopper opens a product.'
      when failing = observed then format(
        'All %s cached market observations have expired; the next product '
        'view in each market will refetch.', observed
      )
      else format(
        '%s of %s cached market observations are current.',
        observed - failing, observed
      )
    end,
    observed, failing, '[]'::jsonb
  );

  -- Provider grants --------------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (
      where c.refresh_expires_at is null
        or c.refresh_expires_at <= now() + interval '24 hours'
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', c.provider_kind,
          'note', case
            when c.refresh_expires_at is null
              then 'Connected with no recorded refresh expiry.'
            when c.refresh_expires_at <= now() then format(
              'The refresh token expired %s; this grant needs reconnecting '
              'by hand.',
              to_char(
                c.refresh_expires_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI'
              )
            )
            else format(
              'The refresh token expires %s.',
              to_char(
                c.refresh_expires_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI'
              )
            )
          end
        )
        order by c.provider_kind
      ) filter (
        where c.refresh_expires_at is null
          or c.refresh_expires_at <= now() + interval '24 hours'
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from private.provider_configs c
  where c.credential_kind = 'oauth' and c.is_enabled;

  checks := checks || private.health_check(
    'provider_grant',
    'providers',
    case
      when observed = 0 then 'unmeasurable'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No OAuth grant is enabled, so no authorization can lapse. The '
        'features behind one are simply off.'
      when failing > 0 then format(
        '%s of %s enabled grants have expired or expire within a day.',
        failing, observed
      )
      else format('All %s enabled grants are current.', observed)
    end,
    observed, failing, items
  );

  -- Provider configuration -------------------------------------------------
  -- Reads whether a secret reference exists. It never reads the secret.
  select
    count(*)::integer,
    count(*) filter (
      where c.is_enabled and c.vault_secret_id is null
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', c.provider_kind,
          'note', 'Enabled with no credential in Vault, so every call to it '
                  'fails.'
        )
        order by c.provider_kind
      ) filter (where c.is_enabled and c.vault_secret_id is null),
      '[]'::jsonb
    )
  into observed, failing, items
  from private.provider_configs c;

  checks := checks || private.health_check(
    'provider_configuration',
    'providers',
    case
      when observed = 0 then 'unmeasurable'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No provider is configured, so nothing can be said about their '
        'credentials.'
      when failing > 0 then format(
        '%s of %s configured providers are enabled with no credential.',
        failing, observed
      )
      else format(
        'All %s configured providers hold a credential reference where they '
        'are enabled.', observed
      )
    end,
    observed, failing, items
  );

  -- `unmeasurable` outranks `warning`: not knowing is worse than a known
  -- soft finding.
  worst := case
    when exists (
      select 1 from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'failed'
    ) then 'failed'
    when exists (
      select 1 from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'unmeasurable'
    ) then 'unmeasurable'
    when exists (
      select 1 from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'warning'
    ) then 'warning'
    else 'ok'
  end;

  return jsonb_build_object(
    'generated_at', now(),
    'worst_status', worst,
    'ok_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'ok'
    ),
    'warning_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'warning'
    ),
    'failed_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'failed'
    ),
    'unmeasurable_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'unmeasurable'
    ),
    'checks', checks
  );
end;
$$;

comment on function public.system_health() is
  'Runs the thirteen operational checks phase 9 requires against the live '
  'database: row-level security, write-policy WITH CHECK, SECURITY DEFINER '
  'search_path, PUBLIC execute grants, migration order, foreign-key indexes, '
  'cron schedules and their execution, recorded job failures, currency '
  'freshness, market-cache freshness, provider grants and provider '
  'configuration. A check that cannot run answers unmeasurable, never ok. It '
  'reports whether a credential reference exists and never reads one.';

-- Let a product recover the options it was imported without.
--
-- `create_product_draft` is the only thing that has ever written
-- `product_variants`, and it runs once. A product imported while the
-- Dropshipping grant was lapsed therefore has **no options at all**, forever:
-- `dsCatalog` swallows every failure into the empty catalogue so an outage
-- cannot fail an import, which is right, but nothing ever went back for what
-- was missed. `update_product_draft` deliberately refuses to carry a label, a
-- price or an image — that would be a way to rewrite source evidence from a
-- client — so there was no path at all, and the missing options included the
-- per-option photographs the catalogue shows.
--
-- This is that path, and it keeps the same rule: the caller supplies nothing
-- it made up. `ali-refresh-variants` reads the provider, normalises the reply
-- through the same `normalizeDsCatalog` the import uses, and calls this with
-- its service-role client. Execute is granted to `service_role` alone, so the
-- only way to reach it is through that function, which authenticates the
-- operator first.
--
-- The actor is passed explicitly for exactly that reason: under the service
-- role `auth.uid()` is null, so the authority check cannot read the session
-- and is made against [p_actor_id] instead — the same shape
-- `resolve_media_health` uses.
--
-- Options are reconciled, not replaced. A delete-and-reinsert would issue new
-- identifiers for options that never changed, and `products.price_variant_id`
-- points at one of them: the curator's chosen headline price would silently
-- revert to the range on every refresh. Rows are matched on
-- `source_variant_id`, which is the provider's own key.
create or replace function public.replace_product_variants(
  p_product_id uuid,
  p_variants jsonb,
  p_actor_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  target public.products;
  actor_role public.app_role;
  actor_active boolean;
  added integer := 0;
  updated integer := 0;
  removed integer := 0;
begin
  select role, is_active
  into actor_role, actor_active
  from public.profiles
  where id = p_actor_id;

  if not coalesce(actor_active, false)
      or actor_role not in ('curator', 'administrator') then
    raise exception using
      errcode = '42501',
      message = 'An active curator or administrator is required.';
  end if;

  select * into target from public.products where id = p_product_id;
  if not found then
    raise exception using
      errcode = 'P0002',
      message = 'The product does not exist.';
  end if;

  -- The same authority `private.can_edit_product` grants, spelled out for an
  -- explicit actor. An administrator may refresh at any status, which is what
  -- matters here: the products missing their options are already approved, and
  -- a curator may never touch those.
  if actor_role = 'curator'
      and not (
        target.owner_id = p_actor_id
        and target.status in ('draft', 'rejected')
      ) then
    raise exception using
      errcode = '42501',
      message = 'This product cannot be edited by this user.';
  end if;

  if jsonb_typeof(p_variants) <> 'array'
      or jsonb_array_length(p_variants) > 100 then
    raise exception using
      errcode = '22023',
      message = 'Variants must be an array containing at most 100 items.';
  end if;

  -- Nothing at all is a refusal, not an instruction to delete. A provider
  -- answering with an empty catalogue is the outage this function exists to
  -- recover from, and acting on it would turn a bad minute into data loss.
  if jsonb_array_length(p_variants) = 0 then
    raise exception using
      errcode = '22023',
      message = 'The provider returned no options; nothing was changed.';
  end if;

  -- `translated_labels` is never touched by any branch below. It holds the
  -- curator's Arabic for an option and the provider has no opinion about it,
  -- so a refresh that reset it would discard editorial work every time a
  -- seller restocked.
  with incoming as (
    select
      item.source_variant_id,
      item.default_label,
      item.image_url,
      item.price_amount,
      item.price_currency,
      coalesce(item.source_metadata, '{}'::jsonb) as source_metadata,
      item.sort_order,
      item.is_available
    from jsonb_to_recordset(p_variants) as item(
      source_variant_id text,
      default_label text,
      image_url text,
      price_amount numeric,
      price_currency text,
      source_metadata jsonb,
      sort_order integer,
      is_available boolean
    )
    where item.source_variant_id is not null
  ),
  changed as (
    update public.product_variants existing
    set default_label = incoming.default_label,
        image_url = incoming.image_url,
        price_amount = incoming.price_amount,
        price_currency = incoming.price_currency,
        source_metadata = incoming.source_metadata,
        sort_order = incoming.sort_order,
        is_available = incoming.is_available
    from incoming
    where existing.product_id = p_product_id
      and existing.source_variant_id = incoming.source_variant_id
    returning 1
  )
  select count(*) into updated from changed;

  with incoming as (
    select
      item.source_variant_id,
      item.default_label,
      item.image_url,
      item.price_amount,
      item.price_currency,
      coalesce(item.source_metadata, '{}'::jsonb) as source_metadata,
      item.sort_order,
      item.is_available
    from jsonb_to_recordset(p_variants) as item(
      source_variant_id text,
      default_label text,
      image_url text,
      price_amount numeric,
      price_currency text,
      source_metadata jsonb,
      sort_order integer,
      is_available boolean
    )
    where item.source_variant_id is not null
  ),
  inserted as (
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
      p_product_id,
      incoming.source_variant_id,
      incoming.default_label,
      '{}'::jsonb,
      incoming.image_url,
      incoming.price_amount,
      incoming.price_currency,
      incoming.source_metadata,
      incoming.sort_order,
      incoming.is_available
    from incoming
    where not exists (
      select 1
      from public.product_variants existing
      where existing.product_id = p_product_id
        and existing.source_variant_id = incoming.source_variant_id
    )
    returning 1
  )
  select count(*) into added from inserted;

  -- An option the seller has withdrawn. `products.price_variant_id` is
  -- `on delete set null`, so a headline pinned to a discontinued option falls
  -- back to the range rather than pointing at a row that is gone.
  with deleted as (
    delete from public.product_variants existing
    where existing.product_id = p_product_id
      and not exists (
        select 1
        from jsonb_to_recordset(p_variants) as item(source_variant_id text)
        where item.source_variant_id = existing.source_variant_id
      )
    returning 1
  )
  select count(*) into removed from deleted;

  return jsonb_build_object(
    'added', added,
    'updated', updated,
    'removed', removed,
    'with_image', (
      select count(*)
      from public.product_variants existing
      where existing.product_id = p_product_id
        and existing.image_url is not null
    )
  );
end;
$$;
