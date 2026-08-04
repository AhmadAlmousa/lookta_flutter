-- Wave 6 affiliate earnings reads (backlog item A3).
--
-- Two administrator-only aggregates over the tables `ali-orders` fills:
-- `public.affiliate_orders`, plus `public.affiliate_clicks` and the `view`
-- rows of `public.product_events` for the funnel's top two stages.
--
-- Three rules the whole file obeys:
--
--   Money is never summed across currencies. `affiliate_orders.currency_code`
--   is the currency the buyer settled in, one per row, so every amount comes
--   back as an array of `{currency_code, amount}` objects and the reader
--   renders one figure per currency instead of one meaningless total.
--
--   Money is returned as `text`. A `numeric(16, 2)` sent through JSON becomes
--   a double on the client and loses the cent it was storing exactly, so each
--   sum is cast to `text` and formatted from the string.
--
--   An order's moment is `coalesce(ordered_at, created_at)`. `ordered_at`
--   comes from the provider's payment time, which a malformed record can be
--   missing; ingestion time is then the only honest stand-in, and dropping
--   the order from the window would understate earnings.
--
-- Attribution is honest about a gap it cannot close.
-- `affiliate_orders.attributed_click_id` is **permanently null** today:
-- `affiliate-link` sends one static AliExpress tracking id for every product
-- and every shopper, so no per-click match exists to make. `affiliate_funnel`
-- therefore returns `attribution_available` beside the attributed figures, so
-- a zero reads as "not measured" rather than "measured, and it was none".
--
-- One mapping worth stating once, because the provider's names and this
-- schema's names differ (see supabase/functions/ali-orders/index.ts):
-- `estimated_commission` holds the provider's `estimated_paid_commission`,
-- and `settled_commission` holds its `estimated_finished_commission`, written
-- only once an order reaches settlement.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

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

revoke all on function public.affiliate_earnings(integer)
from public, anon, authenticated;
grant execute on function public.affiliate_earnings(integer) to authenticated;
revoke all on function public.affiliate_funnel(integer)
from public, anon, authenticated;
grant execute on function public.affiliate_funnel(integer) to authenticated;
