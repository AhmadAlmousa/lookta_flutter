-- A2: `ali-sync` needs somewhere to record *what* drifted, not only *that* it
-- drifted. `snapshot_has_drift` already exists and is already read by the
-- curator drift banner (C4) and by `admin_catalog_overview` — reused as-is,
-- not duplicated under the behaviour doc's `ali_changed` name.
--
-- `ali_change_diff` is the one column this backlog item actually needs.
-- `ali_product_snapshots` and `ali_product_observations` were both checked
-- against A4's stated multi-day history need before writing this migration:
-- `ali_product_observations` already has a `bigint generated always as
-- identity` primary key plus `observed_at timestamptz` and an `availability`
-- column, so it already accumulates one row per sync rather than overwriting
-- a single current row. `ali_product_snapshots` is a different table on
-- purpose — the frozen accept-time baseline `ali-live` compares against and
-- A5's "accept" action overwrites — and stays untouched. No table needs a key
-- change for A2/D5 to ship.

alter table public.products
  add column ali_change_diff jsonb;

comment on column public.products.ali_change_diff is
  'Set by ali-sync: { field: { from, to }, syncedAt } for drifted columns. '
  'The frozen columns themselves are never rewritten from here.';
