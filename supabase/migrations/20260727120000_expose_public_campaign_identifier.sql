-- Expose the campaign identifier in the public campaign read model.
--
-- A product opened from a campaign must carry that attribution through the
-- product page into `affiliate-link`, which accepts only the campaign
-- identifier and re-checks publication and membership itself. Mirrors the
-- same change in `supabase/schemas/04_public_discovery.sql`.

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
