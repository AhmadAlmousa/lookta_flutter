-- The three writes a composed Home needs, and no more.
--
-- Phase 1 of decision 36, second half. Each of these is administrator-only and
-- atomic, and between them they are the whole write surface: the editor never
-- inserts a block itself.
--
-- Blocks are saved as one whole draft rather than one at a time. Saving
-- block-by-block would mean a half-written layout exists between two requests,
-- and a preview taken at the wrong moment would show a Home nobody authored —
-- which is exactly the failure the draft/publish split exists to prevent.

-- Finds, or creates, the draft an administrator is editing.
--
-- A draft is created from whatever is currently published rather than from
-- nothing, so opening the editor for a market that has only ever had the
-- default layout starts from the default rather than from an empty page.
create or replace function private.homepage_draft_for(
  p_owner_id uuid,
  p_country_code text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_draft_id uuid;
  v_published_id uuid;
begin
  select id into v_draft_id
  from public.homepage_layouts
  where coalesce(owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
        = coalesce(p_owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
    and coalesce(country_code, '*') = coalesce(p_country_code, '*')
    and status = 'draft';
  if v_draft_id is not null then
    return v_draft_id;
  end if;

  insert into public.homepage_layouts (owner_id, country_code, status)
  values (p_owner_id, p_country_code, 'draft')
  returning id into v_draft_id;

  select id into v_published_id
  from public.homepage_layouts
  where coalesce(owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
        = coalesce(p_owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
    and coalesce(country_code, '*') = coalesce(p_country_code, '*')
    and status = 'published';
  if v_published_id is null then
    return v_draft_id;
  end if;

  insert into public.homepage_blocks (
    layout_id, source_kind, presentation, sort_order, column_span, row_span,
    category_id, collection_id, campaign_id, product_id, curator_id, tag_id,
    query_key, static_media, default_title, translations, product_limit,
    style, starts_at, ends_at, is_visible
  )
  select
    v_draft_id,
    block.source_kind, block.presentation, block.sort_order,
    block.column_span, block.row_span,
    block.category_id, block.collection_id, block.campaign_id,
    block.product_id, block.curator_id, block.tag_id,
    block.query_key, block.static_media, block.default_title,
    block.translations, block.product_limit, block.style,
    block.starts_at, block.ends_at, block.is_visible
  from public.homepage_blocks block
  where block.layout_id = v_published_id;

  return v_draft_id;
end;
$$;

-- Replaces the whole draft for one surface and market, in one transaction.
--
-- [p_blocks] is the editor's canvas as an array of objects. Position is taken
-- from array order rather than from a `sort_order` key: the client already
-- holds the blocks in the order it drew them, and asking it to also number
-- them is one more thing that can disagree with itself.
--
-- Nothing here trusts the client's identifiers. The draft is emptied and
-- rewritten, so a block deleted on the canvas is deleted here by not being
-- sent, and no request can update a block belonging to a layout it never
-- named. The database's own constraints do the validating — an unknown
-- presentation, a target that does not match its source, a span outside one to
-- twelve — so this function does not restate rules that would then drift.
create or replace function public.save_homepage_draft(
  p_blocks jsonb,
  p_country_code text default null,
  p_owner_id uuid default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_draft_id uuid;
  v_count integer;
begin
  perform private.assert_administrator();

  if jsonb_typeof(p_blocks) <> 'array' then
    raise exception using
      errcode = '22023',
      message = 'A draft is an array of blocks.';
  end if;

  -- A layout is a screen somebody scrolls, not a database export. The cap is
  -- generous for any real Home and stops one request from writing forever.
  if jsonb_array_length(p_blocks) > 60 then
    raise exception using
      errcode = '22023',
      message = 'A layout may hold at most 60 blocks.';
  end if;

  v_draft_id := private.homepage_draft_for(p_owner_id, p_country_code);
  delete from public.homepage_blocks where layout_id = v_draft_id;

  insert into public.homepage_blocks (
    layout_id, source_kind, presentation, sort_order, column_span, row_span,
    category_id, collection_id, campaign_id, product_id, curator_id, tag_id,
    query_key, static_media, default_title, translations, product_limit,
    style, starts_at, ends_at, is_visible
  )
  select
    v_draft_id,
    block.value ->> 'source_kind',
    block.value ->> 'presentation',
    block.ordinality - 1,
    coalesce((block.value ->> 'column_span')::smallint, 12),
    coalesce((block.value ->> 'row_span')::smallint, 1),
    (block.value ->> 'category_id')::uuid,
    (block.value ->> 'collection_id')::uuid,
    (block.value ->> 'campaign_id')::uuid,
    (block.value ->> 'product_id')::uuid,
    (block.value ->> 'curator_id')::uuid,
    (block.value ->> 'tag_id')::uuid,
    block.value ->> 'query_key',
    case
      when block.value -> 'static_media' = 'null'::jsonb then null
      else block.value -> 'static_media'
    end,
    coalesce(block.value ->> 'default_title', ''),
    coalesce(block.value -> 'translations', '{}'::jsonb),
    coalesce((block.value ->> 'product_limit')::smallint, 8),
    coalesce(block.value -> 'style', '{}'::jsonb),
    (block.value ->> 'starts_at')::timestamptz,
    (block.value ->> 'ends_at')::timestamptz,
    coalesce((block.value ->> 'is_visible')::boolean, true)
  from jsonb_array_elements(p_blocks) with ordinality as block(value, ordinality);

  update public.homepage_layouts
  set updated_at = now()
  where id = v_draft_id;

  select count(*) into v_count
  from public.homepage_blocks
  where layout_id = v_draft_id;

  return jsonb_build_object('layout_id', v_draft_id, 'block_count', v_count);
end;
$$;

-- Promotes the draft and leaves a fresh one in its place.
--
-- Three things happen together or not at all: the live layout is archived, the
-- draft becomes live, and a copy of the new live layout becomes the next
-- draft. Editing therefore resumes from what was just published rather than
-- from an empty canvas, and there is never a moment with no published layout —
-- which a shopper reading Home mid-publish would otherwise see as an empty
-- screen.
--
-- The returned summary is what the confirmation shows before this is called
-- for real; it is computed here rather than in the client because the client
-- cannot see the archived layout it is being compared against.
create or replace function public.publish_homepage_layout(
  p_country_code text default null,
  p_owner_id uuid default null,
  p_label text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_draft_id uuid;
  v_live_id uuid;
  v_next_draft_id uuid;
  v_added integer := 0;
  v_removed integer := 0;
  v_kept integer := 0;
begin
  perform private.assert_administrator();

  select id into v_draft_id
  from public.homepage_layouts
  where coalesce(owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
        = coalesce(p_owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
    and coalesce(country_code, '*') = coalesce(p_country_code, '*')
    and status = 'draft';
  if v_draft_id is null then
    raise exception using
      errcode = 'P0002',
      message = 'There is no draft to publish for this market.';
  end if;

  -- A block missing the thing it points at would compose nothing, exactly as
  -- an incomplete `homepage_sections` row could not be activated. Refused at
  -- publish rather than at save, so a half-built block can be left on the
  -- canvas overnight without the editor nagging.
  if exists (
    select 1
    from public.homepage_blocks block
    where block.layout_id = v_draft_id
      and block.is_visible
      and block.source_kind = 'category'
      and not exists (
        select 1 from public.categories c
        where c.id = block.category_id and c.is_visible
      )
  ) then
    raise exception using
      errcode = '23514',
      message = 'A visible block points at a hidden or missing category.';
  end if;

  select id into v_live_id
  from public.homepage_layouts
  where coalesce(owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
        = coalesce(p_owner_id, '00000000-0000-0000-0000-000000000000'::uuid)
    and coalesce(country_code, '*') = coalesce(p_country_code, '*')
    and status = 'published';

  if v_live_id is not null then
    select
      count(*) filter (where live.id is null),
      count(*) filter (where draft.id is null),
      count(*) filter (where live.id is not null and draft.id is not null)
    into v_added, v_removed, v_kept
    from (
      select id, source_kind, presentation, sort_order
      from public.homepage_blocks where layout_id = v_draft_id
    ) draft
    full outer join (
      select id, source_kind, presentation, sort_order
      from public.homepage_blocks where layout_id = v_live_id
    ) live
      on live.sort_order = draft.sort_order
      and live.source_kind = draft.source_kind
      and live.presentation = draft.presentation;

    update public.homepage_layouts
    set status = 'archived'
    where id = v_live_id;
  else
    select count(*) into v_added
    from public.homepage_blocks where layout_id = v_draft_id;
  end if;

  update public.homepage_layouts
  set status = 'published',
      label = coalesce(p_label, label),
      published_at = now(),
      published_by = (select auth.uid())
  where id = v_draft_id;

  v_next_draft_id := private.homepage_draft_for(p_owner_id, p_country_code);

  return jsonb_build_object(
    'published_layout_id', v_draft_id,
    'draft_layout_id', v_next_draft_id,
    'archived_layout_id', v_live_id,
    'added', v_added,
    'removed', v_removed,
    'unchanged', v_kept
  );
end;
$$;

-- Copies an archived revision's blocks over the current draft.
--
-- Restoring never publishes on its own. The point of keeping revisions is to
-- be able to look at one again, and a restore that went straight to shoppers
-- would make "undo" the most dangerous button in the console.
create or replace function public.restore_homepage_layout(p_layout_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_source public.homepage_layouts;
  v_draft_id uuid;
  v_count integer;
begin
  perform private.assert_administrator();

  select * into v_source
  from public.homepage_layouts
  where id = p_layout_id;
  if v_source.id is null then
    raise exception using
      errcode = 'P0002',
      message = 'That layout revision no longer exists.';
  end if;

  -- Restored into the draft of the market it came from, never across markets:
  -- a Gulf layout copied onto a European Home is a mistake nobody asked for
  -- and the surface has no way to express asking for it.
  v_draft_id := private.homepage_draft_for(
    v_source.owner_id,
    v_source.country_code
  );
  if v_draft_id = p_layout_id then
    raise exception using
      errcode = '22023',
      message = 'That revision is already the draft.';
  end if;

  delete from public.homepage_blocks where layout_id = v_draft_id;

  insert into public.homepage_blocks (
    layout_id, source_kind, presentation, sort_order, column_span, row_span,
    category_id, collection_id, campaign_id, product_id, curator_id, tag_id,
    query_key, static_media, default_title, translations, product_limit,
    style, starts_at, ends_at, is_visible
  )
  select
    v_draft_id,
    block.source_kind, block.presentation, block.sort_order,
    block.column_span, block.row_span,
    block.category_id, block.collection_id, block.campaign_id,
    block.product_id, block.curator_id, block.tag_id,
    block.query_key, block.static_media, block.default_title,
    block.translations, block.product_limit, block.style,
    block.starts_at, block.ends_at, block.is_visible
  from public.homepage_blocks block
  where block.layout_id = p_layout_id;

  select count(*) into v_count
  from public.homepage_blocks where layout_id = v_draft_id;

  return jsonb_build_object('layout_id', v_draft_id, 'block_count', v_count);
end;
$$;

revoke execute on function public.save_homepage_draft(jsonb, text, uuid)
  from public, anon, authenticated;
revoke execute on function public.publish_homepage_layout(text, uuid, text)
  from public, anon, authenticated;
revoke execute on function public.restore_homepage_layout(uuid)
  from public, anon, authenticated;

grant execute on function public.save_homepage_draft(jsonb, text, uuid)
  to authenticated;
grant execute on function public.publish_homepage_layout(text, uuid, text)
  to authenticated;
grant execute on function public.restore_homepage_layout(uuid)
  to authenticated;
