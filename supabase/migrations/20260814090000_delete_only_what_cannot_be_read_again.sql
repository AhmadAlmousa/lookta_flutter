-- Phase 10's last unwritten schedule, and the reason it is the smallest one
-- here.
--
-- Seven processors have written to `job_runs` since 6 August and nothing has
-- ever deleted a row: by 10 August that table held 1,723 rows and 1.8 MB and
-- was the largest relation in the database, against a catalogue of three
-- products. The two caches are the same shape in slower motion — every read
-- of `product_live_cache` and `affiliate_link_cache` filters on `expires_at`,
-- so a row past it is unreachable by every caller and permanent by default.
--
-- The processor deletes only those two classes of row and names, in its own
-- body, the ten tables it will not touch and why. The full reasoning lives
-- with the function in `supabase/schemas/04_functions.sql`.
--
-- Three supporting changes, each smaller than it looks:
--
--   * `run_scheduled_job` gains the eighth name in its allow-list, and learns
--     that one processor answers with a breakdown rather than a count.
--   * `system_health`'s expected-schedule list moves out of a local variable
--     into `private.expected_cron_jobs()`. That check is two-sided — it fails
--     on an unrecognized schedule as well as a missing one — so adding a cron
--     entry without updating the list would have turned it red on its own
--     first run. Reading the list from a function makes the next schedule a
--     three-line change instead of a re-emission of a 700-line body, and it
--     is why the one line below is patched rather than replaced.
--   * both new functions are explicitly revoked from `public`. A first
--     `create function` takes PostgreSQL's `execute to PUBLIC` default, which
--     is precisely the drift migration 20260811090000 found in three
--     functions and fixed.


-- 1. The retention processor.

-- The one scheduled job phase 10 named and nobody wrote.
--
-- Six processors have been appending to `job_runs` since 6 August, and by
-- 10 August that table was the largest in the database — 1,723 rows against a
-- catalogue of three products — because nothing has ever deleted a row from
-- it. The caches are the same shape: `product_live_cache` and
-- `affiliate_link_cache` are read through an `expires_at` filter, so an
-- expired row is unreachable by every caller and permanent by default.
--
-- **The rule this function obeys is that it deletes only what nothing can
-- read again.** Two kinds of row qualify, and nothing else does:
--
--   * a cache entry that expired long enough ago that no reader could still
--     want it, and
--   * a scheduled-run record old enough to be history, where the history is
--     already denser than any operator will read.
--
-- What it deliberately does not touch, because each is somebody's evidence:
--
--   `audit_events`               who did what, and the only record of it.
--   `affiliate_clicks`           outbound attribution; the analytics reads
--                                default to a 365-day window, and a click
--                                already survives its own product's deletion
--                                on purpose (migration 20260813090000).
--   `product_events`             the view/save/outbound funnel behind every
--   `page_events`                figure on /admin/analytics.
--   `saved_search_deliveries`    deduplication keys. Deleting one does not
--   `product_watchlist_deliveries`  free space, it re-notifies a shopper
--                                about something they were already told.
--   `ali_product_snapshots`      the frozen baseline drift is measured
--                                against; one row per product, never stale.
--   `ali_product_observations`   the history A4's growth column reads, which
--   `ali_market_snapshots`       needs two observations to say anything.
--   `affiliate_orders`           money.
--   `notifications`              a shopper's own inbox.
--
-- That list is longer than the one it prunes, which is the honest proportion:
-- almost nothing in this database is safe to delete on a timer, and a cleanup
-- job that guessed otherwise would be the most destructive thing scheduled
-- here.
--
-- It answers with a `jsonb` breakdown rather than the bare integer its six
-- siblings return. One number would say 900 rows went and never which table
-- they left, and this is the one processor where that question is the whole
-- of the operator's interest; `run_scheduled_job` publishes the breakdown as
-- the run's `cursor_state`.
create or replace function public.process_data_retention()
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  -- Windows are declared once, here, and reported in the run record, so an
  -- operator reading a run never has to open this file to know what it
  -- applied.
  cache_grace_days constant integer := 7;
  run_history_days constant integer := 30;
  failed_run_history_days constant integer := 180;
  runs_kept_per_job constant integer := 50;
  live_cache_removed integer := 0;
  link_cache_removed integer := 0;
  match_cache_removed integer := 0;
  job_runs_removed integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  -- 1. Expired market context. `product_live_cache_public_read` restricts the
  -- table to unexpired rows, and `ali-live` re-fetches on a miss, so a row
  -- past `expires_at` is already invisible to every caller. The grace period
  -- exists only so a row is still readable by hand while somebody is
  -- debugging the fetch that wrote it.
  with removed as (
    delete from public.product_live_cache cached
    where cached.expires_at
      < now() - make_interval(days => cache_grace_days)
    returning 1
  )
  select count(*) into live_cache_removed from removed;

  -- 2. Expired affiliate destinations. `affiliate-link` reads this cache
  -- through the same expiry filter and regenerates on a miss; the click row
  -- that recorded the tap is a different table and is never touched here.
  with removed as (
    delete from public.affiliate_link_cache cached
    where cached.expires_at
      < now() - make_interval(days => cache_grace_days)
    returning 1
  )
  select count(*) into link_cache_removed from removed;

  -- 3. Comparison is retired scope (decision 6) and this cache has never held
  -- a row. It is pruned anyway rather than left out: a table nothing writes
  -- is exactly the one a future reader would forget, and the predicate costs
  -- nothing against an empty relation.
  with removed as (
    delete from public.smart_match_cache cached
    where cached.expires_at
      < now() - make_interval(days => cache_grace_days)
    returning 1
  )
  select count(*) into match_cache_removed from removed;

  -- 4. Run history. Three rules protect a row, and a run survives if any one
  -- of them holds:
  --
  --   * it is recent;
  --   * it reported trouble and is not yet ancient — the dead-letter case
  --     /admin/jobs exists for, which must outlive the ordinary green run;
  --   * it is among the newest runs of its own job, whatever its age. This is
  --     the rule that keeps a quarterly or a manually-triggered job from
  --     ageing out of the screen entirely and reading as "never ran".
  --
  -- A run that never finished is kept unconditionally: `JobRun.isStalled`
  -- surfaces exactly that row, and deleting it would erase the evidence that
  -- something started and stopped answering.
  --
  -- Keyed on `created_at` rather than `started_at` because it is `not null`
  -- and indexed with `job_name`, and the two are the same moment for every
  -- writer this build has.
  with ranked as (
    select
      run.id,
      row_number() over (
        partition by run.job_name order by run.created_at desc
      ) as recency
    from public.job_runs run
  ),
  removed as (
    delete from public.job_runs run
    using ranked
    where ranked.id = run.id
      and run.finished_at is not null
      and ranked.recency > runs_kept_per_job
      and run.created_at < now() - make_interval(days => run_history_days)
      and not (
        (run.status = 'failed' or run.failed_count > 0)
        and run.created_at
          > now() - make_interval(days => failed_run_history_days)
      )
    returning 1
  )
  select count(*) into job_runs_removed from removed;

  return jsonb_build_object(
    'reports', 'per_table',
    'deleted_total',
    live_cache_removed + link_cache_removed + match_cache_removed
      + job_runs_removed,
    'deleted', jsonb_build_object(
      'product_live_cache', live_cache_removed,
      'affiliate_link_cache', link_cache_removed,
      'smart_match_cache', match_cache_removed,
      'job_runs', job_runs_removed
    ),
    'rules', jsonb_build_object(
      'cache_grace_days', cache_grace_days,
      'run_history_days', run_history_days,
      'failed_run_history_days', failed_run_history_days,
      'runs_kept_per_job', runs_kept_per_job
    ),
    'untouched',
    'Audit events, affiliate clicks and orders, product and page events, '
    'delivery deduplication keys, provider snapshots and observations, and '
    'shopper notifications are never deleted by this job.'
  );
end;
$$;

comment on function public.process_data_retention() is
  'Deletes only rows nothing can read again: cache entries expired longer '
  'than the grace period, and scheduled-run records that are old, finished, '
  'not a recorded failure, and not among the newest runs of their own job. '
  'Every other table is left alone by design; the function body lists them '
  'and says why. Answers with a per-table breakdown rather than one count.';


-- 2. The dispatcher learns its eighth job.

create or replace function public.run_scheduled_job(p_job_name text)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  run_id uuid;
  run_status public.queue_status := 'succeeded';
  detail jsonb;
  changed integer := 0;
  failed integer := 0;
  samples jsonb := '[]'::jsonb;
  failure_message text;
begin
  -- No administrator assertion here, and none is missing. Inside a
  -- `security definer` function `current_user` is always the owner, so the
  -- `current_user not in ('postgres', 'service_role')` guard the six
  -- processors carry can never fire — they are protected by their grants
  -- alone, and so is this. `execute` is `service_role` only; `pg_cron` runs
  -- it as `postgres`, the owner.
  if p_job_name not in (
    'process_product_campaign_schedule',
    'process_saved_search_deliveries',
    'process_product_watchlists',
    'process_fx_refresh',
    'process_provider_grant_alerts',
    'process_analytics_reports',
    'process_data_retention'
  ) then
    raise exception using
      errcode = '22023',
      message = format('Unknown scheduled job: %s', p_job_name);
  end if;

  -- Before the protected block, for the reason `recompute_scores` documents:
  -- the block below is a subtransaction, and rolling it back cannot undo a
  -- row written before it opened.
  insert into public.job_runs (job_name, status, started_at)
  values (p_job_name, 'running', now())
  returning id into run_id;

  begin
    -- Dispatched by name rather than by `execute`: dynamic SQL over a
    -- caller-supplied identifier is how an allow-list becomes decorative.
    case p_job_name
      when 'process_product_campaign_schedule' then
        changed := public.process_product_campaign_schedule();
      when 'process_saved_search_deliveries' then
        changed := public.process_saved_search_deliveries();
      when 'process_product_watchlists' then
        changed := public.process_product_watchlists();
      when 'process_fx_refresh' then
        changed := public.process_fx_refresh();
      when 'process_provider_grant_alerts' then
        changed := public.process_provider_grant_alerts();
      when 'process_analytics_reports' then
        changed := public.process_analytics_reports();
      -- The one processor that reports a breakdown instead of a count,
      -- because it acts on four tables and which one a deletion came from is
      -- the whole of the question an operator opens the run to ask.
      when 'process_data_retention' then
        detail := public.process_data_retention();
        changed := (detail ->> 'deleted_total')::integer;
    end case;
  exception
    when others then
      get stacked diagnostics failure_message = message_text;
      run_status := 'failed';
      -- The `[{ message }]` shape `ali-orders` and `recompute_scores` write,
      -- so one reader renders every job's samples.
      samples := jsonb_build_array(
        jsonb_build_object('message', failure_message)
      );
      failed := 1;
      changed := 0;
      -- A partial breakdown from a run that then raised would describe work
      -- the failed subtransaction has just rolled back.
      detail := null;
  end;

  update public.job_runs
  set
    status = run_status,
    finished_at = now(),
    changed_count = changed,
    failed_count = failed,
    error_samples = samples,
    -- Six of these seven answer with a single number: how many rows they
    -- acted on. They do not report a population, so `scanned_count` and
    -- `skipped_count` stay at their zero default and this says so, rather
    -- than letting a reader take "scanned 0" for a measurement. The seventh
    -- publishes its own breakdown, which replaces the note rather than
    -- joining it — `reports` names which shape the row carries.
    cursor_state = coalesce(
      detail,
      jsonb_build_object(
        'reports', 'changed_only',
        'note',
        'This processor returns only a changed count. scanned_count and '
        'skipped_count are not measured and are not zero measurements.'
      )
    )
  where id = run_id;

  return jsonb_build_object(
    'job_run_id', run_id,
    'status', run_status::text,
    'scanned_count', 0,
    'changed_count', changed,
    'skipped_count', 0,
    'failed_count', failed
  );
end;
$$;

comment on function public.run_scheduled_job(text) is
  'Runs one of the seven SQL cron processors and records it in job_runs. The '
  'run row is opened before the work so a failed run still leaves evidence, '
  'and the processor is dispatched from a closed allow-list by name rather '
  'than by dynamic SQL. Answers with the same job contract ali-sync, '
  'ali-orders and recompute_scores answer with.';


-- 3. The expected-schedule list becomes a function the check reads.

-- The schedules this build expects `pg_cron` to be running.
--
-- A function rather than a literal inside `system_health` so that adding a
-- schedule replaces three lines instead of re-emitting that function's whole
-- body into a migration. It is deliberately a hand-maintained list and not a
-- read of `cron.job`: comparing the schedule table against itself would
-- always agree, and the finding this check exists to make is precisely a
-- disagreement between what is scheduled and what this build believes.
create or replace function private.expected_cron_jobs()
returns text[]
language sql
immutable
set search_path = ''
as $$
  select array[
    'lookta-campaign-schedule',
    'lookta-saved-search-deliveries',
    'lookta-watchlist-deliveries',
    'lookta-fx-refresh',
    'lookta-provider-grant-alerts',
    'lookta-analytics-reports',
    'lookta-recompute-scores',
    'lookta-data-retention'
  ];
$$;


-- `system_health` changes by exactly one line — the initializer above — and
-- re-emitting its 700-line body here to say so would put a second copy of
-- every check in the tree, to rot against the first. So the one line is
-- rewritten in place, from the definition the database itself holds.
--
-- This is the only migration in the repository that patches a function
-- instead of replacing it, and it is safe to read only because it refuses
-- every way it could be wrong: it raises if the function is missing, raises
-- if the list it expects to find is not there, and returns unchanged if the
-- patch has already been applied. A `db reset` runs 20260811090000 first, so
-- the shape it looks for is always the one that migration created.
do $patch$
declare
  definition text;
begin
  select pg_get_functiondef(oid) into definition
  from pg_proc
  where proname = 'system_health'
    and pronamespace = 'public'::regnamespace;

  if definition is null then
    raise exception 'public.system_health() is missing.';
  end if;

  if position('private.expected_cron_jobs()' in definition) > 0 then
    return;
  end if;

  if position('expected_jobs text[] := array[' in definition) = 0 then
    raise exception
      'public.system_health() does not carry the expected schedule literal.';
  end if;

  definition := regexp_replace(
    definition,
    'expected_jobs text\[\] := array\[.*?\];',
    'expected_jobs text[] := private.expected_cron_jobs();',
    'ns'
  );

  execute definition;
end
$patch$;


-- 4. Grants.

-- Narrower than every other processor's grant, and deliberately so: this is
-- the only scheduled function whose whole purpose is to delete rows, and
-- `service_role` is a key no client holds. There is deliberately no
-- administrator trigger for it on /admin/jobs either.
revoke all on function public.process_data_retention()
from public, anon, authenticated;
grant execute on function public.process_data_retention() to service_role;

revoke all on function private.expected_cron_jobs()
from public, anon, authenticated;


-- 5. The schedule.

-- Daily at 04:25 UTC. `cron.schedule` upserts on the job name, so re-running
-- this migration replaces the entry rather than adding a second one. The
-- minute is one no other schedule uses: the hourly processors sit on :05,
-- :20, :35 and :50, and scoring runs at 03:10.
--
-- Daily rather than hourly because nothing here is urgent — a cache row that
-- outlives its grace period by twenty hours costs a few kilobytes — and
-- because `private.cron_period_minutes` can derive a period from this shape,
-- so `system_health`'s execution check can tell whether it is overdue.
select cron.schedule(
  'lookta-data-retention',
  '25 4 * * *',
  $cron$select public.run_scheduled_job('process_data_retention');$cron$
);
