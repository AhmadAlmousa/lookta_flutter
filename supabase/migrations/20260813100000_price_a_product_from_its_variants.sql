-- Price a product from the options it actually sells.
--
-- Reported as "the product editor does not fetch the price", and the database
-- agrees: both multi-variant products in the catalogue carry `price_amount`
-- null while their variants carry real money — one spanning 194.31 to 309.17,
-- the other flat at 75.94. The affiliate reply had no price for either, and
-- the Dropshipping fallback in `ali-ingest` only ever reached
-- `variants[0].price_amount`, which is the first option's price and not the
-- product's.
--
-- A product with options does not have *a* price, so the headline is derived
-- rather than typed. `variant_price_low` and `variant_price_high` record the
-- spread; `price_display` decides which single number `price_amount` — the
-- column every card, filter, sort and score already reads — is set to.
--
-- Named for their provenance, deliberately: `price_low` and `price_high` are
-- already sort-key names in `public_product_search`, and two different things
-- called the same thing in the same schema is how the next reader loses an
-- afternoon.

create type public.price_display_mode as enum ('range', 'average', 'variant');

alter table public.products
  add column if not exists price_display public.price_display_mode
    not null default 'range',
  add column if not exists price_variant_id uuid,
  add column if not exists variant_price_low numeric(14, 2)
    check (variant_price_low is null or variant_price_low >= 0),
  add column if not exists variant_price_high numeric(14, 2)
    check (variant_price_high is null or variant_price_high >= 0);

-- Declared after the column so the reference can be `on delete set null`
-- without the table having to exist first in a fresh build.
alter table public.products
  add constraint products_price_variant_id_fkey
  foreign key (price_variant_id)
  references public.product_variants (id) on delete set null;

comment on column public.products.price_display is
  'Which single number price_amount carries for a product with options: the '
  'lowest (range), the mean, or one pinned variant.';
comment on column public.products.price_variant_id is
  'The option price_amount follows when price_display is ''variant''. Detached '
  'rather than blocking if that option stops being sold.';

-- Recomputes one product's spread and headline price from its options.
--
-- A product with no priced option is left entirely alone: the provider's own
-- price, or the curator's, is the only thing known about it and must not be
-- overwritten with a null derived from an empty set. This is why the whole
-- function is a no-op rather than a clamp for every single-price product in
-- the catalogue.
--
-- `variant` falling back to the low when the pinned option has gone is
-- deliberate: the reference is `on delete set null`, so the alternative is a
-- product that silently loses its price the day a seller retires one colour.
create or replace function private.refresh_product_price(p_product_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  low numeric(14, 2);
  high numeric(14, 2);
  mean numeric(14, 2);
  option_currency text;
  pinned numeric(14, 2);
  mode public.price_display_mode;
  pinned_id uuid;
begin
  select
    min(variant.price_amount),
    max(variant.price_amount),
    round(avg(variant.price_amount), 2),
    min(variant.price_currency)
  into low, high, mean, option_currency
  from public.product_variants variant
  where variant.product_id = p_product_id
    and variant.price_amount is not null;

  if low is null then
    return;
  end if;

  select product.price_display, product.price_variant_id
  into mode, pinned_id
  from public.products product
  where product.id = p_product_id;

  if mode = 'variant' and pinned_id is not null then
    select variant.price_amount
    into pinned
    from public.product_variants variant
    where variant.id = pinned_id
      and variant.product_id = p_product_id;
  end if;

  update public.products
  set
    variant_price_low = low,
    variant_price_high = high,
    -- The low leads for a range because a shopper reads an unqualified figure
    -- as what they will pay, and the lowest is the only one of the three that
    -- is true of some option they can actually buy.
    price_amount = case mode
      when 'average' then mean
      when 'variant' then coalesce(pinned, low)
      else low
    end,
    price_currency = coalesce(option_currency, price_currency)
  where id = p_product_id;
end;
$$;

create or replace function private.refresh_price_from_variant()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.refresh_product_price(
    coalesce(new.product_id, old.product_id)
  );
  return null;
end;
$$;

drop trigger if exists product_variants_refresh_price on public.product_variants;
create trigger product_variants_refresh_price
after insert or update or delete on public.product_variants
for each row
execute function private.refresh_price_from_variant();

create or replace function private.refresh_price_from_choice()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.refresh_product_price(new.id);
  return null;
end;
$$;

-- Fires only on the two columns that decide the headline. The recompute writes
-- neither of them, so it cannot re-enter this trigger.
drop trigger if exists products_refresh_price on public.products;
create trigger products_refresh_price
after update of price_display, price_variant_id on public.products
for each row
when (
  old.price_display is distinct from new.price_display
  or old.price_variant_id is distinct from new.price_variant_id
)
execute function private.refresh_price_from_choice();

do $$
declare
  target uuid;
begin
  for target in
    select distinct product_id from public.product_variants
  loop
    perform private.refresh_product_price(target);
  end loop;
end;
$$;
