-- Refreshes `public.fx_rates` from inside the database.
--
-- Every published rate had expired, so `fx_rates_fresh_read` hid all 56 rows
-- and every converted price rendered as null. The rates were meant to be
-- refreshed by the `fx-refresh` Edge Function, but scheduling an Edge Function
-- requires the service key in Vault, and this project's Vault is empty. Moving
-- the refresh into SQL removes the credential from the problem entirely: the
-- GCC quotes are central-bank pegs (constants) and frankfurter.dev needs no
-- API key, so this schedules exactly like the other three processors.
--
-- The pegs publish unconditionally, so a provider outage can never leave the
-- primary GCC market unconverted; only EUR and GBP depend on the network.
--
-- Mirrors supabase/schemas/03_engagement_monitoring_config.sql,
-- 04_functions.sql and 05_policies_and_grants.sql.

create table if not exists private.fx_refresh_state (
  singleton boolean primary key default true check (singleton),
  request_id bigint,
  requested_at timestamptz
);

comment on table private.fx_refresh_state is
  'The in-flight pg_net request for reference rates. pg_net answers after '
  'commit, so a run collects the previous run''s response and then asks '
  'again.';

insert into private.fx_refresh_state (singleton)
values (true)
on conflict (singleton) do nothing;

-- The GCC quotes are hard central-bank pegs, not estimates: SAR has been
-- 3.75/USD since 1986 (SAMA), AED 3.6725 since 1997 (CBUAE), QAR 3.64 (QCB),
-- OMR 0.384497 (CBO) and BHD 0.376 (CBB).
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

revoke all on function public.process_fx_refresh()
from public, anon, authenticated;
grant execute on function public.process_fx_refresh()
to service_role;

-- Hourly, because the published rates live for 26 hours: a whole day of failed
-- runs cannot expire them.
select cron.schedule(
  'lookta-fx-refresh',
  '20 * * * *',
  'select public.process_fx_refresh()'
);
