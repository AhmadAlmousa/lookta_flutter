# Lookta — areas of improvement (Flutter)

**Written:** 28 July 2026
**Companion to:** `benchmarking.md` (the raw Expo↔Flutter parity audit)
**Audience:** the Flutter developer, who has never seen the Expo project.
**Purpose:** turn each gap into something you can plan against — what it is, where
its data comes from, where it renders, and what else in the app it touches.

Every gap here has been checked against `plan.md` and is **not** a recorded
scope decision. Items that `plan.md` retired or that AliExpress refuses are in
§6, listed only so nobody re-adds them by accident.

This document does not prescribe file layout, state management, or widget
structure. It describes behaviour and data. Fit it to the project's existing
conventions (`lib/features/<feature>/{domain,data,application,presentation}`,
Riverpod providers, GoRouter, typed JSON contracts in `contracts/schemas/`).

---

## 0. Ten minutes of Expo context

You do not need to read the Expo code, but three product concepts are assumed
by nearly every gap below.

**Lookta is a discovery layer, not a shop.** There is no cart and no checkout.
A shopper reads a curated product page and taps Buy, which calls the
`affiliate-link` Edge Function and opens AliExpress. Everything downstream —
earnings, conversion, curator performance — is reconstructed from that one tap
plus orders pulled back from AliExpress later.

**Three numbers that must never be blended.** This is a hard product rule and
it shows up in every analytics surface:

| Number | Source | Meaning |
|---|---|---|
| `ali_feedback_pct` | AliExpress `evaluate_rate` | positive-feedback percentage |
| `ali_orders_30d` | AliExpress `lastest_volume` | orders in the last 30 days |
| `internal_rating` | a Lookta curator | 0–5 editorial "Curator rating" |

Never render any of these as "reviews" or "stars", and never average them
together. The Flutter product page already keeps them in separate trust cards —
new analytics screens must keep the same separation in labels, colour, and
accessibility semantics.

**Snapshot vs live.** When a curator ingests a product, the AliExpress values
are *frozen* into the `products` row. Live values are fetched separately at read
time (`ali-live`, `product_live_cache`). Several gaps below exist purely to
manage the divergence between the two: a nightly job compares them, records the
difference, and asks an administrator whether to accept the new numbers into the
frozen snapshot or keep the editorial one.

---

## 1. What already exists, and what is actually missing

This section matters more than any individual gap, because it changes what each
one costs.

### 1a. The database tables already exist

The Flutter Supabase project already declares every table these features need.
No new table is required for anything in §2–§4:

`ali_product_snapshots`, `ali_product_observations`, `ali_market_snapshots`,
`ali_product_availability_state`, `affiliate_clicks`, `affiliate_orders`,
`affiliate_order_status_history`, `affiliate_order_sync_state`,
`affiliate_data_alerts`, `analytics_report_subscriptions`, `product_events`,
`page_events`, `job_runs`, `audit_events`.

They are empty because nothing writes to them yet, not because they are absent.

### 1b. What is genuinely missing

Three layers, in dependency order.

**Layer 1 — two Edge Functions that fill the empty tables.** `ali-sync` and
`ali-orders`. Until these run, every money and history screen renders an honest
but permanent "no data" state.

**Layer 2 — analytics RPCs.** Postgres functions that aggregate those tables
under administrator/owner row-level security. None exist:

```
following_feed              market_badges (blocked, see §6)
admin_analytics_products    admin_analytics_countries
admin_product_history       admin_product_confidence
shop_analytics              admin_stats
affiliate_earnings          affiliate_funnel
opportunity_leaderboard     promotion_expiry_calendar
curator_metrics             curator_product_stats
curator_performance         campaign_performance
recompute_scores
```

**Layer 3 — Flutter UI.** Roughly eleven screens and five panels.

### 1c. Three pleasant surprises

- **`trending_products_locale` already exists** as a deployed RPC with no Dart
  caller. The Browse trending rail is pure UI work — zero backend.
- **`ai-assist`, `image-edit`, and `translation` are all deployed** Edge
  Functions with zero Dart callers. Every AI gap is client work plus a contract
  schema, not new server code. Their supported actions:
  - `ai-assist`: `draft_product`, `improve_field`, `generate_pros_cons`,
    `generate_use_cases`, `suggest_template`, `compare_products`,
    `assist_review`, `explain_opportunity`
  - `translation`: `translate_fields`, `translate_product`, `translate_template`,
    `generate_ui_strings` (admin), `backfill_catalog` (admin)
  - `image-edit`: takes `product_id`, `source_url`, `instruction`; uploads the
    result to the `product-media` bucket and returns a `storage_path`
- **Administrator governance needs almost no new backend.** Every admin table
  carries an `*_admin_all` RLS policy and `authenticated` already holds table
  grants, so most admin reads are plain PostgREST queries. Only aggregation
  needs an RPC.

### 1d. One live conflict you must resolve before AI image editing

`image-edit` uploads a generated image and returns a `storage_path`. But
migration `20260728120000` made `save_product_draft` **refuse** any new gallery
row that carries a `storage_path`:

```
errcode 22023 — 'Stored images are not created from the editor.'
```

The same migration dropped the `product_media_owner_storage_read` policy on
`storage.objects`, so a curator could not preview a stored object even if one
existed. Both were deliberate: `plan.md` records that Lookta does not re-host
provider photographs, and that storage waits "until a feature genuinely produces
new pixels". AI image editing **is** that feature. Wiring it means narrowing the
refusal to allow generated media specifically (provenance-tagged), and restoring
an owner-scoped storage read policy. Treat this as a migration, not a client
change. See **C10**.

---

## 2. Tier 1 — Shopper surface

Ranked by effect on end-user utilisation. This tier is small: Flutter has
otherwise reached parity on the shopper experience.

---

### S1 · Trending rail on Browse

**What it does.** Shows the twelve products most tapped through to Buy over the
last 30 days, as a product grid under the category tiles on the Explore/Browse
page. Headed "Trending", with the sub-line "Most tapped through to buy right
now." — the label is honest about what the ranking measures, which matters
because it is behaviour, not editorial endorsement.

**Where it appears.** Expo `(public)/browse` → Flutter `/browse`. It sits below
the existing "Categories" grid and above the bottom navigation clearance.

**Data source.** `trending_products_locale(p_limit, p_days, p_locale)` — **this
RPC already exists in the Flutter project and has no Dart caller.** It ranks by
`product_events` rows of type `click` and returns the same localized product-card
shape the rest of the catalogue uses.

**Interactions.** Returns standard product cards, so it reuses the existing card
widget, the existing crop handling (`hero_crop`), display-currency conversion,
and the existing card→`/product/:slug` navigation. Because it is a card grid, it
should carry a placement identifier into product events exactly like Home's
rails do, so an outbound tap originating here is attributable.

**Empty state.** "Nothing trending yet — trending fills in as shoppers tap Buy."
Do not fall back to newest products; a fabricated trending list is worse than an
empty one.

**Shape of the work.** One repository read, one provider, one section widget on
an existing page. No backend, no migration, no new contract.

---

### S2 · "From creators you follow" feed on Home

**What it does.** For a signed-in shopper who follows at least one curator, adds
recent approved products from those curators into the Home page's content pool.
In Expo it is not a separate visually-labelled rail — it is merged into the pool
that feeds the hero feature card, the "New in" strip, and the curated picks,
deduplicated against the editorial sections. This means following someone
quietly personalises the whole page rather than adding a widget.

You may reasonably choose to make it an explicit labelled rail in Flutter
instead. That is a product decision worth asking about; the Expo behaviour is
documented here so you know what you are matching or deliberately changing.

**Where it appears.** Expo `(public)/index` → Flutter `/`. Signed-out users see
nothing different.

**Data source.** `following_feed(p_limit)` — **not implemented.** It must read
`curator_follows` for the calling user (own-only under RLS), join approved
products by those curators, order newest-first, and return the standard
localized product-card shape. It should be `security invoker` so RLS does the
scoping, consistent with the other read models.

**Interactions.**
- `curator_follows` is already live in Flutter (the Engagement feature).
- Feeds the same product-card pipeline as everything else on Home.
- Deduplicate against the editorial home sections before rendering, or the same
  product appears twice on one screen.
- A curator you follow publishing a product also produces a `new_product`
  notification through the existing notifications table — this feed and that
  notification are two views of the same event and should not double-count.

**Shape of the work.** One RPC (migration), one JSON contract, one repository
read, one provider, merge logic on the existing Home page.

---

### S3 · Owner and administrator inline actions on product detail

**What it does.** When the signed-in user is the product's own curator, or any
administrator, the public product page grows a small action bar: **Edit** (opens
the curator editor for that product), and for administrators only, **Add to
collection** and **Remove**. It exists so that spotting a problem while browsing
does not require navigating to a console and finding the row again.

**Where it appears.** Expo `product/[slug]`, rendered between the identity block
and the pros/cons section → Flutter `/product/:slug`. `plan.md` Phase 4
explicitly deferred these to Phases 7/8, so this is a scheduled item rather than
an oversight.

**Data source.** No new reads. It needs the product's `curator_id` (already on
the detail read model) and the caller's server-authoritative role. Actions map
to existing Flutter capabilities: Edit routes to `/curator/edit/:id`; Add to
collection uses the existing admin collection-membership write; Remove calls the
existing `delete_product` RPC.

**Interactions and constraints.**
- Role must come from the server-resolved role the `RoleGate` already uses.
  Never render these from a cached role — that is a stated product guardrail.
- **`delete_product` is guarded, not free.** `affiliate_clicks`,
  `collection_products`, and `product_campaign_items` all reference a product
  `on delete restrict`, so deleting a product with any click history is refused
  and the RPC answers with the reversible alternative. The inline Remove action
  must surface that refusal and offer **Unpublish** beside it, exactly as the
  admin products list already does. Reuse that existing handling rather than
  writing a second one.
- Expo asks for confirmation inline (tap Remove → "Confirm remove"). Match the
  confirmation pattern already used in the Flutter admin surfaces.

**Shape of the work.** UI only, on an existing page, reusing three existing
repository methods.

---

## 3. Tier 2 — Administrator

This is where the bulk of the gap sits: roughly two thirds of the missing work.
The first two items are infrastructure that unblock most of the rest, so they
lead despite having no screen of their own.

---

### A1 · `ali-orders` Edge Function — affiliate order ingestion

**What it does.** Pulls affiliate orders back from AliExpress so Lookta can tell
which outbound taps turned into purchases, and what commission they earned. It
is the single dependency behind every money figure in the product, for all three
roles.

**How it works in Expo.** Calls `aliexpress.affiliate.order.listbyindex` — a
cursor-based endpoint. It walks four independent status streams:
`Payment Completed`, `Buyer Confirmed Receipt`, `Completed Settlement`,
`Invalid`. Each stream keeps its own opaque cursor. The first run backfills a
bounded window; later runs resume from the stored cursor. Timestamps must be
formatted in **America/Los_Angeles** — the provider's order API is PST-based,
not UTC. Rate-limit errors are retried with linear backoff (4 attempts,
1.2s × attempt).

**What it writes.**
- `affiliate_orders` — upsert on `sub_order_id`. Carries paid amount, estimated
  paid commission, finished amount, estimated finished commission, settled
  currency, ship-to country, product id, tracking id, order status, and the raw
  provider payload.
- `affiliate_order_status_history` — one row per observed status transition, so
  an order moving from paid to settled to invalid is auditable.
- `affiliate_order_sync_state` — one row per stream holding `cursor_id`,
  `backfill_completed`, `last_synced_at`, `last_error`.

**Authorisation.** Expo accepts either an `x-jobs-secret` header matched against
a `job_secret()` RPC (for cron) or a signed-in administrator session (for the
manual trigger). Flutter's Edge Functions use `verify_jwt = true` plus an
in-body role assertion; follow that existing pattern and add whatever scheduling
mechanism the project settles on.

**Scheduling caveat, from `plan.md` decision 17/18.** This project **cannot
schedule an Edge Function** — `pg_cron` calling an Edge Function needs `pg_net`
plus the service key in Vault, and this project's Vault is empty. The FX refresh
hit exactly this wall and was rewritten as a SQL processor. `ali-orders` cannot
take that route because it needs the AliExpress app secret, which SQL cannot
hold safely. **Resolve the scheduling story before building this**, or ship it
as a manual administrator trigger first (see **A16**) and schedule it later.

**What it unblocks.** A3 earnings, A4 attributed analytics columns, A7 shop
analytics attribution, A11 scheduled reports, C3 curator affiliate performance,
C5 campaign metrics. Highest fan-out per unit of work in the whole document.

---

### A2 · `ali-sync` Edge Function — catalogue refresh and drift detection

**What it does.** Re-fetches live AliExpress values for catalogue products,
compares them to the frozen editorial snapshot, records the difference for
administrator review, and appends a daily history point. It never silently
overwrites the snapshot — that is the whole point of the design.

**How it works in Expo.** Batched calls to
`aliexpress.affiliate.productdetail.get` (the same method Flutter's `ali-live`
already uses, and the only one this app key is entitled to). Same signing scheme
as the existing functions.

**What it writes.**
- `products.ali_changed` = true and `products.ali_change_diff` = a JSON object
  of `{ field: { from, to }, syncedAt }` for products whose price, feedback
  percentage, or 30-day orders moved. The frozen columns themselves are **not**
  touched.
- `ali_product_snapshots` — one row per product per day: sale price, orders,
  currency, captured date. This is the entire basis of price and demand history
  (A4's detail view) and of growth calculations.
- `affiliate_data_alerts` — an operational alert row when a change crosses a
  materiality threshold: price move ≥5%, commission drop ≥1 percentage point,
  promotion became available or expired, product became unavailable.
- `notifications` — one in-app notification per active administrator when an
  alert is raised, using the existing notifications table.

**Interactions.** Sets the state that A5 (snapshot drift queue), A6 (affiliate
alerts) and C4 (curator drift banner) all read. Feeds the history that A4's
product detail chart and every growth column depend on.

**Same scheduling caveat as A1.**

---

### A3 · Earnings and affiliate funnel

**What it does.** Answers "did any of this make money". Two RPCs behind one
screen.

**Where it appears.** Expo `admin/earnings` → suggest Flutter `/admin/earnings`,
under the existing "Money and moderation" navigation group.

**Layout, top to bottom.**
1. Range chips: 30d / 90d / 12mo (365 default).
2. Six stat cards: orders, settled, invalid, paid (GMV), estimated commission,
   settled commission.
3. "Monthly" — one row per month: month label, order count, commission.
4. "Top products" — ranked list, title + order count + commission.
5. "Top curators" — same shape, keyed by curator name.
6. A "Pull latest orders" button that invokes `ali-orders` inline and reports
   `Pulled N, saved M orders.`

**Data source.**
- `affiliate_earnings(p_days)` → `{ totals, monthly[], topProducts[], topCurators[] }`.
  Amounts come back as **text**, deliberately, to preserve decimal precision —
  do not parse them into `double` on the way through; format from the string or
  use `Decimal`.
- `affiliate_funnel(p_days)` → impressions, affiliate clicks, click-through
  rate, orders, attributed orders, attributed commission, settled orders,
  invalid orders, estimated paid commission, estimated finished commission.
  Expo renders this inside the analytics screen's "funnel" tab rather than here;
  either placement is defensible.

Both aggregate `affiliate_clicks` + `affiliate_orders` + `product_events` under
administrator RLS, so a non-administrator caller gets empty rather than an error.

**Interactions.** Reads only tables A1 fills. Currency is per-row, not global —
orders settle in whatever currency the buyer paid, so totals are grouped by
currency and never summed across them.

**Prerequisites.** A1.

---

### A4 · Advanced product analytics

The single largest admin surface, and the one with the most filter state. Expo
implements it as one screen with four view modes.

**Where it appears.** Expo `admin/analytics` + `admin/analytics/[id]` → suggest
Flutter `/admin/analytics` + `/admin/analytics/:id`.

#### View mode 1 — Products

A filtered, sorted, paginated table of catalogue products with demand and growth
metrics.

**Filters** (all passed to one RPC):

| Filter | Values |
|---|---|
| status | all / approved / pending / draft / rejected |
| category / subcategory | from the existing category tree |
| sort | 30d orders, weekly growth, monthly growth, yearly growth, est. sales value, lowest price, highest price |
| growth period | week / month / year |
| min price / max price | numeric |
| min orders | numeric |
| min growth | numeric percentage |
| days | window length |
| limit / offset | pagination |

**Row content.** Hero image, title, category path, price, top ship-to country,
30-day orders, growth percentage for the selected period (green positive, red
negative), estimated 30-day value. Tapping a row opens the product history
detail.

**Summary band above the table.** Tracked products, 30-day orders, attributed
orders, attributed units, attributed GMV grouped by currency, latest snapshot
timestamp.

**Data source.** `admin_analytics_products(p_status, p_category_id,
p_subcategory_id, p_sort, p_growth_period, p_min_price, p_max_price,
p_min_orders, p_min_growth, p_days, p_limit, p_offset)` returning
`{ summary, items[], total }`.

The growth columns are computed from `ali_product_snapshots` history, not from a
single reading — so **growth is null until A2 has run for at least two periods.**
Say so in the UI rather than rendering a zero.

#### View mode 2 — Countries

Where Lookta-attributed orders actually ship. A country list (code, orders,
units, product count), a totals band grouped by currency, and a top-products
list for the selected country.

**Data source.** `admin_analytics_countries(p_country, p_days, p_limit)`.

#### View mode 3 — Opportunity leaderboard

A ranked list of products by a composite `opportunity_score` broken into six
named components: demand, momentum, monetization, conversion, market fit,
stability — plus a confidence figure and the product's price, shipping fee,
delivery days, and commission.

**Data source.** `opportunity_leaderboard(p_country, p_currency, p_limit)`.

**Note.** `shipping_fee` and `delivery_days` are part of this row shape but are
**null for this app key** (see §6) — render them as unavailable rather than zero.

Each row can be explained in prose by calling `ai-assist` with action
`explain_opportunity`, which returns `{ headline, summary, strengths[], risks[] }`.
That function is already deployed in Flutter.

#### View mode 4 — Funnel

The `affiliate_funnel` figures described in A3, rendered as a funnel rather than
a table.

#### Detail screen — product history

Opened from a product row. Shows:
- Product identity card (hero, title, category path).
- A **data-confidence** card: `admin_product_confidence(p_product_id)` returns
  `{ snapshotCount, historyDays, lastObservedAt, score, level, stale }`. Expo
  labels this explicitly: *"This measures history coverage, not product
  quality."* Keep that sentence or an equivalent — it is the difference between
  an honest metric and a misleading one.
- Lowest / highest recorded price, latest 30-day orders.
- A price-history bar chart over the most recent 30 captured days.
- A demand-history list with proportional bars.

**Data source.** `admin_product_history(p_product_id, p_days)` returning
`{ product, points[] }` where each point is `{ capturedOn, salePrice, orders30d,
currency }`, reading `ali_product_snapshots`.

**Interactions.** Rows link to the public product page and to the review screen.
CSV export is offered on several of these views in Expo — worth keeping, it is
the only way an operator gets this data out of the app.

**Prerequisites.** A2 for history and growth; A1 for attributed columns. The
non-attributed, non-growth columns work from the frozen snapshot alone, so a
first version can ship before either job exists — it will simply have fewer
populated columns.

---

### A5 · Snapshot drift review queue

**What it does.** Lists products whose live AliExpress values have diverged from
the frozen editorial snapshot, and lets an administrator resolve each one:
**Accept update** (copy the live values into the frozen columns) or **Dismiss**
(keep the editorial snapshot as-is). Both clear the flag.

**Where it appears.** Expo `admin/snapshots` → suggest `/admin/snapshots`. The
admin dashboard shows a count badge on the entry row, so an operator sees the
backlog without opening it.

**Layout.** One card per drifted product: hero thumbnail and title (tapping
opens the review screen), then one line per changed field rendered as
`was X → Y` with correct units — price formatted as currency, feedback as a
percentage, orders as a plain count — with a price *drop* highlighted in the
price colour. Then two buttons, Accept and Dismiss.

**Data source.** Read: `products` where `ali_changed = true`, selecting
`ali_change_diff` and hero media — plain PostgREST under the existing admin RLS,
no RPC needed. Write: an update setting `ali_changed = false`,
`ali_change_diff = null`, and on Accept, copying each `to` value into its
snapshot column:

```
salePrice   → ali_sale_price
feedbackPct → ali_feedback_pct
orders30d   → ali_orders_30d
```

**Interactions.** The flag is set by A2. The same flag drives the curator
dashboard banner (C4) — a curator sees "AliExpress data changed on N of your
products" from the same column. Consider whether accepting a drift should bump
`editor_revision`: it should **not**, by analogy with the rating-override
decision recorded in `plan.md` (bumping the curator's edit-conflict token over a
field the curator does not write causes spurious conflicts).

**Prerequisites.** A2.

---

### A6 · Affiliate data alerts

**What it does.** An operational feed of material changes detected by the sync:
price rise, price drop, commission drop, promotion available, promotion expired,
unavailable. Distinct from A5 — drift asks "should the snapshot change?", alerts
say "something happened you may want to act on".

**Where it appears.** Expo `admin/affiliate-alerts` → suggest
`/admin/affiliate-alerts`. A very small screen: header, one explanatory line
("Material price changes (5%), commission drops (1pp), promotion expiry, and
confirmed availability changes."), then a list.

**Data source.** `affiliate_data_alerts` joined to `products` for title and slug,
newest first, limit 40. Plain PostgREST — no RPC. The table already exists.

**Interactions.** Rows navigate to `/product/:slug`. Alerts are written by A2,
which also inserts a matching in-app notification for each active administrator,
so this screen and the notification inbox show the same events — an alert opened
from the bell should land here or on the product, not create a third path.

**Prerequisites.** A2.

---

### A7 · Engagement statistics

**What it does.** Five ranked lists over the last 30 days: most-visited products,
most-clicked (Buy) products, most-shared products, most-visited categories, and
top curators (visits / buys / shares).

**Where it appears.** Expo `admin/stats` → suggest `/admin/stats`, under the
"People" navigation group.

**Data source.** `admin_stats(p_days)` returning
`{ topProducts[], topClicked[], topShared[], topCategories[], topCurators[] }`,
aggregating `product_events` and `page_events` under administrator RLS.

**Why this ranks high despite being small.** It depends on **neither** `ali-sync`
**nor** `ali-orders`. `product_events` and `page_events` are already being
written by the live Flutter app today, so this screen has real data the moment
the RPC exists. It is the cheapest genuinely-useful analytics surface in the
document.

**Interactions.** Rows deep-link to `/product/:slug`, `/category/:slug`, and
`/creator/:id` — all existing routes.

**Prerequisites.** None beyond the RPC.

---

### A8 · Shop analytics

**What it does.** Ranks the *source shops* (the AliExpress sellers behind
catalogue products) so an operator can see which suppliers are worth curating
more from.

**Where it appears.** Expo `admin/shop-analytics` → suggest
`/admin/shop-analytics`.

**Per-shop card content.** Rank, shop name, approved product count, average
AliExpress 30-day orders, attributed order count (prominent), then a row of
averages: opportunity score, standard commission %, hot-product commission %,
relevant-market commission % — **three distinct commission rates, deliberately
shown separately.** Then strongest product by 30-day demand, attributed GMV by
currency, and estimated commission by currency.

**Data source.** `shop_analytics(p_days, p_limit)`. Shop name comes from
`ali_shop_name` on the product row, which arrives with the AliExpress product
detail.

**Why three commission rates.** `plan.md` decision 12 explains it:
`relevant_market_commission_rate` replaces the standard rate for a specific list
of markets per the provider's own rule, and `hot_product_commission_rate` is
reported but never used as the effective rate, because the payload never says
which records are hot products — preferring the larger number would overstate
earnings. Keep them visually distinct, as Expo does.

**Interactions.** Range chips 30 / 90 / 365 days. CSV export. Attribution columns
need A1; the demand and commission columns work from frozen snapshot data alone.

**Prerequisites.** Partial — ships useful without A1, complete with it.

---

### A9 · Promotion calendar

**What it does.** One operational timeline of things that are about to expire:
AliExpress coupon cache expiries and Lookta campaign windows, merged and sorted
by end date.

**Where it appears.** Expo `admin/promotion-calendar`, and the curator route
`curator/promotion-calendar` is literally a re-export of the same screen. So
this is **one screen serving two routes** — build it once and mount it at both
`/admin/promotion-calendar` and `/curator/promotion-calendar`, letting RLS scope
what each caller sees.

**Layout.** Filter chips: upcoming / expired / all (upcoming default). One card
per entry: an icon distinguishing coupon from campaign, the title, the product
title or campaign slug beneath, and a right-aligned countdown — `Expired` in the
danger colour, `Nd` in amber at ≤7 days, green otherwise. Below: full end
timestamp with country and currency, and a selectable coupon code when present.

**Data source.** `promotion_expiry_calendar()` returning entries of
`{ kind: 'coupon' | 'campaign', productId, slug, productTitle, title, code,
startsAt, endsAt, country, currency }`, unioning `affiliate_promotions` and
`product_campaigns`.

**Interactions.** A coupon entry navigates to `/product/:slug`; a campaign entry
navigates to the campaigns screen. `affiliate_promotions` is populated by the
existing `ali-promotion` Edge Function when a shopper opens a product page in a
supported country — note `plan.md` decision 9: **no GCC market is supported by
the provider's promotion API**, so for the primary audience this calendar will
mostly contain campaigns, not coupons. Say that plainly in the empty state
rather than implying there are no offers.

**Prerequisites.** The RPC. No Edge Function dependency.

---

### A10 · Scheduled analytics reports

**What it does.** Lets an administrator subscribe to a recurring summary of
affiliate clicks, attributed orders, and estimated commission, delivered as an
in-app notification plus opt-in device push.

**Where it appears.** Expo `admin/reports` → suggest `/admin/reports`.

**Form fields.** Enabled/paused toggle; frequency weekly or monthly; weekday
picker (weekly only — monthly is fixed to the first of the month); hour 0–23
with validation; IANA timezone text field defaulting to the device timezone;
save button; a "last delivered" line when a previous run exists.

**Data source.** `analytics_report_subscriptions` — **the table already exists**
in the Flutter project. Read is a plain `maybeSingle()` under RLS; write is an
upsert keyed on `user_id`. No RPC needed for the form itself.

**The missing half.** A dispatcher that actually sends the reports. This is a
scheduled RPC (`plan.md` lists "analytics reports" under missing scheduled RPCs).
Given decision 17's lesson — *any job needing only in-database state belongs in
SQL* — this one is a good SQL processor candidate: it reads
`affiliate_clicks`/`affiliate_orders` and writes `notifications`, needing no
external credential at all. It can be scheduled like the four existing
processors.

**Interactions.** Delivers through the existing notifications table and the
existing `notify` push path. The notification kind `analytics_report` already
exists in the Expo enum; check the Flutter notification kind set covers it.

**Prerequisites.** The form is buildable today; meaningful content needs A1.

---

### A11 · Curator performance columns on curator metrics

**What it does.** Flutter's `/admin/curator-metrics` currently shows counts.
Expo's equivalent adds engagement and an approval rate.

**Per-curator card.** Name, approval rate on the right, then six figures:
products, approved, pending, rejected, clicks, saves.

**Approval rate is defined precisely:** `approved / (approved + rejected)`.
Draft and pending work is *not decided yet* and is excluded from the denominator;
with no decisions the cell reads `—`, not `0%`. The Flutter project has already
implemented and unit-tested this exact rule for its overview — reuse it.

**Data source.** `curator_metrics()`. Saves come from `product_events` of type
`save`, **not** from `saved_products`, because that table is own-only under RLS
and an administrator genuinely cannot read another user's saves. That is a
correctness constraint, not an implementation shortcut.

**Prerequisites.** The RPC only.

---

### A12 · AI service settings

**What it does.** An administrator screen for the two AI credentials and their
models, with a connectivity test for each. Two independent sections because text
generation and image editing use separate keys and separate models.

**Where it appears.** Expo `admin/ai` → suggest `/admin/ai`, under "App global
settings".

**Text AI section.** API key field (write-only, `secureTextEntry`), primary model,
fallback model, plus Save / Save-and-test / Remove-saved-key. The test performs a
real round trip: it saves, then calls `ai-assist` with a small fixed review
request and reports success or the provider's error.

**Image AI section.** Image API key, image model, a standing caution that editors
must review every generated result for product fidelity and that generated images
carry provenance metadata, plus the same three buttons. Its test invokes the
image function's connectivity check.

**The security rule this screen exists to express.** *The client can replace a
key and can see whether one is configured; it never receives a key back.* The
read returns `{ model, fallbackModel, imageModel, textKeyConfigured,
imageKeyConfigured }` — booleans, not secrets. Preserve this exactly.

**Gap on the Flutter side.** The deployed `ai-assist` function does **not**
currently expose settings-get / settings-save actions (its action list is
generation-only), and it reads its provider configuration from
`private.provider_configs` / environment. So this needs either two new actions on
`ai-assist` or a small dedicated admin endpoint. Either way it must be an Edge
Function — a key must never transit a client-writable table.

**Prerequisites.** A credential-safe config endpoint. Everything else is a form.

---

### A13 · AI-assisted review

**What it does.** On the product review screen, an advisory policy check of the
curated content before approval. Returns `{ flags[], summary }` where each flag
is `{ severity: 'warn' | 'block', message }`.

**Where it appears.** Expo surfaces it from the AI settings screen's test path
and the review flow → in Flutter it belongs on `/admin/review/:id`, beside the
existing evidence order.

**Data source.** `ai-assist`, action `assist_review` — **already deployed**.
Send title, description, pros, cons, use cases, and specs.

**Interaction rule.** It is **advisory only**. A `block` flag must not disable
the Approve button; it annotates the decision. The human review decision stays
with `review_product`, which remains the sole owner of every pending transition.

**Prerequisites.** A12 (a configured key), plus a contract schema.

---

### A14 · AI-drafted category template

**What it does.** On a category's spec template, drafts a template name and a set
of typed fields by reading real AliExpress products. The administrator pastes a
few product URLs, the app ingests them through `ali-ingest`, and the AI proposes
fields the administrator then stages, edits individually, and adds.

**Where it appears.** Expo `admin/templates/[id]` → Flutter
`/admin/templates/:id`, which already exists with manual field authoring.

**Data source.** `ai-assist`, action `suggest_template` — **already deployed**.
Input is the category name, the ingested products (title, category path, variant
labels), and the existing field keys and labels so the model does not propose
duplicates. Output is `{ name, fields[] }` where a field is
`{ key, label, dataType: text|number|boolean|enum, required, filterable,
options?, placeholder? }`.

**Interactions.** Reuses the existing `ali-ingest` function and the existing
template-field editor. Proposed fields land in a **staged** state and are never
written directly — the administrator reviews, edits, and commits them through
the existing write path, so schema validation and audit stay in one place.
Field labels can be run through the `translation` function's `translate_template`
action for the non-default locale.

**Prerequisites.** A12.

---

### A15 · Manual job triggers

**What it does.** Three buttons on the admin dashboard that run a job on demand
and report the result inline:

| Button | Calls | Reports |
|---|---|---|
| Recompute scores | `recompute_scores()` RPC | `Scored N products.` |
| Run AliExpress sync | `ali-sync` | `Checked N, matched M, flagged K changed.` |
| Pull affiliate orders | `ali-orders` | `Pulled N, saved M orders.` |

Buttons disable each other while any job runs, and a failure renders as
`Failed: <server message>`.

**Where it appears.** Expo `admin/index`, a "Jobs" section → Flutter `/admin`.

**Why it matters more here than in Expo.** Given the Vault constraint that makes
Edge Function scheduling unavailable in this project, manual triggers may be the
*only* way A1 and A2 run at all in the near term. Treat this as part of shipping
them rather than a nicety.

**Interactions.** `recompute_scores` must not touch `score_pinned` — that is the
promotion override, and a recompute that clears it would silently unpromote every
promoted product. Reruns should append to `job_runs` for durable reporting.

**Prerequisites.** A1 and A2 for two of the three buttons; `recompute_scores` is
independent.

---

### A16 · User password reset — verify, do not assume

Expo has `resetUserPassword(userId)`, which calls the `admin-users` Edge Function
with `{ action: 'reset' }` and returns `{ link, email }` — a service-role
operation, because the email lives in `auth.users` and is unreachable under
client RLS.

Flutter has `generateRecoveryLink`. **This is probably already parity.** Confirm
that the Flutter path returns the same two things and is reachable from
`/admin/users`; if so, delete this row from your plan.

---

## 4. Tier 3 — Curator

Curator gaps are real but affect the fewest people, and several are small
finishing items rather than features.

---

### C1 · AI draft generation and per-field improvement

**What it does.** The two highest-leverage curator features in Expo, and the
reason the AI functions were built.

**Generate draft with AI.** One button in the editor fills title, description,
pros, cons, use cases, spec values, and suggested tags from the product's own
AliExpress signals. In Expo the button explicitly overwrites the text fields
(it is an explicit user action) but **merges** specs and tags without clobbering
existing values.

**Improve this field.** A per-field action on title, description, pros, cons, and
use cases that rewrites only that field, leaving the others untouched.

**Where it appears.** Expo `curator/edit/[id]` → Flutter `/curator/edit/:id`,
which already has every one of these fields.

**Data source.** `ai-assist`, actions `draft_product` and `improve_field` — both
**already deployed in Flutter with no Dart caller.** Input includes the product
title, a resolved `"Parent › Child"` category path (built client-side from the
category ids, because the model cannot infer meaning from a UUID), price,
currency, variant labels, the template field definitions, and the available tag
names so the model picks from the real vocabulary rather than inventing tags.

**The translation half.** Expo runs the generated English through
`translateStrings('en', 'ar', …)` and writes Arabic into the product's own
columns while keeping English in the translations map. This matters because of a
rule the Flutter project already enforces: **`ar` is refused as a translation
language** — Arabic lives in `title_ar` / `description_ar` on the product row,
and a `product_translations` row for `ar` would shadow it. So an AI draft must
write Arabic to the product columns and everything else through the
`translations` patch key. The `translation` Edge Function is deployed
(`translate_fields`, `translate_product`).

**Interactions.**
- Writes into existing editor form state; saving still goes through
  `save_product_draft` with expected-revision conflict handling. AI never writes
  to the database directly.
- Suggested tags must be intersected against the administrator-governed `tags`
  vocabulary — `save_product_draft` refuses an unknown tag id (`22023`), and
  curators cannot create tags (that is admin governance, §6).
- Generated specs must satisfy the template's typed fields and required-field
  blocker; a proposed value for a field the template does not have is dropped.

**Shape of the work.** Two JSON contracts, two repository methods, two providers,
and buttons in an existing editor. No backend.

---

### C2 · A curator's own engagement statistics

**What it does.** On the curator dashboard, a panel showing the curator's own
totals — Views, Saves, Buy taps — and a short "Most buy taps" list linking to the
three most-clicked products.

**Where it appears.** Expo `curator/index` → Flutter `/curator`. Placed between
the status count cards and the recent-products list. Hidden entirely when all
three totals are zero, rather than showing a wall of zeroes to a new curator.

**Data source.** `curator_product_stats()` returning one row per owned product:
`{ id, slug, title, status, views, saves, clicks }`, aggregated from
`product_events` scoped to the caller's own products.

**Interactions.** Rows navigate to `/curator/edit/:id`. Same underlying event
stream as A7, scoped by ownership instead of administrator RLS — the two RPCs
should agree on how a view, a save, and a click are counted.

**Prerequisites.** The RPC only. No job dependency — the events already exist.

---

### C3 · Curator affiliate performance panel

**What it does.** A 30-day modelled view of what the curator's work earned:
clicks, attributed orders, conversion rate, attributed value (GMV), estimated
commission, settled commission, and the strongest categories by clicks.

**Where it appears.** Expo `curator/index`, directly below the engagement panel →
Flutter `/curator`.

**Data source.** `curator_performance(p_days, p_curator_id)`. A curator calls it
with a null curator id and gets their own figures; an administrator may pass
another curator's id. That dual behaviour belongs inside the RPC's own
authorisation check, not in the client.

**Interactions.** Reads `affiliate_clicks` and `affiliate_orders`. Renders empty
and honest until A1 runs. Label it clearly as *modelled* / *estimated* where the
figures are pre-settlement — Expo tags the panel "30-day model" for exactly this
reason.

**Prerequisites.** A1.

---

### C4 · AliExpress drift alerts on the curator dashboard

**What it does.** An amber panel: *"AliExpress data changed on N products"*, with
each affected product listed as a link into its editor, so the curator can
re-check their copy against the new numbers.

**Where it appears.** Expo `curator/index` → Flutter `/curator`. Rendered only
when the count is greater than zero.

**Data source.** No new read — the existing owned-products query already selects
`ali_changed`. Filter client-side.

**Interactions.** Same `ali_changed` flag the administrator queue (A5) clears.
Note the ordering consequence: once an administrator accepts or dismisses a
drift, the curator's banner disappears. If that is not the wanted behaviour,
the flag needs splitting — but matching Expo means accepting it.

**Prerequisites.** A2. **The UI itself is a dozen lines** and can be built now,
rendering nothing until the flag starts being set.

---

### C5 · Campaign metrics

**What it does.** Adds a performance band to the campaign detail view: clicks,
attributed orders, conversion rate, and estimated commission for the selected
campaign, with the attribution model stated in plain words beneath —
*"Orders use last campaign click for the same product within 30 days."*

**Where it appears.** Expo `curator/campaigns` → Flutter `/curator/campaigns/:id`.
Campaign CRUD, scheduling, product membership, and the status transitions are all
already built in Flutter; only the metrics band is missing.

**Data source.** `campaign_performance(p_campaign_id, p_days)` returning
`{ days, clicks, attributedOrders, attributedGmv, estimatedCommission,
settledCommission, conversionRate }`.

**Interactions.** Attribution relies on the campaign identifier that Flutter's
product detail **already carries into product events** (`campaign_public_locale`
publishes it and the outbound action propagates it — recorded as done in Phase 4).
So the click side of this metric is already being recorded correctly today; only
the order side waits on A1.

**Prerequisites.** A1 plus the RPC.

---

### C6 · Delete draft

**What it does.** Lets a curator delete their own draft product. Expo exposes it
from the editor and from the owner action bar on the product page.

**Data source.** A plain delete on `products` under the owner RLS policy — no new
RPC. **But** see S3: the `on delete restrict` foreign keys mean this can be
refused for any product with click history. For a genuine draft that has never
been published there is no click history, so it succeeds; the refusal path still
needs handling, and it should reuse the same message-and-offer-unpublish handling
the admin path already has.

**Prerequisites.** None.

---

### C7 · Add gallery image by URL

**What it does.** A text field plus Add button beneath the editor's gallery,
accepting an image URL and appending it as a gallery item. Flutter can currently
move, re-hero, crop, and remove — but never add.

**Where it appears.** Expo `curator/edit/[id]`, immediately below the gallery
list → Flutter `/curator/edit/:id`.

**Data source.** No new backend. The gallery already travels through
`save_product_draft` under the `media` key as a complete set. An added row is a
new entry with a `url` and no `id` — which the RPC already accepts, since the
refusal it enforces is specifically about `storage_path`, not about new URLs.

**Validation to add.** Restrict to the approved provider media hosts. Lookta does
not re-host images and the media-health probe only checks approved hosts, so an
arbitrary URL would render for the curator and then quietly rot in production.
This is a trust boundary — validate it server-side too if the RPC does not
already, rather than only in the form.

**Prerequisites.** None.

---

### C8 · "Submit anyway" over warnings

**What it does.** Precisely scoped, and `benchmarking.md` slightly overstates it:
Expo's pre-submit panel separates **blockers** from **warnings**. The
"Submit anyway" button appears **only when there are zero blockers** — it lets a
curator submit despite warnings, and never lets them submit past a blocker.

Flutter currently blocks on both. The change is to split the existing check
results into the two severities and offer the override for the softer one.

**Where it appears.** Expo `curator/edit/[id]`, the submit blockers panel →
Flutter `/curator/edit/:id`.

**Data source.** None. The Flutter submission blockers already exist
(`SubmissionBlocker`, including the hero-image and required-field rules); this is
a classification change plus one button.

**Interactions.** The server-side checks in `submit_product` are unchanged and
remain authoritative. This only relaxes the client's pre-flight, which is what it
is for.

**Prerequisites.** None.

---

### C9 · Wire bulk import to the source-category mapping

**What it does.** Flutter's `/curator/discover` bulk import currently makes the
curator pick **one** Lookta category for the whole batch, because source-category
mapping did not exist when it was built. It now does —
`/admin/source-categories` and the `ali_source_categories` table are live.

Expo's bulk import instead resolves each product's own category by matching the
AliExpress category hint. The better version, now available, is to look up
`ali_source_categories.mapped_category_id` per product and fall back to the
curator's chosen category only when there is no mapping.

**Where it appears.** Flutter `/curator/discover`, the bulk import path.

**Data source.** `ali_source_categories` — the table already exists and is
already administered. `ali-ingest` returns a category hint per product.

**Interactions.** Picking the right category also picks the right spec template,
because a draft adopts its category's active template
(migration `20260728090000`). So this quietly improves template coverage on
imported drafts, not just categorisation. It is called out as open in `plan.md`
Phase 7's own assessment.

**Prerequisites.** None.

---

### C10 · AI image editing

**What it does.** Prompt-based editing of a product photograph — the example use
cases are background removal and text removal. The result is a genuinely new
image, which is why it is the feature that unlocks image storage.

**Where it appears.** Expo `curator/edit/[id]`, from the gallery → Flutter
`/curator/edit/:id`, alongside the existing crop editor.

**Data source.** `image-edit` Edge Function — **already deployed in Flutter.**
Takes `{ product_id, source_url, instruction }`, requires curator or
administrator role, requires the product to be in `draft` or `rejected` status,
calls the configured image provider gateway, and uploads the result to the
`product-media` bucket, returning:

```
{ storage_path, mime_type, provenance: { generated: true, provider, model,
  human_fidelity_review_required: true } }
```

**The blocker, restated from §1d.** `save_product_draft` currently refuses any
new media row carrying a `storage_path`, and the owner storage-read policy was
dropped. Both must change for this to work end to end:

1. Narrow the refusal so a generated, provenance-tagged object is accepted while
   an arbitrary client-supplied storage path is still refused.
2. Restore an owner-scoped read policy on `storage.objects` so the curator can
   preview the result before saving. Scope it by **ownership**, not by
   `can_edit_product`, so a submitted product still previews in the read-only
   editor — that was the reasoning the first time this policy existed.

**Interactions.**
- Generated images must be visibly marked in the gallery as generated, and the
  function's own `human_fidelity_review_required: true` flag should surface as a
  standing caution in the UI. This is an honesty requirement, not decoration.
- Deleting a draft leaves orphaned objects in the bucket. That is acceptable —
  the administrator media-health scan exists to find them — but confirm the scan
  covers the `generated/` prefix.
- Requires A12's image credential to be configured.

**Prerequisites.** A migration, a policy, A12, and a contract. The most involved
curator item here; sequence it last.

---

### C11 · Variant authoring

**What it does.** Lets a curator order and remove the SKU variants an import
brought in (colour, size, per-variant price and image).

**Status — the question this entry asked has been answered.** It recorded C11
as deferred because `ali-ingest` returned an empty variants array, and asked the
product owner to decide whether hand-authored variants were wanted. Decision 25
of `plan.md` settled both halves: the Dropshipping application returns
`ae_item_sku_info_dtos[]`, so there is something to edit, and variants are
**imported, not authored** — the curator reorders and removes, and never types
a label, a price, or an image.

That narrows the work considerably: there is no authoring form, and the editor's
patch carries **identifiers only**. A label or price travelling from a client
would be a way to rewrite what the provider said, which `source_metadata` and
`source_variant_id` exist to preserve.

**Recommendation.** Built. The server half shipped as migration
`20260804090000` (a `variants` key on `save_product_draft`, modelled on the
gallery's id-preserving delete/update rather than the tag set's delete-all,
which would have discarded the provider's own SKU identity).

---

## 5. Cross-cutting, not tied to one screen

**Amounts are text, on purpose.** Several RPCs return money as strings to
preserve decimal precision. Do not round-trip them through `double`.

**Currency is per-row.** Orders settle in the buyer's currency. Never sum GMV or
commission across currencies into one figure — group by currency, as every Expo
money surface does.

**Empty is a first-class state everywhere in this document.** Almost every screen
here will render empty for a while, because the jobs that fill their tables do
not exist yet. Each one needs an empty state that names *why* it is empty
("Commissions appear here after the nightly pull", "Trending fills in as shoppers
tap Buy") rather than a generic no-data illustration. Given that these features
will ship before their data does, this is the difference between "not built yet"
and "broken".

**CSV export.** Expo offers it on shop analytics and the analytics table. It is
the only route this data has out of the app. Worth keeping.

**The largest risk is not in this document.** `plan.md` Phase 12 names it: there
is **no `integration_test` coverage anywhere in the project**. Phases 5, 6, and 8
are otherwise complete and held open on exactly this, and the administrator
console has never been run against a real backend in a browser or emulator.
Adding eleven more admin screens on top of an untested console increases that
exposure. Building the `integration_test` harness once — it will serve phases 5,
6, and 8 simultaneously — is worth more than any single feature below A3.

---

## 6. Explicitly out of scope — do not plan these

Recorded decisions in `plan.md`, plus two corrections to `benchmarking.md`.

| Item | Why |
|---|---|
| Product comparison — `curator/compare`, comparison UI, comparison contract, AI comparison action, smart-match block | Decision 6, retired. Legacy tables stay untouched until a separately approved deprecation migration. |
| `ali-smartmatch` Edge Function | Decision 6, retired. |
| `affiliate-event` Edge Function | Retired. `log_product_event_context` is already an anon-granted, idempotency-keyed RPC doing this job, and `affiliate-link` writes the authoritative `affiliate_clicks` row. A third write path would create a second source of truth for one tap. |
| Curator-created reusable tags (`create_global_tag`) | Tag vocabulary is administrator governance. A tag is a shared public filter, not a per-product editorial decision. |
| Discovery "hot products" and "promotions" tabs, and the hot-product source behind bulk import | Decision 12 — the provider refuses both methods for this app key. `ali-discover` is `affiliate.product.query` only. Bulk import itself exists in Flutter; only its hot-product source is blocked. |
| Shipping cost, delivery estimate, dispatch country — anywhere they appear | Decision 10 — app key `521186` is not entitled to `sku.detail.get`; the gateway answers `InsufficientPermission`. These fields are null across the product page, the opportunity leaderboard, and market badges. |
| **`market_badges` RPC and shipping/delivery badges on product cards** | Listed as a gap in `benchmarking.md`, but its entire payload is shipping fee and delivery days — the fields decision 10 blocks. Building it would ship an RPC that can only return nulls. **Reclassify as blocked, not missing.** |
| **Revision restore / compare in the curator editor** | Listed as a gap in `benchmarking.md`, but the Expo tree has no revision UI at all — `editor_revision` there is only the optimistic-lock token. **Flutter's read-only revision list is ahead of Expo, not behind it.** Nothing to port. |
| Compact navigation beyond four destinations | Decision 7 — exactly Home, Explore, Likes, Profile. Any new screen here reaches users through an existing surface, not a fifth tab. |
| KWD as a display currency | Decision 8 — Kuwait pegs to an undisclosed basket, so no constant rate exists. Kuwait remains a supported *shipping destination*; country and currency are independent settings. |

---

## 7. Suggested sequencing

Ordered by value delivered per unit of work, respecting dependencies.

**Wave 0 — free wins, no backend at all.**
S1 trending rail (the RPC already exists), C8 submit-anyway, C7 add image by URL,
C6 delete draft, S3 owner actions, C4 drift banner UI. All of these are UI work
against existing endpoints; several are under a day each.

**Wave 1 — the events you already collect.**
A7 engagement statistics, C2 curator own statistics, A11 curator performance
columns, S2 following feed. Four RPCs over `product_events`, `page_events`, and
`curator_follows` — all tables that are already being written today, so these
screens have real data on day one.

**Wave 2 — the AI surfaces.**
C1 curator draft and per-field improve first (the highest-value curator feature,
and the functions are already deployed), then A12 AI settings, then A13 assisted
review and A14 template drafting. C1 needs a configured key, so A12 may need to
lead in practice — confirm whether a key is already provisioned.

**Wave 3 — the two jobs.**
A1 `ali-orders` and A2 `ali-sync`. **Resolve the scheduling question first** —
this project cannot schedule an Edge Function while Vault is empty, so decide
between provisioning Vault, an external scheduler, or shipping A15's manual
triggers as the interim answer. Ship A15 alongside them either way.

**Wave 4 — the money and history screens the jobs unblock.**
A3 earnings and funnel, A5 snapshot drift, A6 affiliate alerts, C3 curator
performance, C5 campaign metrics. All are read-only over tables the jobs fill.

**Wave 5 — the heavy analytics.**
A4 advanced analytics with its four view modes and detail screen, A8 shop
analytics, A9 promotion calendar, A10 scheduled reports. A4 is the largest single
screen in this document; do not start it before Wave 3 or most of its columns
will be empty.

**Wave 6 — the item with a migration behind it.**
C10 AI image editing, once A12 is done and the storage decision in §1d has been
made explicitly.

**Deferred pending a product decision.**
C11 variant authoring. A16 is a verification task, not a build task — check it
early and probably delete it.
