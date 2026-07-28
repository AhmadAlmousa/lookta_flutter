-- Constrains a gallery image's address to an approved provider host.
--
-- The editor can now add an image by pasting its address, which makes
-- `product_media.source_url` a trust boundary it was not before: every entry
-- until now came from `ali-ingest`, so the column had only ever held a
-- provider address. A pasted one is attacker-influenced text that the app
-- renders and that `media-health` later fetches server-side.
--
-- A constraint rather than another check inside `save_product_draft`, because
-- it is not the only write path: `create_product_draft` inserts media too, and
-- had no host check at all. One rule on the column covers both, and every
-- path added later.
--
-- The allowed hosts match `supabase/functions/_shared/media.ts` deliberately.
-- The probe refuses to call anything outside them, so a row it can never
-- check would sit permanently "inconclusive" rather than healthy or missing —
-- and by decision 16 an inconclusive reference is never selectable for
-- cleanup, so it could never be removed either.
--
-- All 77 existing rows already satisfy this, so it is validated immediately
-- rather than left `not valid`.
--
-- Mirrors supabase/schemas/01_catalog_workflow.sql.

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

alter table public.product_media
add constraint product_media_source_url_is_approved
check (source_url is null or private.is_approved_media_url(source_url));
