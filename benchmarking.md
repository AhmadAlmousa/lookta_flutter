# Lookta benchmark — Expo (`lookta/`) → Flutter (`lookta_flutter/`)

Scope: **features and functions only.** No code quality, architecture, or style
judgements. Written 28 July 2026 by reading both trees (routes, `src/lib/*`,
repositories, Edge Functions) and reconciling every gap against
`lookta_flutter/plan.md`.

Findings are split three ways, because they are not the same thing:

- **Gap** — Expo has it, Flutter does not, and nothing says it was dropped.
- **Retired** — a recorded decision in `plan.md` to *not* build it. Not a gap.
- **Blocked** — an AliExpress entitlement or external limit, not code.

---

## 1. Headline

Flutter has reached parity on the **shopper** surface and on **catalogue
governance**. The two real holes are:

1. **Analytics and money.** Every Expo admin/curator surface that reads a
   number — analytics, shop analytics, earnings, affiliate funnel, curator
   stats, product history, opportunity leaderboard, promotion calendar — is
   missing, and they share one root cause: the RPCs behind them were never
   ported. This is ~11 Expo screens.
2. **AI-assisted authoring.** Expo's curator editor has AI draft generation,
   per-field AI improvement, and AI image editing; the admin console has AI
   service settings and AI template drafting. Flutter's `ai-assist` and
   `image-edit` Edge Functions are deployed but **no Flutter UI calls them.**

Everything else is either small (a handful of individual actions) or recorded
as retired/blocked.

---

## 2. Route parity

### Shopper / public

| Expo route | Flutter | Notes |
|---|---|---|
| `(public)/index` Home | `/` | **Gap:** "From creators you follow" feed missing |
| `(public)/browse` | `/browse` | **Gap:** trending rail (`getTrending`) missing |
| `(public)/search` | `/search` | parity |
| `(public)/shortlist` | `/likes` | parity (renamed) |
| `(public)/profile` | `/profile` | parity |
| `product/[slug]` | `/product/:slug` | **Gap:** owner/admin inline actions, market badges |
| `category/[slug]` | `/category/:slug` | parity |
| `collection/[slug]` | `/collection/:slug` | parity |
| `campaign/[slug]` | `/campaign/:slug` | parity |
| `creator/[id]` | `/creator/:id` | parity |
| `notifications` | `/notifications` | parity |
| `saved-searches` | `/saved-searches` | parity |
| `watchlists` | `/watchlists` | parity |
| `(auth)/*` (5 screens) | `/login` `/register` `/forgot-password` `/reset-password` | parity |

### Curator

| Expo route | Flutter | Notes |
|---|---|---|
| `curator/index` | `/curator` | **Gap:** engagement panel, affiliate performance panel, drift alerts |
| `curator/new` | `/curator/new` | parity |
| `curator/products` | `/curator/products` | parity |
| `curator/discover` | `/curator/discover` | partial — search tab only (see §5) |
| `curator/edit/[id]` | `/curator/edit/:id` | **largest single gap** — see §4 |
| `curator/campaigns` | `/curator/campaigns` + `/:id` | **Gap:** campaign metrics |
| `curator/promotion-calendar` | — | **Gap** |
| `curator/compare` | — | **Retired** (decision #6) |

### Admin

| Expo route | Flutter | Notes |
|---|---|---|
| `admin/index` | `/admin` | dashboard present; fewer entries |
| `admin/review/[id]` | `/admin/review/:id` | parity |
| `admin/products` | `/admin/products` | parity (bulk, pin, delete, rating override all present) |
| `admin/categories` | `/admin/categories` | parity |
| `admin/templates` + `[id]` | `/admin/templates` + `:id` | **Gap:** AI template draft |
| `admin/tags` | `/admin/tags` | parity |
| `admin/collections` | `/admin/collections` | parity |
| `admin/sections` (homepage) | `/admin/homepage` | parity |
| `admin/source-categories` | `/admin/source-categories` | parity |
| `admin/media-health` | `/admin/media-health` | parity (Flutter has a server-side probe Expo lacks) |
| `admin/metrics` (curator) | `/admin/curator-metrics` | partial — counts only, no performance |
| `admin/users` | `/admin/users` | parity |
| `admin/notifications` (broadcast) | `/admin/broadcasts` | parity |
| `admin/settings` | `/admin/settings` | parity |
| — | `/admin/audit` | **Flutter-only** |
| `admin/analytics` + `analytics/[id]` | — | **Gap** |
| `admin/shop-analytics` | — | **Gap** |
| `admin/stats` | — | **Gap** |
| `admin/earnings` | — | **Gap** |
| `admin/affiliate-alerts` | — | **Gap** |
| `admin/promotion-calendar` | — | **Gap** |
| `admin/reports` (scheduled) | — | **Gap** |
| `admin/snapshots` (drift) | — | **Gap** |
| `admin/ai` (service settings) | — | **Gap** |

**Score: 14 of 23 Expo admin surfaces exist in Flutter, plus 1 Flutter-only.**

---

## 3. Missing admin functions

All of these exist in `lookta/src/lib/admin.ts`. Grouped by root cause.

### 3a. Blocked on missing analytics RPCs

| Expo function | Backing RPC | Screen |
|---|---|---|
| `getAdminAnalytics(filters)` | `admin_analytics_products` | `admin/analytics` |
| `getAdminCountryAnalytics()` | `admin_analytics_countries` | `admin/analytics` |
| `getAdminProductHistory(id, days)` | `admin_product_history` | `admin/analytics/[id]` |
| `getShopAnalytics(days)` | `shop_analytics` | `admin/shop-analytics` |
| `getAdminStats(days)` | `admin_stats` | `admin/stats` |
| `getEarnings(days)` | `affiliate_earnings` | `admin/earnings` |
| `getAffiliateFunnel(days)` | `affiliate_funnel` | `admin/earnings` |
| `getOpportunityLeaderboard()` | `opportunity_leaderboard` | `admin/index` |
| `getPromotionExpiryCalendar()` | `promotion_expiry_calendar` | `admin/promotion-calendar` |
| `listCuratorMetrics()` | `curator_metrics` | `admin/metrics` (Flutter shows counts only) |

The `admin_analytics_products` filter set Expo supports and Flutter has no
equivalent for: status, category, subcategory, sort, growth period, min/max
price, min orders, min growth, days, limit, offset.

`plan.md` already lists all of these under **"Missing backend contracts"** —
this section is the client-side consequence, not new information.

### 3b. Missing regardless of RPCs

| Missing | Expo source |
|---|---|
| Scheduled analytics reports (subscribe / configure) | `getAnalyticsReportSubscription`, `saveAnalyticsReportSubscription` |
| Snapshot-drift queue: list, accept, dismiss | `listSnapshotChanges`, `acceptSnapshot`, `dismissSnapshot` |
| Affiliate data alerts screen | `admin/affiliate-alerts.tsx` |
| AI service settings + image-AI connectivity test | `loadAiSettings`, `saveAiSettings`, `testImageAiSettings` |
| AI-assisted review | `aiReview` |
| AI-drafted template | `aiDraftTemplate` |
| AI explanation of an opportunity | `aiExplainOpportunity` |
| Manual job triggers: recompute scores, run sync, pull orders | `recomputeScores`, `runAliSync`, `runAliOrders` |
| Password reset for a user | `resetUserPassword` — Flutter has `generateRecoveryLink`; verify it covers the same case |

Present in Flutter, confirmed no gap: pin/promote, bulk status, bulk delete,
rating override, user role/active/display-name, broadcast campaigns, review
approve/reject, all catalogue governance.

---

## 4. Missing curator functions

From `lookta/src/lib/curator.ts` and `curator/edit/[id].tsx`.

| Missing | Expo source | Note |
|---|---|---|
| **AI draft generation** ("Generate draft with AI") | `aiDraft()` | `ai-assist` Edge Function is deployed in Flutter, unused |
| **Per-field AI improve** (title, description, pros, cons, use cases) | `aiField()` | same |
| **AI image editing** | `aiEditImage()` → `image-edit` | `image-edit` deployed in Flutter, unused |
| **Auto-translate title EN→AR on draft creation** | `createDraft()` → `translateStrings` | `translation` deployed in Flutter, unused |
| **Variant authoring** | `createDraft`/`saveDraft` `variants` | Flutter *renders* variants on product detail; cannot author them. Recorded as deferred, not retired — reason given: `ali-ingest` returns an empty array |
| **Add image by URL** | editor `ImageCropEditor` sibling | Flutter can move/hero/crop/remove only |
| **Delete draft** | `deleteDraft()` | no Flutter repository method |
| **Own engagement stats** (views / saves / buy taps / most-clicked) | `myProductStats()` → `curator_product_stats` | needs RPC |
| **Affiliate performance panel** (clicks, attributed orders, conversion, GMV, est. + settled commission, top categories) | `getCuratorPerformance()` → `curator_performance` | needs RPC |
| **AliExpress drift alerts on the dashboard** | `listMyProducts().aliChanged` | |
| **Promotion calendar** | `curator/promotion-calendar.tsx` | needs RPC |
| **Campaign metrics** | `curator/campaigns.tsx` | CRUD present, metrics absent |
| **Revision restore / compare** | editor | Flutter shows a read-only revision list |
| **"Submit anyway" override** on failed pre-checks | editor | Flutter blocks hard |

Present in Flutter, confirmed no gap: ingest from URL, draft create, save with
expected-revision conflict handling, submit, status filtering, tag assignment,
per-language copy, template specs, gallery hero/crop/reorder, discovery import.

---

## 5. Missing shopper functions

| Missing | Expo source |
|---|---|
| **"From creators you follow" feed** on Home | `getFollowingFeed()` → `following_feed` RPC (not ported) |
| **Trending rail** on Browse | `getTrending(12, 30)` |
| **Market badges** on cards | `getMarketBadges()` → `market_badges` RPC (not ported) |
| **Owner/admin inline actions on product detail** (Edit / Add to collection / Remove) | `OwnerActions` in `product/[slug].tsx` — `plan.md` Phase 4 defers these to Phases 7/8 |

Present in Flutter and confirmed: full gallery, trust cards kept distinct
(feedback % / 30-day orders vs internal rating), price movement, coupon,
highlights, pros/cons, variants display, spec table, curator card, related
rail, sticky buy bar, share, save, watch, notifications, saved searches,
watchlists, language/theme/currency preferences.

---

## 6. Missing Edge Functions and jobs

| Expo has | Flutter | Impact |
|---|---|---|
| `ali-sync` | missing | no catalogue refresh from the provider |
| `ali-orders` | missing | no affiliate order pull → earnings/commission everywhere reads empty |
| `affiliate-event` | missing | **Retired** — client events go through queued logging instead |
| `ali-smartmatch` | missing | **Retired** (decision #6) |

Flutter-only: `fx-refresh`, `media-health`.

Missing **schedules** (from `plan.md`): catalogue sync, score recomputation,
affiliate order pull, device-notification dispatch, broadcast dispatch,
analytics reports.

**Live defect, already recorded:** `fx-refresh` has no `pg_cron` schedule, all
56 `fx_rates` rows expired 27 July 21:26 UTC, so `catalog_search_locale`
returns `null` for every display-currency price. The public web catalogue is
unaffected. Scheduling it needs `pg_net` plus the service key in Vault.

---

## 7. Deliberately out of scope — do **not** treat as gaps

Recorded decisions in `plan.md`. Listed so this report is not read as a
build list.

| Item | Decision |
|---|---|
| Product comparison (`curator/compare`, comparison UI/contract, AI comparison) | #6 retired |
| Smart-match block on product detail (`ali-smartmatch`) | #6 retired |
| `affiliate-event` Edge Function | retired |
| Curator-authored reusable tags (`create_global_tag`) | tag creation is admin governance |
| Image upload/storage | crop is metadata over the provider URL; upload waits until AI editing needs new pixels |
| Discovery "hot products" and "promotions" tabs | #12 — provider refused; `ali-discover` is `affiliate.product.query` only |
| Shipping cost, delivery estimate, dispatch country | #10 — `sku.detail.get` not entitled |
| Compact navigation beyond four destinations | #7 — exactly Home, Explore, Likes, Profile |

Note this makes Expo's `bulkImportHotProducts` only *partially* a gap: bulk
import exists in Flutter's discover page (ten at a time, per-item reporting);
the hot-product source feeding it is the blocked part.

---

## 8. Where Flutter is ahead

- `/admin/audit` — audit event history. No Expo equivalent.
- `media-health` as a server-side Edge Function probing provider hosts, versus
  Expo's client-side check.
- `fx-refresh` — currency conversion Expo never had (currently unscheduled).
- Typed transport contracts (13 JSON contracts reconciled with Dart consumers)
  and generated DB types.
- 239 passing tests; clean `dart analyze` / `dart format`; a clean live
  authorization audit and 27 passing negative RLS/ownership tests.

Counterweight, from `plan.md` Phase 12: **there is no `integration_test`
coverage anywhere**, which the plan names as the single largest remaining
risk. Phases 5 and 6 are otherwise complete but held open on exactly this.

---

## 9. Suggested order

1. **`ali-orders` + `ali-sync`.** They unblock earnings, commission, curator
   affiliate performance, and drift/snapshot alerts in one move — the largest
   fan-out per unit of work.
2. **The analytics RPC batch.** One migration covering
   `admin_analytics_products`, `admin_product_history`,
   `admin_analytics_countries`, `shop_analytics`, `admin_stats`,
   `curator_product_stats`, `curator_performance`. Then ~8 admin screens and
   2 curator panels become UI-only work.
3. **Schedule `fx-refresh`.** It is a live user-visible defect (`null` prices),
   and cheapest of the three.
4. **Wire the AI surfaces.** The Edge Functions are already deployed; this is
   client work only — draft generation, per-field improve, image edit,
   auto-translate, AI settings.
5. **Small curator items.** Delete draft, add image by URL, "submit anyway",
   revision restore.
6. **Following feed + market badges** (2 RPCs), then owner actions on product
   detail.
7. **Variants authoring** — only once `ali-ingest` returns them, or a curator
   actually asks to hand-author.
