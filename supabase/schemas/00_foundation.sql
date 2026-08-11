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

-- Which presentations each homepage block source may be rendered as.
--
-- The authority for the compatibility matrix, backing a check constraint on
-- `homepage_blocks` so a spotlight of an entire category cannot be stored by
-- anything — the editor, a script, or a future client that never read this.
--
-- `lib/features/admin/domain/homepage_layout_models.dart` carries the same
-- matrix for the block palette, because Dart cannot read this function. The
-- two must be changed together; the Dart copy names this one, and a test holds
-- it to the same shape.
--
-- Immutable rather than stable: a check constraint may only call a function
-- whose answer cannot change, and this one is a constant written as code.
create or replace function private.homepage_presentation_allowed(
  p_source_kind text,
  p_presentation text
)
returns boolean
language sql
immutable
strict
set search_path = ''
as $$
  select p_presentation = any (
    case p_source_kind
      when 'category' then
        array['tile', 'rail', 'grid', 'banner', 'list']
      when 'collection' then
        array['tile', 'rail', 'grid', 'banner', 'carousel', 'list']
      when 'campaign' then
        array['tile', 'rail', 'grid', 'banner', 'carousel', 'marquee']
      -- A single product cannot be a rail or a grid of itself, and the two
      -- presentations it does allow are the two that show one thing large.
      when 'product' then
        array['tile', 'banner', 'spotlight']
      when 'curator' then
        array['tile', 'rail', 'grid', 'banner', 'list']
      when 'tag' then
        array['tile', 'rail', 'grid', 'list']
      -- A query has no artwork of its own, so it has no tile or banner.
      when 'query' then
        array['rail', 'grid', 'list']
      -- The only source with no foreign key, and so the only one that can go
      -- stale without the database noticing. It renders what it was given.
      when 'static' then
        array['tile', 'banner', 'marquee']
      else array[]::text[]
    end
  );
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
