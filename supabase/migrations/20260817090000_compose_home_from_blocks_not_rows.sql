-- Compose Home from blocks, and give a revision somewhere to live.
--
-- `homepage_sections` is a flat ordered list in which every row is a
-- full-width rail of N products. Its columns admit nothing else —
-- `section_type`, `sort_order`, `product_limit` — so there is nowhere to
-- record how wide a block is, how tall it is, that it points at one specific
-- product rather than a query, or that it belongs to a draft nobody has
-- published. Decision 36 chose all four of those, which is why this is new
-- tables rather than new columns.
--
-- Phase 1 of six. Nothing user-facing changes here: the migration ends with
-- Home composed from the new tables and rendering exactly what it rendered
-- before. `homepage_sections` is left in place, unread, until the block path
-- has been live long enough to trust.

-- The compatibility matrix, as the authority a check constraint can call.
--
-- Immutable rather than stable because a check constraint may only call a
-- function whose answer cannot change; this one is a constant written as code.
-- `lib/features/admin/domain/homepage_layout_models.dart` carries the same
-- matrix for the block palette, because Dart cannot read this function, and
-- the two must be changed together.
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

grant execute on function private.homepage_presentation_allowed(text, text)
to anon, authenticated, service_role;

create table if not exists public.homepage_layouts (
  id uuid primary key default extensions.gen_random_uuid(),
  -- Null for the application's own Home, set for a curator's profile page.
  -- No curator surface exists yet and none is planned this year, but the
  -- column and the index below are written around it now: retrofitting an
  -- owner into tables that assumed one global Home means rebuilding every
  -- index and every function that reads them.
  owner_id uuid references public.profiles (id) on delete cascade,
  -- Null is the default layout every unauthored market falls back to. A
  -- Ramadan hero is right for the Gulf and odd elsewhere, so the market is
  -- part of a layout's identity rather than a filter applied to one.
  country_code text check (
    country_code is null or private.is_country(country_code)
  ),
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  label text,
  published_at timestamptz,
  published_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Exactly one draft and one published layout per surface, per market.
--
-- Both nullable columns are coalesced because Postgres treats two nulls as
-- distinct in a unique index: without this, the default Home could quietly
-- acquire a second draft and neither row would be wrong.
create unique index if not exists homepage_layouts_live_idx
  on public.homepage_layouts (
    coalesce(owner_id, '00000000-0000-0000-0000-000000000000'::uuid),
    coalesce(country_code, '*'),
    status
  )
  where status in ('draft', 'published');

create index if not exists homepage_layouts_owner_idx
  on public.homepage_layouts (owner_id)
  where owner_id is not null;
create index if not exists homepage_layouts_published_by_idx
  on public.homepage_layouts (published_by);

create table if not exists public.homepage_blocks (
  id uuid primary key default extensions.gen_random_uuid(),
  layout_id uuid not null
    references public.homepage_layouts (id) on delete cascade,

  source_kind text not null check (
    source_kind in (
      'category',
      'collection',
      'campaign',
      'product',
      'curator',
      'tag',
      'query',
      'static'
    )
  ),
  presentation text not null check (
    presentation in (
      'tile',
      'rail',
      'grid',
      'banner',
      'spotlight',
      'carousel',
      'list',
      'marquee'
    )
  ),

  -- Placement, authored once at twelve columns. Narrower viewports are
  -- derived by the shared collapse rule and never stored, so there is one
  -- layout rather than one per breakpoint.
  sort_order integer not null default 0,
  column_span smallint not null default 12
    check (column_span between 1 and 12),
  row_span smallint not null default 1 check (row_span between 1 and 6),

  -- Every reference is `restrict`, exactly as `homepage_sections` was: a
  -- block pointing at a deleted category would render a hole, and the console
  -- names homepage composition as a reason a category cannot be deleted.
  category_id uuid references public.categories (id) on delete restrict,
  collection_id uuid references public.collections (id) on delete restrict,
  campaign_id uuid
    references public.product_campaigns (id) on delete restrict,
  product_id uuid references public.products (id) on delete restrict,
  curator_id uuid references public.profiles (id) on delete restrict,
  tag_id uuid references public.tags (id) on delete restrict,
  query_key text check (
    query_key is null or query_key in (
      'trending',
      'newest',
      'most_saved',
      'biggest_discount'
    )
  ),
  static_media jsonb,

  default_title text not null default '',
  translations jsonb not null default '{}'::jsonb,
  product_limit smallint not null default 8
    check (product_limit between 1 and 24),
  -- Shaped but not yet validated in detail. The style vocabulary and its
  -- validator arrive with the properties sheet in phase 4; until then nothing
  -- writes a key here, and an object is all the read path assumes.
  style jsonb not null default '{}'::jsonb
    check (jsonb_typeof(style) = 'object'),

  starts_at timestamptz,
  ends_at timestamptz,
  is_visible boolean not null default true,
  updated_at timestamptz not null default now(),

  check (ends_at is null or starts_at is null or ends_at > starts_at),

  -- Exactly one target, and it is the one `source_kind` names. Two checks
  -- rather than one because they refuse different mistakes: the first catches
  -- a block with no target or two, the second a block whose `source_kind` was
  -- changed without its old target being cleared.
  constraint homepage_blocks_one_target check (
    (category_id is not null)::int
      + (collection_id is not null)::int
      + (campaign_id is not null)::int
      + (product_id is not null)::int
      + (curator_id is not null)::int
      + (tag_id is not null)::int
      + (query_key is not null)::int
      + (static_media is not null)::int = 1
  ),
  constraint homepage_blocks_target_matches_kind check (
    case source_kind
      when 'category' then category_id is not null
      when 'collection' then collection_id is not null
      when 'campaign' then campaign_id is not null
      when 'product' then product_id is not null
      when 'curator' then curator_id is not null
      when 'tag' then tag_id is not null
      when 'query' then query_key is not null
      when 'static' then static_media is not null
    end
  ),
  constraint homepage_blocks_presentation_allowed check (
    private.homepage_presentation_allowed(source_kind, presentation)
  )
);

create index if not exists homepage_blocks_layout_order_idx
  on public.homepage_blocks (layout_id, sort_order, id);
create index if not exists homepage_blocks_category_id_idx
  on public.homepage_blocks (category_id);
create index if not exists homepage_blocks_collection_id_idx
  on public.homepage_blocks (collection_id);
create index if not exists homepage_blocks_campaign_id_idx
  on public.homepage_blocks (campaign_id);
create index if not exists homepage_blocks_product_id_idx
  on public.homepage_blocks (product_id);
create index if not exists homepage_blocks_curator_id_idx
  on public.homepage_blocks (curator_id);
create index if not exists homepage_blocks_tag_id_idx
  on public.homepage_blocks (tag_id);

comment on table public.homepage_sections is
  'Superseded by homepage_layouts and homepage_blocks (decision 36). Kept '
  'unread until the block path has been live long enough to trust; nothing '
  'writes to it and home_sections_locale no longer reads it.';
comment on column public.homepage_layouts.owner_id is
  'Null for the application Home; a curator for their own profile page. '
  'Present from the first migration so the unique index never has to change.';
comment on column public.homepage_layouts.country_code is
  'Null is the default layout every unauthored market falls back to.';
comment on column public.homepage_blocks.column_span is
  'Authored against a twelve-column grid. Tablet and phone spans are derived '
  'by the shared collapse rule, never stored, so there is one layout rather '
  'than one per breakpoint.';
comment on column public.homepage_blocks.style is
  'Theme-resolved enums only — no colour and no length is ever stored here. '
  'See decision 36.';

drop trigger if exists homepage_layouts_set_updated_at
  on public.homepage_layouts;
create trigger homepage_layouts_set_updated_at
before update on public.homepage_layouts
for each row execute function private.set_updated_at();

drop trigger if exists homepage_blocks_set_updated_at
  on public.homepage_blocks;
create trigger homepage_blocks_set_updated_at
before update on public.homepage_blocks
for each row execute function private.set_updated_at();

alter table public.homepage_layouts enable row level security;
alter table public.homepage_blocks enable row level security;

-- A shopper reads the published revision and nothing else. A draft is
-- precisely the thing that must not be visible: the whole point of publishing
-- separately is that a half-finished Home never reaches anyone.
drop policy if exists "homepage_layouts_public_read" on public.homepage_layouts;
create policy "homepage_layouts_public_read"
on public.homepage_layouts
for select
to anon, authenticated
using (status = 'published' or private.is_administrator());

drop policy if exists "homepage_layouts_admin_all" on public.homepage_layouts;
create policy "homepage_layouts_admin_all"
on public.homepage_layouts
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

-- The block's own schedule is enforced here as well as in the read function,
-- the way `homepage_sections` already does it: the function decides what to
-- compose, and the policy decides what may be seen at all.
drop policy if exists "homepage_blocks_public_read" on public.homepage_blocks;
create policy "homepage_blocks_public_read"
on public.homepage_blocks
for select
to anon, authenticated
using (
  (
    is_visible
    and (starts_at is null or starts_at <= now())
    and (ends_at is null or ends_at > now())
    and exists (
      select 1
      from public.homepage_layouts layout
      where layout.id = homepage_blocks.layout_id
        and layout.status = 'published'
    )
  )
  or private.is_administrator()
);

drop policy if exists "homepage_blocks_admin_all" on public.homepage_blocks;
create policy "homepage_blocks_admin_all"
on public.homepage_blocks
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

grant select on public.homepage_layouts to anon;
grant select on public.homepage_blocks to anon;
grant select, insert, update, delete
  on public.homepage_layouts to authenticated;
grant select, insert, update, delete
  on public.homepage_blocks to authenticated;

-- Carry the existing composition across, so Home renders identically.
--
-- Every current section becomes a full-width rail, which is what every
-- current section already is. Order, title, translations, product limit,
-- schedule and target all move unchanged; the `is_active` flag becomes
-- `is_visible`, which is the same thing under the name the block model uses.
--
-- Guarded on the layout not already existing so re-running this migration
-- cannot produce a second published default with a second copy of every
-- block. A `curator` section is dropped rather than translated: the old type
-- selected products by *no* curator in particular — `home_sections_locale`
-- read it as trending — and there is no honest block equivalent, so it is
-- better to lose a section an administrator can re-add than to invent a
-- reference to a curator nobody chose.
-- The locals are prefixed because plpgsql resolves an unqualified name
-- against variables *and* columns, and `homepage_blocks.layout_id` is a
-- column: a bare `layout_id` here is an ambiguous reference, not a variable.
do $$
declare
  v_layout_id uuid;
  v_draft_id uuid;
begin
  if exists (
    select 1
    from public.homepage_layouts
    where owner_id is null
      and country_code is null
      and status = 'published'
  ) then
    return;
  end if;

  insert into public.homepage_layouts (
    owner_id, country_code, status, label, published_at
  )
  values (null, null, 'published', 'Migrated from homepage_sections', now())
  returning id into v_layout_id;

  insert into public.homepage_blocks (
    layout_id,
    source_kind,
    presentation,
    sort_order,
    column_span,
    row_span,
    category_id,
    collection_id,
    query_key,
    default_title,
    translations,
    product_limit,
    starts_at,
    ends_at,
    is_visible
  )
  select
    v_layout_id,
    case
      when section.category_id is not null then 'category'
      when section.collection_id is not null then 'collection'
      else 'query'
    end,
    'rail',
    section.sort_order,
    12,
    1,
    section.category_id,
    section.collection_id,
    case
      when section.category_id is null and section.collection_id is null
        then 'trending'
    end,
    section.default_title,
    section.translations,
    section.product_limit,
    section.starts_at,
    section.ends_at,
    section.is_active
  from public.homepage_sections section
  where section.section_type <> 'curator'
  order by section.sort_order, section.id;

  -- The draft an administrator edits starts as a copy of what is live, so
  -- opening the editor never begins from an empty page.
  insert into public.homepage_layouts (
    owner_id, country_code, status, label
  )
  values (null, null, 'draft', null)
  returning id into v_draft_id;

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
  where block.layout_id = v_layout_id;
end;
$$;
