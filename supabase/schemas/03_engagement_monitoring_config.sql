create table public.product_events (
  id bigint generated always as identity primary key,
  idempotency_key uuid not null unique,
  user_id uuid references public.profiles (id) on delete set null,
  anonymous_session_id uuid,
  product_id uuid not null references public.products (id) on delete cascade,
  event_type public.product_event_type not null,
  placement text,
  campaign_id uuid references public.product_campaigns (id) on delete set null,
  country_code text check (
    country_code is null or private.is_country(country_code)
  ),
  currency_code text check (
    currency_code is null or private.is_currency(currency_code)
  ),
  occurred_at timestamptz not null default now(),
  check (user_id is not null or anonymous_session_id is not null)
);

create index product_events_product_time_idx
  on public.product_events (product_id, occurred_at desc);
create index product_events_user_id_idx
  on public.product_events (user_id, occurred_at desc);
create index product_events_campaign_id_idx
  on public.product_events (campaign_id, occurred_at desc);

create table public.page_events (
  id bigint generated always as identity primary key,
  idempotency_key uuid not null unique,
  user_id uuid references public.profiles (id) on delete set null,
  anonymous_session_id uuid,
  page_kind text not null,
  entity_id uuid,
  occurred_at timestamptz not null default now(),
  check (user_id is not null or anonymous_session_id is not null)
);

create index page_events_kind_time_idx
  on public.page_events (page_kind, occurred_at desc);
create index page_events_user_id_idx
  on public.page_events (user_id, occurred_at desc);

create table public.notifications (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  deduplication_key text,
  kind text not null,
  title text not null check (length(title) between 1 and 160),
  body text not null check (length(body) between 1 and 1000),
  internal_path text check (private.is_internal_path(internal_path)),
  read_at timestamptz,
  device_status text,
  device_error text,
  created_at timestamptz not null default now(),
  unique nulls not distinct (user_id, deduplication_key)
);

create or replace function private.protect_notification_content()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_administrator()
      and (
        new.id is distinct from old.id
        or new.user_id is distinct from old.user_id
        or new.deduplication_key is distinct from old.deduplication_key
        or new.kind is distinct from old.kind
        or new.title is distinct from old.title
        or new.body is distinct from old.body
        or new.internal_path is distinct from old.internal_path
        or new.device_status is distinct from old.device_status
        or new.device_error is distinct from old.device_error
        or new.created_at is distinct from old.created_at
      ) then
    raise exception using
      errcode = '42501',
      message = 'A user may only change notification read state.';
  end if;
  return new;
end;
$$;

create index notifications_user_unread_idx
  on public.notifications (user_id, created_at desc, id)
  where read_at is null;

create trigger notifications_protect_content
before update on public.notifications
for each row execute function private.protect_notification_content();

create table public.push_tokens (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  token text not null unique,
  platform text not null check (platform in ('android', 'ios', 'web')),
  is_active boolean not null default true,
  last_seen_at timestamptz not null default now(),
  invalidated_at timestamptz,
  created_at timestamptz not null default now()
);

create index push_tokens_user_active_idx
  on public.push_tokens (user_id, last_seen_at desc)
  where is_active;

create table public.notification_campaigns (
  id uuid primary key default extensions.gen_random_uuid(),
  title text not null check (length(title) between 1 and 160),
  body text not null check (length(body) between 1 and 1000),
  internal_path text check (private.is_internal_path(internal_path)),
  audience text not null check (
    audience in ('everyone', 'shoppers', 'curators')
  ),
  delivery public.delivery_mode not null,
  status public.queue_status not null default 'queued',
  recipient_count integer check (recipient_count is null or recipient_count >= 0),
  created_by uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  sent_at timestamptz
);

create index notification_campaigns_queue_idx
  on public.notification_campaigns (created_at, id)
  where status = 'queued';
create index notification_campaigns_created_by_idx
  on public.notification_campaigns (created_by);

create table public.saved_searches (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (length(name) between 1 and 120),
  query text,
  filters jsonb not null default '{}'::jsonb,
  sort_key text not null default 'discovery',
  country_code text not null check (private.is_country(country_code)),
  currency_code text not null check (private.is_currency(currency_code)),
  digest_interval_hours smallint not null default 24
    check (digest_interval_hours between 1 and 168),
  delivery public.delivery_mode not null default 'in_app',
  is_active boolean not null default true,
  last_evaluated_at timestamptz,
  next_evaluation_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index saved_searches_user_id_idx
  on public.saved_searches (user_id, updated_at desc);
create index saved_searches_due_idx
  on public.saved_searches (next_evaluation_at, id)
  where is_active;

create table public.saved_search_deliveries (
  saved_search_id uuid not null
    references public.saved_searches (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  delivered_at timestamptz not null default now(),
  notification_id uuid
    references public.notifications (id) on delete set null,
  primary key (saved_search_id, product_id)
);

create index saved_search_deliveries_product_id_idx
  on public.saved_search_deliveries (product_id);
create index saved_search_deliveries_notification_id_idx
  on public.saved_search_deliveries (notification_id);

create table public.product_watchlists (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (length(name) between 1 and 120),
  is_active boolean not null default true,
  last_checked_at timestamptz,
  next_check_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index product_watchlists_user_id_idx
  on public.product_watchlists (user_id, updated_at desc);
create index product_watchlists_due_idx
  on public.product_watchlists (next_check_at, id)
  where is_active;

create table public.product_watchlist_items (
  id uuid primary key default extensions.gen_random_uuid(),
  watchlist_id uuid not null
    references public.product_watchlists (id) on delete cascade,
  product_id uuid references public.products (id) on delete cascade,
  category_id uuid references public.categories (id) on delete cascade,
  baseline jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (num_nonnulls(product_id, category_id) = 1),
  unique nulls not distinct (watchlist_id, product_id, category_id)
);

create index product_watchlist_items_product_id_idx
  on public.product_watchlist_items (product_id);
create index product_watchlist_items_category_id_idx
  on public.product_watchlist_items (category_id);

create table public.product_watchlist_deliveries (
  id uuid primary key default extensions.gen_random_uuid(),
  item_id uuid not null
    references public.product_watchlist_items (id) on delete cascade,
  change_key text not null,
  change_payload jsonb not null,
  notification_id uuid
    references public.notifications (id) on delete set null,
  delivered_at timestamptz not null default now(),
  unique (item_id, change_key)
);

create index product_watchlist_deliveries_notification_id_idx
  on public.product_watchlist_deliveries (notification_id);

create table public.affiliate_data_alerts (
  id uuid primary key default extensions.gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  alert_type text not null check (
    alert_type in (
      'price',
      'commission',
      'promotion_expiry',
      'availability'
    )
  ),
  before_value jsonb,
  after_value jsonb,
  observed_at timestamptz not null default now(),
  acknowledged_by uuid references public.profiles (id) on delete set null,
  acknowledged_at timestamptz
);

create index affiliate_data_alerts_product_id_idx
  on public.affiliate_data_alerts (product_id, observed_at desc);
create index affiliate_data_alerts_unacknowledged_idx
  on public.affiliate_data_alerts (observed_at desc, id)
  where acknowledged_at is null;
create index affiliate_data_alerts_acknowledged_by_idx
  on public.affiliate_data_alerts (acknowledged_by);

create table public.analytics_report_subscriptions (
  id uuid primary key default extensions.gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  frequency text not null check (frequency in ('weekly', 'monthly')),
  weekday smallint check (weekday between 0 and 6),
  hour smallint not null check (hour between 0 and 23),
  timezone text not null,
  delivery public.delivery_mode not null default 'in_app',
  is_active boolean not null default true,
  last_sent_at timestamptz,
  next_send_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (frequency <> 'weekly' or weekday is not null)
);

create index analytics_report_subscriptions_user_id_idx
  on public.analytics_report_subscriptions (user_id);
create index analytics_report_subscriptions_due_idx
  on public.analytics_report_subscriptions (next_send_at, id)
  where is_active;

create table public.app_settings (
  singleton boolean primary key default true check (singleton),
  supported_languages text[] not null default array['ar', 'en'],
  default_language text not null default 'ar'
    check (private.is_language(default_language)),
  default_theme text not null default 'system'
    check (default_theme in ('system', 'light', 'dark')),
  saved_search_default_digest_hours smallint not null default 24
    check (saved_search_default_digest_hours between 1 and 168),
  updated_by uuid references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now(),
  check (default_language = any (supported_languages))
);

create table public.app_config (
  config_key text primary key check (config_key ~ '^[a-z][a-z0-9_.-]*$'),
  value jsonb not null,
  is_public boolean not null default false,
  updated_by uuid references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now()
);

create table public.fx_rates (
  base_currency text not null check (private.is_currency(base_currency)),
  quote_currency text not null check (private.is_currency(quote_currency)),
  rate numeric(20, 10) not null check (rate > 0),
  source_name text not null,
  observed_at timestamptz not null,
  expires_at timestamptz not null,
  primary key (base_currency, quote_currency),
  check (base_currency <> quote_currency),
  check (expires_at > observed_at)
);

create index fx_rates_expiry_idx on public.fx_rates (expires_at);

comment on table public.app_config is
  'Non-secret application configuration. Secrets belong in Vault.';

create index app_config_updated_by_idx on public.app_config (updated_by);

create table private.fx_refresh_state (
  singleton boolean primary key default true check (singleton),
  request_id bigint,
  requested_at timestamptz
);

comment on table private.fx_refresh_state is
  'The in-flight pg_net request for reference rates. pg_net answers after '
  'commit, so a run collects the previous run''s response and then asks '
  'again.';

insert into private.fx_refresh_state (singleton)
values (true)
on conflict (singleton) do nothing;

create table private.provider_configs (
  provider_kind text primary key,
  provider_name text not null,
  model_name text,
  fallback_provider_name text,
  fallback_model_name text,
  vault_secret_id uuid,
  credential_kind text not null default 'api_key'
    check (credential_kind in ('api_key', 'oauth')),
  is_enabled boolean not null default false,
  connected_account text,
  connected_at timestamptz,
  access_expires_at timestamptz,
  refresh_expires_at timestamptz,
  updated_by uuid references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now()
);

comment on column private.provider_configs.vault_secret_id is
  'Reference to Supabase Vault only; plaintext credentials are forbidden.';
comment on column private.provider_configs.credential_kind is
  'How the credential is obtained: an OAuth code exchange, or a pasted API '
  'key. The administrator surface offers a different action for each, and '
  'only a grant can expire without anyone touching it.';
comment on column private.provider_configs.connected_account is
  'Provider-side account the grant belongs to, shown to an administrator so '
  'a reconnection can be recognised as the same operations account.';
comment on column private.provider_configs.refresh_expires_at is
  'When the refresh token dies. Plain text on purpose: the alert processor '
  'watches this without reading the secret.';

create index provider_configs_updated_by_idx
  on private.provider_configs (updated_by);

create table public.ui_translations (
  string_key text not null check (string_key ~ '^[a-z][a-z0-9_.-]*$'),
  language_code text not null check (private.is_language(language_code)),
  value text not null,
  updated_at timestamptz not null default now(),
  primary key (string_key, language_code)
);

create table public.translation_runs (
  id uuid primary key default extensions.gen_random_uuid(),
  target_language text not null check (private.is_language(target_language)),
  scope text not null,
  status public.queue_status not null default 'queued',
  total_count integer not null default 0 check (total_count >= 0),
  success_count integer not null default 0 check (success_count >= 0),
  failure_count integer not null default 0 check (failure_count >= 0),
  provider_name text,
  fallback_used boolean not null default false,
  error_samples jsonb not null default '[]'::jsonb,
  requested_by uuid not null references public.profiles (id) on delete restrict,
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now()
);

create index translation_runs_requested_by_idx
  on public.translation_runs (requested_by, created_at desc);
create index translation_runs_queue_idx
  on public.translation_runs (created_at, id)
  where status = 'queued';

create table public.job_runs (
  id uuid primary key default extensions.gen_random_uuid(),
  job_name text not null,
  status public.queue_status not null default 'queued',
  idempotency_key text unique,
  scanned_count integer not null default 0 check (scanned_count >= 0),
  changed_count integer not null default 0 check (changed_count >= 0),
  skipped_count integer not null default 0 check (skipped_count >= 0),
  failed_count integer not null default 0 check (failed_count >= 0),
  error_samples jsonb not null default '[]'::jsonb,
  cursor_state jsonb,
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now()
);

create index job_runs_job_created_idx
  on public.job_runs (job_name, created_at desc);
create index job_runs_queue_idx
  on public.job_runs (created_at, id)
  where status = 'queued';

create table public.audit_events (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles (id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  before_value jsonb,
  after_value jsonb,
  created_at timestamptz not null default now()
);

create index audit_events_actor_time_idx
  on public.audit_events (actor_id, created_at desc);
create index audit_events_entity_time_idx
  on public.audit_events (entity_type, entity_id, created_at desc);

create trigger saved_searches_set_updated_at
before update on public.saved_searches
for each row execute function private.set_updated_at();

create trigger product_watchlists_set_updated_at
before update on public.product_watchlists
for each row execute function private.set_updated_at();

create trigger analytics_report_subscriptions_set_updated_at
before update on public.analytics_report_subscriptions
for each row execute function private.set_updated_at();

create trigger app_settings_set_updated_at
before update on public.app_settings
for each row execute function private.set_updated_at();

create trigger app_config_set_updated_at
before update on public.app_config
for each row execute function private.set_updated_at();

create trigger provider_configs_set_updated_at
before update on private.provider_configs
for each row execute function private.set_updated_at();
