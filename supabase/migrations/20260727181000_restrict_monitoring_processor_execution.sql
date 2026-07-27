-- The declarative schema revokes public execute before granting; a function
-- created by migration keeps the PUBLIC default instead, so revoke explicitly.
--
-- Mirrors supabase/schemas/05_policies_and_grants.sql.

revoke all on function public.process_saved_search_deliveries()
from public, anon, authenticated;
revoke all on function public.process_product_watchlists()
from public, anon, authenticated;

grant execute on function public.process_saved_search_deliveries()
to service_role;
grant execute on function public.process_product_watchlists()
to service_role;
