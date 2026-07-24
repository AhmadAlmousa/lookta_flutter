
create index if not exists app_settings_updated_by_idx
  on public.app_settings(updated_by);
create index if not exists product_campaigns_approved_by_idx
  on public.product_campaigns(approved_by);
create index if not exists product_revisions_actor_id_idx
  on public.product_revisions(actor_id);

