create table public.collections (
  id uuid primary key default extensions.gen_random_uuid(),
  slug text not null unique check (private.slug_is_valid(slug)),
  default_title text not null check (length(default_title) between 1 and 160),
  default_description text not null default '',
  translations jsonb not null default '{}'::jsonb,
  is_active boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  created_by uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);

create index collections_active_idx
  on public.collections (starts_at, ends_at, id)
  where is_active;
create index collections_created_by_idx
  on public.collections (created_by);

create table public.collection_products (
  collection_id uuid not null
    references public.collections (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  sort_order integer not null default 0,
  added_at timestamptz not null default now(),
  primary key (collection_id, product_id)
);

create index collection_products_product_id_idx
  on public.collection_products (product_id);
create index collection_products_order_idx
  on public.collection_products (collection_id, sort_order, product_id);

create table public.homepage_sections (
  id uuid primary key default extensions.gen_random_uuid(),
  section_type text not null check (
    section_type in (
      'hero',
      'category',
      'collection',
      'product_grid',
      'curator'
    )
  ),
  default_title text not null,
  translations jsonb not null default '{}'::jsonb,
  category_id uuid references public.categories (id) on delete restrict,
  collection_id uuid references public.collections (id) on delete restrict,
  product_limit smallint not null default 8
    check (product_limit between 1 and 24),
  sort_order integer not null default 0,
  is_active boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  updated_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);

create index homepage_sections_category_id_idx
  on public.homepage_sections (category_id);
create index homepage_sections_collection_id_idx
  on public.homepage_sections (collection_id);
create index homepage_sections_active_order_idx
  on public.homepage_sections (sort_order, id)
  where is_active;

create table public.ali_source_categories (
  id bigint generated always as identity primary key,
  source_category_id text not null unique,
  source_name text not null,
  category_id uuid references public.categories (id) on delete set null,
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

create index ali_source_categories_category_id_idx
  on public.ali_source_categories (category_id);

create table public.saved_products (
  user_id uuid not null references public.profiles (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

create index saved_products_product_id_idx
  on public.saved_products (product_id);

create table public.curator_follows (
  user_id uuid not null references public.profiles (id) on delete cascade,
  curator_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, curator_id),
  check (user_id <> curator_id)
);

create index curator_follows_curator_id_idx
  on public.curator_follows (curator_id);

create table public.product_campaigns (
  id uuid primary key default extensions.gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete restrict,
  slug text not null unique check (private.slug_is_valid(slug)),
  default_title text not null check (length(default_title) between 1 and 160),
  default_description text not null default '',
  translations jsonb not null default '{}'::jsonb,
  status public.campaign_status not null default 'draft',
  starts_at timestamptz,
  ends_at timestamptz,
  approved_by uuid references public.profiles (id) on delete set null,
  published_at timestamptz,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at),
  check (
    status <> 'scheduled'
    or (starts_at is not null and ends_at is not null)
  ),
  check (
    status <> 'published'
    or published_at is not null
  )
);

create index product_campaigns_owner_id_idx
  on public.product_campaigns (owner_id);
create index product_campaigns_public_idx
  on public.product_campaigns (starts_at, ends_at, id)
  where status = 'published';
create index product_campaigns_schedule_idx
  on public.product_campaigns (status, starts_at, ends_at)
  where status in ('scheduled', 'published');

create table public.product_campaign_items (
  campaign_id uuid not null
    references public.product_campaigns (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  sort_order integer not null default 0,
  added_at timestamptz not null default now(),
  primary key (campaign_id, product_id)
);

create index product_campaign_items_product_id_idx
  on public.product_campaign_items (product_id);
create index product_campaign_items_order_idx
  on public.product_campaign_items (campaign_id, sort_order, product_id);

create table public.comparison_workspaces (
  id uuid primary key default extensions.gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (length(name) between 1 and 120),
  country_code text not null default 'SA'
    check (private.is_country(country_code)),
  currency_code text not null default 'SAR'
    check (private.is_currency(currency_code)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index comparison_workspaces_owner_id_idx
  on public.comparison_workspaces (owner_id, updated_at desc);

create table public.comparison_workspace_items (
  workspace_id uuid not null
    references public.comparison_workspaces (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  sort_order smallint not null check (sort_order between 0 and 3),
  primary key (workspace_id, product_id),
  unique (workspace_id, sort_order)
);

create index comparison_workspace_items_product_id_idx
  on public.comparison_workspace_items (product_id);

create table public.ali_product_snapshots (
  product_id uuid primary key
    references public.products (id) on delete cascade,
  source_payload jsonb not null,
  price_amount numeric(14, 2),
  price_currency text check (
    price_currency is null or private.is_currency(price_currency)
  ),
  positive_feedback_percent numeric(5, 2) check (
    positive_feedback_percent is null
    or positive_feedback_percent between 0 and 100
  ),
  orders_30d integer check (orders_30d is null or orders_30d >= 0),
  accepted_by uuid references public.profiles (id) on delete set null,
  accepted_at timestamptz not null default now()
);

create index ali_product_snapshots_accepted_by_idx
  on public.ali_product_snapshots (accepted_by);

create table public.ali_product_observations (
  id bigint generated always as identity primary key,
  product_id uuid not null references public.products (id) on delete cascade,
  observed_at timestamptz not null default now(),
  price_amount numeric(14, 2),
  price_currency text check (
    price_currency is null or private.is_currency(price_currency)
  ),
  positive_feedback_percent numeric(5, 2) check (
    positive_feedback_percent is null
    or positive_feedback_percent between 0 and 100
  ),
  orders_30d integer check (orders_30d is null or orders_30d >= 0),
  availability text,
  source_payload jsonb not null default '{}'::jsonb
);

create index ali_product_observations_product_time_idx
  on public.ali_product_observations (product_id, observed_at desc);

create table public.ali_market_snapshots (
  id bigint generated always as identity primary key,
  product_id uuid not null references public.products (id) on delete cascade,
  country_code text not null check (private.is_country(country_code)),
  currency_code text not null check (private.is_currency(currency_code)),
  price_amount numeric(14, 2) check (price_amount is null or price_amount >= 0),
  shipping_amount numeric(14, 2)
    check (shipping_amount is null or shipping_amount >= 0),
  tax_amount numeric(14, 2) check (tax_amount is null or tax_amount >= 0),
  commission_percent numeric(6, 3) check (
    commission_percent is null
    or commission_percent between 0 and 100
  ),
  delivery_min_days smallint check (
    delivery_min_days is null or delivery_min_days >= 0
  ),
  delivery_max_days smallint check (
    delivery_max_days is null or delivery_max_days >= delivery_min_days
  ),
  is_available boolean,
  promotion jsonb,
  observed_at timestamptz not null default now()
);

create index ali_market_snapshots_lookup_idx
  on public.ali_market_snapshots (
    product_id,
    country_code,
    currency_code,
    observed_at desc
  );

create table public.ali_product_availability_state (
  product_id uuid not null references public.products (id) on delete cascade,
  country_code text not null check (private.is_country(country_code)),
  consecutive_available_count smallint not null default 0
    check (consecutive_available_count >= 0),
  consecutive_unavailable_count smallint not null default 0
    check (consecutive_unavailable_count >= 0),
  confirmed_available boolean,
  last_observed_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (product_id, country_code)
);

create table public.product_live_cache (
  product_id uuid not null references public.products (id) on delete cascade,
  country_code text not null check (private.is_country(country_code)),
  currency_code text not null check (private.is_currency(currency_code)),
  payload jsonb not null,
  observed_at timestamptz not null,
  expires_at timestamptz not null,
  primary key (product_id, country_code, currency_code),
  check (expires_at > observed_at)
);

create index product_live_cache_expiry_idx
  on public.product_live_cache (expires_at);

create table public.affiliate_promotions (
  id uuid primary key default extensions.gen_random_uuid(),
  product_id uuid references public.products (id) on delete cascade,
  country_code text not null check (private.is_country(country_code)),
  code text,
  benefit text not null,
  eligibility jsonb not null default '{}'::jsonb,
  starts_at timestamptz,
  ends_at timestamptz,
  is_active boolean not null default true,
  source_payload jsonb not null default '{}'::jsonb,
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);

create index affiliate_promotions_product_id_idx
  on public.affiliate_promotions (product_id);
create index affiliate_promotions_active_market_idx
  on public.affiliate_promotions (country_code, ends_at, product_id)
  where is_active;

create table public.affiliate_link_cache (
  id uuid primary key default extensions.gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  country_code text not null check (private.is_country(country_code)),
  currency_code text not null check (private.is_currency(currency_code)),
  campaign_id uuid references public.product_campaigns (id) on delete cascade,
  destination_url text not null check (destination_url ~ '^https://'),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  unique nulls not distinct (
    product_id,
    country_code,
    currency_code,
    campaign_id
  ),
  check (expires_at > created_at)
);

create index affiliate_link_cache_expiry_idx
  on public.affiliate_link_cache (expires_at);
create index affiliate_link_cache_campaign_id_idx
  on public.affiliate_link_cache (campaign_id);

create table public.affiliate_clicks (
  id uuid primary key default extensions.gen_random_uuid(),
  idempotency_key uuid not null unique,
  user_id uuid references public.profiles (id) on delete set null,
  anonymous_session_id uuid,
  -- Detached rather than restricted when the product goes. A tap is history,
  -- and history that blocks a deletion is not being protected, it is being
  -- used as a lock. `source_ali_product_id` and `source_product_slug` are
  -- frozen at insert by `private.freeze_click_source`, so a click stays
  -- identifiable once the product it named no longer exists.
  product_id uuid references public.products (id) on delete set null,
  source_ali_product_id text,
  source_product_slug text,
  placement text not null check (length(placement) between 1 and 80),
  campaign_id uuid references public.product_campaigns (id) on delete set null,
  country_code text not null check (private.is_country(country_code)),
  currency_code text not null check (private.is_currency(currency_code)),
  safe_tracking_id text not null unique,
  clicked_at timestamptz not null default now(),
  check (user_id is not null or anonymous_session_id is not null)
);

create index affiliate_clicks_product_time_idx
  on public.affiliate_clicks (product_id, clicked_at desc);
create index affiliate_clicks_user_id_idx
  on public.affiliate_clicks (user_id, clicked_at desc);
create index affiliate_clicks_campaign_id_idx
  on public.affiliate_clicks (campaign_id, clicked_at desc);

create table public.affiliate_orders (
  id uuid primary key default extensions.gen_random_uuid(),
  external_order_id text not null unique,
  ali_product_id text,
  product_id uuid references public.products (id) on delete set null,
  country_code text check (
    country_code is null or private.is_country(country_code)
  ),
  normalized_status text not null,
  units integer not null default 1 check (units > 0),
  gross_amount numeric(16, 2) check (gross_amount is null or gross_amount >= 0),
  currency_code text check (
    currency_code is null or private.is_currency(currency_code)
  ),
  estimated_commission numeric(16, 2) check (
    estimated_commission is null or estimated_commission >= 0
  ),
  settled_commission numeric(16, 2) check (
    settled_commission is null or settled_commission >= 0
  ),
  attributed_click_id uuid
    references public.affiliate_clicks (id) on delete set null,
  ordered_at timestamptz,
  settled_at timestamptz,
  source_payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index affiliate_orders_product_id_idx
  on public.affiliate_orders (product_id);
create index affiliate_orders_attributed_click_id_idx
  on public.affiliate_orders (attributed_click_id);
create index affiliate_orders_ordered_at_idx
  on public.affiliate_orders (ordered_at desc, id);

create table public.affiliate_order_status_history (
  id bigint generated always as identity primary key,
  order_id uuid not null
    references public.affiliate_orders (id) on delete cascade,
  normalized_status text not null,
  source_status text,
  observed_at timestamptz not null default now(),
  source_payload jsonb not null default '{}'::jsonb
);

create index affiliate_order_status_history_order_time_idx
  on public.affiliate_order_status_history (order_id, observed_at desc);

create table public.affiliate_order_sync_state (
  stream_key text primary key,
  cursor_value text,
  last_started_at timestamptz,
  last_succeeded_at timestamptz,
  updated_at timestamptz not null default now()
);

create table public.smart_match_cache (
  product_id uuid not null references public.products (id) on delete cascade,
  country_code text not null check (private.is_country(country_code)),
  payload jsonb not null,
  observed_at timestamptz not null,
  expires_at timestamptz not null,
  primary key (product_id, country_code),
  check (expires_at > observed_at)
);

create index smart_match_cache_expiry_idx
  on public.smart_match_cache (expires_at);

create trigger collections_set_updated_at
before update on public.collections
for each row execute function private.set_updated_at();

create trigger homepage_sections_set_updated_at
before update on public.homepage_sections
for each row execute function private.set_updated_at();

create trigger product_campaigns_set_updated_at
before update on public.product_campaigns
for each row execute function private.set_updated_at();

create trigger comparison_workspaces_set_updated_at
before update on public.comparison_workspaces
for each row execute function private.set_updated_at();

create trigger affiliate_orders_set_updated_at
before update on public.affiliate_orders
for each row execute function private.set_updated_at();

-- Copies the product's identity onto the click that names it.
--
-- The snapshot is taken here rather than in `affiliate-link` so it cannot be
-- forgotten by a second writer and cannot disagree with the row it describes.
-- A caller that supplied its own values is left alone.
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

create trigger affiliate_clicks_freeze_source
before insert on public.affiliate_clicks
for each row execute function private.freeze_click_source();
