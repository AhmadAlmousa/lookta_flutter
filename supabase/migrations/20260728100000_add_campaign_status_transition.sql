-- Let a curator schedule, cancel, or end their own draft campaign through a
-- security-definer RPC, since `product_campaigns_owner_draft_all` only lets
-- them touch the row directly while it is still `draft`.
--
-- Mirrors supabase/schemas/04_functions.sql and 05_policies_and_grants.sql.

create or replace function public.set_campaign_status(
  p_campaign_id uuid,
  p_status public.campaign_status
)
returns public.product_campaigns
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_campaign public.product_campaigns;
  updated public.product_campaigns;
begin
  perform private.assert_curator();

  select *
  into current_campaign
  from public.product_campaigns
  where id = p_campaign_id
  for update;

  if current_campaign.id is null
      or (
        current_campaign.owner_id <> (select auth.uid())
        and not private.is_administrator()
      ) then
    raise exception using
      errcode = '42501',
      message = 'This campaign cannot be changed by the current user.';
  end if;

  -- Publishing and archiving-by-schedule stay `process_product_campaign_schedule`'s
  -- job: it flips a campaign live and closes it strictly by `starts_at`/
  -- `ends_at`, so a curator only ever asks for the transitions that job does
  -- not make: scheduling a draft, cancelling back to draft before it goes
  -- live, or ending a scheduled or published campaign early.
  if (current_campaign.status, p_status) not in (
        ('draft', 'scheduled'),
        ('scheduled', 'draft'),
        ('scheduled', 'archived'),
        ('published', 'archived')
      ) then
    raise exception using
      errcode = '23514',
      message = 'That campaign status change is not permitted.';
  end if;

  if p_status = 'scheduled'
      and (
        current_campaign.starts_at is null
        or current_campaign.ends_at is null
      ) then
    raise exception using
      errcode = '23514',
      message = 'A start and end time are required before scheduling.';
  end if;

  update public.product_campaigns
  set
    status = p_status,
    archived_at = case
      when p_status = 'archived' then now()
      else archived_at
    end
  where id = p_campaign_id
  returning * into updated;

  return updated;
end;
$$;

-- A function created inside a migration keeps the PUBLIC execute default
-- rather than the declarative schema's blanket revoke, which is the same
-- drift fixed in 20260727181000. Made explicit here rather than relying on
-- a full schema apply.
revoke all on function public.set_campaign_status(uuid, public.campaign_status)
from public, anon, authenticated;
grant execute on function public.set_campaign_status(
  uuid,
  public.campaign_status
)
to authenticated;
