-- Holds the AliExpress Dropshipping OAuth grant, and says so before it dies.
--
-- Decision 27: the grant is kept alive by traffic (refresh-on-use in the
-- shared Edge Function client), watched by SQL (the processor below), and
-- rescued by an administrator (`ali-ds-grant`). Nothing here refreshes it. A
-- scheduled SQL refresher is possible — pgcrypto signs GOP requests correctly
-- and pg_net can post them — but it means a second implementation of the
-- signature algorithm, so decision 27 makes it conditional on the probe rather
-- than the default.
--
-- The token pair is one Vault secret, referenced by the `vault_secret_id`
-- column `private.provider_configs` already carries for exactly this purpose.
-- The two expiry timestamps are deliberately **not** in the secret: they are
-- not credentials, and keeping them as plain columns is what lets the alert
-- processor watch the grant without ever decrypting anything.
--
-- Mirrors supabase/schemas/03_engagement_monitoring_config.sql,
-- 04_functions.sql and 05_policies_and_grants.sql.

alter table private.provider_configs
  add column if not exists connected_account text,
  add column if not exists connected_at timestamptz,
  add column if not exists access_expires_at timestamptz,
  add column if not exists refresh_expires_at timestamptz;

comment on column private.provider_configs.connected_account is
  'Provider-side account the grant belongs to, shown to an administrator so '
  'a reconnection can be recognised as the same operations account.';
comment on column private.provider_configs.refresh_expires_at is
  'When the refresh token dies. Plain text on purpose: the alert processor '
  'watches this without reading the secret.';

insert into private.provider_configs (
  provider_kind, provider_name, is_enabled
)
values ('aliexpress_ds', 'AliExpress Dropshipping', false)
on conflict (provider_kind) do nothing;

-- Reads the decrypted grant. Service role only: this returns a credential.
create or replace function public.read_provider_grant(p_provider_kind text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  config private.provider_configs;
  stored text;
begin
  select * into config
  from private.provider_configs
  where provider_kind = p_provider_kind
    and is_enabled;

  if not found or config.vault_secret_id is null then
    return null;
  end if;

  select secrets.decrypted_secret into stored
  from vault.decrypted_secrets secrets
  where secrets.id = config.vault_secret_id;

  if stored is null then
    return null;
  end if;

  return jsonb_build_object(
    'tokens', stored::jsonb,
    'connected_account', config.connected_account,
    'access_expires_at', config.access_expires_at,
    'refresh_expires_at', config.refresh_expires_at
  );
exception
  -- A secret that is not JSON is a mangled grant, not a reason to fail every
  -- product page: the caller treats null as "not connected" and falls back.
  when invalid_text_representation then
    return null;
end;
$$;

-- Writes a grant, creating the Vault secret on first connection.
--
-- `p_tokens` carries whatever the provider returned, so a refresh token that
-- rotates and one that does not are both stored the same way and neither
-- needs a code change.
create or replace function public.write_provider_grant(
  p_provider_kind text,
  p_tokens jsonb,
  p_access_expires_at timestamptz,
  p_refresh_expires_at timestamptz,
  p_connected_account text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  existing uuid;
begin
  if p_tokens ->> 'access_token' is null
    or p_tokens ->> 'refresh_token' is null then
    raise exception using
      errcode = '22023',
      message = 'A grant needs both an access token and a refresh token.';
  end if;

  select vault_secret_id into existing
  from private.provider_configs
  where provider_kind = p_provider_kind;

  if existing is null then
    existing := vault.create_secret(
      p_tokens::text,
      'provider_grant:' || p_provider_kind,
      'OAuth grant held for ' || p_provider_kind
    );
  else
    perform vault.update_secret(existing, p_tokens::text);
  end if;

  update private.provider_configs
  set
    vault_secret_id = existing,
    is_enabled = true,
    connected_account = coalesce(p_connected_account, connected_account),
    connected_at = coalesce(connected_at, now()),
    access_expires_at = p_access_expires_at,
    refresh_expires_at = p_refresh_expires_at,
    updated_at = now()
  where provider_kind = p_provider_kind;

  if not found then
    raise exception using
      errcode = '22023',
      message = 'Unknown provider kind.';
  end if;
end;
$$;

-- What an administrator may see: whether a grant exists and when it dies.
-- Never the token itself, which is why this is a separate function from
-- `read_provider_grant` rather than a parameter on it.
create or replace function public.provider_grant_status()
returns table (
  provider_kind text,
  provider_name text,
  is_connected boolean,
  connected_account text,
  connected_at timestamptz,
  access_expires_at timestamptz,
  refresh_expires_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    config.provider_kind,
    config.provider_name,
    config.is_enabled and config.vault_secret_id is not null,
    config.connected_account,
    config.connected_at,
    config.access_expires_at,
    config.refresh_expires_at
  from private.provider_configs config
  where private.is_administrator()
  order by config.provider_kind;
$$;

-- Tells every administrator before a grant expires, rather than after.
--
-- Decision 17's damage was not that the exchange rates expired; it was that
-- nothing said so, and every price rendered null for four days. A dead
-- provider grant is that same failure, so it gets the alert that incident
-- should have had. Deduplicated on the expiry itself, so an approaching
-- deadline is announced once and a renewed grant announces again.
create or replace function public.process_provider_grant_alerts()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  written integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  with expiring as (
    select
      config.provider_kind,
      config.provider_name,
      config.refresh_expires_at
    from private.provider_configs config
    where config.is_enabled
      and config.vault_secret_id is not null
      and config.refresh_expires_at is not null
      and config.refresh_expires_at < now() + interval '24 hours'
  ),
  announced as (
    insert into public.notifications (
      user_id, deduplication_key, kind, title, body, internal_path
    )
    select
      administrator.id,
      'provider_grant:' || expiring.provider_kind || ':'
        || extract(epoch from expiring.refresh_expires_at)::bigint,
      'provider_grant',
      expiring.provider_name,
      case
        when expiring.refresh_expires_at <= now()
          then 'The connection has expired. Product details, shipping and '
            || 'delivery estimates are unavailable until it is reconnected.'
        else 'The connection expires within a day. Reconnect it to keep '
          || 'product details, shipping and delivery estimates live.'
      end,
      '/admin/settings'
    from expiring
    cross join public.profiles administrator
    where administrator.role = 'administrator'
      and administrator.is_active
    on conflict (user_id, deduplication_key) do nothing
    returning 1
  )
  select count(*) into written from announced;

  return written;
end;
$$;

revoke all on function public.read_provider_grant(text)
from public, anon, authenticated;
grant execute on function public.read_provider_grant(text) to service_role;

revoke all on function public.write_provider_grant(
  text, jsonb, timestamptz, timestamptz, text
) from public, anon, authenticated;
grant execute on function public.write_provider_grant(
  text, jsonb, timestamptz, timestamptz, text
) to service_role;

revoke all on function public.provider_grant_status() from public, anon;
grant execute on function public.provider_grant_status()
to authenticated, service_role;

revoke all on function public.process_provider_grant_alerts()
from public, anon, authenticated;
grant execute on function public.process_provider_grant_alerts()
to service_role;

-- Hourly. The window is a day wide, so a whole day of failed runs still
-- leaves the warning ahead of the expiry.
select cron.schedule(
  'lookta-provider-grant-alerts',
  '35 * * * *',
  'select public.process_provider_grant_alerts()'
);
