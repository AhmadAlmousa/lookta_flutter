-- Let a click outlive the product it was about.
--
-- `affiliate_clicks.product_id` referenced `products` with `on delete
-- restrict`, so a single outbound tap — including a curator's own, testing
-- their own draft — made the product permanently undeletable. The refusal was
-- deliberate: losing the click row would silently destroy outbound
-- attribution. But the choice was never between keeping the product and losing
-- the history; it was between keeping the product and keeping the *link*.
--
-- So the click now records what it was about rather than only pointing at it.
-- `source_ali_product_id` and `source_product_slug` are frozen at insert, the
-- reference becomes `on delete set null`, and a deleted product leaves its
-- click rows intact and still identifiable. Every analytics read joins
-- `products` inline, so a detached click drops out of per-product figures —
-- which is correct, the product is gone — while catalogue-wide click totals,
-- which never join, keep counting the tap that genuinely happened.
--
-- `collection_products` and `product_campaign_items` carried the same
-- `restrict` and have no such history to protect: they are membership rows,
-- and a product that no longer exists is not in a collection. They cascade.

alter table public.affiliate_clicks
  add column if not exists source_ali_product_id text,
  add column if not exists source_product_slug text;

comment on column public.affiliate_clicks.source_ali_product_id is
  'The provider product identifier this tap was for, frozen at click time so '
  'the row stays identifiable after the Lookta product is deleted.';
comment on column public.affiliate_clicks.source_product_slug is
  'The Lookta slug this tap was for, frozen at click time.';

update public.affiliate_clicks click
set
  source_ali_product_id = product.ali_product_id,
  source_product_slug = product.slug
from public.products product
where product.id = click.product_id
  and click.source_ali_product_id is null;

-- The snapshot is taken by the database rather than by `affiliate-link`, so it
-- cannot be forgotten by a second writer and cannot disagree with the row it
-- describes. A caller that supplied its own values is left alone.
create or replace function private.freeze_click_source()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.product_id is not null and new.source_ali_product_id is null then
    select product.ali_product_id, product.slug
    into new.source_ali_product_id, new.source_product_slug
    from public.products product
    where product.id = new.product_id;
  end if;
  return new;
end;
$$;

drop trigger if exists affiliate_clicks_freeze_source on public.affiliate_clicks;
create trigger affiliate_clicks_freeze_source
before insert on public.affiliate_clicks
for each row
execute function private.freeze_click_source();

alter table public.affiliate_clicks
  alter column product_id drop not null;

alter table public.affiliate_clicks
  drop constraint affiliate_clicks_product_id_fkey;

alter table public.affiliate_clicks
  add constraint affiliate_clicks_product_id_fkey
  foreign key (product_id) references public.products (id) on delete set null;

alter table public.collection_products
  drop constraint collection_products_product_id_fkey;

alter table public.collection_products
  add constraint collection_products_product_id_fkey
  foreign key (product_id) references public.products (id) on delete cascade;

alter table public.product_campaign_items
  drop constraint product_campaign_items_product_id_fkey;

alter table public.product_campaign_items
  add constraint product_campaign_items_product_id_fkey
  foreign key (product_id) references public.products (id) on delete cascade;

-- With the reference detached, the only history a delete could still destroy
-- is an order: `affiliate_orders.product_id` was already `on delete set null`,
-- so a product that earned a commission would have been unlinked in silence.
-- That is the refusal worth keeping, and it is now stated as a rule rather
-- than caught as a constraint violation. Everything else deletes.
create or replace function public.delete_product(p_product_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  before_product public.products;
  order_count integer;
begin
  perform private.assert_administrator();

  select *
  into before_product
  from public.products
  where id = p_product_id
  for update;

  if before_product.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'Product not found.';
  end if;

  select count(*)
  into order_count
  from public.affiliate_orders affiliate_order
  where affiliate_order.product_id = p_product_id
     or affiliate_order.attributed_click_id in (
       select click.id
       from public.affiliate_clicks click
       where click.product_id = p_product_id
     );

  if order_count > 0 then
    raise exception using
      errcode = '23503',
      message = 'This product has ' || order_count || ' attributed order(s). '
        || 'Unpublish it instead of deleting it.';
  end if;

  insert into public.audit_events (
    actor_id,
    action,
    entity_type,
    entity_id,
    before_value
  )
  values (
    (select auth.uid()),
    'product.delete',
    'product',
    p_product_id::text,
    to_jsonb(before_product)
  );

  delete from public.products where id = p_product_id;
end;
$$;
