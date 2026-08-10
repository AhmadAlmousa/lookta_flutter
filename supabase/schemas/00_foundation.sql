create extension if not exists pgcrypto with schema extensions;
create extension if not exists pg_cron with schema pg_catalog;
create extension if not exists pg_net with schema extensions;
create extension if not exists supabase_vault with schema vault;

create schema if not exists private;

revoke all on schema private from public;

create type public.app_role as enum (
  'shopper',
  'curator',
  'administrator'
);

create type public.product_status as enum (
  'draft',
  'pending',
  'approved',
  'rejected',
  'unpublished'
);

create type public.template_field_type as enum (
  'text',
  'number',
  'boolean',
  'single_select',
  'multi_select'
);

create type public.campaign_status as enum (
  'draft',
  'scheduled',
  'published',
  'archived'
);

create type public.delivery_mode as enum (
  'in_app',
  'device',
  'both'
);

create type public.queue_status as enum (
  'queued',
  'running',
  'succeeded',
  'failed'
);

-- Which single number a product with options presents as its price.
--
-- `range` carries the lowest, because a shopper reads an unqualified figure as
-- what they will pay and the lowest is the only one of the three that is true
-- of an option they can actually buy. The spread is published alongside it.
create type public.price_display_mode as enum (
  'range',
  'average',
  'variant'
);

create type public.product_event_type as enum (
  'view',
  'save',
  'unsave',
  'outbound_buy_tap',
  'share'
);

create or replace function private.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function private.slug_is_valid(value text)
returns boolean
language sql
immutable
strict
set search_path = ''
as $$
  select value ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$';
$$;

create or replace function private.is_internal_path(value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select value is null
    or (
      value ~ '^/[a-z0-9/_?=&%.-]*$'
      and value !~ '^//'
      and value !~ '\.\.'
    );
$$;

create or replace function private.is_currency(value text)
returns boolean
language sql
immutable
strict
set search_path = ''
as $$
  select value ~ '^[A-Z]{3}$';
$$;

create or replace function private.is_approved_media_url(p_url text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select
    p_url is not null
    and length(p_url) between 12 and 2048
    -- Anchored, and the authority may hold host characters only: a `@` or a
    -- `:` would carry credentials or a port past a plain suffix check.
    and p_url ~* '^https://([a-z0-9-]+\.)+(alicdn|aliexpress-media)\.com(/|$)';
$$;

comment on function private.is_approved_media_url(text) is
  'Whether a media address uses an approved provider host over HTTPS.';

create or replace function private.is_country(value text)
returns boolean
language sql
immutable
strict
set search_path = ''
as $$
  select value ~ '^[A-Z]{2}$';
$$;

create or replace function private.is_language(value text)
returns boolean
language sql
immutable
strict
set search_path = ''
as $$
  select value ~ '^[a-z]{2}(?:-[A-Z]{2})?$';
$$;
