-- Let a product recover the options it was imported without.
--
-- `create_product_draft` is the only thing that has ever written
-- `product_variants`, and it runs once. A product imported while the
-- Dropshipping grant was lapsed therefore has **no options at all**, forever:
-- `dsCatalog` swallows every failure into the empty catalogue so an outage
-- cannot fail an import, which is right, but nothing ever went back for what
-- was missed. `update_product_draft` deliberately refuses to carry a label, a
-- price or an image — that would be a way to rewrite source evidence from a
-- client — so there was no path at all, and the missing options included the
-- per-option photographs the catalogue shows.
--
-- This is that path, and it keeps the same rule: the caller supplies nothing
-- it made up. `ali-refresh-variants` reads the provider, normalises the reply
-- through the same `normalizeDsCatalog` the import uses, and calls this with
-- its service-role client. Execute is granted to `service_role` alone, so the
-- only way to reach it is through that function, which authenticates the
-- operator first.
--
-- The actor is passed explicitly for exactly that reason: under the service
-- role `auth.uid()` is null, so the authority check cannot read the session
-- and is made against [p_actor_id] instead — the same shape
-- `resolve_media_health` uses.
--
-- Options are reconciled, not replaced. A delete-and-reinsert would issue new
-- identifiers for options that never changed, and `products.price_variant_id`
-- points at one of them: the curator's chosen headline price would silently
-- revert to the range on every refresh. Rows are matched on
-- `source_variant_id`, which is the provider's own key.
create or replace function public.replace_product_variants(
  p_product_id uuid,
  p_variants jsonb,
  p_actor_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  target public.products;
  actor_role public.app_role;
  actor_active boolean;
  added integer := 0;
  updated integer := 0;
  removed integer := 0;
begin
  select role, is_active
  into actor_role, actor_active
  from public.profiles
  where id = p_actor_id;

  if not coalesce(actor_active, false)
      or actor_role not in ('curator', 'administrator') then
    raise exception using
      errcode = '42501',
      message = 'An active curator or administrator is required.';
  end if;

  select * into target from public.products where id = p_product_id;
  if not found then
    raise exception using
      errcode = 'P0002',
      message = 'The product does not exist.';
  end if;

  -- The same authority `private.can_edit_product` grants, spelled out for an
  -- explicit actor. An administrator may refresh at any status, which is what
  -- matters here: the products missing their options are already approved, and
  -- a curator may never touch those.
  if actor_role = 'curator'
      and not (
        target.owner_id = p_actor_id
        and target.status in ('draft', 'rejected')
      ) then
    raise exception using
      errcode = '42501',
      message = 'This product cannot be edited by this user.';
  end if;

  if jsonb_typeof(p_variants) <> 'array'
      or jsonb_array_length(p_variants) > 100 then
    raise exception using
      errcode = '22023',
      message = 'Variants must be an array containing at most 100 items.';
  end if;

  -- Nothing at all is a refusal, not an instruction to delete. A provider
  -- answering with an empty catalogue is the outage this function exists to
  -- recover from, and acting on it would turn a bad minute into data loss.
  if jsonb_array_length(p_variants) = 0 then
    raise exception using
      errcode = '22023',
      message = 'The provider returned no options; nothing was changed.';
  end if;

  -- `translated_labels` is never touched by any branch below. It holds the
  -- curator's Arabic for an option and the provider has no opinion about it,
  -- so a refresh that reset it would discard editorial work every time a
  -- seller restocked.
  with incoming as (
    select
      item.source_variant_id,
      item.default_label,
      item.image_url,
      item.price_amount,
      item.price_currency,
      coalesce(item.source_metadata, '{}'::jsonb) as source_metadata,
      item.sort_order,
      item.is_available
    from jsonb_to_recordset(p_variants) as item(
      source_variant_id text,
      default_label text,
      image_url text,
      price_amount numeric,
      price_currency text,
      source_metadata jsonb,
      sort_order integer,
      is_available boolean
    )
    where item.source_variant_id is not null
  ),
  changed as (
    update public.product_variants existing
    set default_label = incoming.default_label,
        image_url = incoming.image_url,
        price_amount = incoming.price_amount,
        price_currency = incoming.price_currency,
        source_metadata = incoming.source_metadata,
        sort_order = incoming.sort_order,
        is_available = incoming.is_available
    from incoming
    where existing.product_id = p_product_id
      and existing.source_variant_id = incoming.source_variant_id
    returning 1
  )
  select count(*) into updated from changed;

  with incoming as (
    select
      item.source_variant_id,
      item.default_label,
      item.image_url,
      item.price_amount,
      item.price_currency,
      coalesce(item.source_metadata, '{}'::jsonb) as source_metadata,
      item.sort_order,
      item.is_available
    from jsonb_to_recordset(p_variants) as item(
      source_variant_id text,
      default_label text,
      image_url text,
      price_amount numeric,
      price_currency text,
      source_metadata jsonb,
      sort_order integer,
      is_available boolean
    )
    where item.source_variant_id is not null
  ),
  inserted as (
    insert into public.product_variants (
      product_id,
      source_variant_id,
      default_label,
      translated_labels,
      image_url,
      price_amount,
      price_currency,
      source_metadata,
      sort_order,
      is_available
    )
    select
      p_product_id,
      incoming.source_variant_id,
      incoming.default_label,
      '{}'::jsonb,
      incoming.image_url,
      incoming.price_amount,
      incoming.price_currency,
      incoming.source_metadata,
      incoming.sort_order,
      incoming.is_available
    from incoming
    where not exists (
      select 1
      from public.product_variants existing
      where existing.product_id = p_product_id
        and existing.source_variant_id = incoming.source_variant_id
    )
    returning 1
  )
  select count(*) into added from inserted;

  -- An option the seller has withdrawn. `products.price_variant_id` is
  -- `on delete set null`, so a headline pinned to a discontinued option falls
  -- back to the range rather than pointing at a row that is gone.
  with deleted as (
    delete from public.product_variants existing
    where existing.product_id = p_product_id
      and not exists (
        select 1
        from jsonb_to_recordset(p_variants) as item(source_variant_id text)
        where item.source_variant_id = existing.source_variant_id
      )
    returning 1
  )
  select count(*) into removed from deleted;

  return jsonb_build_object(
    'added', added,
    'updated', updated,
    'removed', removed,
    'with_image', (
      select count(*)
      from public.product_variants existing
      where existing.product_id = p_product_id
        and existing.image_url is not null
    )
  );
end;
$$;

revoke all on function public.replace_product_variants(uuid, jsonb, uuid)
  from public;
revoke all on function public.replace_product_variants(uuid, jsonb, uuid)
  from anon, authenticated;
grant execute on function public.replace_product_variants(uuid, jsonb, uuid)
  to service_role;
