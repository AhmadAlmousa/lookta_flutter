-- Shop analytics (backlog item A8).
--
-- One administrator-only aggregate behind `/admin/shop-analytics`: the
-- catalogue grouped by the AliExpress shop each product was sourced from.
--
-- Three rules, two inherited from
-- `20260807090000_add_product_analytics_reads.sql` and one specific to this
-- screen:
--
--   Money is never summed across currencies, and never leaves as a number.
--   Every amount is an array of `{currency_code, amount}` with the amount
--   cast to `text`, so a `numeric(16, 2)` keeps the cent it stores exactly.
--
--   An unmeasurable figure is null with a reason, never zero.
--
--   **No commission rate is stored anywhere in this database, and this
--   function says so rather than computing one.** Decision 12 makes three
--   rates the defining content of this screen — `commission_rate`,
--   `relevant_market_commission_rate` and `hot_product_commission_rate`, kept
--   visually distinct because the provider's own substitution rule applies to
--   the second and the third must never be used as the effective rate. None
--   of the three has a source here. `ali_market_snapshots.commission_percent`
--   exists but `ali-live` inserts that table without ever setting the column,
--   so it is null in all nine live rows; and the frozen
--   `ali_product_snapshots.source_payload` is the Dropshipping
--   `ds.product.get` reply, which carries no commission field at all. The
--   rates are therefore emitted as null with the reason `not_stored`, which
--   is the one reason code that never closes on its own: no job filling in
--   will produce these, only the affiliate permission A1 is blocked on.
--
--   `source_shop_name` is the shop column. The behaviour document's
--   `ali_shop_name` does not exist on this schema.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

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

revoke all on function public.shop_analytics(integer, integer)
from public, anon, authenticated;
grant execute on function
  public.shop_analytics(integer, integer) to authenticated;
