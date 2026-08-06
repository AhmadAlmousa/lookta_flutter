-- Two halves of the same gap, both named by phase 9 and phase 10.
--
-- First: the six SQL cron processors returned a count to `pg_cron` and wrote
-- nothing. `pg_cron` records only that the statement did not raise, so a
-- processor that ran and delivered nothing was indistinguishable from one that
-- ran and delivered everything, and `/admin/jobs` had to say in words that a
-- cron failure was invisible to it. `public.run_scheduled_job` is what the
-- schedules call now: it opens the `job_runs` row before the work, so a run
-- that fails still leaves the evidence of having been attempted, exactly as
-- `recompute_scores` already did.
--
-- Second: nothing checked the checks. The FX expiry defect — every price null
-- for days because 56 rows had quietly passed `expires_at` — was found by hand,
-- and the note in the plan that "no check would catch the same class of expiry
-- in `product_live_cache` or a stalled processor" is still true. Writing
-- `public.system_health` against the live database found two more of the same
-- shape on its first run, both fixed or reported below.

-- 1. Drift found by the `function_execute_grants` check below, on the first
-- run, before it had a screen.
--
-- `create or replace function` preserves an existing ACL, but a *new*
-- `create function` gets the PostgreSQL default of `execute` to `PUBLIC`.
-- These three were created without the `revoke` every sibling carries, so all
-- three sat on the default while the audit recorded that none did. All three
-- are meant to be reachable by `anon`, and are separately granted to it, so
-- this is not an escalation — it is the hygiene rule the project audits for,
-- broken in the one place the audit did not look again.
revoke all on function public.log_page_event_context(uuid, text, uuid, uuid)
from public;
grant execute on function
  public.log_page_event_context(uuid, text, uuid, uuid)
to anon, authenticated, service_role;

revoke all on function public.product_detail_locale(text, text, text)
from public;
grant execute on function public.product_detail_locale(text, text, text)
to anon, authenticated, service_role;

revoke all on function
  public.related_products_locale(uuid, text, text, integer)
from public;
grant execute on function
  public.related_products_locale(uuid, text, text, integer)
to anon, authenticated, service_role;

-- 2. One run record per scheduled processor.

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
    'process_analytics_reports'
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
  end;

  update public.job_runs
  set
    status = run_status,
    finished_at = now(),
    changed_count = changed,
    failed_count = failed,
    error_samples = samples,
    -- Every one of these six answers with a single number: how many rows it
    -- acted on. It does not report a population, so `scanned_count` and
    -- `skipped_count` stay at their zero default and this says so, rather
    -- than letting a reader take "scanned 0" for a measurement.
    cursor_state = jsonb_build_object(
      'reports', 'changed_only',
      'note',
      'This processor returns only a changed count. scanned_count and '
      'skipped_count are not measured and are not zero measurements.'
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
  'Runs one of the six SQL cron processors and records it in job_runs. The '
  'run row is opened before the work so a failed run still leaves evidence, '
  'and the processor is dispatched from a closed allow-list by name rather '
  'than by dynamic SQL. Answers with the same job contract ali-sync, '
  'ali-orders and recompute_scores answer with.';

revoke all on function public.run_scheduled_job(text)
from public, anon, authenticated;
grant execute on function public.run_scheduled_job(text) to service_role;

-- 3. Repoint every schedule at the dispatcher. `cron.schedule` upserts on the
-- job name, so these replace the existing six rather than adding to them.

select cron.schedule(
  'lookta-campaign-schedule',
  '*/5 * * * *',
  $cron$select public.run_scheduled_job('process_product_campaign_schedule');$cron$
);

select cron.schedule(
  'lookta-saved-search-deliveries',
  '*/15 * * * *',
  $cron$select public.run_scheduled_job('process_saved_search_deliveries');$cron$
);

select cron.schedule(
  'lookta-watchlist-deliveries',
  '5 * * * *',
  $cron$select public.run_scheduled_job('process_product_watchlists');$cron$
);

select cron.schedule(
  'lookta-fx-refresh',
  '20 * * * *',
  $cron$select public.run_scheduled_job('process_fx_refresh');$cron$
);

select cron.schedule(
  'lookta-provider-grant-alerts',
  '35 * * * *',
  $cron$select public.run_scheduled_job('process_provider_grant_alerts');$cron$
);

select cron.schedule(
  'lookta-analytics-reports',
  '50 * * * *',
  $cron$select public.run_scheduled_job('process_analytics_reports');$cron$
);

-- 4. Scoring gets its schedule. It reads nothing outside Postgres, so it
-- belongs in SQL by decision 17's lesson, and it already keeps its own run
-- record — which is why it does not go through the dispatcher.
--
-- The guard had to change to be reachable from `pg_cron` at all, and the
-- obvious change would have been a hole. Copying the sibling processors'
-- `current_user not in ('postgres', 'service_role')` would have skipped the
-- assertion for *every* caller, because `current_user` inside a
-- `security definer` function is always the owner — and this function, unlike
-- the six, is granted to `authenticated`. So the exemption is narrow, and it
-- is deliberately two conditions rather than one, because each alone rests on
-- an assumption this repository cannot test from a `postgres` connection:
--
--   * `session_user` survives the `set role` PostgREST performs, so it is
--     `postgres` under cron and `authenticator` under any API call. That is
--     true, and it is not something a test running as `postgres` can prove.
--   * `request.jwt.claims` is set for a PostgREST request and unset under
--     cron. Also true, and also unprovable from here — in the other
--     direction, since an unauthenticated request might not set it at all.
--
-- Requiring both to look like cron means either assumption can be wrong on
-- its own without opening the function, and a session that sets the claims —
-- which is exactly how this project's negative tests are written — asserts
-- like any other caller instead of silently taking the cron path.
--
-- The one thing this must never become is a single condition.
create or replace function public.recompute_scores()
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  run_id uuid;
  run_status public.queue_status := 'succeeded';
  scanned integer := 0;
  changed integer := 0;
  skipped integer := 0;
  failed integer := 0;
  unmeasurable integer := 0;
  max_outbound integer;
  max_views integer;
  max_orders integer;
  has_rating boolean;
  has_recency boolean;
  weight_total numeric;
  used text[];
  dropped jsonb := '{}'::jsonb;
  samples jsonb := '[]'::jsonb;
  failure_message text;
begin
  if session_user <> 'postgres'
    or current_setting('request.jwt.claims', true) is not null
  then
    perform private.assert_administrator();
  end if;

  insert into public.job_runs (job_name, status, started_at)
  values ('recompute_scores', 'running', now())
  returning id into run_id;

  begin
    select count(*)
    into scanned
    from public.products product
    where product.status = 'approved';

    select
      max(private.outbound_interest_7d(product.id)),
      max((
        select count(*)
        from public.product_events event
        where event.product_id = product.id
          and event.event_type = 'view'
          and event.occurred_at >= now() - interval '7 days'
      )),
      max(product.orders_30d),
      bool_or(
        coalesce(product.admin_rating_override, product.curator_rating)
          is not null
      ),
      bool_or(product.approved_at is not null)
    into max_outbound, max_views, max_orders, has_rating, has_recency
    from public.products product
    where product.status = 'approved';

    used := array[]::text[];

    if coalesce(has_rating, false) then
      used := used || 'curator_rating'::text;
    else
      dropped := dropped || jsonb_build_object(
        'curator_rating',
        'No approved product carries a curator rating or an administrator '
        'override, so there is nothing to rank on.'
      );
    end if;

    if coalesce(has_recency, false) then
      used := used || 'approval_recency'::text;
    else
      dropped := dropped || jsonb_build_object(
        'approval_recency',
        'No approved product carries an approval timestamp.'
      );
    end if;

    if coalesce(max_outbound, 0) > 0 then
      used := used || 'outbound_interest'::text;
    else
      dropped := dropped || jsonb_build_object(
        'outbound_interest',
        'No approved product was tapped through to AliExpress in the window.'
      );
    end if;

    if coalesce(max_views, 0) > 0 then
      used := used || 'views'::text;
    else
      dropped := dropped || jsonb_build_object(
        'views',
        'No approved product was viewed in the window.'
      );
    end if;

    if coalesce(max_orders, 0) > 0 then
      used := used || 'orders_30d'::text;
    else
      dropped := dropped || jsonb_build_object(
        'orders_30d',
        'No approved product carries a 30-day order reading.'
      );
    end if;

    weight_total := array_length(used, 1);

    with scored as (
      select
        product.id,
        case
          when weight_total is null then null
          else round((
            (
              case when 'curator_rating' = any(used) then
                coalesce(
                  coalesce(
                    product.admin_rating_override, product.curator_rating
                  ) / 5.0,
                  0
                )
              else 0 end
              + case when 'approval_recency' = any(used) then
                  greatest(
                    0,
                    1 - (
                      extract(
                        epoch from now() - coalesce(product.approved_at, now())
                      ) / (86400 * 90)
                    )
                  )
                else 0 end
              + case when 'outbound_interest' = any(used) then
                  private.outbound_interest_7d(product.id)::numeric
                    / nullif(max_outbound, 0)
                else 0 end
              + case when 'views' = any(used) then
                  (
                    select count(*)
                    from public.product_events event
                    where event.product_id = product.id
                      and event.event_type = 'view'
                      and event.occurred_at >= now() - interval '7 days'
                  )::numeric / nullif(max_views, 0)
                else 0 end
              + case when 'orders_30d' = any(used) then
                  coalesce(product.orders_30d, 0)::numeric
                    / nullif(max_orders, 0)
                else 0 end
            ) / weight_total
          )::numeric, 4)
        end as score
      from public.products product
      where product.status = 'approved'
    ),
    written as (
      update public.products product
      set discovery_score = scored.score
      from scored
      where product.id = scored.id
        and product.discovery_score is distinct from scored.score
        and scored.score is not null
      returning product.id
    )
    select
      (select count(*) from written),
      (select count(*) from scored where scored.score is null)
    into changed, unmeasurable;

    skipped := scanned - changed;
  exception
    when others then
      get stacked diagnostics failure_message = message_text;
      run_status := 'failed';
      samples := jsonb_build_array(
        jsonb_build_object('message', failure_message)
      );
      failed := scanned;
      changed := 0;
      skipped := 0;
      unmeasurable := 0;
  end;

  update public.job_runs
  set
    status = run_status,
    finished_at = now(),
    scanned_count = scanned,
    changed_count = changed,
    skipped_count = skipped,
    failed_count = failed,
    error_samples = samples,
    cursor_state = jsonb_build_object(
      'components_used', to_jsonb(coalesce(used, array[]::text[])),
      'components_dropped', dropped,
      'unmeasurable_product_count', unmeasurable,
      'window_days', 7
    )
  where id = run_id;

  return jsonb_build_object(
    'job_run_id', run_id,
    'status', run_status::text,
    'scanned_count', scanned,
    'changed_count', changed,
    'skipped_count', skipped,
    'failed_count', failed
  );
end;
$$;

select cron.schedule(
  'lookta-recompute-scores',
  '10 3 * * *',
  $cron$select public.recompute_scores();$cron$
);

-- 5. The checks.

create or replace function private.health_check(
  p_key text,
  p_group text,
  p_status text,
  p_summary text,
  p_observed integer,
  p_failing integer,
  p_items jsonb
)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'key', p_key,
    'group', p_group,
    'status', p_status,
    'summary', p_summary,
    'detail', case
      when p_observed is null and p_failing is null then null
      else jsonb_build_object(
        'observed', p_observed,
        'failing', coalesce(p_failing, 0),
        'truncated', coalesce(jsonb_array_length(p_items), 0) > 10,
        'items', coalesce(
          (
            select jsonb_agg(item)
            from (
              select item
              from jsonb_array_elements(coalesce(p_items, '[]'::jsonb)) as item
              limit 10
            ) capped
          ),
          '[]'::jsonb
        )
      )
    end
  );
$$;

comment on function private.health_check(
  text, text, text, text, integer, integer, jsonb
) is
  'Assembles one system_health check, capping its item list at ten and '
  'setting truncated when there were more.';

-- How often a schedule is expected to fire, for the two cron shapes this
-- project uses. Anything else answers null, and the check that reads it
-- reports the job unmeasurable rather than inventing a window.
create or replace function private.cron_period_minutes(p_schedule text)
returns integer
language sql
immutable
set search_path = ''
as $$
  select case
    when p_schedule ~ '^\*/[0-9]+ \* \* \* \*$'
      then (regexp_replace(p_schedule, '^\*/([0-9]+).*$', '\1'))::integer
    when p_schedule ~ '^[0-9]+ \* \* \* \*$' then 60
    when p_schedule ~ '^[0-9]+ [0-9]+ \* \* \*$' then 1440
    else null
  end;
$$;

create or replace function public.system_health()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  checks jsonb := '[]'::jsonb;
  observed integer;
  failing integer;
  -- Findings that are genuinely wrong, as opposed to not yet knowable. Only
  -- `cron_execution` needs to tell the two apart within one check.
  hard integer;
  items jsonb;
  expected_jobs text[] := array[
    'lookta-campaign-schedule',
    'lookta-saved-search-deliveries',
    'lookta-watchlist-deliveries',
    'lookta-fx-refresh',
    'lookta-provider-grant-alerts',
    'lookta-analytics-reports',
    'lookta-recompute-scores'
  ];
  worst text := 'ok';
begin
  perform private.assert_administrator();

  -- Row-level security -----------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (
      where not c.relrowsecurity
        or not exists (select 1 from pg_policy p where p.polrelid = c.oid)
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', c.relname,
          'note', case
            when not c.relrowsecurity then 'Row-level security is disabled.'
            else 'Row-level security is enabled with no policy, so the table '
                 'is closed to every role but denies nothing explicitly.'
          end
        )
        order by c.relname
      ) filter (
        where not c.relrowsecurity
          or not exists (select 1 from pg_policy p where p.polrelid = c.oid)
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind = 'r';

  checks := checks || private.health_check(
    'row_level_security',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s public tables have no enforceable row-level security.',
        failing, observed
      )
      else format(
        'All %s public tables enforce row-level security with at least one '
        'policy.', observed
      )
    end,
    observed, failing, items
  );

  -- Write policies without a WITH CHECK ------------------------------------
  select
    count(*)::integer,
    count(*) filter (where p.polwithcheck is null)::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', format('%s.%s', p.polrelid::regclass::text, p.polname),
          'note', 'A write policy with no WITH CHECK cannot constrain the row '
                  'being written.'
        )
        order by p.polrelid::regclass::text, p.polname
      ) filter (where p.polwithcheck is null),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_policy p
  join pg_class c on c.oid = p.polrelid
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and p.polcmd in ('w', 'a');

  checks := checks || private.health_check(
    'policy_with_check',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s insert or update policies are missing WITH CHECK.',
        failing, observed
      )
      else format(
        'All %s insert and update policies constrain the written row.',
        observed
      )
    end,
    observed, failing, items
  );

  -- SECURITY DEFINER functions without a pinned search_path ----------------
  select
    count(*)::integer,
    count(*) filter (
      where not exists (
        select 1
        from unnest(coalesce(p.proconfig, array[]::text[])) cfg
        where cfg like 'search\_path=%'
      )
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', p.oid::regprocedure::text,
          'note', 'SECURITY DEFINER with an unpinned search_path resolves '
                  'names against the caller''s path.'
        )
        order by p.oid::regprocedure::text
      ) filter (
        where not exists (
          select 1
          from unnest(coalesce(p.proconfig, array[]::text[])) cfg
          where cfg like 'search\_path=%'
        )
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private') and p.prosecdef;

  checks := checks || private.health_check(
    'function_search_path',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s SECURITY DEFINER functions do not pin search_path.',
        failing, observed
      )
      else format(
        'All %s SECURITY DEFINER functions pin search_path.', observed
      )
    end,
    observed, failing, items
  );

  -- Functions left on the PUBLIC execute default ---------------------------
  select
    count(*)::integer,
    count(*) filter (
      where p.proacl is null
        or exists (
          select 1 from aclexplode(p.proacl) a
          where a.grantee = 0 and a.privilege_type = 'EXECUTE'
        )
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', p.oid::regprocedure::text,
          'note', case
            when p.proacl is null
              then 'No grants at all, which is the PUBLIC execute default.'
            else 'PUBLIC holds execute.'
          end
        )
        order by p.oid::regprocedure::text
      ) filter (
        where p.proacl is null
          or exists (
            select 1 from aclexplode(p.proacl) a
            where a.grantee = 0 and a.privilege_type = 'EXECUTE'
          )
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.prokind in ('f', 'p');

  checks := checks || private.health_check(
    'function_execute_grants',
    'authorization',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s public functions still carry the PUBLIC execute default.',
        failing, observed
      )
      else format(
        'All %s public functions have explicit, least-privilege execute '
        'grants.', observed
      )
    end,
    observed, failing, items
  );

  -- Migration order --------------------------------------------------------
  -- What this can honestly check is narrow, and saying so is the point. The
  -- database cannot know which migration files exist locally, so it cannot
  -- detect a missing one. It can detect the failure that actually breaks
  -- ordering: a version that is not a 14-digit timestamp sorts as text
  -- against ones that are, so the next migration may not sort after it.
  select
    count(*)::integer,
    count(*) filter (where m.version !~ '^[0-9]{14}$')::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', m.version,
          'note', 'Not a 14-digit timestamp, so it does not sort predictably '
                  'against the versions that are.'
        )
        order by m.version
      ) filter (where m.version !~ '^[0-9]{14}$'),
      '[]'::jsonb
    )
  into observed, failing, items
  from supabase_migrations.schema_migrations m;

  checks := checks || private.health_check(
    'migration_order',
    'schema',
    case
      when observed = 0 then 'unmeasurable'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No migration history is recorded, so nothing can be said about the '
        'schema''s provenance.'
      when failing > 0 then format(
        '%s of %s recorded migration versions are not sortable timestamps.',
        failing, observed
      )
      else format(
        '%s migrations are recorded, every version a sortable timestamp. '
        'This cannot tell you a migration is missing — only the repository '
        'knows which files should be here.', observed
      )
    end,
    observed, failing, items
  );

  -- Foreign keys with no supporting index ----------------------------------
  with fk as (
    select c.conrelid, c.conname, c.conkey, c.conrelid::regclass::text as tbl
    from pg_constraint c
    join pg_class rel on rel.oid = c.conrelid
    join pg_namespace n on n.oid = rel.relnamespace
    where c.contype = 'f' and n.nspname = 'public'
  ),
  unindexed as (
    select fk.tbl, fk.conname
    from fk
    where not exists (
      select 1 from pg_index i
      where i.indrelid = fk.conrelid
        and (i.indkey::smallint[])[0:array_length(fk.conkey, 1) - 1]
              = fk.conkey
    )
  )
  select
    (select count(*)::integer from fk),
    (select count(*)::integer from unindexed),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name', format('%s.%s', tbl, conname),
            'note', 'No index leads with this key, so a cascade or a join '
                    'over it scans the table.'
          )
          order by tbl, conname
        )
        from unindexed
      ),
      '[]'::jsonb
    )
  into observed, failing, items;

  checks := checks || private.health_check(
    'foreign_key_indexes',
    'schema',
    -- A warning, not a failure: this costs speed, never correctness.
    case when failing > 0 then 'warning' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of %s foreign keys have no index leading with their columns.',
        failing, observed
      )
      else format('All %s foreign keys are indexed.', observed)
    end,
    observed, failing, items
  );

  -- Every expected schedule exists and is active ---------------------------
  select
    array_length(expected_jobs, 1),
    count(*)::integer,
    coalesce(jsonb_agg(finding order by finding ->> 'name'), '[]'::jsonb)
  into observed, failing, items
  from (
    select jsonb_build_object(
      'name', missing.name,
      'note', 'Expected by this build and not scheduled at all.'
    ) as finding
    from unnest(expected_jobs) as missing(name)
    where not exists (select 1 from cron.job j where j.jobname = missing.name)
    union all
    select jsonb_build_object(
      'name', j.jobname,
      'note', case
        when not j.active then 'Scheduled but inactive, so it never fires.'
        else 'Scheduled here but not expected by this build.'
      end
    )
    from cron.job j
    where not j.active or not (j.jobname = any(expected_jobs))
  ) findings;

  checks := checks || private.health_check(
    'cron_schedules',
    'schedules',
    case when failing > 0 then 'failed' else 'ok' end,
    case
      when failing > 0 then format(
        '%s of the %s expected schedules are missing, inactive, or '
        'unrecognized.', failing, observed
      )
      else format('All %s expected schedules exist and are active.', observed)
    end,
    observed, failing, items
  );

  -- Every schedule fired recently enough for its own period ----------------
  with runs as (
    select
      j.jobname,
      private.cron_period_minutes(j.schedule) as period,
      max(d.start_time) as last_start,
      count(*) filter (
        where d.status <> 'succeeded'
          and d.start_time > now() - interval '24 hours'
      ) as recent_failures
    from cron.job j
    left join cron.job_run_details d on d.jobid = j.jobid
    where j.active
    group by j.jobname, j.schedule
  ),
  judged as (
    select
      jobname,
      case
        when period is null then 'unjudgeable'
        -- Not overdue. A schedule that has never fired is a schedule nothing
        -- is yet known about — which is what a job added in the last cycle
        -- looks like — and calling that a failure teaches an operator to
        -- ignore this row.
        when last_start is null then 'never'
        when recent_failures > 0 then 'failing'
        when last_start
          < now() - make_interval(mins => period * 2 + 5) then 'overdue'
        else 'ok'
      end as verdict,
      period,
      last_start,
      recent_failures
    from runs
  )
  select
    (select count(*)::integer from judged),
    (select count(*)::integer from judged where verdict <> 'ok'),
    (
      select count(*)::integer from judged
      where verdict in ('failing', 'overdue')
    ),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name', jobname,
            'note', case verdict
              when 'unjudgeable' then
                'This build cannot derive an expected period from its cron '
                'expression, so nothing is claimed about it.'
              when 'never' then
                'Has never fired, so there is nothing to compare against yet.'
              when 'failing' then format(
                '%s run(s) did not succeed in the last 24 hours.',
                recent_failures
              )
              else format(
                'Last fired %s; expected every %s minutes.',
                to_char(last_start at time zone 'UTC', 'YYYY-MM-DD HH24:MI'),
                period
              )
            end
          )
          order by jobname
        )
        from judged where verdict <> 'ok'
      ),
      '[]'::jsonb
    )
  into observed, failing, hard, items;

  checks := checks || private.health_check(
    'cron_execution',
    'schedules',
    case
      when observed = 0 then 'unmeasurable'
      when hard > 0 then 'failed'
      when failing > 0 then 'unmeasurable'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No active schedule exists, so there is no execution to judge.'
      when hard > 0 then format(
        '%s of %s active schedules are overdue or failing.', hard, observed
      )
      when failing > 0 then format(
        '%s of %s active schedules cannot be judged yet; the rest fired '
        'within their own period.', failing, observed
      )
      else format(
        'All %s active schedules fired within their own period and none '
        'failed in the last 24 hours.', observed
      )
    end,
    observed, failing, items
  );

  -- Durable job records ----------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (
      where r.status = 'failed' or r.failed_count > 0
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', r.job_name,
          'note', format(
            'Run %s: status %s, %s failed.',
            to_char(r.created_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI'),
            r.status, r.failed_count
          )
        )
        order by r.created_at desc
      ) filter (where r.status = 'failed' or r.failed_count > 0),
      '[]'::jsonb
    )
  into observed, failing, items
  from public.job_runs r
  where r.created_at > now() - interval '24 hours';

  checks := checks || private.health_check(
    'job_failures',
    'schedules',
    case
      when failing > 0 then 'failed'
      -- Not `ok`. A window with no run in it is an absence of measurement,
      -- and calling that healthy is the exact mistake the expired FX rates
      -- got away with for days.
      when observed = 0 then 'unmeasurable'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No job recorded a run in the last 24 hours, so there is nothing to '
        'judge. Check the schedules above rather than reading this as clean.'
      when failing > 0 then format(
        '%s of %s recorded runs failed or reported a failure.',
        failing, observed
      )
      else format(
        'All %s runs recorded in the last 24 hours succeeded.', observed
      )
    end,
    observed, failing, items
  );

  -- Currency freshness -----------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (where f.expires_at <= now())::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', format('%s to %s', f.base_currency, f.quote_currency),
          'note', format(
            'Expired %s.',
            to_char(f.expires_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI')
          )
        )
        order by f.base_currency, f.quote_currency
      ) filter (where f.expires_at <= now()),
      '[]'::jsonb
    )
  into observed, failing, items
  from public.fx_rates f;

  checks := checks || private.health_check(
    'fx_freshness',
    'data',
    case
      when observed = 0 then 'failed'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No currency pair is published at all, so every converted price is '
        'null.'
      when failing > 0 then format(
        '%s of %s currency pairs have expired, so their prices convert to '
        'null.', failing, observed
      )
      else format('All %s currency pairs are current.', observed)
    end,
    observed, failing, items
  );

  -- Market cache freshness -------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (where c.expires_at <= now())::integer
  into observed, failing
  from public.product_live_cache c;

  checks := checks || private.health_check(
    'market_cache_freshness',
    'data',
    case
      -- An empty cache is not a defect: it fills on demand and expires by
      -- design. It is an absence of measurement, and says so.
      when observed = 0 then 'unmeasurable'
      when failing = observed then 'warning'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No product has live market data cached, so nothing here can be '
        'called stale. This cache fills when a shopper opens a product.'
      when failing = observed then format(
        'All %s cached market observations have expired; the next product '
        'view in each market will refetch.', observed
      )
      else format(
        '%s of %s cached market observations are current.',
        observed - failing, observed
      )
    end,
    observed, failing, '[]'::jsonb
  );

  -- Provider grants --------------------------------------------------------
  select
    count(*)::integer,
    count(*) filter (
      where c.refresh_expires_at is null
        or c.refresh_expires_at <= now() + interval '24 hours'
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', c.provider_kind,
          'note', case
            when c.refresh_expires_at is null
              then 'Connected with no recorded refresh expiry.'
            when c.refresh_expires_at <= now() then format(
              'The refresh token expired %s; this grant needs reconnecting '
              'by hand.',
              to_char(
                c.refresh_expires_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI'
              )
            )
            else format(
              'The refresh token expires %s.',
              to_char(
                c.refresh_expires_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI'
              )
            )
          end
        )
        order by c.provider_kind
      ) filter (
        where c.refresh_expires_at is null
          or c.refresh_expires_at <= now() + interval '24 hours'
      ),
      '[]'::jsonb
    )
  into observed, failing, items
  from private.provider_configs c
  where c.credential_kind = 'oauth' and c.is_enabled;

  checks := checks || private.health_check(
    'provider_grant',
    'providers',
    case
      when observed = 0 then 'unmeasurable'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No OAuth grant is enabled, so no authorization can lapse. The '
        'features behind one are simply off.'
      when failing > 0 then format(
        '%s of %s enabled grants have expired or expire within a day.',
        failing, observed
      )
      else format('All %s enabled grants are current.', observed)
    end,
    observed, failing, items
  );

  -- Provider configuration -------------------------------------------------
  -- Reads whether a secret reference exists. It never reads the secret.
  select
    count(*)::integer,
    count(*) filter (
      where c.is_enabled and c.vault_secret_id is null
    )::integer,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'name', c.provider_kind,
          'note', 'Enabled with no credential in Vault, so every call to it '
                  'fails.'
        )
        order by c.provider_kind
      ) filter (where c.is_enabled and c.vault_secret_id is null),
      '[]'::jsonb
    )
  into observed, failing, items
  from private.provider_configs c;

  checks := checks || private.health_check(
    'provider_configuration',
    'providers',
    case
      when observed = 0 then 'unmeasurable'
      when failing > 0 then 'failed'
      else 'ok'
    end,
    case
      when observed = 0 then
        'No provider is configured, so nothing can be said about their '
        'credentials.'
      when failing > 0 then format(
        '%s of %s configured providers are enabled with no credential.',
        failing, observed
      )
      else format(
        'All %s configured providers hold a credential reference where they '
        'are enabled.', observed
      )
    end,
    observed, failing, items
  );

  -- `unmeasurable` outranks `warning`: not knowing is worse than a known
  -- soft finding.
  worst := case
    when exists (
      select 1 from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'failed'
    ) then 'failed'
    when exists (
      select 1 from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'unmeasurable'
    ) then 'unmeasurable'
    when exists (
      select 1 from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'warning'
    ) then 'warning'
    else 'ok'
  end;

  return jsonb_build_object(
    'generated_at', now(),
    'worst_status', worst,
    'ok_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'ok'
    ),
    'warning_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'warning'
    ),
    'failed_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'failed'
    ),
    'unmeasurable_count', (
      select count(*) from jsonb_array_elements(checks) c
      where c.value ->> 'status' = 'unmeasurable'
    ),
    'checks', checks
  );
end;
$$;

comment on function public.system_health() is
  'Runs the thirteen operational checks phase 9 requires against the live '
  'database: row-level security, write-policy WITH CHECK, SECURITY DEFINER '
  'search_path, PUBLIC execute grants, migration order, foreign-key indexes, '
  'cron schedules and their execution, recorded job failures, currency '
  'freshness, market-cache freshness, provider grants and provider '
  'configuration. A check that cannot run answers unmeasurable, never ok. It '
  'reports whether a credential reference exists and never reads one.';

revoke all on function public.system_health() from public, anon, authenticated;
grant execute on function public.system_health() to authenticated;
