create or replace function private.outbound_interest_7d(
  p_product_id uuid
)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::integer
  from public.product_events event
  join public.products product on product.id = event.product_id
  where event.product_id = p_product_id
    and event.event_type = 'outbound_buy_tap'
    and event.occurred_at >= now() - interval '7 days'
    and product.status = 'approved';
$$;

create or replace function private.current_user_follows_curator(
  p_curator_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (select auth.uid()) is not null
    and exists (
      select 1
      from public.curator_follows follow
      where follow.curator_id = p_curator_id
        and follow.user_id = (select auth.uid())
    );
$$;

create or replace function public.product_card_locale(
  p_product_id uuid,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR'
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    'id', product.id,
    'slug', product.slug,
    'title', coalesce(translation.title, product.title_ar),
    'description',
      coalesce(translation.description, product.description_ar),
    'category_id', category.id,
    'category_name',
      coalesce(category_translation.name, category.default_name),
    'price_amount',
      case
        when product.price_currency = p_currency_code
          then product.price_amount
        when fx.rate is not null
          then round(product.price_amount * fx.rate, 2)
        else product.price_amount
      end,
    'price_currency',
      case
        when product.price_currency = p_currency_code or fx.rate is not null
          then p_currency_code
        else product.price_currency
      end,
    'positive_feedback_percent', product.positive_feedback_percent,
    'orders_30d', product.orders_30d,
    'curator_rating',
      coalesce(product.admin_rating_override, product.curator_rating),
    'discovery_score', product.discovery_score,
    'hero_image_url', hero.source_url,
    'hero_storage_path', hero.storage_path,
    'hero_crop', hero.crop_metadata,
    'tags', coalesce(tag.items, '[]'::jsonb)
  )
  from public.products product
  join public.categories category on category.id = product.category_id
  left join public.product_translations translation
    on translation.product_id = product.id
   and translation.language_code = p_language_code
  left join public.category_translations category_translation
    on category_translation.category_id = category.id
   and category_translation.language_code = p_language_code
  left join public.fx_rates fx
    on fx.base_currency = product.price_currency
   and fx.quote_currency = p_currency_code
   and fx.expires_at > now()
  left join lateral (
    select media.source_url, media.storage_path, media.crop_metadata
    from public.product_media media
    where media.product_id = product.id
      and not media.is_hidden
    order by media.is_hero desc, media.sort_order, media.id
    limit 1
  ) hero on true
  left join lateral (
    select jsonb_agg(tag.slug order by tag.slug) as items
    from public.product_tags membership
    join public.tags tag on tag.id = membership.tag_id
    where membership.product_id = product.id
  ) tag on true
  where product.id = p_product_id
    and product.status = 'approved';
$$;

create or replace function public.catalog_search_locale(
  p_query text default null,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_category_slug text default null,
  p_tag_slug text default null,
  p_sort text default 'trending',
  p_min_price numeric default null,
  p_max_price numeric default null,
  p_min_curator_rating numeric default null,
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  with candidates as (
    select
      product.id,
      product.approved_at,
      product.discovery_score,
      coalesce(product.admin_rating_override, product.curator_rating)
        as curator_rating,
      case
        when product.price_currency = p_currency_code
          then product.price_amount
        when fx.rate is not null
          then round(product.price_amount * fx.rate, 2)
        else null
      end as display_price,
      private.outbound_interest_7d(product.id) as outbound_count
    from public.products product
    join public.categories category on category.id = product.category_id
    left join public.product_translations translation
      on translation.product_id = product.id
     and translation.language_code = p_language_code
    left join public.category_translations category_translation
      on category_translation.category_id = category.id
     and category_translation.language_code = p_language_code
    left join public.fx_rates fx
      on fx.base_currency = product.price_currency
     and fx.quote_currency = p_currency_code
     and fx.expires_at > now()
    where product.status = 'approved'
      and category.is_visible
      and (
        nullif(trim(p_category_slug), '') is null
        or category.slug = lower(trim(p_category_slug))
      )
      and (
        nullif(trim(p_tag_slug), '') is null
        or exists (
          select 1
          from public.product_tags membership
          join public.tags tag on tag.id = membership.tag_id
          where membership.product_id = product.id
            and tag.slug = lower(trim(p_tag_slug))
        )
      )
      and (
        nullif(trim(p_query), '') is null
        or lower(
          coalesce(translation.title, product.title_ar) || ' ' ||
          coalesce(translation.description, product.description_ar) || ' ' ||
          coalesce(category_translation.name, category.default_name)
        ) like '%' || lower(trim(p_query)) || '%'
        or exists (
          select 1
          from public.product_tags membership
          join public.tags tag on tag.id = membership.tag_id
          where membership.product_id = product.id
            and lower(
              coalesce(
                tag.translations ->> p_language_code,
                tag.default_name
              )
            ) like '%' || lower(trim(p_query)) || '%'
        )
      )
      and (
        p_min_curator_rating is null
        or coalesce(product.admin_rating_override, product.curator_rating)
          >= p_min_curator_rating
      )
      and (
        p_min_price is null
        or (
          case
            when product.price_currency = p_currency_code
              then product.price_amount
            when fx.rate is not null
              then round(product.price_amount * fx.rate, 2)
            else null
          end
        ) >= p_min_price
      )
      and (
        p_max_price is null
        or (
          case
            when product.price_currency = p_currency_code
              then product.price_amount
            when fx.rate is not null
              then round(product.price_amount * fx.rate, 2)
            else null
          end
        ) <= p_max_price
      )
  ),
  ordered as (
    select
      candidate.id,
      row_number() over (
        order by
          case when p_sort = 'trending'
            then candidate.outbound_count end desc nulls last,
          case when p_sort = 'newest'
            then candidate.approved_at end desc nulls last,
          case when p_sort = 'priceLowToHigh'
            then candidate.display_price end asc nulls last,
          case when p_sort = 'priceHighToLow'
            then candidate.display_price end desc nulls last,
          case when p_sort = 'curatorRating'
            then candidate.curator_rating end desc nulls last,
          candidate.discovery_score desc,
          candidate.id
      ) as position
    from candidates candidate
  ),
  page as (
    select ordered.id, ordered.position
    from ordered
    order by ordered.position
    limit least(greatest(p_limit, 1), 48)
    offset greatest(p_offset, 0)
  )
  select jsonb_build_object(
    'items',
      coalesce(
        (
          select jsonb_agg(
            public.product_card_locale(
              page.id,
              p_language_code,
              p_currency_code
            )
            order by page.position
          )
          from page
        ),
        '[]'::jsonb
      ),
    'total_count', (select count(*) from candidates),
    'next_offset',
      case
        when greatest(p_offset, 0) + (select count(*) from page)
          < (select count(*) from candidates)
          then greatest(p_offset, 0) + (select count(*) from page)
        else null
      end
  );
$$;

create or replace function public.trending_products_locale(
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select public.catalog_search_locale(
    p_language_code => p_language_code,
    p_currency_code => p_currency_code,
    p_sort => 'trending',
    p_limit => p_limit,
    p_offset => p_offset
  );
$$;

create or replace function public.saved_products_locale(
  p_language_code text default 'ar',
  p_currency_code text default 'SAR'
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(
      public.product_card_locale(
        saved.product_id,
        p_language_code,
        p_currency_code
      )
      order by saved.created_at desc, saved.product_id
    ),
    '[]'::jsonb
  )
  from public.saved_products saved
  join public.products product on product.id = saved.product_id
  where saved.user_id = (select auth.uid())
    and product.status = 'approved';
$$;

-- Products from the curators the caller follows, newest approval first.
--
-- `security invoker`, like every other locale read: `curator_follows` is
-- owner-scoped by row-level security, so the server decides whose feed this
-- is and the function never filters by identity itself.
create or replace function public.following_feed_locale(
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(
      public.product_card_locale(
        feed.id,
        p_language_code,
        p_currency_code
      )
      order by feed.approved_at desc nulls last, feed.id
    ),
    '[]'::jsonb
  )
  from (
    select product.id, product.approved_at
    from public.products product
    join public.curator_follows follow
      on follow.curator_id = product.owner_id
    where product.status = 'approved'
    order by product.approved_at desc nulls last, product.id
    limit greatest(coalesce(p_limit, 12), 0)
    offset greatest(coalesce(p_offset, 0), 0)
  ) feed;
$$;

create or replace function public.category_facets_locale(
  p_category_slug text,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    'title', coalesce(translation.name, category.default_name),
    'description', coalesce(translation.description, ''),
    'avatar_url', null,
    'is_following', false,
    'page', public.catalog_search_locale(
      p_language_code => p_language_code,
      p_currency_code => p_currency_code,
      p_category_slug => category.slug,
      p_limit => p_limit,
      p_offset => p_offset
    ),
    'facets', jsonb_build_object(
      'tags',
        coalesce(
          (
            select jsonb_agg(
              jsonb_build_object(
                'slug', tag.slug,
                'name', coalesce(
                  tag.translations ->> p_language_code,
                  tag.default_name
                ),
                'count', membership.product_count
              )
              order by membership.product_count desc, tag.slug
            )
            from (
              select product_tag.tag_id, count(*) as product_count
              from public.product_tags product_tag
              join public.products product
                on product.id = product_tag.product_id
              where product.category_id = category.id
                and product.status = 'approved'
              group by product_tag.tag_id
            ) membership
            join public.tags tag on tag.id = membership.tag_id
          ),
          '[]'::jsonb
        ),
      'template_fields',
        coalesce(
          (
            select jsonb_agg(
              jsonb_build_object(
                'key', field.field_key,
                'label', coalesce(
                  field_translation.label,
                  field.default_label
                ),
                'type', field.field_type,
                'options', field.canonical_options,
                'unit', field.unit
              )
              order by field.sort_order, field.id
            )
            from public.templates template
            join public.template_fields field
              on field.template_id = template.id
             and field.is_filterable
            left join public.template_field_translations field_translation
              on field_translation.field_id = field.id
             and field_translation.language_code = p_language_code
            where template.category_id = category.id
              and template.is_active
              and template.archived_at is null
          ),
          '[]'::jsonb
        )
    )
  )
  from public.categories category
  left join public.category_translations translation
    on translation.category_id = category.id
   and translation.language_code = p_language_code
  where category.slug = lower(trim(p_category_slug))
    and category.is_visible;
$$;

create or replace function public.collection_public_locale(
  p_collection_slug text,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    'title', coalesce(
      collection.translations -> p_language_code ->> 'title',
      collection.translations ->> p_language_code,
      collection.default_title
    ),
    'description', coalesce(
      collection.translations -> p_language_code ->> 'description',
      collection.default_description
    ),
    'avatar_url', null,
    'is_following', false,
    'page', jsonb_build_object(
      'items',
        coalesce(
          (
            select jsonb_agg(
              public.product_card_locale(
                member.product_id,
                p_language_code,
                p_currency_code
              )
              order by member.sort_order, member.product_id
            )
            from (
              select item.product_id, item.sort_order
              from public.collection_products item
              join public.products product on product.id = item.product_id
              where item.collection_id = collection.id
                and product.status = 'approved'
              order by item.sort_order, item.product_id
              limit least(greatest(p_limit, 1), 48)
              offset greatest(p_offset, 0)
            ) member
          ),
          '[]'::jsonb
        ),
      'total_count',
        (
          select count(*)
          from public.collection_products item
          join public.products product on product.id = item.product_id
          where item.collection_id = collection.id
            and product.status = 'approved'
        ),
      'next_offset',
        case
          when greatest(p_offset, 0) + least(greatest(p_limit, 1), 48)
            < (
              select count(*)
              from public.collection_products item
              join public.products product on product.id = item.product_id
              where item.collection_id = collection.id
                and product.status = 'approved'
            )
            then greatest(p_offset, 0) + least(greatest(p_limit, 1), 48)
          else null
        end
    )
  )
  from public.collections collection
  where collection.slug = lower(trim(p_collection_slug))
    and collection.is_active
    and (collection.starts_at is null or collection.starts_at <= now())
    and (collection.ends_at is null or collection.ends_at > now());
$$;

create or replace function public.campaign_public_locale(
  p_campaign_slug text,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    -- The campaign identifier is public so a product opened from a campaign
    -- can carry that attribution into `affiliate-link`, which accepts only the
    -- identifier and re-checks publication and membership itself.
    'id', campaign.id,
    'title', coalesce(
      campaign.translations -> p_language_code ->> 'title',
      campaign.translations ->> p_language_code,
      campaign.default_title
    ),
    'description', coalesce(
      campaign.translations -> p_language_code ->> 'description',
      campaign.default_description
    ),
    'avatar_url', null,
    'is_following', false,
    'page', jsonb_build_object(
      'items',
        coalesce(
          (
            select jsonb_agg(
              public.product_card_locale(
                member.product_id,
                p_language_code,
                p_currency_code
              )
              order by member.sort_order, member.product_id
            )
            from (
              select item.product_id, item.sort_order
              from public.product_campaign_items item
              join public.products product on product.id = item.product_id
              where item.campaign_id = campaign.id
                and product.status = 'approved'
              order by item.sort_order, item.product_id
              limit least(greatest(p_limit, 1), 48)
              offset greatest(p_offset, 0)
            ) member
          ),
          '[]'::jsonb
        ),
      'total_count',
        (
          select count(*)
          from public.product_campaign_items item
          join public.products product on product.id = item.product_id
          where item.campaign_id = campaign.id
            and product.status = 'approved'
        ),
      'next_offset',
        case
          when greatest(p_offset, 0) + least(greatest(p_limit, 1), 48)
            < (
              select count(*)
              from public.product_campaign_items item
              join public.products product on product.id = item.product_id
              where item.campaign_id = campaign.id
                and product.status = 'approved'
            )
            then greatest(p_offset, 0) + least(greatest(p_limit, 1), 48)
          else null
        end
    )
  )
  from public.product_campaigns campaign
  where campaign.slug = lower(trim(p_campaign_slug))
    and campaign.status = 'published'
    and (campaign.starts_at is null or campaign.starts_at <= now())
    and (campaign.ends_at is null or campaign.ends_at > now());
$$;

create or replace function public.curator_public(
  p_curator_id uuid,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 12,
  p_offset integer default 0
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    'title', curator.display_name,
    'description', coalesce(curator.bio, ''),
    'avatar_url', curator.avatar_url,
    'is_following', private.current_user_follows_curator(curator.id),
    'page', jsonb_build_object(
      'items',
        coalesce(
          (
            select jsonb_agg(
              public.product_card_locale(
                member.id,
                p_language_code,
                p_currency_code
              )
              order by member.discovery_score desc, member.id
            )
            from (
              select product.id, product.discovery_score
              from public.products product
              where product.owner_id = curator.id
                and product.status = 'approved'
              order by product.discovery_score desc, product.id
              limit least(greatest(p_limit, 1), 48)
              offset greatest(p_offset, 0)
            ) member
          ),
          '[]'::jsonb
        ),
      'total_count',
        (
          select count(*)
          from public.products product
          where product.owner_id = curator.id
            and product.status = 'approved'
        ),
      'next_offset',
        case
          when greatest(p_offset, 0) + least(greatest(p_limit, 1), 48)
            < (
              select count(*)
              from public.products product
              where product.owner_id = curator.id
                and product.status = 'approved'
            )
            then greatest(p_offset, 0) + least(greatest(p_limit, 1), 48)
          else null
        end
    )
  )
  from public.profiles curator
  where curator.id = p_curator_id
    and curator.is_active
    and curator.is_public
    and curator.role in ('curator', 'administrator');
$$;

create or replace function public.home_sections_locale(
  p_language_code text default 'ar',
  p_currency_code text default 'SAR'
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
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
            order by category.sort_order, category.id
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
              'id', section.id,
              'title', coalesce(
                section.translations -> p_language_code ->> 'title',
                section.translations ->> p_language_code,
                section.default_title
              ),
              'description', coalesce(
                section.translations -> p_language_code ->> 'description',
                ''
              ),
              'kind', section.section_type,
              'destination',
                case
                  when section.section_type = 'curator'
                    and collection.created_by is not null
                    then '/creator/' || collection.created_by::text
                  when section.category_id is not null
                    then '/category/' || category.slug
                  when section.collection_id is not null
                    then '/collection/' || collection.slug
                  else null
                end,
              'products',
                case
                  when section.collection_id is not null
                    then coalesce(
                      public.collection_public_locale(
                        collection.slug,
                        p_language_code,
                        p_currency_code,
                        section.product_limit,
                        0
                      ) -> 'page' -> 'items',
                      '[]'::jsonb
                    )
                  else public.catalog_search_locale(
                    p_language_code => p_language_code,
                    p_currency_code => p_currency_code,
                    p_category_slug => category.slug,
                    p_sort => case
                      when section.section_type = 'product_grid'
                        then 'newest'
                      else 'trending'
                    end,
                    p_limit => section.product_limit
                  ) -> 'items'
                end
            )
            order by section.sort_order, section.id
          )
          from public.homepage_sections section
          left join public.categories category
            on category.id = section.category_id
          left join public.collections collection
            on collection.id = section.collection_id
          where section.is_active
            and (section.starts_at is null or section.starts_at <= now())
            and (section.ends_at is null or section.ends_at > now())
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

-- Localized, currency-aware product detail for the public product page.
--
-- Replaces the earlier two-argument version. The currency argument was added
-- as a drop-and-replace rather than a defaulted overload because two
-- `product_detail_locale` functions differing only by a defaulted trailing
-- argument make every two-argument call ambiguous.
create or replace function public.product_detail_locale(
  p_slug text,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR'
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select jsonb_build_object(
    'id', product.id,
    'slug', product.slug,
    'title', coalesce(translation.title, product.title_ar),
    'description', coalesce(translation.description, product.description_ar),
    'editorial_reason',
      coalesce(translation.editorial_reason, product.editorial_reason_ar),
    'pros', coalesce(translation.pros, product.pros),
    'cons', coalesce(translation.cons, product.cons),
    'use_cases', coalesce(translation.use_cases, product.use_cases),
    'price_amount',
      case
        when product.price_currency = p_currency_code
          then product.price_amount
        when fx.rate is not null
          then round(product.price_amount * fx.rate, 2)
        else product.price_amount
      end,
    'price_currency',
      case
        when product.price_currency = p_currency_code or fx.rate is not null
          then p_currency_code
        else product.price_currency
      end,
    -- The spread, converted on the same terms as the headline. Published only
    -- when the options actually differ: a product whose every option costs the
    -- same has a price, not a range, and rendering "$76 – $76" would invent a
    -- choice the shopper does not have.
    'price_low',
      case
        when product.variant_price_low is null
          or product.variant_price_low = product.variant_price_high
          then null
        when product.price_currency = p_currency_code
          then product.variant_price_low
        when fx.rate is not null
          then round(product.variant_price_low * fx.rate, 2)
        else product.variant_price_low
      end,
    'price_high',
      case
        when product.variant_price_high is null
          or product.variant_price_low = product.variant_price_high
          then null
        when product.price_currency = p_currency_code
          then product.variant_price_high
        when fx.rate is not null
          then round(product.variant_price_high * fx.rate, 2)
        else product.variant_price_high
      end,
    'positive_feedback_percent', product.positive_feedback_percent,
    'orders_30d', product.orders_30d,
    'avg_evaluation_rating', product.avg_evaluation_rating,
    'evaluation_count', product.evaluation_count,
    'curator_rating',
      coalesce(product.admin_rating_override, product.curator_rating),
    'shop_name', product.source_shop_name,
    'category', jsonb_build_object(
      'id', category.id,
      'slug', category.slug,
      'name',
        coalesce(category_translation.name, category.default_name)
    ),
    -- Null when the owner's profile is not publicly readable. Attribution is
    -- the curator's to publish; the product is the catalogue's, so a private
    -- curator must not take an approved product off the public site with it.
    'curator',
      case
        when owner.id is null then null
        else jsonb_build_object(
          'id', owner.id,
          'display_name', owner.display_name,
          'avatar_url', owner.avatar_url
        )
      end,
    'media', coalesce(media.items, '[]'::jsonb),
    'variants', coalesce(variant.items, '[]'::jsonb),
    'specifications', coalesce(specification.items, '[]'::jsonb),
    'tags', coalesce(tag.items, '[]'::jsonb)
  )
  from public.products product
  join public.categories category on category.id = product.category_id
  left join public.profiles owner on owner.id = product.owner_id
  left join public.product_translations translation
    on translation.product_id = product.id
   and translation.language_code = p_language_code
  left join public.category_translations category_translation
    on category_translation.category_id = category.id
   and category_translation.language_code = p_language_code
  left join public.fx_rates fx
    on fx.base_currency = product.price_currency
   and fx.quote_currency = p_currency_code
   and fx.expires_at > now()
  -- The frozen `ali_product_snapshots` row is deliberately not joined here.
  -- It is owner/admin-only (it carries the raw provider payload), so an
  -- anonymous caller of this `security invoker` function would silently read
  -- nulls. The price-drop comparison is returned by `ali-live` instead, which
  -- runs with service-role access and already owns live market context.
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'id', item.id,
        'type', item.media_type,
        'url', item.source_url,
        'storage_path', item.storage_path,
        'is_hero', item.is_hero,
        'crop', item.crop_metadata,
        'provenance', item.provenance
      )
      order by item.sort_order, item.id
    ) as items
    from public.product_media item
    where item.product_id = product.id
      -- A hidden image is withheld rather than deleted, so it is the read
      -- model that has to skip it; the row is still there for the editor.
      and not item.is_hidden
  ) media on true
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'id', item.id,
        'label', coalesce(
          item.translated_labels ->> p_language_code,
          item.default_label
        ),
        'image_url', item.image_url,
        'price_amount',
          case
            when item.price_amount is null then null
            when item.price_currency = p_currency_code
              then item.price_amount
            when variant_fx.rate is not null
              then round(item.price_amount * variant_fx.rate, 2)
            else item.price_amount
          end,
        'price_currency',
          case
            when item.price_currency = p_currency_code
              or variant_fx.rate is not null
              then p_currency_code
            else item.price_currency
          end,
        'is_available', item.is_available
      )
      order by item.sort_order, item.id
    ) as items
    from public.product_variants item
    left join public.fx_rates variant_fx
      on variant_fx.base_currency = item.price_currency
     and variant_fx.quote_currency = p_currency_code
     and variant_fx.expires_at > now()
    where item.product_id = product.id
  ) variant on true
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'key', field.field_key,
        'label', coalesce(field_translation.label, field.default_label),
        'value', item.canonical_value,
        'unit', field.unit
      )
      order by field.sort_order, field.id
    ) as items
    from public.product_specs item
    join public.template_fields field on field.id = item.field_id
    left join public.template_field_translations field_translation
      on field_translation.field_id = field.id
     and field_translation.language_code = p_language_code
    where item.product_id = product.id
  ) specification on true
  left join lateral (
    select jsonb_agg(
      jsonb_build_object(
        'slug', item.slug,
        'name', coalesce(
          item.translations ->> p_language_code,
          item.default_name
        )
      )
      order by item.default_name
    ) as items
    from public.product_tags membership
    join public.tags item on item.id = membership.tag_id
    where membership.product_id = product.id
  ) tag on true
  where product.slug = p_slug
    and product.status = 'approved';
$$;

-- Approved Lookta products related to `p_product_id`, for the product-page
-- rail. Related products are always internal catalogue entries, never
-- provider recommendations.
create or replace function public.related_products_locale(
  p_product_id uuid,
  p_language_code text default 'ar',
  p_currency_code text default 'SAR',
  p_limit integer default 8
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    (
      select jsonb_agg(
        public.product_card_locale(
          related.id,
          p_language_code,
          p_currency_code
        )
        order by related.position
      )
      from (
        select
          candidate.id,
          row_number() over (
            order by
              candidate.is_discovery_pinned desc,
              candidate.discovery_score desc,
              candidate.id
          ) as position
        from public.products candidate
        where candidate.status = 'approved'
          and candidate.id <> p_product_id
          and candidate.category_id = (
            select category_id
            from public.products
            where id = p_product_id
              and status = 'approved'
          )
        limit least(greatest(p_limit, 1), 24)
      ) related
    ),
    '[]'::jsonb
  );
$$;
