-- Check-constraint validators must be executable by every writing role.
--
-- `private.is_currency`, `is_country`, `is_language`, `slug_is_valid` and
-- `is_internal_path` back check constraints on fx_rates, affiliate_clicks,
-- affiliate_link_cache, product_live_cache, product_events and others. They
-- were granted to anon and authenticated only, so every Edge Function write
-- through PostgREST (which runs as service_role) failed with
-- "permission denied for function is_currency" — a 42501 surfaced as an
-- opaque 500. The functions validate input shape and carry no authorization
-- meaning, so granting them does not widen any privilege.

grant usage on schema private to service_role;

grant execute on function private.slug_is_valid(text) to service_role;
grant execute on function private.is_internal_path(text) to service_role;
grant execute on function private.is_currency(text) to service_role;
grant execute on function private.is_country(text) to service_role;
grant execute on function private.is_language(text) to service_role;
