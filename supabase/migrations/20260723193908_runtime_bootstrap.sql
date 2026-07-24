insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'product-media',
  'product-media',
  false,
  12582912,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

insert into public.app_settings (singleton)
values (true)
on conflict (singleton) do nothing;

select cron.schedule(
  'lookta-campaign-schedule',
  '*/5 * * * *',
  'select public.process_product_campaign_schedule()'
);

