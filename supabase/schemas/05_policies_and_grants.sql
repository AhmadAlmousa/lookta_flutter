alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.category_translations enable row level security;
alter table public.templates enable row level security;
alter table public.template_translations enable row level security;
alter table public.template_fields enable row level security;
alter table public.template_field_translations enable row level security;
alter table public.products enable row level security;
alter table public.product_translations enable row level security;
alter table public.product_specs enable row level security;
alter table public.product_media enable row level security;
alter table public.product_variants enable row level security;
alter table public.product_revisions enable row level security;
alter table public.tags enable row level security;
alter table public.product_tags enable row level security;
alter table public.collections enable row level security;
alter table public.collection_products enable row level security;
alter table public.homepage_sections enable row level security;
alter table public.homepage_layouts enable row level security;
alter table public.homepage_blocks enable row level security;
alter table public.ali_source_categories enable row level security;
alter table public.saved_products enable row level security;
alter table public.curator_follows enable row level security;
alter table public.product_campaigns enable row level security;
alter table public.product_campaign_items enable row level security;
alter table public.comparison_workspaces enable row level security;
alter table public.comparison_workspace_items enable row level security;
alter table public.ali_product_snapshots enable row level security;
alter table public.ali_product_observations enable row level security;
alter table public.ali_market_snapshots enable row level security;
alter table public.ali_product_availability_state enable row level security;
alter table public.product_live_cache enable row level security;
alter table public.affiliate_promotions enable row level security;
alter table public.affiliate_link_cache enable row level security;
alter table public.affiliate_clicks enable row level security;
alter table public.affiliate_orders enable row level security;
alter table public.affiliate_order_status_history enable row level security;
alter table public.affiliate_order_sync_state enable row level security;
alter table public.smart_match_cache enable row level security;
alter table public.product_events enable row level security;
alter table public.page_events enable row level security;
alter table public.notifications enable row level security;
alter table public.push_tokens enable row level security;
alter table public.notification_campaigns enable row level security;
alter table public.saved_searches enable row level security;
alter table public.saved_search_deliveries enable row level security;
alter table public.product_watchlists enable row level security;
alter table public.product_watchlist_items enable row level security;
alter table public.product_watchlist_deliveries enable row level security;
alter table public.affiliate_data_alerts enable row level security;
alter table public.analytics_report_subscriptions enable row level security;
alter table public.app_settings enable row level security;
alter table public.app_config enable row level security;
alter table public.fx_rates enable row level security;
alter table public.ui_translations enable row level security;
alter table public.translation_runs enable row level security;
alter table public.job_runs enable row level security;
alter table public.audit_events enable row level security;

create policy "profiles_public_or_self_read"
on public.profiles
for select
to anon, authenticated
using (
  (
    is_active
    and is_public
    and role in ('curator', 'administrator')
  )
  or id = (select auth.uid())
  or private.is_administrator()
);

create policy "profiles_self_update"
on public.profiles
for update
to authenticated
using (id = (select auth.uid()) and is_active)
with check (id = (select auth.uid()) and is_active);

create policy "profiles_admin_all"
on public.profiles
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "categories_public_read"
on public.categories
for select
to anon, authenticated
using (is_visible or private.is_administrator());

create policy "categories_admin_all"
on public.categories
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "category_translations_public_read"
on public.category_translations
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.categories category
    where category.id = category_id
      and category.is_visible
  )
  or private.is_administrator()
);

create policy "category_translations_admin_all"
on public.category_translations
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "templates_active_read"
on public.templates
for select
to anon, authenticated
using (
  (is_active and archived_at is null)
  or private.is_administrator()
);

create policy "templates_admin_all"
on public.templates
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "template_translations_active_read"
on public.template_translations
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.templates template
    where template.id = template_id
      and template.is_active
      and template.archived_at is null
  )
  or private.is_administrator()
);

create policy "template_translations_admin_all"
on public.template_translations
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "template_fields_active_read"
on public.template_fields
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.templates template
    where template.id = template_id
      and template.is_active
      and template.archived_at is null
  )
  or private.is_administrator()
);

create policy "template_fields_admin_all"
on public.template_fields
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "template_field_translations_active_read"
on public.template_field_translations
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.template_fields field
    join public.templates template on template.id = field.template_id
    where field.id = field_id
      and template.is_active
      and template.archived_at is null
  )
  or private.is_administrator()
);

create policy "template_field_translations_admin_all"
on public.template_field_translations
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "products_public_or_owned_read"
on public.products
for select
to anon, authenticated
using (
  status = 'approved'
  or owner_id = (select auth.uid())
  or private.is_administrator()
);

create policy "products_admin_all"
on public.products
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

-- A curator may remove their own draft, and nothing else.
--
-- Only `draft` and `rejected` qualify: anything published or awaiting review
-- is not the curator's alone to destroy. Everything a draft can accumulate
-- either cascades or detaches, so the delete succeeds and the click history it
-- may have gathered survives it, still naming the provider product it was for.
create policy "products_owner_delete_unpublished"
on public.products
for delete
to authenticated
using (
  owner_id = (select auth.uid())
  and status in ('draft', 'rejected')
  and private.current_role() = 'curator'
);

create policy "product_translations_visible_read"
on public.product_translations
for select
to anon, authenticated
using (
  exists (
    select 1 from public.products product
    where product.id = product_id
  )
);

create policy "product_translations_admin_all"
on public.product_translations
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_specs_visible_read"
on public.product_specs
for select
to anon, authenticated
using (
  exists (
    select 1 from public.products product
    where product.id = product_id
  )
);

create policy "product_specs_admin_all"
on public.product_specs
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_media_visible_read"
on public.product_media
for select
to anon, authenticated
using (
  exists (
    select 1 from public.products product
    where product.id = product_id
  )
);

create policy "product_media_admin_all"
on public.product_media
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_variants_visible_read"
on public.product_variants
for select
to anon, authenticated
using (
  exists (
    select 1 from public.products product
    where product.id = product_id
  )
);

create policy "product_variants_admin_all"
on public.product_variants
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_revisions_owned_read"
on public.product_revisions
for select
to authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and (
        product.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "product_revisions_admin_all"
on public.product_revisions
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "tags_public_read"
on public.tags
for select
to anon, authenticated
using (true);

create policy "tags_admin_all"
on public.tags
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_tags_visible_read"
on public.product_tags
for select
to anon, authenticated
using (
  exists (
    select 1 from public.products product
    where product.id = product_id
  )
);

create policy "product_tags_admin_all"
on public.product_tags
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "collections_public_read"
on public.collections
for select
to anon, authenticated
using (
  (
    is_active
    and (starts_at is null or starts_at <= now())
    and (ends_at is null or ends_at > now())
  )
  or private.is_administrator()
);

create policy "collections_admin_all"
on public.collections
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "collection_products_public_read"
on public.collection_products
for select
to anon, authenticated
using (
  (
    exists (
      select 1 from public.collections collection
      where collection.id = collection_id
    )
    and exists (
      select 1 from public.products product
      where product.id = product_id
        and product.status = 'approved'
    )
  )
  or private.is_administrator()
);

create policy "collection_products_admin_all"
on public.collection_products
for all
to authenticated
using (private.is_administrator())
with check (
  private.is_administrator()
  and exists (
    select 1 from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
);

create policy "homepage_sections_public_read"
on public.homepage_sections
for select
to anon, authenticated
using (
  (
    is_active
    and (starts_at is null or starts_at <= now())
    and (ends_at is null or ends_at > now())
  )
  or private.is_administrator()
);

create policy "homepage_sections_admin_all"
on public.homepage_sections
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

-- A shopper reads the published revision and nothing else. Draft and archived
-- layouts are an administrator's working state, and a draft is precisely the
-- thing that must not be visible: the whole point of publishing separately is
-- that a half-finished Home never reaches anyone.
create policy "homepage_layouts_public_read"
on public.homepage_layouts
for select
to anon, authenticated
using (status = 'published' or private.is_administrator());

create policy "homepage_layouts_admin_all"
on public.homepage_layouts
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

-- The block's own schedule is enforced here as well as in the read function,
-- the way `homepage_sections` already does it: the function decides what to
-- compose, and the policy decides what may be seen at all.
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

create policy "homepage_blocks_admin_all"
on public.homepage_blocks
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "ali_source_categories_admin_all"
on public.ali_source_categories
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "saved_products_owner_all"
on public.saved_products
for all
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
);

create policy "saved_products_admin_read"
on public.saved_products
for select
to authenticated
using (private.is_administrator());

create policy "curator_follows_owner_all"
on public.curator_follows
for all
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.profiles curator
    where curator.id = curator_id
      and curator.role in ('curator', 'administrator')
      and curator.is_active
      and curator.is_public
  )
);

create policy "curator_follows_admin_read"
on public.curator_follows
for select
to authenticated
using (private.is_administrator());

create policy "product_campaigns_public_or_owned_read"
on public.product_campaigns
for select
to anon, authenticated
using (
  (
    status = 'published'
    and (starts_at is null or starts_at <= now())
    and (ends_at is null or ends_at > now())
  )
  or owner_id = (select auth.uid())
  or private.is_administrator()
);

create policy "product_campaigns_owner_draft_all"
on public.product_campaigns
for all
to authenticated
using (
  owner_id = (select auth.uid())
  and status = 'draft'
  and private.current_role() = 'curator'
)
with check (
  owner_id = (select auth.uid())
  and status = 'draft'
  and private.current_role() = 'curator'
);

create policy "product_campaigns_admin_all"
on public.product_campaigns
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_campaign_items_visible_read"
on public.product_campaign_items
for select
to anon, authenticated
using (
  (
    exists (
      select 1 from public.product_campaigns campaign
      where campaign.id = campaign_id
    )
    and exists (
      select 1 from public.products product
      where product.id = product_id
        and product.status = 'approved'
    )
  )
  or private.is_administrator()
);

create policy "product_campaign_items_owner_draft_all"
on public.product_campaign_items
for all
to authenticated
using (
  exists (
    select 1
    from public.product_campaigns campaign
    where campaign.id = campaign_id
      and campaign.owner_id = (select auth.uid())
      and campaign.status = 'draft'
  )
)
with check (
  exists (
    select 1
    from public.product_campaigns campaign
    where campaign.id = campaign_id
      and campaign.owner_id = (select auth.uid())
      and campaign.status = 'draft'
  )
  and exists (
    select 1 from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
);

create policy "product_campaign_items_admin_all"
on public.product_campaign_items
for all
to authenticated
using (private.is_administrator())
with check (
  private.is_administrator()
  and exists (
    select 1 from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
);

create policy "comparison_workspaces_owner_all"
on public.comparison_workspaces
for all
to authenticated
using (owner_id = (select auth.uid()) or private.is_administrator())
with check (owner_id = (select auth.uid()) or private.is_administrator());

create policy "comparison_workspace_items_owner_all"
on public.comparison_workspace_items
for all
to authenticated
using (
  exists (
    select 1
    from public.comparison_workspaces workspace
    where workspace.id = workspace_id
      and (
        workspace.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
)
with check (
  exists (
    select 1
    from public.comparison_workspaces workspace
    where workspace.id = workspace_id
      and (
        workspace.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "ali_product_snapshots_owner_or_admin_read"
on public.ali_product_snapshots
for select
to authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and (
        product.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "ali_product_snapshots_admin_all"
on public.ali_product_snapshots
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "ali_product_observations_owner_or_admin_read"
on public.ali_product_observations
for select
to authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and (
        product.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "ali_product_observations_admin_all"
on public.ali_product_observations
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "ali_market_snapshots_public_read"
on public.ali_market_snapshots
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
  or private.is_administrator()
);

create policy "ali_market_snapshots_admin_all"
on public.ali_market_snapshots
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "ali_availability_public_read"
on public.ali_product_availability_state
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
  or private.is_administrator()
);

create policy "ali_availability_admin_all"
on public.ali_product_availability_state
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_live_cache_public_read"
on public.product_live_cache
for select
to anon, authenticated
using (
  expires_at > now()
  and exists (
    select 1
    from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
);

create policy "product_live_cache_admin_all"
on public.product_live_cache
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_promotions_public_read"
on public.affiliate_promotions
for select
to anon, authenticated
using (
  is_active
  and (starts_at is null or starts_at <= now())
  and (ends_at is null or ends_at > now())
  and exists (
    select 1
    from public.products product
    where product.id = product_id
      and product.status = 'approved'
  )
);

create policy "affiliate_promotions_admin_all"
on public.affiliate_promotions
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_link_cache_admin_all"
on public.affiliate_link_cache
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_clicks_owner_read"
on public.affiliate_clicks
for select
to authenticated
using (
  user_id = (select auth.uid())
  or private.is_administrator()
);

create policy "affiliate_clicks_admin_all"
on public.affiliate_clicks
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_orders_admin_all"
on public.affiliate_orders
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_order_history_admin_all"
on public.affiliate_order_status_history
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_sync_state_admin_all"
on public.affiliate_order_sync_state
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "smart_match_cache_owner_or_admin_read"
on public.smart_match_cache
for select
to authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and (
        product.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "smart_match_cache_admin_all"
on public.smart_match_cache
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_events_owner_or_admin_read"
on public.product_events
for select
to authenticated
using (
  user_id = (select auth.uid())
  or private.is_administrator()
);

create policy "product_events_admin_all"
on public.product_events
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "page_events_owner_or_admin_read"
on public.page_events
for select
to authenticated
using (
  user_id = (select auth.uid())
  or private.is_administrator()
);

create policy "page_events_admin_all"
on public.page_events
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "notifications_owner_read"
on public.notifications
for select
to authenticated
using (user_id = (select auth.uid()));

create policy "notifications_owner_update"
on public.notifications
for update
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "notifications_admin_all"
on public.notifications
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "push_tokens_owner_all"
on public.push_tokens
for all
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "push_tokens_admin_read"
on public.push_tokens
for select
to authenticated
using (private.is_administrator());

create policy "notification_campaigns_admin_all"
on public.notification_campaigns
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "saved_searches_owner_all"
on public.saved_searches
for all
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "saved_searches_admin_read"
on public.saved_searches
for select
to authenticated
using (private.is_administrator());

create policy "saved_search_deliveries_owner_read"
on public.saved_search_deliveries
for select
to authenticated
using (
  exists (
    select 1 from public.saved_searches search
    where search.id = saved_search_id
      and (
        search.user_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "saved_search_deliveries_admin_all"
on public.saved_search_deliveries
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "product_watchlists_owner_all"
on public.product_watchlists
for all
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "product_watchlists_admin_read"
on public.product_watchlists
for select
to authenticated
using (private.is_administrator());

create policy "product_watchlist_items_owner_all"
on public.product_watchlist_items
for all
to authenticated
using (
  exists (
    select 1 from public.product_watchlists watchlist
    where watchlist.id = watchlist_id
      and watchlist.user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1 from public.product_watchlists watchlist
    where watchlist.id = watchlist_id
      and watchlist.user_id = (select auth.uid())
  )
);

create policy "product_watchlist_items_admin_read"
on public.product_watchlist_items
for select
to authenticated
using (private.is_administrator());

create policy "product_watchlist_deliveries_owner_read"
on public.product_watchlist_deliveries
for select
to authenticated
using (
  exists (
    select 1
    from public.product_watchlist_items item
    join public.product_watchlists watchlist
      on watchlist.id = item.watchlist_id
    where item.id = item_id
      and (
        watchlist.user_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "product_watchlist_deliveries_admin_all"
on public.product_watchlist_deliveries
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "affiliate_data_alerts_owner_or_admin_read"
on public.affiliate_data_alerts
for select
to authenticated
using (
  exists (
    select 1
    from public.products product
    where product.id = product_id
      and (
        product.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "affiliate_data_alerts_admin_all"
on public.affiliate_data_alerts
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "analytics_report_subscriptions_admin_all"
on public.analytics_report_subscriptions
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "app_settings_public_read"
on public.app_settings
for select
to anon, authenticated
using (true);

create policy "app_settings_admin_all"
on public.app_settings
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "app_config_public_read"
on public.app_config
for select
to anon, authenticated
using (is_public or private.is_administrator());

create policy "app_config_admin_all"
on public.app_config
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "fx_rates_fresh_read"
on public.fx_rates
for select
to anon, authenticated
using (expires_at > now() or private.is_administrator());

create policy "fx_rates_admin_all"
on public.fx_rates
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "ui_translations_public_read"
on public.ui_translations
for select
to anon, authenticated
using (true);

create policy "ui_translations_admin_all"
on public.ui_translations
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "translation_runs_admin_all"
on public.translation_runs
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "job_runs_admin_all"
on public.job_runs
for all
to authenticated
using (private.is_administrator())
with check (private.is_administrator());

create policy "audit_events_admin_read"
on public.audit_events
for select
to authenticated
using (private.is_administrator());

create policy "audit_events_admin_insert"
on public.audit_events
for insert
to authenticated
with check (private.is_administrator());

create policy "product_media_public_storage_read"
on storage.objects
for select
to anon, authenticated
using (
  bucket_id = 'product-media'
  and exists (
    select 1
    from public.product_media media
    join public.products product on product.id = media.product_id
    where media.storage_path = name
      and product.status = 'approved'
  )
);

-- The public policy above only covers an approved product, so without this a
-- curator could upload an image and then never see it: signing a URL needs
-- select on the object, and a draft is by definition not approved yet. It is
-- scoped by ownership rather than by `can_edit_product` so a submitted or
-- published product still renders in the read-only editor.
create policy "product_media_owner_storage_read"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'product-media'
  and exists (
    select 1
    from public.products product
    where product.id::text = (storage.foldername(name))[1]
      and (
        product.owner_id = (select auth.uid())
        or private.is_administrator()
      )
  )
);

create policy "product_media_owner_storage_insert"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'product-media'
  and (storage.foldername(name))[1] ~ '^[0-9a-f-]{36}$'
  and exists (
    select 1
    from public.products product
    where product.id::text = (storage.foldername(name))[1]
      and private.can_edit_product(product)
  )
);

create policy "product_media_owner_storage_update"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'product-media'
  and exists (
    select 1
    from public.products product
    where product.id::text = (storage.foldername(name))[1]
      and private.can_edit_product(product)
  )
)
with check (
  bucket_id = 'product-media'
  and exists (
    select 1
    from public.products product
    where product.id::text = (storage.foldername(name))[1]
      and private.can_edit_product(product)
  )
);

create policy "product_media_owner_storage_delete"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'product-media'
  and exists (
    select 1
    from public.products product
    where product.id::text = (storage.foldername(name))[1]
      and private.can_edit_product(product)
  )
);

revoke all on schema private from public, anon, authenticated;
grant usage on schema private to anon, authenticated;

revoke execute on all functions in schema private
from public, anon, authenticated;
grant execute on function private.current_role()
to anon, authenticated;
grant execute on function private.is_administrator()
to anon, authenticated;
grant execute on function private.is_curator_or_administrator()
to authenticated;
grant execute on function private.can_edit_product(public.products)
to authenticated;
-- These five back check constraints, so every role that writes the affected
-- tables must be able to execute them. That includes service_role: an Edge
-- Function writing fx_rates or affiliate_clicks through PostgREST otherwise
-- fails the constraint with "permission denied for function". They validate
-- input shape only and carry no authorization meaning.
grant usage on schema private to service_role;
grant execute on function private.slug_is_valid(text)
to anon, authenticated, service_role;
grant execute on function private.homepage_presentation_allowed(text, text)
to anon, authenticated, service_role;
grant execute on function private.is_internal_path(text)
to anon, authenticated, service_role;
grant execute on function private.is_currency(text)
to anon, authenticated, service_role;
grant execute on function private.is_country(text)
to anon, authenticated, service_role;
grant execute on function private.is_language(text)
to anon, authenticated, service_role;
revoke all on function private.outbound_interest_7d(uuid)
from public;
grant execute on function private.outbound_interest_7d(uuid)
to anon, authenticated;
revoke all on function private.current_user_follows_curator(uuid)
from public;
grant execute on function private.current_user_follows_curator(uuid)
to anon, authenticated;

revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;

grant select on table
  public.profiles,
  public.categories,
  public.category_translations,
  public.templates,
  public.template_translations,
  public.template_fields,
  public.template_field_translations,
  public.products,
  public.product_translations,
  public.product_specs,
  public.product_media,
  public.product_variants,
  public.tags,
  public.product_tags,
  public.collections,
  public.collection_products,
  public.homepage_sections,
  public.homepage_layouts,
  public.homepage_blocks,
  public.product_campaigns,
  public.product_campaign_items,
  public.ali_market_snapshots,
  public.ali_product_availability_state,
  public.product_live_cache,
  public.affiliate_promotions,
  public.app_settings,
  public.app_config,
  public.fx_rates,
  public.ui_translations
to anon;

grant select, insert, update, delete
on all tables in schema public
to authenticated;
grant usage, select
on all sequences in schema public
to authenticated;

revoke execute on all functions in schema public
from public, anon, authenticated;

grant execute on function public.products_by_ids_locale(uuid[], text)
to anon, authenticated;
grant execute on function public.search_products_locale(
  text,
  text,
  uuid,
  integer,
  numeric,
  uuid
)
to anon, authenticated;
grant execute on function public.product_detail_locale(text, text, text)
to anon, authenticated;
grant execute on function public.related_products_locale(
  uuid,
  text,
  text,
  integer
)
to anon, authenticated;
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
grant execute on function public.following_feed_locale(
  text,
  text,
  integer,
  integer
)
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
grant execute on function public.log_product_event_context(
  uuid,
  uuid,
  public.product_event_type,
  uuid,
  text,
  uuid,
  text,
  text
)
to anon, authenticated;
grant execute on function public.log_page_event_context(
  uuid,
  text,
  uuid,
  uuid
)
to anon, authenticated;

-- The full signature, arguments with defaults included. Postgres identifies a
-- function by every argument type it declares, so the nine-argument spelling
-- this line carried until 12 August 2026 named a function that stopped
-- existing when `p_source_payload` and the four frozen source facts were
-- appended, and re-applying this file would have failed on it.
grant execute on function public.create_product_draft(
  text,
  uuid,
  uuid,
  text,
  text,
  text,
  text,
  jsonb,
  jsonb,
  jsonb,
  numeric,
  text,
  numeric,
  integer,
  numeric,
  integer
)
to authenticated;
grant execute on function public.save_product_draft(uuid, integer, jsonb)
to authenticated;
grant execute on function public.submit_product(uuid, integer)
to authenticated;
grant execute on function public.review_product(uuid, text, text)
to authenticated;
grant execute on function public.set_campaign_status(
  uuid,
  public.campaign_status
)
to authenticated;
grant execute on function public.admin_catalog_overview()
to authenticated;
-- The three analytics reads assert their own role inside the function, the
-- same way `admin_catalog_overview` does: `authenticated` may call them,
-- and a shopper is refused with `42501` rather than handed empty results.
grant execute on function public.admin_stats(integer)
to authenticated;
grant execute on function public.curator_metrics(integer)
to authenticated;
grant execute on function public.curator_product_stats(integer)
to authenticated;
-- The two performance reads decide entitlement inside the function as well:
-- `curator_performance` answers for the caller unless an administrator names
-- somebody else, and `campaign_performance` answers only for the campaign's
-- owner or an administrator.
revoke all on function public.curator_performance(integer, uuid)
from public, anon, authenticated;
grant execute on function public.curator_performance(integer, uuid)
to authenticated;
revoke all on function public.campaign_performance(uuid, integer)
from public, anon, authenticated;
grant execute on function public.campaign_performance(uuid, integer)
to authenticated;
grant execute on function public.set_product_publication(
  uuid,
  public.product_status,
  text
)
to authenticated;
grant execute on function public.override_curator_rating(uuid, numeric, text)
to authenticated;
grant execute on function public.delete_product(uuid)
to authenticated;
-- Not granted to `authenticated`: a media reference may only be removed after
-- the server has re-probed it, so `media-health` is the only caller.
revoke all on function public.resolve_media_health(uuid[], uuid)
from public, anon, authenticated;
grant execute on function public.resolve_media_health(uuid[], uuid)
to service_role;
-- Not granted to `authenticated` for the same reason, inverted: options are
-- source evidence, and a curator able to call this directly could post labels,
-- prices and images of their own invention. `ali-refresh-variants` reads the
-- provider first and is the only caller.
revoke all on function public.replace_product_variants(uuid, jsonb, uuid)
from public, anon, authenticated;
grant execute on function public.replace_product_variants(uuid, jsonb, uuid)
to service_role;
grant execute on function public.merge_guest_saved_products(uuid[])
to authenticated;
grant execute on function public.set_product_saved(uuid, boolean)
to authenticated;
grant execute on function public.process_product_campaign_schedule()
to service_role;
revoke all on function public.process_saved_search_deliveries()
from public, anon, authenticated;
grant execute on function public.process_saved_search_deliveries()
to service_role;
revoke all on function public.process_product_watchlists()
from public, anon, authenticated;
grant execute on function public.process_product_watchlists()
to service_role;
revoke all on function public.process_fx_refresh()
from public, anon, authenticated;
grant execute on function public.process_fx_refresh()
to service_role;
revoke all on function public.read_provider_grant(text)
from public, anon, authenticated;
grant execute on function public.read_provider_grant(text) to service_role;

revoke all on function public.write_provider_grant(
  text, jsonb, timestamptz, timestamptz, text
) from public, anon, authenticated;
grant execute on function public.write_provider_grant(
  text, jsonb, timestamptz, timestamptz, text
) to service_role;

revoke all on function public.write_provider_key(
  text, text, text, text
) from public, anon;
grant execute on function public.write_provider_key(
  text, text, text, text
) to authenticated, service_role;

revoke all on function public.clear_provider_key(text) from public, anon;
grant execute on function public.clear_provider_key(text)
to authenticated, service_role;

revoke all on function public.provider_grant_status() from public, anon;
grant execute on function public.provider_grant_status()
to authenticated, service_role;

-- `promotion_expiry_calendar` is granted to every signed-in account rather
-- than to administrators alone, because one definition serves both the
-- administrator console and the curator workspace. It is safe to widen only
-- because the function scopes the caller itself: `security definer` bypasses
-- the policies on `affiliate_promotions` and `product_campaigns`, so a
-- curator is narrowed to their own rows inside the body, not out here.
revoke all on function public.promotion_expiry_calendar()
from public, anon, authenticated;
grant execute on function public.promotion_expiry_calendar() to authenticated;

revoke all on function public.process_provider_grant_alerts()
from public, anon, authenticated;
grant execute on function public.process_provider_grant_alerts()
to service_role;

revoke all on function public.affiliate_earnings(integer)
from public, anon, authenticated;
grant execute on function public.affiliate_earnings(integer) to authenticated;

revoke all on function public.affiliate_funnel(integer)
from public, anon, authenticated;
grant execute on function public.affiliate_funnel(integer) to authenticated;

-- The five product analytics reads are administrator-only, and each
-- asserts that inside its own body: `security definer` bypasses row-level
-- security, so the grant alone would not scope them.

revoke all on function public.admin_analytics_products(
  text, uuid, uuid, text, text, numeric, numeric, integer, numeric,
  integer, integer, integer
) from public, anon, authenticated;
grant execute on function public.admin_analytics_products(
  text, uuid, uuid, text, text, numeric, numeric, integer, numeric,
  integer, integer, integer
) to authenticated;
revoke all on function public.admin_analytics_countries(text, integer, integer)
from public, anon, authenticated;
grant execute on function
  public.admin_analytics_countries(text, integer, integer) to authenticated;
revoke all on function public.opportunity_leaderboard(text, text, integer)
from public, anon, authenticated;
grant execute on function
  public.opportunity_leaderboard(text, text, integer) to authenticated;
revoke all on function public.admin_product_history(uuid, integer)
from public, anon, authenticated;
grant execute on function
  public.admin_product_history(uuid, integer) to authenticated;
revoke all on function public.admin_product_confidence(uuid)
from public, anon, authenticated;
grant execute on function
  public.admin_product_confidence(uuid) to authenticated;

-- `shop_analytics` is administrator-only, asserted inside its own body.

revoke all on function public.shop_analytics(integer, integer)
from public, anon, authenticated;
grant execute on function
  public.shop_analytics(integer, integer) to authenticated;

-- The three subscription reads and writes are administrator-only and
-- scope themselves to the caller; the processor is service_role only.

revoke all on function public.analytics_report_subscription()
from public, anon, authenticated;
grant execute on function
  public.analytics_report_subscription() to authenticated;

revoke all on function public.save_analytics_report_subscription(
  text, smallint, text, smallint, text
) from public, anon, authenticated;
grant execute on function public.save_analytics_report_subscription(
  text, smallint, text, smallint, text
) to authenticated;

revoke all on function public.cancel_analytics_report_subscription()
from public, anon, authenticated;
grant execute on function
  public.cancel_analytics_report_subscription() to authenticated;

revoke all on function public.process_analytics_reports()
from public, anon, authenticated;
grant execute on function public.process_analytics_reports() to service_role;

-- `recompute_scores` is administrator-only, asserted inside its own
-- body, and is the third of the three manually triggered jobs.

revoke all on function public.recompute_scores()
from public, anon, authenticated;
grant execute on function public.recompute_scores() to authenticated;

-- Three functions created without the `revoke` every sibling carries, so
-- all three sat on the PostgreSQL default of `execute` to PUBLIC while the
-- authorization audit recorded that none did. `create or replace` preserves
-- an existing ACL; only a first `create` takes the default, which is why the
-- drift appeared one function at a time and never in a re-run. Found by
-- `system_health`'s `function_execute_grants` check on its first run.
revoke all on function public.log_page_event_context(uuid, text, uuid, uuid)
from public;
grant execute on function
  public.log_page_event_context(uuid, text, uuid, uuid)
to anon, authenticated, service_role;

revoke all on function public.product_detail_locale(text, text, text)
from public;
grant execute on function public.product_detail_locale(text, text, text)
to anon, authenticated, service_role;

revoke all on function
  public.related_products_locale(uuid, text, text, integer)
from public;
grant execute on function
  public.related_products_locale(uuid, text, text, integer)
to anon, authenticated, service_role;

-- The scheduled-job dispatcher is reachable only by `pg_cron`, which runs it
-- as the owner. It carries no administrator assertion and needs none: inside
-- a `security definer` function `current_user` is always the owner, so the
-- guard the six processors carry can never fire, and the grant is the whole
-- protection for all seven.
revoke all on function public.run_scheduled_job(text)
from public, anon, authenticated;
grant execute on function public.run_scheduled_job(text) to service_role;

-- Narrower than every other processor's grant, and deliberately so: this is
-- the only scheduled function whose whole purpose is to delete rows, and
-- `service_role` is a key no client holds. There is no administrator trigger
-- for it on /admin/jobs for the same reason — a button that deletes history
-- on demand is not a thing this console needs.
revoke all on function public.process_data_retention()
from public, anon, authenticated;
grant execute on function public.process_data_retention() to service_role;

-- `system_health` is administrator-only, asserted inside its own body. It
-- reports whether a provider credential reference exists and never reads one.
revoke all on function public.system_health() from public, anon, authenticated;
grant execute on function public.system_health() to authenticated;
