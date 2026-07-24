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

  if p_template_id is not null and not exists (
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

  update public.products
  set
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
    editor_revision = editor_revision + 1,
    rejection_note = null,
    rejected_at = null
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
        'hero_storage_path', hero.storage_path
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
      media.storage_path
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
        'hero_storage_path', hero.storage_path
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
      select media.source_url, media.storage_path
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

create or replace function public.product_detail_locale(
  p_slug text,
  p_language_code text default 'ar'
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
    'price_amount', product.price_amount,
    'price_currency', product.price_currency,
    'positive_feedback_percent', product.positive_feedback_percent,
    'orders_30d', product.orders_30d,
    'curator_rating',
      coalesce(product.admin_rating_override, product.curator_rating),
    'category', jsonb_build_object(
      'id', category.id,
      'slug', category.slug,
      'name',
        coalesce(category_translation.name, category.default_name)
    ),
    'curator', jsonb_build_object(
      'id', owner.id,
      'display_name', owner.display_name,
      'avatar_url', owner.avatar_url
    ),
    'media', coalesce(media.items, '[]'::jsonb),
    'variants', coalesce(variant.items, '[]'::jsonb),
    'specifications', coalesce(specification.items, '[]'::jsonb),
    'tags', coalesce(tag.items, '[]'::jsonb)
  )
  from public.products product
  join public.categories category on category.id = product.category_id
  join public.profiles owner on owner.id = product.owner_id
  left join public.product_translations translation
    on translation.product_id = product.id
   and translation.language_code = p_language_code
  left join public.category_translations category_translation
    on category_translation.category_id = category.id
   and category_translation.language_code = p_language_code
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
        'price_amount', item.price_amount,
        'price_currency', item.price_currency,
        'is_available', item.is_available
      )
      order by item.sort_order, item.id
    ) as items
    from public.product_variants item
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
