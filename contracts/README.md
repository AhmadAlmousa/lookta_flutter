# Lookta transport contracts

These JSON Schema documents define the bounded payloads shared by Flutter,
Supabase Edge Functions, and the public web application. Database rows are not
transport contracts: clients should use the localized RPCs and Edge Functions.

Validate contract changes before changing a consumer. The schemas remain the
language-neutral source of truth; Flutter validates and models them in
`lib/core/transport/`:

- `affiliate_link_contract.dart` for the affiliate request and response.
- `ali_ingest_contract.dart` for curator source previews.
- `public_product_contract.dart` for localized catalog RPC products.

Two payloads are modelled directly by the feature domain rather than by a
separate transport type, because each has exactly one producer and one
consumer, so a second mapping layer would only duplicate the same fields:

- `product_detail.schema.json` →
  `lib/features/catalog/domain/product_detail.dart`.
- `ali_live_*.schema.json` and `ali_promotion_*.schema.json` →
  `lib/features/catalog/domain/market_context.dart`.

Both still validate through `lib/core/transport/contract_validation.dart`.

Keep these models and their mirrored tests aligned whenever a contract changes.
