-- A12: an administrator configures the AI services, and never reads a key back.
--
-- The credential-safe plumbing already exists. `private.provider_configs`
-- holds one row per provider, the key material lives in Vault, and
-- `provider_grant_status` reports that a connection exists without being able
-- to return it. The AI services are three more rows in that table: the
-- `model_name` and `fallback_*` columns were written for them on 23 July and
-- have been null ever since.
--
-- What differs from the Dropshipping grant is only the credential. An OAuth
-- grant is exchanged and expires on its own; an API key is pasted and lives
-- until it is replaced. That is one column and one writer, not a second table.

alter table private.provider_configs
  add column credential_kind text not null default 'api_key'
    check (credential_kind in ('api_key', 'oauth'));

comment on column private.provider_configs.credential_kind is
  'How the credential is obtained: an OAuth code exchange, or a pasted API '
  'key. The administrator surface offers a different action for each, and '
  'only a grant can expire without anyone touching it.';

update private.provider_configs
set credential_kind = 'oauth'
where provider_kind = 'aliexpress_ds';

-- The three gateways `ai-assist`, `translation` and `image-edit` already call.
-- Seeded disabled, which is what every caller already handles: an
-- unconfigured provider falls back to its environment secret, exactly as
-- today, so this migration changes no behaviour until a key is pasted.
insert into private.provider_configs (
  provider_kind, provider_name, is_enabled, credential_kind
)
values
  ('ai_text', 'AI text', false, 'api_key'),
  ('ai_translation', 'AI translation', false, 'api_key'),
  ('ai_image', 'AI image', false, 'api_key')
on conflict (provider_kind) do nothing;

-- Replaces an AI provider's key and model choice.
--
-- Administrator-checked here rather than behind an Edge Function, because
-- writing a key needs no network call: `ali-ds-grant` is a function only
-- because it has to exchange a code with AliExpress first. The key goes from
-- the request straight into Vault, and nothing an administrator can call ever
-- returns it.
create or replace function public.write_provider_key(
  p_provider_kind text,
  p_api_key text default null,
  p_provider_name text default null,
  p_model_name text default null,
  p_fallback_provider_name text default null,
  p_fallback_model_name text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  config private.provider_configs;
  secret uuid;
  supplied text;
begin
  perform private.assert_administrator();

  select * into config
  from private.provider_configs
  where provider_kind = p_provider_kind;

  -- A grant is not a key: refusing here keeps `write_provider_grant`'s
  -- access/refresh pair the only way the Dropshipping row is ever written.
  if not found or config.credential_kind <> 'api_key' then
    raise exception using
      errcode = '22023',
      message = 'Unknown AI provider.';
  end if;

  secret := config.vault_secret_id;
  supplied := nullif(btrim(p_api_key), '');
  -- No key supplied means "keep the stored one", so a model can be changed
  -- without re-pasting a secret the administrator cannot read back.
  if supplied is not null then
    if secret is null then
      secret := vault.create_secret(
        jsonb_build_object('api_key', supplied)::text,
        'provider_key:' || p_provider_kind,
        'API key held for ' || p_provider_kind
      );
    else
      perform vault.update_secret(
        secret,
        jsonb_build_object('api_key', supplied)::text
      );
    end if;
  end if;

  update private.provider_configs
  set
    vault_secret_id = secret,
    provider_name = coalesce(
      nullif(btrim(p_provider_name), ''), provider_name
    ),
    model_name = nullif(btrim(p_model_name), ''),
    fallback_provider_name = nullif(btrim(p_fallback_provider_name), ''),
    fallback_model_name = nullif(btrim(p_fallback_model_name), ''),
    -- Enabled exactly when a key exists, so `read_provider_grant` can never
    -- hand a caller an enabled provider with nothing behind it.
    is_enabled = secret is not null,
    updated_by = auth.uid(),
    updated_at = now()
  where provider_kind = p_provider_kind;
end;
$$;

-- Reads the decrypted credential. Service role only: this returns one.
--
-- Extended for A12 to carry the routing beside the secret, so a caller makes
-- one round trip for "which model, on whose key" rather than two. The
-- Dropshipping caller reads `tokens` and ignores the rest, unchanged.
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
    'credential_kind', config.credential_kind,
    'provider_name', config.provider_name,
    'model_name', config.model_name,
    'fallback_provider_name', config.fallback_provider_name,
    'fallback_model_name', config.fallback_model_name,
    'connected_account', config.connected_account,
    'access_expires_at', config.access_expires_at,
    'refresh_expires_at', config.refresh_expires_at
  );
exception
  -- A secret that is not JSON is a mangled credential, not a reason to fail
  -- every product page: the caller treats null as "not configured" and falls
  -- back.
  when invalid_text_representation then
    return null;
end;
$$;

-- What an administrator may see: whether a credential exists, what it routes
-- to, and when it dies. Never the credential, which is why this stays a
-- separate function from `read_provider_grant` rather than a flag on it.
--
-- Dropped rather than replaced because the return type gains columns.
drop function if exists public.provider_grant_status();

create or replace function public.provider_grant_status()
returns table (
  provider_kind text,
  provider_name text,
  credential_kind text,
  is_connected boolean,
  model_name text,
  fallback_provider_name text,
  fallback_model_name text,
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
    config.credential_kind,
    config.is_enabled and config.vault_secret_id is not null,
    config.model_name,
    config.fallback_provider_name,
    config.fallback_model_name,
    config.connected_account,
    config.connected_at,
    config.access_expires_at,
    config.refresh_expires_at
  from private.provider_configs config
  where private.is_administrator()
  order by config.credential_kind, config.provider_kind;
$$;

revoke all on function public.write_provider_key(
  text, text, text, text, text, text
) from public, anon;
grant execute on function public.write_provider_key(
  text, text, text, text, text, text
) to authenticated, service_role;

revoke all on function public.read_provider_grant(text)
from public, anon, authenticated;
grant execute on function public.read_provider_grant(text) to service_role;

revoke all on function public.provider_grant_status() from public, anon;
grant execute on function public.provider_grant_status()
to authenticated, service_role;
