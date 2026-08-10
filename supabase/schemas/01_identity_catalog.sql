create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  role public.app_role not null default 'shopper',
  is_active boolean not null default true,
  -- Public by default. `profiles_public_read` still requires a curator or
  -- administrator role, so this exposes nothing about a shopper.
  is_public boolean not null default true,
  bio text,
  avatar_url text,
  preferred_language text not null default 'ar'
    check (private.is_language(preferred_language)),
  preferred_currency text not null default 'SAR'
    check (private.is_currency(preferred_currency)),
  preferred_country text not null default 'SA'
    check (private.is_country(preferred_country)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is
  'Application identity and authorization profile linked to auth.users.';
comment on column public.profiles.role is
  'Server-authoritative role. Never populated from user-controlled metadata.';

create table public.categories (
  id uuid primary key default extensions.gen_random_uuid(),
  parent_id uuid references public.categories (id) on delete restrict,
  slug text not null unique check (private.slug_is_valid(slug)),
  default_name text not null check (length(default_name) between 1 and 120),
  emoji text,
  sort_order integer not null default 0,
  is_visible boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (parent_id is null or parent_id <> id)
);

create index categories_parent_id_idx on public.categories (parent_id);
create index categories_visible_order_idx
  on public.categories (sort_order, id)
  where is_visible;

create table public.category_translations (
  category_id uuid not null
    references public.categories (id) on delete cascade,
  language_code text not null check (private.is_language(language_code)),
  name text not null check (length(name) between 1 and 120),
  description text,
  primary key (category_id, language_code)
);

create table public.templates (
  id uuid primary key default extensions.gen_random_uuid(),
  category_id uuid not null
    references public.categories (id) on delete restrict,
  default_name text not null check (length(default_name) between 1 and 120),
  version integer not null default 1 check (version > 0),
  is_active boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (category_id, version)
);

create unique index templates_one_active_per_category_idx
  on public.templates (category_id)
  where is_active and archived_at is null;
create index templates_category_id_idx on public.templates (category_id);

create table public.template_translations (
  template_id uuid not null
    references public.templates (id) on delete cascade,
  language_code text not null check (private.is_language(language_code)),
  name text not null check (length(name) between 1 and 120),
  primary key (template_id, language_code)
);

create table public.template_fields (
  id uuid primary key default extensions.gen_random_uuid(),
  template_id uuid not null
    references public.templates (id) on delete cascade,
  field_key text not null check (field_key ~ '^[a-z][a-z0-9_]*$'),
  default_label text not null check (length(default_label) between 1 and 120),
  default_placeholder text,
  field_type public.template_field_type not null,
  canonical_options jsonb not null default '[]'::jsonb,
  unit text,
  is_required boolean not null default false,
  is_filterable boolean not null default false,
  is_critical boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (template_id, field_key),
  check (
    field_type not in ('single_select', 'multi_select')
    or jsonb_typeof(canonical_options) = 'array'
  )
);

create index template_fields_template_order_idx
  on public.template_fields (template_id, sort_order, id);

create table public.template_field_translations (
  field_id uuid not null
    references public.template_fields (id) on delete cascade,
  language_code text not null check (private.is_language(language_code)),
  label text not null check (length(label) between 1 and 120),
  placeholder text,
  option_labels jsonb not null default '{}'::jsonb,
  primary key (field_id, language_code),
  check (jsonb_typeof(option_labels) = 'object')
);

create table public.products (
  id uuid primary key default extensions.gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete restrict,
  category_id uuid not null
    references public.categories (id) on delete restrict,
  template_id uuid references public.templates (id) on delete restrict,
  slug text not null unique check (private.slug_is_valid(slug)),
  status public.product_status not null default 'draft',
  title_ar text not null check (length(title_ar) between 1 and 240),
  description_ar text not null default '',
  editorial_reason_ar text not null default '',
  pros jsonb not null default '[]'::jsonb,
  cons jsonb not null default '[]'::jsonb,
  use_cases jsonb not null default '[]'::jsonb,
  -- Derived, not typed, for any product that sells options: a product with
  -- variants does not have *a* price. `private.refresh_product_price` keeps
  -- these in step with `product_variants`, and `price_display` decides which
  -- single number `price_amount` carries — the column every card, filter,
  -- sort and score already reads. A product with no priced option is left
  -- alone, so a provider's or a curator's own price is never overwritten with
  -- a null derived from an empty set.
  price_display public.price_display_mode not null default 'range',
  price_variant_id uuid,
  variant_price_low numeric(14, 2)
    check (variant_price_low is null or variant_price_low >= 0),
  variant_price_high numeric(14, 2)
    check (variant_price_high is null or variant_price_high >= 0),
  price_amount numeric(14, 2) check (price_amount is null or price_amount >= 0),
  price_currency text check (
    price_currency is null or private.is_currency(price_currency)
  ),
  ali_product_id text not null,
  source_url text not null check (source_url ~ '^https://'),
  source_shop_name text,
  source_category text,
  positive_feedback_percent numeric(5, 2) check (
    positive_feedback_percent is null
    or positive_feedback_percent between 0 and 100
  ),
  orders_30d integer check (orders_30d is null or orders_30d >= 0),
  avg_evaluation_rating numeric(2, 1) check (
    avg_evaluation_rating is null
    or avg_evaluation_rating between 0 and 5
  ),
  evaluation_count integer check (
    evaluation_count is null or evaluation_count >= 0
  ),
  curator_rating numeric(2, 1) check (curator_rating between 0 and 5),
  admin_rating_override numeric(2, 1) check (
    admin_rating_override between 0 and 5
  ),
  admin_rating_reason text,
  discovery_score numeric(5, 2) not null default 0 check (
    discovery_score between 0 and 100
  ),
  is_discovery_pinned boolean not null default false,
  snapshot_has_drift boolean not null default false,
  -- Written only by `ali-sync`: `{ field: { from, to }, syncedAt }` for every
  -- frozen column a live re-fetch disagreed with. The frozen columns
  -- themselves are never touched — an administrator accepts or dismisses the
  -- drift later (A5), which is the entire reason this column exists beside
  -- `snapshot_has_drift`.
  ali_change_diff jsonb,
  rejection_note text,
  editor_revision integer not null default 1 check (editor_revision > 0),
  submitted_at timestamptz,
  approved_at timestamptz,
  rejected_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (ali_product_id),
  check (
    status <> 'rejected'
    or (rejection_note is not null and length(trim(rejection_note)) > 0)
  ),
  check (
    (status = 'approved' and approved_at is not null)
    or status <> 'approved'
  )
);

comment on column public.products.positive_feedback_percent is
  'AliExpress positive-feedback percentage; never label this as reviews.';
comment on column public.products.orders_30d is
  'AliExpress Orders · 30 days demand signal, distinct from feedback.';
comment on column public.products.avg_evaluation_rating is
  'AliExpress shopper rating out of 5. It is the provider''s average of '
  'what its own buyers said; it is never Lookta''s Curator rating and must '
  'never be labelled as one.';
comment on column public.products.evaluation_count is
  'How many AliExpress evaluations that provider average is drawn from; '
  'never label this as orders, and never as Lookta reviews.';

create index products_owner_id_idx on public.products (owner_id);
create index products_category_id_idx on public.products (category_id);
create index products_template_id_idx on public.products (template_id);
create index products_approved_discovery_idx
  on public.products (
    is_discovery_pinned desc,
    discovery_score desc,
    approved_at desc,
    id
  )
  where status = 'approved';
create index products_owner_workflow_idx
  on public.products (owner_id, status, updated_at desc, id);
create index products_pending_review_idx
  on public.products (submitted_at, id)
  where status = 'pending';

create table public.product_translations (
  product_id uuid not null references public.products (id) on delete cascade,
  language_code text not null check (private.is_language(language_code)),
  title text not null check (length(title) between 1 and 240),
  description text not null default '',
  editorial_reason text not null default '',
  pros jsonb not null default '[]'::jsonb,
  cons jsonb not null default '[]'::jsonb,
  use_cases jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (product_id, language_code)
);

create table public.product_specs (
  product_id uuid not null references public.products (id) on delete cascade,
  field_id uuid not null
    references public.template_fields (id) on delete restrict,
  canonical_value jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (product_id, field_id)
);

create index product_specs_field_id_idx
  on public.product_specs (field_id);

create table public.product_media (
  id uuid primary key default extensions.gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  media_type text not null default 'image'
    check (media_type in ('image', 'video')),
  source_url text,
  storage_path text,
  sort_order integer not null default 0,
  is_hero boolean not null default false,
  -- Withheld from shoppers without being destroyed. The editor offers this
  -- instead of a delete so a misjudged tap costs one more tap rather than the
  -- row, its position and its crop. The hero is never hidden: every public
  -- read model skips a hidden row, so a hidden hero would publish a product
  -- whose first image no shopper may see.
  is_hidden boolean not null default false,
  crop_metadata jsonb not null default '{}'::jsonb,
  provenance jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (num_nonnulls(source_url, storage_path) = 1),
  -- A pasted address is attacker-influenced text the app renders and
  -- `media-health` fetches server-side, so the host is constrained on the
  -- column rather than in one write path: `create_product_draft` and
  -- `save_product_draft` both insert here, and so will anything added later.
  constraint product_media_source_url_is_approved
    check (source_url is null or private.is_approved_media_url(source_url)),
  check (
    storage_path is null
    or storage_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9/_-]+\.[A-Za-z0-9]+$'
  )
);

create index product_media_product_order_idx
  on public.product_media (product_id, sort_order, id);
create unique index product_media_one_hero_idx
  on public.product_media (product_id)
  where is_hero;
alter table public.product_media
  add constraint product_media_hero_is_visible
  check (not (is_hero and is_hidden));

create table public.product_variants (
  id uuid primary key default extensions.gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  source_variant_id text,
  default_label text not null,
  translated_labels jsonb not null default '{}'::jsonb,
  image_url text check (image_url is null or image_url ~ '^https://'),
  price_amount numeric(14, 2) check (price_amount is null or price_amount >= 0),
  price_currency text check (
    price_currency is null or private.is_currency(price_currency)
  ),
  source_metadata jsonb not null default '{}'::jsonb,
  sort_order integer not null default 0,
  is_available boolean,
  unique (product_id, source_variant_id)
);

create index product_variants_product_order_idx
  on public.product_variants (product_id, sort_order, id);

create table public.product_revisions (
  id bigint generated always as identity primary key,
  product_id uuid not null references public.products (id) on delete cascade,
  revision integer not null,
  actor_id uuid references public.profiles (id) on delete set null,
  snapshot jsonb not null,
  created_at timestamptz not null default now(),
  unique (product_id, revision)
);

create index product_revisions_product_created_idx
  on public.product_revisions (product_id, created_at desc);

create table public.tags (
  id uuid primary key default extensions.gen_random_uuid(),
  slug text not null unique check (private.slug_is_valid(slug)),
  default_name text not null check (length(default_name) between 1 and 80),
  translations jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.product_tags (
  product_id uuid not null references public.products (id) on delete cascade,
  tag_id uuid not null references public.tags (id) on delete cascade,
  primary key (product_id, tag_id)
);

create index product_tags_tag_id_idx on public.product_tags (tag_id);

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (
    id,
    display_name
  )
  values (
    new.id,
    left(
      coalesce(
        nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
        split_part(coalesce(new.email, ''), '@', 1)
      ),
      120
    )
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create or replace function private.protect_profile_authorization()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.id <> old.id then
    raise exception using
      errcode = '42501',
      message = 'Profile identity cannot be changed.';
  end if;

  if (
    new.role is distinct from old.role
    or new.is_active is distinct from old.is_active
    or new.is_public is distinct from old.is_public
  ) and not private.is_administrator() then
    raise exception using
      errcode = '42501',
      message = 'Only an administrator can change profile authorization.';
  end if;

  if old.id = (select auth.uid())
      and new.role is distinct from old.role then
    raise exception using
      errcode = '42501',
      message = 'Administrators cannot change their own role.';
  end if;

  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function private.handle_new_user();

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function private.set_updated_at();

create trigger profiles_protect_authorization
before update on public.profiles
for each row execute function private.protect_profile_authorization();

create trigger categories_set_updated_at
before update on public.categories
for each row execute function private.set_updated_at();

create trigger templates_set_updated_at
before update on public.templates
for each row execute function private.set_updated_at();

create trigger template_fields_set_updated_at
before update on public.template_fields
for each row execute function private.set_updated_at();

create trigger products_set_updated_at
before update on public.products
for each row execute function private.set_updated_at();

-- Declared here rather than inline on the column: `products` is defined before
-- `product_variants`, so the reference cannot exist until both tables do.
alter table public.products
  add constraint products_price_variant_id_fkey
  foreign key (price_variant_id)
  references public.product_variants (id) on delete set null;

-- Recomputes one product's spread and headline price from its options.
--
-- A product with no priced option is left entirely alone. That is the reason
-- for the early return rather than a clamp: the provider's own price, or the
-- curator's, is the only thing known about a product without variants, and
-- overwriting it with a null derived from an empty set would blank the price
-- of most of the catalogue.
--
-- `variant` falling back to the low when the pinned option has gone is
-- deliberate too. The reference is `on delete set null`, so the alternative is
-- a product that silently loses its price the day a seller retires one colour.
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

create trigger product_variants_refresh_price
after insert or update or delete on public.product_variants
for each row execute function private.refresh_price_from_variant();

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
create trigger products_refresh_price
after update of price_display, price_variant_id on public.products
for each row
when (
  old.price_display is distinct from new.price_display
  or old.price_variant_id is distinct from new.price_variant_id
)
execute function private.refresh_price_from_choice();
