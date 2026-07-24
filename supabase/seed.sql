insert into public.app_settings (singleton)
values (true)
on conflict (singleton) do nothing;
