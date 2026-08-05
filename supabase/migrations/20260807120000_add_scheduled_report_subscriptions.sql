-- Scheduled analytics reports (backlog item A10).
--
-- `analytics_report_subscriptions` has existed since the schema was first
-- laid out and has never had a row. Three things were missing, and this
-- migration adds all three.
--
--   **The unique constraint the specified upsert needs.** The table's only
--   unique key is its primary key, so `on conflict (user_id)` had nothing to
--   conflict on and the specified behaviour was impossible to write. One
--   subscription per administrator is the intended shape — the screen offers
--   one schedule, not a list — so the constraint states it.
--
--   **A server-side `next_send_at`.** The column is `not null` with no
--   default, and the value is a timezone calculation: "every Monday at 09:00
--   in Asia/Riyadh" is not a fixed interval, because the offset moves. A
--   client computing it would be computing it in the browser's zone, so it is
--   computed here from the frequency, weekday, hour and timezone the
--   subscriber chose.
--
--   **The dispatcher, which is a SQL processor rather than an Edge
--   Function.** It needs no credential and talks to nothing outside this
--   database, so decision 17's lesson applies directly: `pg_cron` and `pg_net`
--   are installed and five processors already run on staggered minutes
--   (5, 20, 35, */5, */15). `process_analytics_reports` takes minute 50,
--   which was unused.
--
-- What the report can honestly say is the constraint on its body. Every
-- earnings figure in this database is unmeasured — no affiliate order has
-- ever been ingested — so the digest reports the catalogue counts that are
-- real and names the figures that are not, rather than mailing a row of
-- zeroes on a schedule.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

-- One schedule per administrator.
--
-- Added as a constraint rather than a bare index so `on conflict (user_id)`
-- can name it, and so a second row fails loudly rather than leaving two
-- schedules quietly disagreeing about when the report goes out.
alter table public.analytics_report_subscriptions
  add constraint analytics_report_subscriptions_user_id_key unique (user_id);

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

revoke all on function public.analytics_report_subscription()
from public, anon, authenticated;
grant execute on function
  public.analytics_report_subscription() to authenticated;

revoke all on function public.save_analytics_report_subscription(
  text, smallint, text, smallint, text
) from public, anon, authenticated;
grant execute on function public.save_analytics_report_subscription(
  text, smallint, text, smallint, text
) to authenticated;

revoke all on function public.cancel_analytics_report_subscription()
from public, anon, authenticated;
grant execute on function
  public.cancel_analytics_report_subscription() to authenticated;

revoke all on function public.process_analytics_reports()
from public, anon, authenticated;
grant execute on function public.process_analytics_reports() to service_role;

-- Minute 50, the one the five existing processors left free:
-- `lookta-campaign-schedule` (*/5), `lookta-saved-search-deliveries` (*/15),
-- `lookta-watchlist-deliveries` (5), `lookta-fx-refresh` (20) and
-- `lookta-provider-grant-alerts` (35).
select cron.schedule(
  'lookta-analytics-reports',
  '50 * * * *',
  $cron$select public.process_analytics_reports();$cron$
);
