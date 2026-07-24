alter table public.products
  drop constraint products_curator_score_check,
  drop constraint products_admin_score_override_check;

alter table public.products
  rename column curator_score to curator_rating;

alter table public.products
  rename column admin_score_override to admin_rating_override;

alter table public.products
  rename column admin_score_reason to admin_rating_reason;

alter table public.products
  alter column curator_rating type numeric(2, 1)
    using round(curator_rating / 20.0, 1),
  alter column admin_rating_override type numeric(2, 1)
    using round(admin_rating_override / 20.0, 1);

alter table public.products
  add constraint products_curator_rating_check
    check (curator_rating between 0 and 5),
  add constraint products_admin_rating_override_check
    check (admin_rating_override between 0 and 5);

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
