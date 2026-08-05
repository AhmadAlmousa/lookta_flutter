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

The five product analytics reads are modelled together, for the same
one-producer-one-consumer reason:

- `admin_analytics_products.schema.json`,
  `admin_analytics_countries.schema.json`,
  `opportunity_leaderboard.schema.json`,
  `admin_product_history.schema.json` and
  `admin_product_confidence.schema.json` →
  `lib/features/admin/domain/product_analytics.dart`.

`shop_analytics.schema.json` joins them, modelled by
`lib/features/admin/domain/shop_analytics.dart`, and states the sharpest form
of the same rule: its three commission rates are typed `null`, not
`["number", "null"]`, because decision 12 makes them the defining content of
that screen and this database has no source for any of them. A build that
starts sending a number there is a contract change, not a data change.

One operational contract carries no analytics at all, only a schedule:

- `analytics_report_subscription.schema.json` →
  `lib/features/admin/domain/report_subscription.dart`.

Its `subscription` is nullable by design — never having subscribed is the
ordinary first visit — and `next_send_at` is always the server's, because an
hour in an IANA zone is not a fixed offset from UTC.

They add one invariant the money contracts do not need. **An unmeasurable
figure is null and carries a reason code beside it, never zero.** The
distinction is the whole point of the screens above them: "measured, and it
was none" and "nobody has measured" are different facts, and a contract that
allowed `0` for the second would let a screen claim a measurement nobody took.
So `growth_percent` is null with a `growth_reason`, every leaderboard
component is null with its own `reason`, and `attribution_available` and
`orders_available` are booleans stating whether the figures beside them mean
anything at all. Two reason codes are worth telling apart: `no_observations`
closes the day `ali-sync` runs, while `not_stored` never closes, because the
value has no source in this database.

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
