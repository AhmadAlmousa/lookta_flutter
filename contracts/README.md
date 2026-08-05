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

The affiliate reporting RPCs are modelled by their feature domain for the same
reason:

- `affiliate_earnings.schema.json` and `affiliate_funnel.schema.json` →
  `lib/features/admin/domain/earnings_models.dart`.
- `curator_performance.schema.json` and `campaign_performance.schema.json` →
  `lib/features/curator/domain/curator_models.dart`.

One operational RPC is modelled the same way and deliberately carries no money
at all:

- `promotion_expiry_calendar.schema.json` →
  `lib/features/operations/domain/promotion_calendar.dart`.

It reports expiry windows, coupon codes, and markets, so no `numeric` is cast
and the decimal-text rule below has nothing to bind. What it does state
instead is the authorisation split, because one `security definer` definition
serves two roles: `scope` names which branch answered, and every field a
source table simply does not record — a campaign's currency, a coupon's
missing product — is null rather than filled in.

Those four carry money, and each states the same two invariants so that
breaking one fails against the contract rather than quietly on a screen. Money
is decimal text, never a number, because the server casts `numeric(16, 2)` to
`text` to keep the cent it stores exactly. Money is per currency: every amount
is an array of `{currency_code, amount}`, and no scalar total exists to be
summed across currencies. Rates are the numbers, and a rate with no
denominator is null rather than zero.

These four close `additionalProperties` because each is built by a single
`jsonb_build_object`, so the emitted key set is known exactly and a new key is
a deliberate contract change. Their Dart models still ignore a key they do not
know: the schema binds the producer, while an already-installed build has to
survive an additive server change. That asymmetry is intended, but a model may
never accept a *value* the schema forbids, so both read money and rates
through `lib/core/transport/contract_validation.dart` and refuse a numeric
amount outright.

Keep these models and their mirrored tests aligned whenever a contract changes.
