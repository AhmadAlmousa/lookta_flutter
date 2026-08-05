-- The third dashboard job button: recompute `products.discovery_score`.
--
-- `discovery_score` has ordered search, category listings, collection
-- membership and the trending rail since the schema was written, and **nothing
-- has ever written it**. Confirmed live before this migration: all fourteen
-- product rows sit at `0.00`, no function body in `public` or `private`
-- assigns it, and no trigger touches it. Every discovery surface has therefore
-- been ordering by a constant and falling through to its tiebreakers
-- (`approved_at desc, id`). This function is the writer that column always
-- assumed.
--
-- WHAT THE SCORE IS MADE OF, AND WHY EACH PART IS ALLOWED IN
--
-- The rule this project settled on in wave 7 is that a null carries a reason
-- and never a zero. A ranking key cannot be null — the column is `not null` —
-- so the same rule is applied one level up: a component that cannot be
-- measured is **dropped from the formula**, and the remaining weights are
-- renormalized, rather than contributing a zero that would read as "measured,
-- and it was nothing". Five components, each verified populated on the live
-- database first:
--
--   * Curator rating, weight 0.35. `coalesce(admin_rating_override,
--     curator_rating)`, present on 12 of 13 approved products. This is the
--     only editorial judgement in the catalogue, so it carries the most.
--   * Outbound intent over 7 days, weight 0.25, through
--     `private.outbound_interest_7d`. Reusing that helper rather than
--     recounting `product_events` here keeps one definition of "outbound
--     interest" shared with the trending rail, which calls it per candidate
--     row the same way.
--   * Product views over 7 days, weight 0.10, from `product_events`. A view is
--     weaker evidence than a tap through to the seller, and is weighted so.
--   * Source order volume, weight 0.20, log-scaled. `orders_30d` is populated
--     on 12 of 13 approved products and spans 0 to 677, so it is scaled by
--     `ln(1 + n)` — untransformed it would let one listing dominate the whole
--     catalogue. It is admissible despite being a *source* number because it
--     is a frozen column this platform vouches for: `ali-sync` only reports
--     drift against it, and an administrator accepts the new value by hand.
--   * Approval recency, weight 0.10, decayed linearly over 30 days.
--
-- WHAT IS DELIBERATELY LEFT OUT, AND WHY
--
--   * Saves. `saved_products` holds **0 rows**. A saves component would score
--     every product identically and call that a measurement.
--   * Dwell and page journeys. `page_events` holds **0 rows**.
--   * Affiliate conversion. `affiliate_orders` holds 0 rows and the AliExpress
--     order permission has not been granted, so revenue per product is not
--     measurable at all yet.
--   * Source positive feedback. `positive_feedback_percent` is present on only
--     4 of 13 approved products — under a third of the catalogue — so it would
--     change the composition of the score for a minority of rows without
--     telling a reader which rows those were.
--   * Anything from `ali_product_observations` (0 rows) or `affiliate_clicks`,
--     which records the same tap `product_events.outbound_buy_tap` already
--     records; counting both would count one shopper's action twice.
--
-- A component is dropped for *everybody* when nobody in the catalogue has it:
-- normalizing against a zero maximum has no meaning. Which components survived
-- and which were dropped is reported in `job_runs.cursor_state`, so the run is
-- readable afterwards rather than being a number nobody can account for.
--
-- WHY THE DENOMINATOR IS CATALOGUE-WIDE AND NOT PER ROW
--
-- The first live run of this function ranked, at 95.37, the one product with
-- **no curator rating and no source order count at all** — above a 4.3-rated
-- listing at 77.65 and the catalogue's 677-order leader at 53.33. The cause
-- was renormalizing per row: dropping a component the *row* lacked took that
-- component's weight out of that row's denominator, so a product was scored
-- over whatever evidence happened to exist for it, and the less evidence it
-- had the smaller the denominator and the higher it ranked. **Absence became
-- an advantage.**
--
-- So the two cases are kept apart. A component nobody can measure is dropped
-- from the denominator for **every** row, which is fair because it changes
-- nothing about their relative order. A component this row alone is missing
-- stays in the denominator and contributes nothing, which is what "no evidence
-- of quality here" should mean for a ranking key. Every row is therefore
-- scored against the same denominator, and the score is comparable across the
-- catalogue — which is the only thing a ranking key is for.
--
-- CONCURRENCY AND RE-RUNNING
--
-- No advisory lock. The computation is deterministic, and under READ COMMITTED
-- the `is distinct from` predicate is re-evaluated after each row lock is
-- acquired, so a second concurrent run finds nothing left to change and
-- honestly reports zero changes. A lock would replace a truthful zero-change
-- run with a refusal.
--
-- One consequence worth naming rather than discovering: `products` carries
-- `products_set_updated_at`, so a product whose score actually moves gets a
-- fresh `updated_at` and rises in the administrator products list, which
-- orders by it. That is the same thing `ali-sync` already does when it writes
-- a drift flag, and it is true — the row did change. Only rows whose score
-- actually moved are written, so a second run bumps nothing.
--
-- No migration is needed for `job_runs` itself: `job_runs_admin_all` was
-- confirmed present on the live database, `for all to authenticated using
-- private.is_administrator()`, and `authenticated` already holds select,
-- insert, update and delete through the blanket table grant.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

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
  perform private.assert_administrator();

  -- Inserted before the work and outside the protected block, so a run that
  -- fails still leaves the record of having been attempted: the exception
  -- block below is a subtransaction, and rolling it back cannot undo a row
  -- written before it opened.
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

    -- Every appended name is cast explicitly. `text[] || 'literal'` resolves
    -- to `anyarray || anyarray`, not `anyarray || anyelement`, so an uncast
    -- literal is parsed as an array literal and raises `malformed array
    -- literal` — at run time, which a `create or replace` only parses past.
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
        'No approved product records when it was approved.'
      );
    end if;

    if coalesce(max_outbound, 0) > 0 then
      used := used || 'outbound_interest_7d'::text;
    else
      dropped := dropped || jsonb_build_object(
        'outbound_interest_7d',
        'No product recorded an outbound tap in the last 7 days, so there '
        'is no maximum to rank against.'
      );
    end if;

    if coalesce(max_views, 0) > 0 then
      used := used || 'views_7d'::text;
    else
      dropped := dropped || jsonb_build_object(
        'views_7d',
        'No product was viewed in the last 7 days, so there is no maximum '
        'to rank against.'
      );
    end if;

    if coalesce(max_orders, 0) > 0 then
      used := used || 'source_orders_30d'::text;
    else
      dropped := dropped || jsonb_build_object(
        'source_orders_30d',
        'No approved product carries a source order count, so there is no '
        'maximum to rank against.'
      );
    end if;

    -- One denominator for every row. It counts the components the *catalogue*
    -- can measure, never the ones this row happens to have, so a product with
    -- a gap is scored against the same scale as a product without one.
    weight_total :=
      case when coalesce(has_rating, false) then 0.35 else 0 end
      + case when coalesce(max_outbound, 0) > 0 then 0.25 else 0 end
      + case when coalesce(max_views, 0) > 0 then 0.10 else 0 end
      + case when coalesce(max_orders, 0) > 0 then 0.20 else 0 end
      + case when coalesce(has_recency, false) then 0.10 else 0 end;

    with signal as (
      select
        product.id,
        coalesce(product.admin_rating_override, product.curator_rating)
          as rating,
        product.orders_30d as source_orders,
        product.approved_at,
        private.outbound_interest_7d(product.id) as outbound,
        (
          select count(*)
          from public.product_events event
          where event.product_id = product.id
            and event.event_type = 'view'
            and event.occurred_at >= now() - interval '7 days'
        ) as view_count
      from public.products product
      where product.status = 'approved'
    ),
    weighted as (
      select
        signal.id,
        (
          case
            when signal.rating is not null then 0.35 * (signal.rating / 5.0)
            else 0
          end
          + case
              when coalesce(max_outbound, 0) > 0
                then 0.25 * (signal.outbound::numeric / max_outbound)
              else 0
            end
          + case
              when coalesce(max_views, 0) > 0
                then 0.10 * (signal.view_count::numeric / max_views)
              else 0
            end
          + case
              when signal.source_orders is not null
                and coalesce(max_orders, 0) > 0
                then 0.20 * (
                  ln((1 + signal.source_orders)::numeric)
                  / ln((1 + max_orders)::numeric)
                )
              else 0
            end
          + case
              when signal.approved_at is not null
                then 0.10 * greatest(
                  0,
                  1 - extract(
                    epoch from (now() - signal.approved_at)
                  ) / 2592000
                )
              else 0
            end
        ) as weighted_total
      from signal
    ),
    scored as (
      select
        weighted.id,
        case
          when weight_total > 0
            then least(
              100,
              round(100 * weighted.weighted_total / weight_total, 2)
            )
          else null
        end as score
      from weighted
    ),
    written as (
      update public.products target
      set discovery_score = scored.score
      from scored
      where target.id = scored.id
        and scored.score is not null
        and target.discovery_score is distinct from scored.score
      returning target.id
    )
    select
      (select count(*) from written),
      (select count(*) from scored where scored.score is null)
    into changed, unmeasurable;

    -- Everything examined and not written: rows already carrying the computed
    -- value, and rows with nothing measurable about them at all.
    skipped := scanned - changed;
  exception
    when others then
      get stacked diagnostics failure_message = message_text;
      run_status := 'failed';
      -- The same `[{ message }]` shape `ali-orders` writes on its own failure
      -- path, so one reader renders every job's samples.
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
    -- Not a cursor: this job finishes in one pass. It is what a reader needs
    -- to account for the numbers — which signals were in the formula, which
    -- were dropped and why, and how many products had no measurable signal.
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

comment on function public.recompute_scores() is
  'Recomputes products.discovery_score for every approved product from the '
  'signals this database actually holds, appends its own job_runs row, and '
  'answers with the same job contract ali-sync and ali-orders answer with. '
  'A component that cannot be measured is dropped from the formula and named '
  'in cursor_state rather than contributing a zero.';

revoke all on function public.recompute_scores()
from public, anon, authenticated;
grant execute on function public.recompute_scores() to authenticated;
