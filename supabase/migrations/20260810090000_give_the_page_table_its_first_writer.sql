-- Give `page_events` its first writer.
--
-- The table has existed since 23 July and `admin_stats` has been reading it
-- since 31 July, where `page_view_counts` groups it by `page_kind`. Nothing
-- has ever inserted a row: there was no RPC, and the only two policies on the
-- table read and administer it, so neither `anon` nor an ordinary signed-in
-- shopper could write it directly. Every funnel number that depends on page
-- views has therefore been a confident zero.
--
-- `log_page_event_context` is the writer, shaped exactly like its neighbour
-- `log_product_event_context`: security definer so the shopper never needs a
-- write policy, a caller-minted idempotency key so a replayed delivery queue
-- cannot double count, and an anonymous session accepted in place of an
-- account so a signed-out visit still counts.
--
-- Two rules are specific to this table.
--
--   `page_kind` is plain text with no check constraint, so the allowlist in
--   this function is the only thing that keeps the column countable. An
--   unrecognised kind is refused rather than stored: `admin_stats` groups by
--   this value, and one typo would appear beside the real kinds as though it
--   were a page. The list matches the public shopper surfaces the client
--   records, and nothing else — curator-workspace and administrator routes are
--   deliberately absent, because usage statistics describe the shopper funnel
--   and an administrator walking their own console would otherwise dominate
--   the counts.
--
--   `entity_id` is stored exactly as it arrives and is never joined against a
--   table. A category the shopper opened is worth counting whether or not that
--   record still exists when the numbers are read, and the routes that carry a
--   slug rather than an identifier send null instead of inventing one.
--
-- Nothing beyond kind and an optional identifier is accepted. No search term,
-- no query string, no free text a shopper typed ever reaches this table.

create or replace function public.log_page_event_context(
  p_idempotency_key uuid,
  p_page_kind text,
  p_entity_id uuid default null,
  p_anonymous_session_id uuid default null
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  event_id bigint;
begin
  if p_anonymous_session_id is null and (select auth.uid()) is null then
    raise exception using
      errcode = '22023',
      message = 'An authenticated user or anonymous session is required.';
  end if;

  if p_page_kind not in (
    'home',
    'browse',
    'search',
    'likes',
    'profile',
    'product',
    'category',
    'collection',
    'campaign',
    'curator',
    'notifications',
    'saved_searches',
    'watchlists'
  ) then
    raise exception using
      errcode = '22023',
      message = 'Unknown page kind.';
  end if;

  insert into public.page_events (
    idempotency_key,
    user_id,
    anonymous_session_id,
    page_kind,
    entity_id
  )
  values (
    p_idempotency_key,
    (select auth.uid()),
    p_anonymous_session_id,
    p_page_kind,
    p_entity_id
  )
  on conflict (idempotency_key) do update
    set idempotency_key = excluded.idempotency_key
  returning id into event_id;

  return event_id;
end;
$$;

grant execute on function public.log_page_event_context(
  uuid,
  text,
  uuid,
  uuid
)
to anon, authenticated;
