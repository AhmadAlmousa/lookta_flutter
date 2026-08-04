-- Curator and campaign affiliate performance reads (C3, C5).
--
-- Two aggregations over `affiliate_clicks` and `affiliate_orders`, each
-- scoped to what the caller is entitled to see rather than to what the
-- client asks for.
--
-- Two rules run through both functions:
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
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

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

revoke all on function public.curator_performance(integer, uuid)
from public, anon, authenticated;
grant execute on function public.curator_performance(integer, uuid)
to authenticated;
revoke all on function public.campaign_performance(uuid, integer)
from public, anon, authenticated;
grant execute on function public.campaign_performance(uuid, integer)
to authenticated;
