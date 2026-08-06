-- Say it more than once, and where somebody is looking.

-- The grant lapsed on 30 July and nobody noticed for six days. The alert was
-- not broken: `process_provider_grant_alerts` fired on schedule and wrote
-- exactly one notification, which was the only row in the entire table. The
-- alarm was correct; nobody was listening.
--
-- Two things were wrong with saying it once. The threshold — 24 hours — was
-- written for a credential with a long life, and this application is in
-- `test` status, where the refresh token dies 48 hours after the human grant.
-- Half a lifetime is not early warning. And the notice deduplicated on the
-- expiry instant, so it could never repeat as the deadline closed.
--
-- Now three stages, each with its own deduplication key, and each queued for
-- device delivery rather than an inbox that only opens for somebody who was
-- already in the app. The louder half of this change is in the client: the
-- console home names a dying connection above everything else, because that
-- is the screen an administrator actually opens.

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

  -- Three stages rather than one. The single 24-hour warning was written for
  -- a credential with a long life; the application is in `test` status, where
  -- the refresh token dies 48 hours after the human grant and **refreshing
  -- does not move that wall** — observed live on 30 July, when a refresh at
  -- T+30h extended the access token and left `refresh_expires_at` exactly at
  -- connect + 48h. So one notice at half-life, deduplicated on the expiry
  -- instant, fired once into an inbox nobody opened and the grant lapsed for
  -- six days. Each stage carries its own deduplication key, so the warning
  -- repeats as the deadline closes instead of being said once.
  with staged as (
    select
      config.provider_kind,
      config.provider_name,
      config.refresh_expires_at,
      case
        when config.refresh_expires_at <= now() then 'expired'
        when config.refresh_expires_at < now() + interval '6 hours'
          then 'urgent'
        else 'soon'
      end as stage
    from private.provider_configs config
    where config.is_enabled
      and config.vault_secret_id is not null
      and config.refresh_expires_at is not null
      and config.refresh_expires_at < now() + interval '24 hours'
  ),
  announced as (
    insert into public.notifications (
      user_id,
      deduplication_key,
      kind,
      title,
      body,
      internal_path,
      -- Queued for `notify` as well as the inbox. An inbox entry is only seen
      -- by somebody who was already opening the app, which is precisely the
      -- person who did not need telling.
      device_status
    )
    select
      administrator.id,
      'provider_grant:' || staged.provider_kind || ':' || staged.stage || ':'
        || extract(epoch from staged.refresh_expires_at)::bigint,
      'provider_grant',
      staged.provider_name,
      case staged.stage
        when 'expired'
          then 'The connection has expired. Product details, shipping and '
            || 'delivery estimates are unavailable until it is reconnected.'
        when 'urgent'
          then 'The connection expires within six hours. Reconnect it now to '
            || 'keep shipping and delivery estimates live.'
        else 'The connection expires within a day. Reconnect it to keep '
          || 'product details, shipping and delivery estimates live.'
      end,
      '/admin/settings',
      'pending'
    from staged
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
