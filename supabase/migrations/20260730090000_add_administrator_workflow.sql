-- Administrator moderation and governance workflow.
--
-- Every administrator table already carries an `*_admin_all` row-level policy
-- and `authenticated` already holds table grants, so the console needs no new
-- policies: it reads and writes through row-level security like the engagement
-- feature does. These five functions cover only what row-level security cannot
-- express — a status transition, an audited override, a guarded delete, one
-- dashboard round trip, and a cleanup that must follow a server-side recheck.
--
-- Mirrors supabase/schemas/04_functions.sql and 05_policies_and_grants.sql.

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

-- A function created inside a migration keeps the PUBLIC execute default
-- rather than the declarative schema's blanket revoke, the drift first fixed
-- in 20260727181000. Made explicit here rather than relying on a schema apply.
revoke all on function public.admin_catalog_overview()
from public, anon, authenticated;
grant execute on function public.admin_catalog_overview()
to authenticated;

revoke all on function public.set_product_publication(
  uuid,
  public.product_status,
  text
)
from public, anon, authenticated;
grant execute on function public.set_product_publication(
  uuid,
  public.product_status,
  text
)
to authenticated;

revoke all on function public.override_curator_rating(uuid, numeric, text)
from public, anon, authenticated;
grant execute on function public.override_curator_rating(uuid, numeric, text)
to authenticated;

revoke all on function public.delete_product(uuid)
from public, anon, authenticated;
grant execute on function public.delete_product(uuid)
to authenticated;

-- Not granted to `authenticated` at all: a media reference may only be removed
-- once the server has re-probed it, so `media-health` is the only caller.
revoke all on function public.resolve_media_health(uuid[], uuid)
from public, anon, authenticated;
grant execute on function public.resolve_media_health(uuid[], uuid)
to service_role;
