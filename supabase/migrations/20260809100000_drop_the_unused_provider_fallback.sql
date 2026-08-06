-- Stop offering a fallback that never worked.
--
-- `fallback_provider_name` and `fallback_model_name` have been on
-- `provider_configs` since 23 July and `/admin/ai` has been writing them from
-- two fields on every provider card. Almost nothing ever read them: the
-- translation route ignored them outright, because Azure carries its own
-- credentials and has no model to choose; and text assistance moved to Gemini
-- through the Firebase SDK, so it stopped reaching the gateway at all. What
-- was left was one retry on the image route that could only succeed if a
-- *second* vendor's key happened to be in the deployment environment — a
-- condition no operator was told about and none has met.
--
-- So the two fields asked for a configuration that would fail differently
-- rather than succeed. They are removed here rather than left as decoration,
-- and the retry that read them is removed from `_shared/ai_text.ts` and
-- `_shared/ai_image.ts` in the same change.

alter table private.provider_configs
  drop column if exists fallback_provider_name,
  drop column if exists fallback_model_name;

drop function if exists public.write_provider_key(
  text, text, text, text, text, text
);
drop function if exists public.provider_grant_status();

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

create or replace function public.write_provider_key(
  p_provider_kind text,
  p_api_key text default null,
  p_provider_name text default null,
  p_model_name text default null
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
    -- Enabled exactly when a key exists, so `read_provider_grant` can never
    -- hand a caller an enabled provider with nothing behind it.
    is_enabled = secret is not null,
    updated_by = auth.uid(),
    updated_at = now()
  where provider_kind = p_provider_kind;
end;
$$;

create or replace function public.provider_grant_status()
returns table (
  provider_kind text,
  provider_name text,
  credential_kind text,
  is_connected boolean,
  model_name text,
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
    config.connected_account,
    config.connected_at,
    config.access_expires_at,
    config.refresh_expires_at
  from private.provider_configs config
  where private.is_administrator()
  order by config.credential_kind, config.provider_kind;
$$;

-- Re-granted because both functions were dropped rather than replaced: a
-- signature change takes the grants with it, and a console that can no longer
-- read its own provider list is a worse outcome than the fields this removes.
revoke all on function public.write_provider_key(
  text, text, text, text
) from public, anon;
grant execute on function public.write_provider_key(
  text, text, text, text
) to authenticated, service_role;

revoke all on function public.provider_grant_status() from public, anon;
grant execute on function public.provider_grant_status()
to authenticated, service_role;
