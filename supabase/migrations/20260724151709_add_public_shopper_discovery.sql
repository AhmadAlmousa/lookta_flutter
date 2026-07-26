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
    select media.source_url, media.storage_path
    from public.product_media media
    where media.product_id = product.id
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


revoke all on function private.outbound_interest_7d(uuid)
from public, anon, authenticated;
grant execute on function private.outbound_interest_7d(uuid)
to anon, authenticated;
revoke all on function private.current_user_follows_curator(uuid)
from public, anon, authenticated;
grant execute on function private.current_user_follows_curator(uuid)
to anon, authenticated;

revoke all on function public.product_card_locale(uuid, text, text)
from public, anon, authenticated;
revoke all on function public.catalog_search_locale(
  text,
  text,
  text,
  text,
  text,
  text,
  numeric,
  numeric,
  numeric,
  integer,
  integer
)
from public, anon, authenticated;
revoke all on function public.trending_products_locale(
  text,
  text,
  integer,
  integer
)
from public, anon, authenticated;
revoke all on function public.saved_products_locale(text, text)
from public, anon, authenticated;
revoke all on function public.category_facets_locale(
  text,
  text,
  text,
  integer,
  integer
)
from public, anon, authenticated;
revoke all on function public.collection_public_locale(
  text,
  text,
  text,
  integer,
  integer
)
from public, anon, authenticated;
revoke all on function public.campaign_public_locale(
  text,
  text,
  text,
  integer,
  integer
)
from public, anon, authenticated;
revoke all on function public.curator_public(
  uuid,
  text,
  text,
  integer,
  integer
)
from public, anon, authenticated;
revoke all on function public.home_sections_locale(text, text)
from public, anon, authenticated;

grant execute on function public.product_card_locale(uuid, text, text)
to anon, authenticated;
grant execute on function public.catalog_search_locale(
  text,
  text,
  text,
  text,
  text,
  text,
  numeric,
  numeric,
  numeric,
  integer,
  integer
)
to anon, authenticated;
grant execute on function public.trending_products_locale(
  text,
  text,
  integer,
  integer
)
to anon, authenticated;
grant execute on function public.saved_products_locale(text, text)
to authenticated;
grant execute on function public.category_facets_locale(
  text,
  text,
  text,
  integer,
  integer
)
to anon, authenticated;
grant execute on function public.collection_public_locale(
  text,
  text,
  text,
  integer,
  integer
)
to anon, authenticated;
grant execute on function public.campaign_public_locale(
  text,
  text,
  text,
  integer,
  integer
)
to anon, authenticated;
grant execute on function public.curator_public(
  uuid,
  text,
  text,
  integer,
  integer
)
to anon, authenticated;
grant execute on function public.home_sections_locale(text, text)
to anon, authenticated;
