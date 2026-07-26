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
