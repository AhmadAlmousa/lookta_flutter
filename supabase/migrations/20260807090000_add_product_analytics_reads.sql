-- Wave 6 product analytics reads (backlog item A4).
--
-- Five administrator-only aggregates behind `/admin/analytics`: a filtered
-- product table, a ship-to country breakdown, an opportunity leaderboard, one
-- product's observation history, and that history's coverage score.
--
-- Four rules the whole file obeys, three inherited from
-- `20260806090000_add_affiliate_earnings_reads.sql` and one new:
--
--   Money is never summed across currencies, and never leaves as a number.
--   Every amount is an array of `{currency_code, amount}` with the amount cast
--   to `text`, so a `numeric(16, 2)` keeps the cent it stores exactly. A
--   single product's price is still an array of one, so the reader has one
--   money shape to render rather than two.
--
--   An unmeasurable figure is null with a reason, never zero. Every null this
--   file can produce carries a machine-readable reason code beside it so the
--   screen can say *why* nothing is there. This is the difference between
--   "measured, and it was none" and "nobody has measured".
--
--   Growth comes from `public.ali_product_observations`, which is the history
--   table. `public.ali_product_snapshots` is **not** history: its primary key
--   is `product_id`, so it holds exactly one frozen editorial row per product
--   and can never yield a trend. The observations table has no rows at all
--   until `ali-sync` runs, so growth is null on every row today and the
--   reason code says so.
--
--   No commission rate is stored anywhere in this database.
--   `ali_market_snapshots.commission_percent` exists but `ali-live` never
--   writes it, so it is null in all nine live rows. The leaderboard's
--   monetization component is therefore null *always*, not merely null today,
--   and it says which of those two it is.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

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

revoke all on function public.admin_analytics_products(
  text, uuid, uuid, text, text, numeric, numeric, integer, numeric,
  integer, integer, integer
) from public, anon, authenticated;
grant execute on function public.admin_analytics_products(
  text, uuid, uuid, text, text, numeric, numeric, integer, numeric,
  integer, integer, integer
) to authenticated;
revoke all on function public.admin_analytics_countries(text, integer, integer)
from public, anon, authenticated;
grant execute on function
  public.admin_analytics_countries(text, integer, integer) to authenticated;
revoke all on function public.opportunity_leaderboard(text, text, integer)
from public, anon, authenticated;
grant execute on function
  public.opportunity_leaderboard(text, text, integer) to authenticated;
revoke all on function public.admin_product_history(uuid, integer)
from public, anon, authenticated;
grant execute on function
  public.admin_product_history(uuid, integer) to authenticated;
revoke all on function public.admin_product_confidence(uuid)
from public, anon, authenticated;
grant execute on function
  public.admin_product_confidence(uuid) to authenticated;
