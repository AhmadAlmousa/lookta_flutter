-- Compose Home from the published layout, and fall back rather than empty.
--
-- Phase 1 of decision 36, last part. `home_sections_locale` stops reading
-- `homepage_sections` and reads the blocks of a published layout instead.
--
-- Three resolutions happen in order, and the order is the point: the layout
-- authored for the shopper's market, else the default layout every unauthored
-- market falls back to, else nothing — at which point the `trending` key this
-- function has always returned carries Home on its own, exactly as it does
-- today with an empty `homepage_sections`. A market nobody has composed a Home
-- for is never a blank screen.
--
-- The signature gains two arguments and is therefore dropped and recreated
-- rather than replaced. Adding defaulted trailing parameters to a *second*
-- function of the same name is what made `product_detail_locale` ambiguous for
-- every two-argument caller; there is one function here, before and after.
drop function if exists public.home_sections_locale(text, text);

create or replace function public.home_sections_locale(
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_country_code text default null,
  p_layout_id uuid default null
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  with layout as (
    select coalesce(
      -- An administrator previewing their own draft. Gated here so the intent
      -- is legible, and gated again by row-level security, which is what
      -- actually decides: a shopper passing a draft's identifier selects no
      -- row and falls through to the published layout below.
      (
        select id
        from public.homepage_layouts
        where id = p_layout_id
          and p_layout_id is not null
          and private.is_administrator()
      ),
      (
        select id
        from public.homepage_layouts
        where owner_id is null
          and country_code = p_country_code
          and status = 'published'
      ),
      (
        select id
        from public.homepage_layouts
        where owner_id is null
          and country_code is null
          and status = 'published'
      )
    ) as id
  )
  select jsonb_build_object(
    'categories',
      coalesce(
        (
          select jsonb_agg(
            jsonb_build_object(
              'id', category.id,
              'slug', category.slug,
              'name', coalesce(translation.name, category.default_name),
              'description', coalesce(translation.description, ''),
              'emoji', category.emoji,
              'product_count',
                (
                  select count(*)
                  from public.products product
                  where product.category_id = category.id
                    and product.status = 'approved'
                )
            )
            order by category.sort_order, category.default_name
          )
          from public.categories category
          left join public.category_translations translation
            on translation.category_id = category.id
            and translation.language_code = p_language_code
          where category.is_visible
        ),
        '[]'::jsonb
      ),
    'sections',
      coalesce(
        (
          select jsonb_agg(
            jsonb_build_object(
              'id', block.id,
              'title', coalesce(
                block.translations -> p_language_code ->> 'title',
                block.translations ->> p_language_code,
                block.default_title
              ),
              'description', coalesce(
                block.translations -> p_language_code ->> 'description',
                ''
              ),
              -- `kind` keeps naming the *source*, which is what every existing
              -- client reads it as. The presentation and the grid placement
              -- are new keys beside it, so a client that has not learned about
              -- blocks yet still renders a rail and is merely plain.
              'kind', block.source_kind,
              'presentation', block.presentation,
              'column_span', block.column_span,
              'row_span', block.row_span,
              'style', block.style,
              'destination',
                case block.source_kind
                  when 'category' then '/category/' || category.slug
                  when 'collection' then '/collection/' || collection.slug
                  when 'campaign' then '/campaign/' || campaign.slug
                  when 'curator' then '/creator/' || block.curator_id::text
                  when 'tag' then '/browse?tag=' || tag.slug
                  when 'product' then '/product/' || product.slug
                  when 'static' then block.static_media ->> 'destination'
                  else null
                end,
              'media', block.static_media,
              'products',
                case block.source_kind
                  when 'collection' then coalesce(
                    public.collection_public_locale(
                      collection.slug,
                      p_language_code,
                      p_currency_code,
                      block.product_limit,
                      0
                    ) -> 'page' -> 'items',
                    '[]'::jsonb
                  )
                  when 'campaign' then coalesce(
                    public.campaign_public_locale(
                      campaign.slug,
                      p_language_code,
                      p_currency_code,
                      block.product_limit,
                      0
                    ) -> 'page' -> 'items',
                    '[]'::jsonb
                  )
                  when 'curator' then coalesce(
                    public.curator_public(
                      block.curator_id,
                      p_language_code,
                      p_currency_code,
                      block.product_limit,
                      0
                    ) -> 'page' -> 'items',
                    '[]'::jsonb
                  )
                  when 'category' then coalesce(
                    public.catalog_search_locale(
                      p_language_code => p_language_code,
                      p_currency_code => p_currency_code,
                      p_category_slug => category.slug,
                      p_sort => 'trending',
                      p_limit => block.product_limit
                    ) -> 'items',
                    '[]'::jsonb
                  )
                  when 'tag' then coalesce(
                    public.catalog_search_locale(
                      p_language_code => p_language_code,
                      p_currency_code => p_currency_code,
                      p_tag_slug => tag.slug,
                      p_sort => 'trending',
                      p_limit => block.product_limit
                    ) -> 'items',
                    '[]'::jsonb
                  )
                  -- A query block is the one that keeps Home alive without
                  -- anyone editing it. `most_saved` and `biggest_discount` are
                  -- accepted by the column and served as `trending` until the
                  -- search function learns those sorts; answering with the
                  -- catalogue's best guess beats answering with nothing.
                  when 'query' then coalesce(
                    public.catalog_search_locale(
                      p_language_code => p_language_code,
                      p_currency_code => p_currency_code,
                      p_sort => case block.query_key
                        when 'newest' then 'newest'
                        else 'trending'
                      end,
                      p_limit => block.product_limit
                    ) -> 'items',
                    '[]'::jsonb
                  )
                  -- One product, carried in the same array shape as every
                  -- other block, so a client never branches on cardinality.
                  when 'product' then coalesce(
                    public.products_by_ids_locale(
                      array[block.product_id],
                      p_language_code
                    ),
                    '[]'::jsonb
                  )
                  -- A static block is an image and a destination. It has no
                  -- catalogue query behind it and renders what it was given.
                  else '[]'::jsonb
                end
            )
            order by block.sort_order, block.id
          )
          from public.homepage_blocks block
          join layout on layout.id = block.layout_id
          left join public.categories category
            on category.id = block.category_id
          left join public.collections collection
            on collection.id = block.collection_id
          left join public.product_campaigns campaign
            on campaign.id = block.campaign_id
          left join public.tags tag on tag.id = block.tag_id
          left join public.products product on product.id = block.product_id
          where block.is_visible
            and (block.starts_at is null or block.starts_at <= now())
            and (block.ends_at is null or block.ends_at > now())
        ),
        '[]'::jsonb
      ),
    'trending',
      public.trending_products_locale(
        p_language_code,
        p_currency_code,
        12,
        0
      ) -> 'items'
  );
$$;

grant execute on function public.home_sections_locale(text, text, text, uuid)
to anon, authenticated;
