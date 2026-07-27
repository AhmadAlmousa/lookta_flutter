-- Scheduled saved-search and watchlist delivery processors.
--
-- Mirrors supabase/schemas/04_functions.sql and
-- supabase/schemas/05_policies_and_grants.sql.

-- Scheduled monitoring evaluators.
--
-- Both processors are deliberately deduplicated at the database level rather
-- than in application code: `saved_search_deliveries` is keyed by search and
-- product, and `product_watchlist_deliveries` is keyed by item and a change
-- key that encodes the observed value. An unchanged condition therefore
-- cannot produce a second alert, however often the job runs.

create or replace function public.process_saved_search_deliveries()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  search record;
  new_products uuid[];
  created_notification uuid;
  delivered_count integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  for search in
    select
      saved.*,
      coalesce(owner.preferred_language, 'ar') as language_code
    from public.saved_searches saved
    join public.profiles owner on owner.id = saved.user_id
    where saved.is_active
      and owner.is_active
      and saved.next_evaluation_at <= now()
    order by saved.next_evaluation_at
    limit 200
  loop
    created_notification := null;

    select coalesce(array_agg(candidate.id), '{}'::uuid[])
    into new_products
    from (
      select (item ->> 'id')::uuid as id
      from jsonb_array_elements(
        public.catalog_search_locale(
          p_query => search.query,
          p_language_code => search.language_code,
          p_currency_code => search.currency_code,
          p_category_slug => search.filters ->> 'category',
          p_tag_slug => search.filters ->> 'tag',
          -- A monitor reports what is new, so the stored sort is ignored here.
          p_sort => 'newest',
          p_min_price => (search.filters ->> 'minPrice')::numeric,
          p_max_price => (search.filters ->> 'maxPrice')::numeric,
          p_min_curator_rating => (search.filters ->> 'rating')::numeric,
          p_limit => 24
        ) -> 'items'
      ) as item
    ) candidate
    where not exists (
      select 1
      from public.saved_search_deliveries delivery
      where delivery.saved_search_id = search.id
        and delivery.product_id = candidate.id
    );

    if array_length(new_products, 1) > 0 then
      -- A first run would otherwise announce the entire catalogue as "new",
      -- so it only records the baseline and starts reporting from the next.
      if search.last_evaluated_at is not null then
        insert into public.notifications (
          user_id,
          deduplication_key,
          kind,
          title,
          body,
          internal_path
        )
        values (
          search.user_id,
          'saved_search:' || search.id || ':' || new_products[1],
          'saved_search',
          search.name,
          array_length(new_products, 1) || ' new products match this search.',
          '/saved-searches'
        )
        on conflict do nothing
        returning id into created_notification;
      end if;

      insert into public.saved_search_deliveries (
        saved_search_id,
        product_id,
        notification_id
      )
      select search.id, candidate.product_id, created_notification
      from unnest(new_products) as candidate(product_id)
      on conflict do nothing;

      delivered_count := delivered_count + array_length(new_products, 1);
    end if;

    update public.saved_searches
    set
      last_evaluated_at = now(),
      next_evaluation_at =
        now() + make_interval(hours => search.digest_interval_hours),
      updated_at = now()
    where id = search.id;
  end loop;

  return delivered_count;
end;
$$;

create or replace function public.process_product_watchlists()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  watchlist record;
  item record;
  observed jsonb;
  change_key text;
  change_payload jsonb;
  created_notification uuid;
  delivered_count integer := 0;
begin
  if current_user not in ('postgres', 'service_role') then
    perform private.assert_administrator();
  end if;

  for watchlist in
    select list.*
    from public.product_watchlists list
    join public.profiles owner on owner.id = list.user_id
    where list.is_active
      and owner.is_active
      and list.next_check_at <= now()
    order by list.next_check_at
    limit 200
  loop
    for item in
      select * from public.product_watchlist_items
      where watchlist_id = watchlist.id
    loop
      created_notification := null;

      if item.product_id is not null then
        select jsonb_build_object(
          'price_amount', product.price_amount,
          'price_currency', product.price_currency,
          'is_available', product.status = 'approved',
          'has_promotion', exists (
            select 1
            from public.affiliate_promotions promotion
            where promotion.product_id = product.id
              and promotion.is_active
              and (promotion.ends_at is null or promotion.ends_at > now())
          )
        )
        into observed
        from public.products product
        where product.id = item.product_id;

        continue when observed is null or observed = item.baseline;

        -- A newly watched product has no baseline, so its current state is
        -- recorded silently instead of announced as a change.
        change_key := case
          when item.baseline = '{}'::jsonb then null
          when coalesce(item.baseline ->> 'is_available', '')
            is distinct from (observed ->> 'is_available')
            then 'availability:' || (observed ->> 'is_available')
          when coalesce(item.baseline ->> 'has_promotion', '')
            is distinct from (observed ->> 'has_promotion')
            then 'promotion:' || (observed ->> 'has_promotion')
          when coalesce(item.baseline ->> 'price_amount', '')
            is distinct from (observed ->> 'price_amount')
            then 'price:' || (observed ->> 'price_amount')
          else null
        end;
        change_payload := jsonb_build_object(
          'before', item.baseline,
          'after', observed
        );
      else
        -- One alert per run per category: an hourly check that finds several
        -- new products reports the newest and leaves the rest to the list.
        select jsonb_build_object('product_id', product.id)
        into observed
        from public.products product
        where product.category_id = item.category_id
          and product.status = 'approved'
          and product.approved_at > coalesce(
            (item.baseline ->> 'checked_at')::timestamptz,
            item.created_at
          )
        order by product.approved_at desc
        limit 1;

        change_key := case
          when observed is null then null
          else 'new_product:' || (observed ->> 'product_id')
        end;
        change_payload := coalesce(observed, '{}'::jsonb);
        observed := jsonb_build_object(
          'checked_at', to_char(now(), 'YYYY-MM-DD"T"HH24:MI:SSOF')
        );
      end if;

      if change_key is not null then
        insert into public.notifications (
          user_id,
          deduplication_key,
          kind,
          title,
          body,
          internal_path
        )
        values (
          watchlist.user_id,
          'watchlist:' || item.id || ':' || change_key,
          'watchlist',
          watchlist.name,
          'A watched item changed: ' || split_part(change_key, ':', 1) || '.',
          '/watchlists'
        )
        on conflict do nothing
        returning id into created_notification;

        insert into public.product_watchlist_deliveries (
          item_id,
          change_key,
          change_payload,
          notification_id
        )
        values (item.id, change_key, change_payload, created_notification)
        on conflict do nothing;

        delivered_count := delivered_count + 1;
      end if;

      -- The baseline advances whether or not an alert fired, so a change is
      -- reported once rather than on every subsequent run.
      update public.product_watchlist_items
      set baseline = observed
      where id = item.id;
    end loop;

    update public.product_watchlists
    set
      last_checked_at = now(),
      next_check_at = now() + interval '1 hour',
      updated_at = now()
    where id = watchlist.id;
  end loop;

  return delivered_count;
end;
$$;

grant execute on function public.process_saved_search_deliveries()
to service_role;
grant execute on function public.process_product_watchlists()
to service_role;

select cron.schedule(
  'lookta-saved-search-deliveries',
  '*/15 * * * *',
  'select public.process_saved_search_deliveries()'
);

select cron.schedule(
  'lookta-watchlist-deliveries',
  '5 * * * *',
  'select public.process_product_watchlists()'
);
