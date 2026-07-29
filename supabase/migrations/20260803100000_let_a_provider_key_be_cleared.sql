-- A12 follow-up: a pasted key can be taken back.
--
-- `write_provider_key` can replace a key but not remove one, and a stored key
-- cannot be read back to check it. A typo on first setup therefore left the
-- AI surfaces calling a provider with a bad credential and no way back to the
-- deployment secret except pasting another *valid* key — which is exactly
-- what an administrator setting one up for the first time may not have yet.
--
-- Disabling is the revert: `read_provider_grant` returns nothing for a row
-- that is not enabled, so the gateway falls back to the environment exactly
-- as it did before any key was pasted. The Vault row is deleted rather than
-- orphaned, because a credential nobody can reach is still a stored
-- credential.

create or replace function public.clear_provider_key(p_provider_kind text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  config private.provider_configs;
begin
  perform private.assert_administrator();

  select * into config
  from private.provider_configs
  where provider_kind = p_provider_kind;

  -- A grant is revoked by reconnecting, not by clearing: dropping the
  -- Dropshipping tokens here would strand the one operations account.
  if not found or config.credential_kind <> 'api_key' then
    raise exception using
      errcode = '22023',
      message = 'Unknown AI provider.';
  end if;

  update private.provider_configs
  set
    vault_secret_id = null,
    is_enabled = false,
    updated_by = auth.uid(),
    updated_at = now()
  where provider_kind = p_provider_kind;

  if config.vault_secret_id is not null then
    delete from vault.secrets where id = config.vault_secret_id;
  end if;
end;
$$;

revoke all on function public.clear_provider_key(text) from public, anon;
grant execute on function public.clear_provider_key(text)
to authenticated, service_role;
