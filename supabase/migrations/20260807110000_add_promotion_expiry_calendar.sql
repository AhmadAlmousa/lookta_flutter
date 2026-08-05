-- One expiry timeline over cached coupons and campaign windows (A9).
--
-- Two sources, one list: `affiliate_promotions` holds the provider's coupon
-- cache and `product_campaigns` holds this platform's own campaign windows.
-- Both carry an `ends_at`, and an operator wants to see whichever expires
-- next regardless of which table it came from.
--
-- Three decisions the behaviour note did not make, recorded here because the
-- schema forced each one:
--
--   * `affiliate_promotions` has no `title`. `benefit` is the only
--     human-readable description of the offer and is `not null`, so it is
--     what the entry's title carries. Inventing a title from the code would
--     read worse than the offer itself.
--   * `affiliate_promotions` has no currency either, and neither does
--     `product_campaigns`. A coupon therefore reports the currency the
--     product's own price is denominated in, and a campaign reports null: a
--     campaign spans the catalogue and names no single currency. Null is
--     returned rather than a guess, and the interface names the absence.
--   * `product_id` is nullable on `affiliate_promotions`, so the join to
--     `products` is a left join. An orphaned coupon stays visible to an
--     administrator with a null slug — dropping a real cached offer because
--     its product was deleted would hide it rather than explain it.
--
-- Nothing here publishes an amount. The calendar reports windows, codes, and
-- markets, so no `numeric` is cast and no money crosses this boundary at all.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

-- Coupons and campaigns about to expire, soonest first.
--
-- The authorisation is the whole reason this is `plpgsql` rather than a view.
-- `security definer` turns row-level security off for the body, so scoping a
-- caller cannot be left to the policies on either table: it has to be written
-- here. This function serves two roles from one definition, so it must not
-- assert an administrator unconditionally the way the console's other reads
-- do. The rule instead:
--
--   * An administrator sees every coupon and every campaign.
--   * A curator sees only campaigns they own (`product_campaigns.owner_id`)
--     and only coupons cached against products they own. A coupon whose
--     product row is gone has no owner, so the left join yields a null
--     `owner_id`, `owner_id = caller` is null rather than true, and the
--     curator does not see it. That is the intended reading of the null.
--
-- Modelled on `curator_performance`, which splits own-versus-administrator
-- the same way, except that this read has no "somebody else's figures" mode:
-- there is no target parameter to abuse, so scope follows the caller alone.
--
-- Sorted by `ends_at` with nulls last. An entry with no end date never
-- expires, so it cannot be placed on a timeline; it sorts to the bottom and
-- the interface labels it rather than inventing a countdown for it.
--
-- Bounded internally instead of by a parameter so the signature stays the
-- zero-argument one the calendar was specified with. The bound is reported
-- back as `truncated` rather than silently applied.
create or replace function public.promotion_expiry_calendar()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  is_admin boolean;
  entry_limit constant integer := 500;
  coupon_total bigint;
  campaign_total bigint;
  entries jsonb;
begin
  if caller is null then
    raise exception using
      errcode = '42501',
      message = 'A signed-in curator or administrator is required.';
  end if;

  is_admin := private.is_administrator();

  with coupon as (
    select
      promotion.id as id,
      'coupon' as kind,
      promotion.product_id as product_id,
      product.slug as slug,
      product.title_ar as product_title,
      promotion.benefit as title,
      promotion.code as code,
      promotion.starts_at as starts_at,
      promotion.ends_at as ends_at,
      promotion.country_code as country_code,
      product.price_currency as currency_code
    from public.affiliate_promotions promotion
    left join public.products product
      on product.id = promotion.product_id
    -- A withdrawn coupon is not an upcoming expiry, and showing one would
    -- invite an operator to act on an offer the provider already pulled.
    where promotion.is_active
      and (is_admin or product.owner_id = caller)
  ),
  campaign as (
    select
      campaign_row.id as id,
      'campaign' as kind,
      null::uuid as product_id,
      campaign_row.slug as slug,
      null::text as product_title,
      campaign_row.default_title as title,
      null::text as code,
      campaign_row.starts_at as starts_at,
      campaign_row.ends_at as ends_at,
      null::text as country_code,
      null::text as currency_code
    from public.product_campaigns campaign_row
    -- Every status except archived: a draft's window is still something its
    -- owner planned, and the calendar is about windows rather than about
    -- publication. An archived campaign is finished by definition.
    where campaign_row.archived_at is null
      and campaign_row.status <> 'archived'::public.campaign_status
      and (is_admin or campaign_row.owner_id = caller)
  ),
  merged as (
    select * from coupon
    union all
    select * from campaign
  ),
  ordered as (
    select *
    from merged
    order by merged.ends_at asc nulls last, merged.title asc
    limit entry_limit
  )
  select
    (select count(*) from coupon),
    (select count(*) from campaign),
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'id', ordered.id,
            'kind', ordered.kind,
            'product_id', ordered.product_id,
            'slug', ordered.slug,
            'product_title', ordered.product_title,
            'title', ordered.title,
            'code', ordered.code,
            'starts_at', ordered.starts_at,
            'ends_at', ordered.ends_at,
            'country_code', ordered.country_code,
            'currency_code', ordered.currency_code
          )
          order by ordered.ends_at asc nulls last, ordered.title asc
        )
        from ordered
      ),
      '[]'::jsonb
    )
  into coupon_total, campaign_total, entries;

  -- The two totals count what this caller may see before the bound is
  -- applied, which is what lets the interface distinguish "no coupon has
  -- ever been cached" from "coupons exist, none of them upcoming". Without
  -- them an empty list has no explanation, and an unexplained empty screen
  -- is the failure this surface exists to avoid.
  return jsonb_build_object(
    'generated_at', now(),
    'scope', case when is_admin then 'administrator' else 'own' end,
    'entry_limit', entry_limit,
    'truncated', (coupon_total + campaign_total) > entry_limit,
    'coupon_total', coupon_total,
    'campaign_total', campaign_total,
    'entries', entries
  );
end;
$$;

comment on function public.promotion_expiry_calendar() is
  'Coupon and campaign expiries, soonest first. An administrator sees every '
  'row; a curator sees only campaigns they own and coupons on products they '
  'own. Scope is decided here because security definer bypasses RLS.';

revoke all on function public.promotion_expiry_calendar()
from public, anon, authenticated;
grant execute on function public.promotion_expiry_calendar() to authenticated;
