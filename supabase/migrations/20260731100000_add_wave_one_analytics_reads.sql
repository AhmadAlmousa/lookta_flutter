-- Wave 1 analytics reads.
--
-- Everything here answers from `product_events`, `page_events`, and
-- `curator_follows`, which the app has been writing since phase 4. Nothing
-- waits on affiliate orders or snapshot drift, so these surfaces carry real
-- data the day they ship.
--
-- One counting rule, shared by all three statistics functions so a curator and
-- an administrator never read different numbers for the same product:
--   view  = product_events.event_type 'view'
--   save  = 'save' minus 'unsave', floored at zero
--   click = 'outbound_buy_tap'
--   share = 'share'
--
-- Mirrors supabase/schemas/04_functions.sql, 04_public_discovery.sql and
-- 05_policies_and_grants.sql.

-- Products from the curators the caller follows, newest approval first.
--
-- `security invoker`, like every other locale read: `curator_follows` is
-- owner-scoped by row-level security, so the server decides whose feed this
-- is and the function never filters by identity itself.
create or replace function public.following_feed_locale(
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(
      public.product_card_locale(
        feed.id,
        p_language_code,
        p_currency_code
      )
      order by feed.approved_at desc nulls last, feed.id
    ),
    '[]'::jsonb
  )
  from (
    select product.id, product.approved_at
    from public.products product
    join public.curator_follows follow
      on follow.curator_id = product.owner_id
    where product.status = 'approved'
    order by product.approved_at desc nulls last, product.id
    limit greatest(coalesce(p_limit, 12), 0)
    offset greatest(coalesce(p_offset, 0), 0)
  ) feed;
$$;

comment on function public.following_feed_locale(text, text, integer, integer)
is 'Approved products by the curators the caller follows.';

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

revoke all on function public.admin_stats(integer)
from public, anon, authenticated;
grant execute on function public.admin_stats(integer) to authenticated;
revoke all on function public.curator_metrics(integer)
from public, anon, authenticated;
grant execute on function public.curator_metrics(integer) to authenticated;
revoke all on function public.curator_product_stats(integer)
from public, anon, authenticated;
grant execute on function public.curator_product_stats(integer)
to authenticated;
revoke all on function public.following_feed_locale(
  text,
  text,
  integer,
  integer
)
from public, anon, authenticated;
grant execute on function public.following_feed_locale(
  text,
  text,
  integer,
  integer
)
to authenticated;
