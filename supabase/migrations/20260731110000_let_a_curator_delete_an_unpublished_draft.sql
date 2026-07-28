-- Lets a curator delete their own unpublished draft.
--
-- `products` carried a public/owned read policy and an administrator-all
-- policy, and nothing else: a curator could create a draft and edit it through
-- `save_product_draft`, but could never remove one. The same missing-owner-
-- policy shape that made curator media and tags impossible before migrations
-- `20260728110000` and `20260729090000`.
--
-- The scope is deliberately narrow. Only `draft` and `rejected` are
-- deletable — anything the catalogue has published or is currently reviewing
-- is not the curator's alone to destroy — and `collection_products`,
-- `product_campaign_items`, and `affiliate_clicks` still reference a product
-- `on delete restrict`, so a draft that somehow acquired attribution is
-- refused with `23503` rather than taking the click history with it. The
-- editor surfaces that refusal the same way the administrator path does.
--
-- No audit row: `audit_events` records what an administrator did to someone
-- else's work. A curator removing their own unpublished draft is neither.
--
-- Mirrors supabase/schemas/05_policies_and_grants.sql.

create policy "products_owner_delete_unpublished"
on public.products
for delete
to authenticated
using (
  owner_id = (select auth.uid())
  and status in ('draft', 'rejected')
  and private.current_role() = 'curator'
);
