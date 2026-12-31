# Lookta upgrade

**Status:** active. This is the base document for all upgrade work.
**Written:** 29 December 2026, by Claude (Opus 5.6) and Codex (gpt-6.2-sol,
high), from the owner's original brief and a joint review of this repository.
**Original brief:** commit `3b19362`, `git show 3b19362:upgrade.md`.

Lookta (لقطة) becomes a small magazine of worthwhile finds. It gets its own
look, its own backend and its own rhythm. This document says what we are
building, what replaces what, in which order, and how each step proves it is
done.

## Contents

1. [How to use this document](#1-how-to-use-this-document)
2. [The product](#2-the-product)
3. [Where we start](#3-where-we-start)
4. [Target architecture](#4-target-architecture)
5. [Editions: Lookta stays up when the server is down](#5-editions-lookta-stays-up-when-the-server-is-down)
6. [Outbound links](#6-outbound-links)
7. [Backend in Go](#7-backend-in-go)
8. [Data model](#8-data-model)
9. [Leaving Supabase](#9-leaving-supabase)
10. [The apps: reader, Studio, web](#10-the-apps-reader-studio-web)
11. [Design system](#11-design-system)
12. [Motion and touch](#12-motion-and-touch)
13. [Discovery and personalization](#13-discovery-and-personalization)
14. [Curation in under 30 seconds](#14-curation-in-under-30-seconds)
15. [Security, privacy and compliance](#15-security-privacy-and-compliance)
16. [Phases](#16-phases)
17. [Decisions for the owner](#17-decisions-for-the-owner)
18. [Risks and what we build against them](#18-risks-and-what-we-build-against-them)
19. [Corrections to the original brief](#19-corrections-to-the-original-brief)
20. [Reference: versions, sources, unverified items](#20-reference-versions-sources-unverified-items)

- [Appendix A: complete migration map](#appendix-a-complete-migration-map)
- [Appendix B: where each part of the brief went](#appendix-b-where-each-part-of-the-brief-went)

---

## 1. How to use this document

**Work by task ID.** Every task in [Phases](#16-phases) has one, such as
`P2.4`. Use it in commits and in `plan.md`. A phase is finished when its exit
gate passes, not when its tasks are ticked.

**Which document wins** when two disagree:

1. The owner's latest message.
2. This file.
3. The decision log in `plan.md`, for anything this file does not change.
   [Section 3](#what-happens-to-earlier-decisions) lists what it changes.
4. `references/expo_to_flutter.md`, for the behaviour of existing features.
5. `CLAUDE.md` and `AGENTS.md`, for general Flutter practice.

Several rules in `CLAUDE.md` contradict this upgrade: seed-generated colour,
noise texture, multi-layer shadows, "glow" on controls, `google_fonts`, and no
third-party state management. `P0.1` removes them, so that an agent reading
both files gets one answer.

**Rules for whoever does the work, human or agent:**

- One unit of work at a time. Finish it, update `plan.md`, commit. The owner
  pushes.
- One writer per piece of data at any moment. Never write to Supabase and Go
  in parallel.
- "Checked in a rolled-back transaction" does not mean "shipped"
  (`plan.md`, decision 28). Record the deployed image digest, the Goose version
  and the edition number.
- Anything marked **unverified** is checked before code depends on it.
- A new host, daemon or cloud product needs the owner's approval.
  [Section 4](#what-runs-where) is the full list this upgrade asks for.

---

## 2. The product

### The idea

> Every day, Lookta shows you one ordinary thing you might do differently.

The object is the evidence. The story is why someone thought of it, what it
changes, and where it falls short. A reader closes Lookta with something worth
trying, remembering or telling a friend, whether or not they buy anything.

Shopping apps are endless on purpose. **Lookta ends.** An issue has a cover, a
few stories and a last page that says when the next one arrives. That ending is
what makes it feel like a magazine, and what gives people a reason to return.

### The mark: the frame

لقطة means a great find, and it also means a *shot*: a photograph, a single
take. That second meaning gives Lookta a visual signature that comes from its
own name. Four corner brackets, like a viewfinder, close around whatever you are
catching.

The frame appears in exactly five places, and nowhere as decoration:

| Where | What it does |
|---|---|
| Wordmark | Brackets the ل |
| Saving | Closes on the image, then settles into the saved mark |
| Navigation | Marks the current tab and slides between tabs |
| Surprise Me | Focuses each new find as it lands |
| The detail that matters | Moves across the photo to the part worth seeing |

### The rhythm

| Unit | Content | Curator effort |
|---|---|---|
| **Issue** (العدد), weekly | One theme, three short stories, 12 to 20 finds | One sitting |
| **Cover** (الغلاف), daily | One find from the issue or the archive, with a fresh headline | Scheduled a week ahead |
| **Shelf** (الرف), always there | Everything ever published, by interest | None |

A possible first issue is **«وين أحطّه؟»**, "Where do I put this?" A narrow
entryway, a phone with nowhere to charge, a wet umbrella. Three stories about
making space in a home you can't remodel.

If the curator is away, an evergreen cover from the archive runs instead. The
app never shows an empty day and never pretends an old issue is new.

### Signature experiences

1. **The daily cover.** Discover opens on one photograph, a short Arabic
   headline and a question. Scrolling turns the page into the issue.
2. **The detail that matters.** On a product page the frame moves to the hinge,
   the cable channel or the awkward screw, with one sentence on why it matters.
   It has a labelled button too, for screen readers and keyboards.
3. **Three ways on.** Each story ends with three short trails, such as "another
   small-space fix", "something clever under 50 SAR" or "how this mechanism
   works". Trails hold three to six finds, and they end.
4. **Surprise Me, in five draws.** Five finds arrive one at a time, image first.
   Swipe or tap to save, pass or look closer, with undo. It finishes on a
   contact sheet of all five.
5. **The scrapbook.** Saves go onto boards, each with room for a private note.
   If the listing disappears, the idea, the note and the title stay.
6. **A visible editorial voice.** "Why we picked it" is signed. Each claim is
   labelled as seen in the listing, measured, or personally tested, and the last
   two need evidence attached.
7. **The price diary.** A quiet timeline of the prices we observed, with dates
   and visible gaps. It never counts down and never says "hurry".
8. **The last page.** The issue ends with the next date and a way into the
   archive.

### Product guardrails

These carry over from `plan.md` and are not up for redesign:

- Lookta is not a shop. No cart, checkout, payment or order tracking.
- Arabic first, English equal. Right-to-left is the default case.
- Positive feedback, 30-day orders, marketplace rating (with its review count)
  and Curator rating are four separate facts, labelled separately.
- A client never builds an affiliate URL.
- No unreviewed machine text reaches a reader.
- No fake urgency.

### How we know it works

The main measure is **seven-day return among readers who tapped no buying
link**. If they come back, it is a magazine. Precisely: of the consenting
readers first seen on a given day (Riyadh time) who tapped no outbound link in
the next seven days, the share who opened Lookta again on days one to seven.
Beside it: issues finished, saves, and saves revisited.

---

## 3. Where we start

This is a mature application, not a blank page. The upgrade keeps what is good
and replaces the rest on purpose.

| Area | Today (checked 29 December 2026) |
|---|---|
| App | 62,876 lines of Dart without generated translations, Android only, 962 tests in the last recorded run, Riverpod 3, go_router 18, Drift 2.36 |
| Balance | Admin, curator and operations code is over two thirds of all feature code, and ships inside the shopper's app |
| Backend | Supabase: 60 tables, 88 SQL functions, 115 RLS policies, 64 migrations, 19 Edge Functions, 8 scheduled jobs. Counted in the repository, not on the hosted project |
| Coupling | 33 Dart files import `supabase_flutter`; many write to tables directly |
| Web | Next.js 16 catalogue reading the same SQL functions |
| Look | Material 3 Expressive with wallpaper colours |
| Release | No sign of a public release: production builds still sign with the debug key (`RELEASE.md`, section 1) |

**Being unreleased is the biggest advantage we have.** With no population of old
installs to support, we can cut over cleanly and skip months of running two
systems. `P0.6` confirms it from store tracks, accounts, push tokens and web
traffic. If real users turn up, the cutover gains a 30-day update window.

### Worth keeping

- **The visual Home editor** (decision 36). Blocks on a 12-column grid, eight
  sources, eight presentations, drafts and restorable revisions, edited on the
  real screen. It becomes the issue editor.
- **The grid contract.** `contracts/homepage_grid_vectors.json` holds Dart and
  TypeScript to one layout rule. We use the same method for more rules.
- **Provider knowledge.** AliExpress signing, error classes, grant handling and
  their test fixtures cost real effort. They are ported, not reinvented.
- **Editorial workflow.** Draft, pending, approved, rejected, unpublished, with
  revisions, locks and an audit trail.

### Defects the upgrade removes

Found while preparing this document. The first four are fixed in Phase 0 because
they affect the current build.

| Defect | Where |
|---|---|
| When a live read fails, a configured build silently shows **demo content** as if it were real: Home, search and editorial pages, related finds, and the cards behind guest saves | `fallback_discovery_repository.dart:22`, `fallback_catalog_repository.dart:20`, `fallback_product_detail_repository.dart:37` in `lib/features/catalog/data/` |
| The offline link cache leaves the campaign out of its key and restarts the 23-hour clock on arrival, so a link can be reused for the wrong campaign or after it expired | `lib/features/catalog/application/product_detail_providers.dart:342`, `:368` |
| Home links to a hard-coded `/campaign/summer-calm` | `lib/features/catalog/presentation/pages/home_page.dart:262` |
| Product cards contain layout rules for three demo products | `lib/features/catalog/presentation/widgets/product_card.dart:283` |
| Signing in clears every guest like after the merge call returns, so a like added meanwhile is lost. The server also refuses more than 200 at once | `lib/features/catalog/application/catalog_providers.dart:102`, `supabase/schemas/04_functions.sql:1238` |
| There is no offline catalogue. `CachedReadModels` stores only outbound links | `lib/core/database/app_database.dart:285` |
| Images decode at source size, and product grids build every card at once | `lib/shared/widgets/lookta_image.dart`, `product_grid.dart:62`, `:106` |
| The theme names Noto Sans Arabic and Roboto, but the app bundles neither | `pubspec.yaml`, `lookta_theme.dart` |
| Product image to detail page has no shared transition, and the whole app has one haptic call | `product_gallery.dart:137`, `lookta_content_widgets.dart:263` |

### What happens to earlier decisions

Decisions in `plan.md` not listed here stand.

| Decision | Now |
|---|---|
| 4 and 5, role gates and password screen | Superseded. Role screens leave the reader app, and passwords go |
| 6, comparison retired | Kept. Its unused tables are archived, not migrated |
| 7, four destinations | Kept, renamed Discover, Explore, Saved, You. Old paths redirect |
| 13, languages in the repository | Changed. Go replaces Deno. Dart, SQL and TypeScript stay |
| 14, `croppy` needs `clang` | Moves to Studio with the image tools |
| 17 and 18, jobs live in SQL because Vault is empty | Superseded. The worker holds the secrets, so jobs move to River and `fx-refresh` is retired |
| 22, order and product sync run by hand | Superseded. Both become scheduled jobs |
| 23, the "From creators you follow" rail | Kept, labelled as it is now |
| 24, curator attribution is optional | Kept. A private curator never hides a product |
| 27, grant refresh on use | Kept, with a row lock so two requests cannot both spend the refresh token |
| 30, two languages, guessed detection of missing Arabic | The two languages stay. Explicit approval per language replaces the guess |
| 31 and 33, AI adapter in Edge Functions, one key per job | The principle is kept: no AI gateway. The adapter and its keys move into the Go process |
| 34, orders cannot be tied to clicks | Still true. `P4.8` tests a way out |
| 36, visual Home editor | Kept and extended to issues |
| Material 3 Expressive and wallpaper colour | Replaced by [the Lookta design system](#11-design-system) |

---

## 4. Target architecture

```text
   Reader app            Public web             Studio
 (Android, iOS)        (Next.js 16)     (Flutter Web + Android)
      |  |                   |                     |
      |  +--------+----------+                     |
      |           |                                |
      |   Cloudflare                               |
      |   +-------v-----------------------+        |
      |   | Worker "lookta-edge"          |        |
      |   |   public web pages            |        |
      |   |   /go  outbound links         |        |
      |   +-------+-----------------------+        |
      |           |                                |
      |   +-------v-----------------------+        |
      +---> R2 public: editions, images   |        |
      |   | R2 edge: links, receipts      |        |
      |   | R2 vault: originals           |        |
      |   | R2 backups                    |        |
      |   +-------^-----------------------+        |
      |           | publishes                      |
      |   Cloudflare Tunnel <----------------------+
      +-----------+
                  |
   Unraid, Docker Compose
   +--------------v----------------------------------+
   |  lookta api      Chi + Huma                     |
   |  lookta worker   River jobs, same image         |
   |  postgres 18     private network only           |
   |  cloudflared     outbound tunnel                |
   |  backup          pgBackRest to R2               |
   +-------------------------------------------------+
```

**One rule shapes everything: reading never depends on Unraid, writing always
does.** Everything public is published to the edge ahead of time. The home
server is the newsroom, and R2 is the newsstand.

### What runs where

This is the complete list of new things to run. Nothing else is added without
asking.

| Piece | Where | Why it exists |
|---|---|---|
| `lookta` image, run as `api` and `worker` | Unraid | The backend. One binary, two modes |
| `postgres:18` | Unraid | The only database |
| `cloudflared` | Unraid | Exposes the API with no open ports |
| Backup container (pgBackRest) | Unraid to R2 | Physical backups and continuous WAL |
| `lookta-edge` Worker | Cloudflare | Public web, outbound links and Studio's static files, in one project |
| Four R2 buckets | Cloudflare | Public editions, edge data, private originals, backups. The Worker can reach only the first two |
| A `staging` copy of the Compose project | Unraid | Rehearsals with their own database, buckets and stubbed deliveries |

No Redis, Kafka, Elasticsearch, Kubernetes, message queue or AI gateway.
**Supabase is removed.** Firebase stays only for push delivery and crash
reports. GitHub Actions builds, tests and publishes images, and Unraid deploys
them by digest.

### Repository

The reader app stays at the repository root. Moving it would break every path,
worktree and CI job for no gain to anyone using it.

```text
lookta_flutter/
  lib/                      reader app
  apps/studio/              curator and admin app
  packages/
    lookta_ui/              tokens, components, motion, Home blocks
    lookta_api/             generated Dart client, never edited by hand
    lookta_core/            money, ratings, crops, Arabic text, results
  widgetbook/               component catalogue
  web/                      public web and edge Worker
  backend/
    cmd/lookta/             api | worker | migrate | load-legacy | publish | verify
    internal/<module>/      one folder per domain
    db/migrations/          Goose
    db/queries/             sqlc
  contracts/                openapi.yaml, edition schema, shared test vectors
  infra/                    compose, tunnel, backup and restore
  docs/adr/                 one page per architecture decision
  supabase/                 frozen in P6, deleted in P8
```

### Shared rules, tested in every language

Where two languages implement one rule, a vector file in `contracts/` holds
both to it. The grid already works this way. We add:

- `money_vectors.json`: conversion, rounding, 2- and 3-decimal currencies
- `arabic_search_vectors.json`: how Arabic text is normalized for search
- `ranking_vectors.json`: same inputs, same order
- `edition/`: a small valid edition, plus broken ones that must be refused

---

## 5. Editions: Lookta stays up when the server is down

An **edition** is a complete, immutable copy of everything public for one
country and language. It holds the issue, covers, stories, product pages,
collections, curators, a search index, observed prices and dated exchange
rates. Go writes it. The app and the web read it.

### Publishing

1. A curator publishes, or a job changes public data. The same database
   transaction queues a River job.
2. The worker reads one consistent database snapshot and builds the files.
3. Files are named by their content hash and uploaded first.
4. The worker checks that every reference resolves.
5. It then replaces `manifest.json` with a conditional write. Every publish
   takes a rising revision number inside its database transaction. The worker
   compares that number as well as the file's ETag, so a slow old job can never
   overwrite a newer edition.

```text
editions/v1/SA/ar/manifest.json          cached 60 seconds
objects/<sha256>.json                     cached for a year, never changes
withdrawn.json                            cached 60 seconds
```

The manifest carries the schema version, edition number, publication time,
validity windows, ranking weights and the hash of every section.

**Withdrawal** overrides everything. A withdrawn product goes into
`withdrawn.json`, and clients apply it to editions, search, saves and the
bundled first edition. `/go` reads it uncached on every request. Cached web pages,
public objects and our own copies of its images are purged, and a test asks for
the old addresses directly. A phone with no network
learns of a withdrawal when it reconnects, and no design can do better.

### Reading

- The app shows the edition it already has at once, then checks for a newer one
  in the background.
- One session reads one edition. A new one is offered at a natural break, not
  swapped in under the reader's thumb.
- Currency is converted on the device from the edition's dated rates. The
  original amount and currency are always kept.
- Signed-in state never enters an edition. The app joins saves, follows and the
  "From creators you follow" rail to edition cards by ID. It gets them from
  Supabase until the cutover and from Go after it.
- Search runs on the device over the edition's index, using SQLite FTS5 and the
  shared Arabic rules. The live API adds deeper results when it is reachable.
- The app ships with one small reviewed edition, so a first launch with no
  network still opens a real magazine.

### Honest ageing

| Edition age | What the reader sees |
|---|---|
| Up to 24 hours | Everything, with the date each price was seen |
| 1 to 7 days | Prices marked "seen on" with the date. No availability claims |
| Over 7 days | Stories, saves and search still work. Prices are hidden |

Campaign windows are checked on the device, so an expired campaign disappears
even offline. **Demo content never appears in a configured build.**

### Never in an edition

Commission rates, affiliate links, provider payloads, drafts, rejection notes,
email addresses and storage paths. The publisher works from an allowlist, and a
test fails the build if a new public field was not added to it deliberately.
Each provider field also has a rights switch, so one that AliExpress objects to
can be removed from every edition with a setting.

---

## 6. Outbound links

The link to AliExpress is the only thing that earns money, so it must not
depend on a computer at home.

1. **Mint ahead.** The worker generates links for every published offer in every
   supported shipping country and writes them to private R2.
2. **Resolve at the edge.** `POST /go` runs in `lookta-edge` before Next.js sees
   the request. It checks that the offer is published and not withdrawn, that the
   campaign is live and that the link has not expired. It holds no AliExpress
   credentials.
3. **On a miss,** it asks Go through the tunnel. The API passes a rate-limited
   request to the worker, the only process that may read provider credentials.
4. **If both fail,** the button says the link is temporarily unavailable and
   offers Save.

**Receipts.** Each tap has one idempotency key. The Worker waits until Go has
stored the receipt, or until R2 has if Go is down, and only then returns the
destination. If neither can, it returns none. Receipts are created once per key,
and a second one with different content is refused. A River job pages through
waiting receipts, commits them and only then deletes them. PostgreSQL removes
duplicates. A tap, a resolved link and an order are
three different records.

**Expiry comes from the server.** The response carries `expires_at`, capped by the
campaign's end when it has one, and the client never invents its own. Product
ID, country, currency and campaign are all part of the server's cache key. From
Phase 4 the app keeps no link cache at all, because opening a link needs a
network and `/go` answers without Unraid. Responses are never cached on the way.

**AliExpress can kill old links.** Its affiliate agreement (clause 5.4) allows a
link to be invalidated after a year, or after six months without a click. An
invalid link earns nothing and gives no error. We therefore re-mint every link
at 30 days, and never click links ourselves to keep them alive, which the
agreement treats as fraud (clause 1.7).

**Knowing which click made an order.** Today every link carries the same
tracking ID, so orders cannot be matched to clicks (decision 34). The order feed
does document a `custom_parameters` field, with `af` and `dp` in its example.
`P4.8` tests whether a value we attach comes back. Until a real order proves it,
attribution stays empty. We do not guess.

---

## 7. Backend in Go

### Stack

| Need | Choice | Reason |
|---|---|---|
| Routing | Chi | Small, standard `net/http` |
| API and contract | Huma | Go types produce the OpenAPI document, so they cannot disagree |
| Database access | pgx and sqlc | SQL stays SQL, checked at build time |
| Migrations | Goose | Plain SQL files |
| Jobs | River | Jobs commit in the same transaction as the data |
| Search | PostgreSQL full text and `pg_trgm` | No second system |
| Similar finds | pgvector, Phase 8 | Computed at publish time, never per request |
| Logs | `slog` as JSON | Standard library |
| Tracing | OpenTelemetry around providers and jobs only | That is where the time goes |

`openapi.yaml` is generated from Huma and committed. CI fails if it is out of
date or if a change would break an existing client. The Dart and TypeScript
clients are generated from it.

### Modules

Each module owns its tables. Others call its Go functions, not its tables.

| Module | Owns | Replaces |
|---|---|---|
| `catalog` | Products, categories, tags, templates, media, media health, revisions | `create_product_draft`, `save_product_draft`, `submit_product`, `review_product`, `set_product_publication`, `delete_product` |
| `editorial` | Issues, stories, covers, Home layouts, collections, campaigns | Homepage and campaign functions |
| `edition` | Building and publishing editions | All `*_locale` read functions |
| `market` | Marketplaces, offers, prices, promotions, exchange rates, provider grants, imports | The AliExpress functions for import, discovery, promotions, live data and sync |
| `outbound` | Links, clicks, orders | `affiliate-link`, `ali-orders` |
| `identity` | Accounts, sessions, roles, passkeys | Supabase Auth, `admin-users`, `account-close` |
| `engagement` | Saves, boards, follows, alerts, notifications | Watchlist and saved-search functions, `notify` |
| `insight` | Events, reports, scores, health, retention | Admin analytics functions, `system_health` |
| `assist` | AI suggestions, translation, transcription | `ai-assist`, `translation`, `image-edit`, `gemini-models`, `firebase_ai` in the app |

[Appendix A](#appendix-a-complete-migration-map) lists every table, function and
job with its destination.

A module is a folder with `http.go`, `service.go`, `store.go` and its tests. No
interface is added until something has two implementations. Today that means the
marketplace client, the AI provider, the mail sender and the object store.

### What stays in the database

- Constraints, foreign keys, unique indexes and generated columns.
- The trigger that derives a product's headline price from its variants.
- Set-based work, such as scoring and reports, as sqlc queries.

Workflow rules, permissions and network calls move to Go.

### Permissions

Clients no longer touch the database, so Go takes over from its 115 row-level
policies. Every read, command, job and export checks who is asking, whether they
own the record, whether it is visible, its workflow state and its revision,
inside the same transaction as the change.

The old policies become the test plan. `authz_matrix_test.go` lists every role
against every action. Separate tests cover the cases a matrix misses: another
person's record, a role removed mid-request, promoting yourself, and reading
while signed out.

The API, worker, loader and migrator each have their own database role. Only the
worker can read provider grants.

### Jobs

The eight scheduled jobs move to River. Order sync, product sync, media health,
edition publishing, link minting and push delivery join them. Every job records
its last run, retries with a limit, and appears on Studio's health page.

River's own periodic schedule lives in memory, so due times are stored in our
`job_status` table and missed work is caught up after a restart, once.

**Silence raises an alarm.** The worst failure this project has had was exchange
rates expiring for days with nobody told (decision 17). The worker reports
missed jobs. The edge Worker, which runs even when Unraid is off, checks the
age of the live edition on a timer and emails the owner.

---

## 8. Data model

This table shows what changes shape. [Appendix A](#appendix-a-complete-migration-map)
has every table.

Existing IDs and slugs are preserved. Every current product becomes one
`products` row and one `offers` row. Merging offers is always a curator's
explicit choice.

| Today | Target |
|---|---|
| `products` (editorial columns), `product_translations`, `product_specs`, `product_revisions` | `products`, with `product_texts` for each language. Each text records who proofread it, and the approval is cleared when the words change |
| `products.ali_product_id`, `source_url`, `source_shop_name`, `positive_feedback_percent`, `orders_30d`, `avg_evaluation_rating` | `marketplaces`, and `offers` unique on marketplace and external ID |
| `product_variants` | `offer_variants`, keeping IDs and the chosen headline variant |
| `product_media` | `media`, plus `origin` (provider, owned or generated), `rights` and an optional focal point with caption for "the detail that matters" |
| `ali_product_snapshots` | `offer_baselines`: what the listing said when the curator accepted it |
| `ali_product_observations`, `ali_market_snapshots`, `ali_product_availability_state` | `offer_observations`: append-only facts by offer, variant, country and time. Unknown stays null |
| `product_live_cache` | `offer_live`, short-lived |
| `homepage_layouts`, `homepage_blocks` | Kept. Gain an optional `issue_id` |
| New | `issues`, `stories`, `story_items`, `covers`, `trails` |
| `collections`, `product_campaigns` and their items | Kept |
| `saved_products` | `saves`, plus `boards` and `board_items` with private notes |
| `product_watchlists`, `saved_searches` and their deliveries | `alerts` and `alert_deliveries`, one mechanism |
| `affiliate_link_cache`, `affiliate_clicks`, `affiliate_orders` | `links`, `clicks` and `orders`, keyed by offer. Clicks still outlive a deleted product |
| `product_events`, `page_events` | `events`. Raw rows live at most 90 days, then only daily totals |
| `private.provider_configs` and Vault | `provider_grants`, encrypted with a key kept outside PostgreSQL |
| `job_runs` | River's tables, plus `job_status` |

**Not carried over:** `comparison_workspaces`, `comparison_workspace_items`,
`smart_match_cache`, `ui_translations`, `translation_runs` and
`homepage_sections`. They stay in the final Supabase archive ([decision D9](#17-decisions-for-the-owner)).

**Money** is `numeric` in PostgreSQL and a decimal string in the API. It always
carries its currency, and a converted amount also carries the rate's date.

**Search text** is stored normalized. Alef forms, taa marbuta, alef maqsura,
tatweel and diacritics are folded by one rule shared with the app.

---

## 9. Leaving Supabase

### The method

**The new database is built first, and a loader fills it as often as we like.**
We do not point Go at the Supabase database, because that would tie the new
schema to the old one's functions, policies and `auth.uid()`.

`lookta load-legacy` reads Supabase through a read-only connection and writes
the new schema. It runs on a schedule until the cutover and ends each run with a
reconciliation report. Its rules:

- Read everything from one consistent snapshot.
- Upsert by the original ID, and touch only columns Supabase still owns. The
  discovery score is excluded from Phase 3 on.
- Carry deletions across as tombstones.
- Never touch rows Go owns. Historical clicks, links and orders are imported
  once, when links move in Phase 4 (`P4.6`), and skipped from then on.
- Keep product, campaign and account references on clicks nullable, beside
  frozen source IDs, so a deleted product never blocks a run or erases history.

```text
Step 1   Supabase owns writes --load--> Go --publish--> editions --> app, web
Step 2   Outbound links and clicks belong to Go
Step 3   Studio is built and rehearsed on loaded data
Step 4   Cutover: freeze, last load, compare, switch. Go owns everything
Step 5   Supabase read-only for 30 days, then archived and deleted
```

Readers benefit from step 1.

### Who owns each write

| Data | P0 to P3 | P4 and P5 | From P6 |
|---|---|---|---|
| Products, campaigns, collections, Home | Supabase | Supabase | Go |
| Accounts, roles, sessions for readers | Supabase | Supabase | Go |
| Saves, follows, alerts, push tokens | Supabase | Supabase | Go |
| Reading events | Supabase | Supabase | Go |
| Discovery score | Supabase; Go from P3 | Go | Go |
| Links, clicks, orders | Supabase | **Go** | Go |
| Boards and private notes | The phone, from P2 | The phone | Go, synced |
| Issues, stories, covers | Bundled test data | Staging | Go |

While accounts are still in Supabase, `/go` accepts a signed-in reader only after
checking their Supabase token on the server. Otherwise it records an anonymous
click. Legacy click and earnings screens stop at P4, and say so, until Studio
reads the Go figures. The return measure joins openings and taps by analytics ID
across both systems, and is reported only for cohorts with seven full days.

### Proving a read is equal

`lookta verify` calls the old SQL function and the new endpoint with the same
inputs, then compares IDs and their order, text in both languages, money,
visibility and error cases. It covers every published product in both languages
and all eight display currencies, for every configured market, plus the signed-in
reads. Both sides use the same data snapshot and the same clock, or prices and
campaign windows would differ for no reason. A difference is fixed, or listed
with a reason. The report is committed.

### Accounts: no more passwords

Sign-in becomes a **passkey** or a **six-digit code sent by email**. Accounts
stay optional and browsing never needs one.

This removes password storage, resets and hash migration instead of rebuilding
them. Existing accounts keep their ID, verified address, role and disabled or
closed state, and the first emailed code proves ownership. A code works once,
expires quickly, is tied to one account and purpose, and allows few attempts. It
never reactivates a disabled account.

Curators and administrators must use a passkey. The first one for each is
enrolled in person, and the owner keeps a second passkey and an offline recovery
code. Staff sign-in is built and tested on staging in Phase 5, and readers' in
Phase 6. Both replace Supabase sign-in together at the cutover.

Sessions are random tokens, stored hashed in PostgreSQL, rotated, and revocable
at once. With a single backend there is no need for JWTs.

### Guests who sign in

Guest likes, boards and notes merge in numbered batches of at most 200, each
with its own idempotency key and bound to one account. A batch is saved on the
phone before it is sent, and the phone clears only the versions the server
confirmed. Likes added during the merge survive, a killed app resumes where it
stopped, and a second person signing in on the same phone never receives the
first one's saves.

### Everything else

| Supabase piece | Where it goes |
|---|---|
| Edge Functions (19) | Go modules, each with its existing fixtures ported first |
| `pg_cron`, `pg_net` | River |
| Vault | Provider keys are reissued into Docker secrets. The Dropshipping grant is reconnected, not copied |
| Storage | Copied to private R2 and compared by hash |
| RLS | The authorization matrix test |
| Generated types, `config.toml`, CLI | Deleted with it |

### Cutover

Rehearse twice on a restored copy, and time it. Then:

1. **Fence Supabase before copying anything.** Revoke write grants, disable
   sign-in, functions, storage writes and schedules. Let requests in flight
   finish and queues drain. Prove it by trying to write with an old build.
   Editions keep serving, so readers can still read.
2. Run the final load. Compare counts, foreign keys, checksums and media.
3. Move the remaining seven schedules to River, one at a time, checking each
   one's last run and next due time. Scoring moved in Phase 3.
4. Release the Go-backed app and Studio, and open writes.
5. Publish one product and one Home change. Save, follow and tap a link on a
   real phone. These steps were already rehearsed on staging.

**Rollback:** before step 4, restore the grants and the old builds. Links stay on
Go, which has owned them since Phase 4. After step 4 we go forward only, using
point-in-time recovery and the previous image.

**Delete Supabase** 30 days after cutover, once there has been no legitimate
traffic, two restores from our own backups have succeeded, and an encrypted
final dump is stored off-site.

### Backups

At most 15 minutes of data lost, and at most two hours to restore. pgBackRest
sends encrypted physical backups nightly and WAL continuously, which is what
makes it possible to return to a chosen minute. A weekly logical dump is kept as
well, for moving between PostgreSQL versions. An alarm fires if WAL falls behind.

A monthly job restores to a chosen time in an isolated database, checks it, and
reports how long it took. The encryption key is stored away from Unraid. A backup
that has never been restored does not count.

---

## 10. The apps: reader, Studio, web

### Two apps instead of one

Over two thirds of today's feature code is for running Lookta, and it ships to
every reader. We split it.

**Lookta** is the reader. No role checks, no console, no image tools. It is
smaller, starts faster and is simpler to review in the stores.

**Lookta Studio** is the curator's and administrator's app, built from the
existing screens. It runs in a browser for desk work and as an Android app for
sharing from AliExpress. Both come from `apps/studio`. The browser version is
served from Cloudflare behind Access. An iPhone version with its own share
extension follows in Phase 8, or earlier if you curate from an iPhone (D10).

Studio first ships on Supabase, with Supabase staff sign-in behind Access, so
there is always a working way to publish. Its Go version is rehearsed on staging
and takes over at the cutover.

Flutter Web is the right choice over SvelteKit for one decisive reason: the
issue editor renders the *real* reader blocks from `lookta_ui`. What the curator
arranges is exactly what readers get. Another framework would need a third
implementation of every block.

`share_handler` and Crashlytics have no web version, and wallpaper colour is
going away. Studio puts the first two behind small platform adapters. The
browser build of `croppy` is **unverified** and is tested first (`P5.1`).

### Studio's shape

The console's many destinations become five, with a command bar on desktop:

- **Inbox:** drafts waiting for a decision.
- **Issue:** the visual editor and the cover calendar.
- **Catalogue:** products, collections, categories, tags, templates.
- **Numbers:** readers, saves, clicks, earnings.
- **Machine room:** jobs, grants, links, media health, users, settings.

### The public web

Next.js 16 stays. It already has the right URLs, languages, structured data and
sitemap. Two things change. It reads editions instead of Supabase, and it runs
on Cloudflare Workers so it survives a home outage. It shares the design tokens,
exported from `lookta_ui` as CSS variables.

There are two adapters. Cloudflare recommends `vinext` for new projects, but the
project itself still calls it not ready for every workload. OpenNext is more
mature, and its current release needs Next.js 16.5.2 or later, so we upgrade
from 16.2.11. **Start with OpenNext**, and hide the choice behind the build
command.

### Reader navigation

| Tab | Holds | Old path |
|---|---|---|
| Discover / اكتشف | Cover, issue, last page | `/` |
| Explore / تصفّح | Interests, search, trails, Surprise Me, archive | `/browse`, `/search` |
| Saved / لقطاتي | Boards, recently viewed, alerts | `/likes`, `/watchlists` |
| You / أنت | Interests, country, currency, language, appearance, account | `/profile`, `/account` |

Every existing deep link keeps working, with its language, query and campaign.
Saved searches and notifications move under You. The web's `/curator/:id` opens
the app's `/creator/:id`. `/curator` and `/admin` workspaces, and the AliExpress
authorization callback, open Studio. `/auth/callback` keeps working until the
cutover, and then it and the old password pages lead to sign-in. Android App
Links and iOS Universal Links point at the same web addresses.

---

## 11. Design system

**Warm paper, black ink, one tangerine mark.** Photographs run to the edge of
the page. Words sit on clean paper beneath them, not in boxes. Hierarchy comes
from type and space.

It lives in `packages/lookta_ui`. Screens use its components and tokens. A lint
in CI rejects raw colours, text styles, radii and durations in feature code.

### Colour

| Role | Light | Dark | Lowest contrast (light, dark) |
|---|---|---|---|
| Paper | `#F8F5EF` | `#151513` | |
| Band | `#EEE8DC` | `#22211D` | |
| Raised | `#FFFFFF` | `#22221F` | |
| Ink | `#201E1A` | `#F5F1E9` | 13.6, 14.2 |
| Quiet ink | `#625E56` | `#BBB6AC` | 5.3, 7.9 |
| Hairline | `#D9D3C8` | `#403E38` | decorative only |
| Control edge | `#8A8478` | `#7D796F` | 3.0, 3.7 |
| Tangerine, text and actions | `#B83B14` | `#FF9469` | 4.7, 7.4 |
| Tangerine, the frame mark | `#E8531F` | `#FF9469` | 3.0, 7.4 |
| Curator rating | `#79416D` | `#E9A9D6` | 6.2, 8.4 |
| Marketplace rating | `#365D87` | `#9CC9FF` | 5.6, 9.3 |
| Positive feedback | `#28634E` | `#8DD5B4` | 5.8, 9.3 |
| 30-day orders | `#77521B` | `#E9C27C` | 5.7, 9.5 |
| Error | `#A3202C` | `#FFB3AD` | 6.1, 9.3 |

Computed against Paper, Band and Raised, showing the lowest figure. Text needs
4.5 and control edges need 3.0. The bright tangerine is for the mark only, never
for text. Text on a filled button is white in light and `#151513` in dark.

Tangerine is spent, not spread: at most one tangerine element per screen besides
navigation. It is the only colour that means "do this".

**Spot inks** make the pages lively. Each interest keeps one ink everywhere:

| Ink and interest | Light | Dark | Lowest contrast (light, dark) |
|---|---|---|---|
| Olive, entryways | `#5A6212` | `#C9D36B` | 5.4, 9.9 |
| Leaf, small kitchens | `#2A6B35` | `#86D993` | 5.3, 9.4 |
| Sky, tidy desks | `#1F6284` | `#7CC7F2` | 5.5, 8.6 |
| Caramel, coffee at home | `#84512A` | `#DDBB96` | 5.4, 8.8 |
| Sun, evening light | `#735800` | `#F2D05E` | 5.5, 10.6 |
| Teal, days out | `#0F675C` | `#5FD6C4` | 5.5, 9.0 |
| Violet, clever fixes | `#5F48A8` | `#C3B0FF` | 5.8, 8.3 |
| Rose, sound and pictures | `#9C2F62` | `#FF9EC4` | 5.7, 8.3 |

They colour short words: prices, story and collection titles, interest names, a
curator's name, and section tabs. A product page takes the ink of the find's
first interest. Sections that belong to no interest, such as Collections, keep a
fixed ink. Paragraphs, product names, anything on vellum and secondary text stay
neutral, so colour still points at something.

### Type

**One family for both scripts: Alexandria.** It was drawn for Arabic and Latin
together, so a headline mixing «لقطة» with a brand name sits on one line without
fighting. It is variable, it has tabular figures, and the web already uses it.
It also avoids Inter and Geist, which are what most generated apps look like.

| Style | Arabic size/line | Latin size/line | Weight |
|---|---|---|---|
| Cover | 36/52 | 40/46 | 700 |
| Headline | 26/38 | 28/34 | 650 |
| Title | 19/30 | 19/26 | 600 |
| Body | 16/28 | 16/25 | 400 |
| Label | 14/22 | 14/20 | 550 |
| Caption | 13/20 | 13/18 | 450 |

- Never letter-space Arabic. The joins break.
- Digits are Latin in both languages, as today, with tabular figures for prices.
  The font's default digits are proportional, so `tnum` is set explicitly.
- Prices, sizes and Latin names inside Arabic are bidi-isolated.
- Saudi, Emirati and Omani currency symbols keep their bundled glyphs.
- Layouts work at 200% text size. We adapt and do not clamp.

Proof sheets on a real phone decide the final cut (`P1.2`). The alternative to
compare is Alexandria for Arabic and headlines with Geist for Latin body text.

### Space and shape

- 4-point scale: 4, 8, 12, 16, 24, 32, 48, 64, 96.
- Page margins 20, 32 and 48 on phone, tablet and desktop. The grid stays 4, 8
  and 12 columns with the existing breakpoints and vectors.
- Radii: 0 for full-bleed photographs, 4 for inset images, 8 for controls, 16
  for sheets. No pills. Circles only for avatars and icon buttons.
- Every section opens the same way: a 2-point rule across the page, with the
  section's name hanging from it on a solid tab, both in the
  section's spot ink. Neighbouring sections
  alternate between Paper and Band. No other text sits on a solid block in
  the page, so a heading can't be mistaken for content.
- **Vellum**, a frosted tracing paper, for things that float over what is still
  there: the bars, and controls on a photograph. Never behind anything read at
  length, and never vellum on vellum. It holds 72% paper under ink and 88% under
  quiet text, so both keep 4.5 over pure black or white. Readers who ask for
  more contrast get solid paper. Behind a sheet the page drops out of focus, and
  a full-screen photograph lights its margins with its own blurred colours.
- One shadow, for things that truly float: sheets and dragged items.
- Touch targets are at least 48.

### Components

| Group | Components |
|---|---|
| Finds | `FindCard` in tall, wide and compact forms, `FindRow`, `FindPrice`, `FactLine` for the four trust signals, `AttributeTable` |
| Editorial | `Cover`, `StoryOpener`, `CollectionTile`, `PullQuote`, `Trail`, `LastPage`, `Byline`, `WhyWePickedIt`, `Disclosure` |
| Structure | `PageScaffold`, `SliverSection`, `SectionHead`, `IssueGrid`, `Hairline`. `IssueGrid` renders all eight existing presentations and adds an asymmetric masonry one |
| Controls | `InkButton`, `QuietButton`, `FrameSave`, `ChoiceRow`, `FilterSheet`, `SearchField`, `FrameNavBar` |
| Surfaces | `Vellum`, `SliverVellumBar`, `PaperSheet`, `PhotoViewer`, `Notice` |
| States | `LoadingPlate`, `EmptyPage`, `TroublePage`, `StaleNote` |

Material and Cupertino still supply focus, text selection, scrolling, semantics
and platform back behaviour. They stop supplying the look.

**Icons:** one stroke-based set drawn for Lookta, 24-point grid, 1.5 stroke,
mirrored for right-to-left where direction has meaning.

### Replacing the old look

`LooktaTheme` and the new system run side by side. Each route moves completely,
in this order: shell, Discover with its editor, product, Explore, Saved, You and
sign-in, then Studio. When the last one moves, the old theme, its tokens and
wallpaper colour are deleted together. A CI count of files importing the old
tokens may only go down.

### Widgetbook

Every component is shown in Arabic and English, light and dark, at 100% and 200%
text, with reduced motion, and in its loading, empty, error and missing-data
states. Golden tests are generated from the same stories, so the catalogue and
the tests cannot drift apart.

---

## 12. Motion and touch

Motion explains where something came from and where it went. It follows the
finger, can be interrupted, and never makes anyone wait.

### Springs

All use mass 1. Times are the simulated point at which movement stays within 1%.

| Token | Stiffness, damping | Settles | Overshoot | Used for |
|---|---|---|---|---|
| `press` | 1400, 68 | 141 ms | 0% | Release after a press |
| `catch` | 900, 42 | 219 ms | 5% | The frame closing on a save |
| `select` | 700, 48 | 198 ms | 0% | Navigation, tabs, filters |
| `sheet` | 320, 34 | 329 ms | 0% | Sheets, carrying finger speed |
| `travel` | 260, 30 | 346 ms | 0% | Image flights and interactive return |

Only `catch` overshoots. It is the one moment meant to feel like a snap.

Pressing a card compresses it to 0.985. Fades use fixed times and one ease-out
curve, `Cubic(0.2, 0, 0, 1)`: 80 ms press-in, 180 ms image reveal, 100 ms
crossfade. Springs run on Flutter's own `SpringSimulation`, and fades on ordinary
curves. `flutter_animate` stays for simple entrances.

### Signature transitions

1. **Card to page.** The photo flies from its card to the page and returns to
   the same card. Tags include the route, block and product, because one find
   can appear twice on a screen. Crop and focal point are interpolated. If the
   card has gone, it fades.
2. **Pull to return.** Dragging the product page down carries the photo home.
   Letting go halfway settles either way.
3. **The catch.** Brackets close on the image, one light tap is felt, and the
   Saved tab acknowledges it.
4. **Cover to issue.** The headline shrinks into the header as the page turns,
   and grows back on return. The cover photo moves slightly slower than the
   text, the only parallax in the app.
5. **Five draws.** Finds follow the finger with real velocity.
6. **Photo loading.** A plate in the photo's own colour, then the photo. Nothing
   moves on arrival.

**Rive** is used for three things: the Surprise Me shuffle, the last page and the
empty states. Everything else is Flutter.

### Haptics

| Moment | Feedback |
|---|---|
| Save, undo | Light |
| Filter chosen, draw completed, sheet snaps | Selection |
| Issue or product published in Studio | Medium, once |
| Scrolling, loading, changing tabs, errors | None |

### Reduced motion

Movement becomes a 100 ms crossfade. Parallax, flights and the shuffle stop.
Nothing is lost: every gesture also has a visible button.

---

## 13. Discovery and personalization

**The issue is the same for everyone.** Personalization never reorders a story
or a pinned block. It works only in slots the curator marks "for you", in the
shelf and in Surprise Me.

Ranking runs on the device, is deterministic, and reads its weights from the
edition, so they can change without an app update.

| Signal | Starting weight |
|---|---|
| Interests the reader chose | 40% |
| Editorial score | 25% |
| Freshness | 15% |
| Similar to saves | 10% |
| Novelty | 10% |

Recent skips lower a find. No more than two in a row share a category. Every
personalized slot has "Why this?" and a reset. Reading history, skips and
interests stay on the phone unless the reader turns on sync.

**Surprise Me** draws one find from a known interest, two from neighbouring
interests, one curator wildcard and one older gem. It works offline.

**Explore** filters by category, interest, tag, collection, price range, product
attribute and popularity. Interests are named the way people think, such as
"small kitchens", not like shop departments.

**Search** understands Arabic spelling variants and mixed Arabic and English. A
search with no results shows the nearest interests. If the reader has consented,
the query is recorded without identity, after anything resembling an email,
number or address is removed, as a hint for the curator.

**Similar finds** arrive in Phase 8. Embeddings are computed at publish time and
shipped in the edition, so there is no per-reader inference.

---

## 14. Curation in under 30 seconds

Thirty seconds of the *curator's* attention. The machine's work happens while
they keep browsing.

1. **Share** a product from AliExpress to Studio. The sheet says "caught" and
   closes at once. There is nothing to fill in.
2. **The worker prepares it:** checks the link, resolves the product, finds
   duplicates, gathers the photos, confirms affiliate eligibility and suggests a
   title, description, category and tags in both languages. Pasting a link in the
   browser does the same.
3. **The inbox shows one proof card:** Arabic and English side by side, photos
   in suggested order, facts from the listing and any warnings.
4. **The curator says why.** Hold a button and talk: *"I like it because it
   folds flat behind the door."* The words are transcribed, lightly cleaned and
   translated for approval. The reason stays human and takes ten seconds.
5. **Publish, schedule, save as a draft or send to an issue.** One gesture, with
   undo.

| Rule | How it is enforced |
|---|---|
| Nothing publishes unreviewed | Both languages need approval, and editing clears it |
| AI adds no facts | Every number in a suggestion must exist in the listing data, or it is flagged |
| No invented quality or testing claims | A list of claim words in both languages is flagged for the curator |
| "Tested" means tested | Needs a photo or note as evidence |
| Active time stays low | Studio measures reading, talking and tapping per publish, excluding provider waits |

**AI providers** sit behind one interface with hosted and Ollama adapters. Text
starts on Gemini, whose default today is `gemini-3.6-flash`, and translation on
Azure. Studio keeps the model setting. Transcription needs a provider that is
good at Gulf Arabic, chosen by test in `P5.5`. None of this is needed to publish:
if it all fails, the curator types.

**Content before launch:** at least 120 approved finds, four finished issues and
28 scheduled covers. A magazine cannot launch empty, and the current catalogue
is very small.

---

## 15. Security, privacy and compliance

### Provider content

The affiliate agreement describes our service as "hosting, publishing,
displaying, distributing" their content to promote it (clause 1.17). It also
says not to copy, modify or make derivative works from it without written
consent (clauses 8.2 and 8.4). The API agreement restricts storing platform
information and making it available to third parties (clause 7.3.2). We read that
as: showing it is the point, changing it is not allowed, and storing our own
copies is unclear. So, until we have a written answer:

- Provider photos load from AliExpress's own servers. We do not re-host, retouch
  or cut them out. Cropping happens at display time, as it does now.
- AI-edited versions of provider photos are not published. Any already uploaded
  are listed in `P0.6` and held back.
- Editions carry the listing facts the app already shows today, each with its
  rights switch.
- Phones keep only the normal short-lived image cache.
- Covers use **our own photographs** where possible. This is also what will make
  Lookta look unlike every affiliate app.
- `media.rights` records the basis for each image, and the publisher refuses an
  image without one. Media also keeps its attribution and source.

`P0.7` sends one letter asking about re-hosting, retouching, edition storage,
mobile promotion and read-only use of the Dropshipping API. This is our reading
of the agreements, not legal advice.

### Security

- Studio and its API routes sit behind Cloudflare Access *and* a passkey.
- Product URLs are parsed, matched to an allowlist, resolved, and refused if they
  lead to a private address, including after a redirect.
- Every input is validated against the OpenAPI contract before a handler runs.
- Secrets live in Docker secrets on Unraid and encrypted Worker secrets. Never in
  the repository, an image, a log or a client.
- Rate limits at the edge and again in Go for sign-in, links and events.
- Containers run without root, with read-only file systems. PostgreSQL is never
  exposed.
- Images deploy by digest. CI scans Go, npm and Dart dependencies.

### Privacy

- No advertising SDKs and no advertising identifier.
- Analytics are opt-in. Without consent nothing is even queued, in the app or on
  the web. The analytics ID is random, separate from the guest ID that protects
  saves and links, and replaced every 90 days. Raw events are deleted by then, and
  only daily totals are kept.
- Account deletion works inside the app and on the web, and finishes in one
  request. It ends every session, erases personal data and keeps published
  editorial work under Lookta's name.

### Stores

Affiliate disclosure sits beside every outbound button and in the listing. The
independent value reviewers look for is real: original writing, issues, boards,
offline reading and search. Both stores get a review account.

---

## 16. Phases

Each phase ends with something usable. Commands assume the repository root.
Database and container checks run in CI or on Unraid, because the development
machine has 9 GB of memory and no Docker.

### Phase 0: Clear the ground

*Result: one source of truth and an honest current build.*

Do `P0.5` before `P0.3` and `P0.4`. The installed SDK is older than the one CI
uses, and 8 tests fail on it.

- [ ] **P0.1** Rewrite `CLAUDE.md` and `AGENTS.md` to match this document. Make
      one point to the other, since they are identical today.
- [ ] **P0.2** Move the history in `plan.md` (465 KB) to `docs/history/`. Keep a
      short live plan with the decision log.
- [ ] **P0.3** Stop demo content appearing in configured builds, in all three
      fallback repositories and when Supabase fails to start. Cover each read
      with a test. "Not published" and "could not load" stay different answers.
- [ ] **P0.4** Return `expires_at` from `affiliate-link`. Use it in the app, put
      the campaign in the cache key and drop old entries. Teach the app to read
      the new field before deploying the function. Accept published campaigns
      with no start or end date, as the public reads already do. Remove
      `summer-calm` and the demo-product alignment rules.
- [x] **P0.5** Install Flutter 3.50.3, so all tests pass locally as in CI.
      *Installed beside 3.47.6, in `~/flutter-3.50.3`; `flutter` on `PATH` is
      still the old one, which another project uses.*
- [ ] **P0.6** Record the hosted truth: migrations, functions, schedules, table
      sizes, accounts, push tokens, stored files and AI-edited images. Check
      store tracks, installs from a file and web traffic for real users.
- [ ] **P0.7** Send the content-rights letter to AliExpress. Record the answer for
      each source: display, storage, caching, changes, sharing.
- [ ] **P0.8** Create the upload key and store it safely.
- [ ] **P0.9** Build a repeatable 500-find test feed. Measure today's app with it
      in profile mode, on one mid-range and one flagship phone: cold start,
      frames, memory, download size. These are the numbers to beat.

`P0.10` to `P0.14` make the AliExpress code match the official SDK and docs. They
stay in today's Edge Functions and SQL. Nothing in them waits for Go, which the
owner has not started (1 January 2027).

- [x] **P0.10** One AliExpress client that behaves like the SDK: signing, reply
      shape, every form of refusal, and one retry when throttled.
- [x] **P0.11** What shoppers see: real option names, a trustworthy shipping fee,
      "not sold here", and no fault cached as an answer.
- [ ] **P0.12** Order and product sync that are safe to run by hand.
- [ ] **P0.13** The Dropshipping connection: no lost refresh, and a reminder that
      repeats while it is dead.
- [ ] **P0.14** Deploy all of it, and confirm the hosted functions match the
      repository.

**Gate:** `dart analyze --fatal-infos` and `flutter test` pass on 3.50.3. With
the network off, a configured build shows an error state and no demo content.
`docs/baseline.md` holds the measurements and the hosted inventory.

### Phase 1: The look

*Result: a phone prototype of one complete issue that people want to touch.*

- [ ] **P1.1** `lookta_ui`: tokens, theme, lint rule, CSS export. *Tokens and
      theme done. Lint rule and CSS export remain.*
- [ ] **P1.2** Type proof sheets on a phone, both scripts, both options. Owner
      picks.
- [x] **P1.3** The frame: wordmark, save, navigation. Icon set.
- [ ] **P1.4** Motion tokens and a tuning screen with live sliders. *Tokens
      done. Tuning screen remains.*
- [ ] **P1.5** Components, Widgetbook and goldens. *Components done. Widgetbook
      and goldens remain.*
- [ ] **P1.6** All four tabs, product page, Surprise Me and last page, on
      realistic Arabic and English data. Every state included. The prototype is
      its own entry point, so its sample data can never reach a real build.
      *Built in `apps/prototype`, with old, missing and empty states. Loading and
      signed-in states remain.*
- [x] **P1.7** Card-to-page flight and pull to return.

**Gate:** the owner uses the prototype on a real phone, in both languages and
both themes, and approves the look. *Look approved on 31 December 2026 from the
prototype. The goldens are still owed.* Every component has goldens in Arabic and
English, light and dark. No overflow at 200% text. Every gesture has a button.

### Phase 2: The new reader

*Result: the redesigned app running on today's data.*

- [ ] **P2.1** Repository interfaces that no longer expose Supabase types.
- [ ] **P2.2** Discover, with lazy slivers replacing the eager column and grids.
      *Rebuilt on `lookta_ui`, with rows built as they come into view. The
      product grids inside a row are still eager.*
- [ ] **P2.3** The visual editor renders the new blocks. The grid vectors pass
      unchanged.
- [ ] **P2.4** Product, Explore with its filters, Saved, You. Redirects for every
      old path. Share keeps working. *All four rebuilt. The redirects have not
      been checked.*
- [ ] **P2.5** Images decoded at display size, with stable plates. The next image
      size is fetched just before it is needed.
- [ ] **P2.6** Boards and notes on the phone. Saves respond at once and roll back
      on failure. Guest merge follows [section 9](#guests-who-sign-in).
      *Built, on the phone only. Guest likes merge in batches of 200 and only
      confirmed ones are cleared. Batches are not yet saved with their own key
      before sending.*
- [x] **P2.7** Surprise Me and on-device ranking, with vectors.
- [ ] **P2.8** iOS project, building in CI on macOS.
- [ ] **P2.9** Consent before any event is queued.

**Gate:** on both P0.9 phones, with the same feed, scrolling misses under 1% of
frames at the phone's full refresh rate, 120 Hz included. Cold start and memory
beat the baseline. Each of the 25 whole-app journeys is ported or retired with a
reason. Files under `lib/` importing the old theme are only in `admin`,
`curator` and `operations`.

### Phase 3: Go and editions

*Result: Lookta keeps working when Unraid is switched off.*

- [ ] **P3.1** `backend/` skeleton: Chi, Huma, pgx, sqlc, Goose, River, health,
      CI, image build.
- [ ] **P3.2** Compose for production and staging, tunnel, pgBackRest, and a first
      timed restore to a chosen minute.
- [ ] **P3.3** New schema and `load-legacy`. Test reruns after a delete and after
      a reimport.
- [ ] **P3.4** Typed read endpoints. Then try two Dart generators on that real
      contract, `swagger_parser` and `openapi_generator`, and keep the one with
      correct nulls, enums and errors. Generate the TypeScript client.
- [ ] **P3.5** Edition builder, schema, allowlist test, rights switches, revision
      ordering and R2 publishing. Move scoring to Go and stop its old schedule.
- [ ] **P3.6** `lookta verify` against today's SQL functions.
- [ ] **P3.7** App: Drift edition store, on-device search, ageing rules, bundled
      first edition, withdrawals.
- [ ] **P3.8** Web: upgrade Next.js, read editions, deploy to Workers.
- [ ] **P3.9** Edition-age alarm in the edge Worker, with a tested email sender.

**Gate:** `go test -race ./...` passes, migrations apply to an empty database and
to a loaded one, and `lookta verify` reports no unexplained difference. **With
Unraid off for 24 hours and phones online**, a fresh install, the web and shared
links work, withdrawn items stay hidden, expired campaigns are gone and the alarm
arrives. In airplane mode the last edition opens.

### Phase 4: Links

*Result: a buying link that survives a home outage.*

- [ ] **P4.1** Port AliExpress signing and errors to Go, with today's fixtures.
- [ ] **P4.2** Rehearse the import of historical clicks, links and orders.
- [ ] **P4.3** Link minting and 30-day renewal, within provider quota.
- [ ] **P4.4** `POST /go` in the edge Worker, with expiry, withdrawal, campaign and
      identity checks.
- [ ] **P4.5** Receipts, stored in R2 when Go is away.
- [ ] **P4.6** Switch. Mint every link and stage both clients first. Then stop
      `affiliate-link` and the manual `ali-orders`, let them drain, import once,
      reconcile, and turn on `/go` for the app and web. If P0.6 found real users,
      the old address forwards to `/go` for 30 days.
- [ ] **P4.7** Order sync on a schedule, if the key has the permission.
- [ ] **P4.8** If it does, the attribution test: one real purchase through a link
      with a marker. Record what comes back.

**Gate:** 1,000 replayed taps, a third of them duplicates, create exactly one
click per key, even when acknowledgements are lost. With Go stopped, links still
open and every receipt arrives after restart. No expired or withdrawn offer
resolves. A loader run afterwards changes no click.

### Phase 5: Studio

*Result: share, talk, publish.*

- [ ] **P5.1** Test `croppy`, the editor and file handling in a browser build.
      Replace what fails.
- [ ] **P5.2** Move admin, curator and operations code to `apps/studio`, still on
      Supabase and its sign-in, behind Cloudflare Access on desktop and mobile.
      Ship it, then remove that code from the reader app.
- [ ] **P5.3** On staging, Go identity for staff: passkeys with user verification,
      sessions, tested recovery.
- [ ] **P5.4** Go commands for catalogue, editorial, review and users, with the
      authorization tests. Port the provider and editorial functions in
      [Appendix A](#appendix-a-complete-migration-map).
- [ ] **P5.5** Share-to-draft, paste, background preparation, inbox, proof card,
      voice reason, suggestions and the invented-fact check. A shared link is
      saved on the phone before Studio says "caught".
- [ ] **P5.6** Issue editor and cover calendar on the existing Home editor.
- [ ] **P5.7** All jobs in River on staging, stored due times, missed-run alerts,
      machine room.

**Gate:** on staging, 20 ordinary products are published with median active time
under 30 seconds. Every refusal is tested. Every scheduled job survives a restart
without a skipped or doubled run. The reader build contains no Studio code, and
its download is smaller than the P0.9 baseline.

### Phase 6: Cutover

*Result: Lookta runs on its own backend.*

- [ ] **P6.1** Reader sign-in: passkeys, email codes, account deletion.
- [ ] **P6.2** Saves, boards, follows, alerts and notification settings in Go, with
      guest merge.
- [ ] **P6.3** Push delivery to a real device. This has never been proven.
- [ ] **P6.4** Two timed rehearsals on staging, including step 1's fence.
- [ ] **P6.5** Cutover as in [section 9](#cutover).
- [ ] **P6.6** Freeze `supabase/`. Start the 30-day clock.

**Gate:** counts, checksums and media match. Test accounts of every kind sign in,
and disabled ones cannot. Killing the app during a guest merge loses nothing. One
real push arrives. `grep -rl supabase_flutter lib apps packages` returns nothing.

### Phase 7: Launch

*Result: Issue 01 in both stores.*

- [ ] **P7.1** Bank the content: 120 finds, four issues, 28 covers.
- [ ] **P7.2** Our own photography for the covers of the first four issues.
- [ ] **P7.3** Store policy review, listings, disclosures, privacy forms, review
      accounts.
- [ ] **P7.4** Deep links verified on both platforms with release certificates.
- [ ] **P7.5** TalkBack and VoiceOver walk through every journey, in Arabic
      first.
- [ ] **P7.6** A closed test with real readers, then release.

**Gate:** both stores approve. Two consecutive weekly issues publish on time. A
restore drill passes in the same month.

### Phase 8: Depth

*Result: more reasons to return.*

- [ ] **P8.1** Archive and delete Supabase, 30 days after cutover.
- [ ] **P8.2** Price diary, and one alert per find below a chosen price.
- [ ] **P8.3** Similar finds, then search by meaning, with pgvector.
- [ ] **P8.4** Shareable boards.
- [ ] **P8.5** Home-screen widget showing today's cover.
- [ ] **P8.6** Studio on iPhone, with its own share extension.
- [ ] **P8.7** A second marketplace, to prove products and offers are separate.
- [ ] **P8.8** Reader submissions into the curator's inbox.

**Gate for each:** it ships alone, works offline or says why not, and adds no new
service.

### Checks that run from now on

Every phase keeps these passing: formatting, analysis, all tests, goldens,
integration tests, contract drift and compatibility, migrations from empty, the
edition allowlist, pinned and repeatable builds, and the size of the reader app.
From Phase 2, the scroll benchmark runs on a real phone before each release,
with CPU, memory and frames read in Flutter DevTools. A result more than 10%
worse blocks the release.

---

## 17. Decisions for the owner

Work proceeds on the default unless you say otherwise. The last column shows
when changing your mind becomes expensive.

| # | Decision | Default | Needed by |
|---|---|---|---|
| D1 | Publishing rhythm | One issue a week, a cover every day | P1.6 |
| D2 | The frame as Lookta's mark | Yes | P1.3 |
| D3 | Typeface | Alexandria for both scripts, confirmed on proof sheets | P1.2 |
| D4 | Wallpaper colours | Removed. Lookta looks like Lookta on every phone | P1.1 |
| D5 | One Cloudflare Worker and R2 as new services | Yes, for the web and outbound links | P3.5 |
| D6 | Separate Studio app | Yes | P5.2 |
| D7 | Sign-in without passwords | Yes: passkey or emailed code | P6.1 |
| D8 | Who sends email | Cloudflare Email Service behind an interface. Alarms need it first, then sign-in codes | P3.9 |
| D9 | Six unused legacy tables, listed in Appendix A | Archived in the final dump, not migrated | P3.3 |
| D10 | iOS | Reader built from P2 and launched with Android. Needs an Apple developer account and a Mac in CI. Studio on iPhone waits for P8.6, unless that is the phone you curate from | P2.8 |
| D11 | First market | Saudi Arabia, then the rest of the GCC. KWD waits for a real rate source (decision 8) | P7.1 |
| D12 | Domain for the web, `/go` and API | Yours to choose. App links depend on it | P3.8 |
| D13 | If AliExpress has not answered by Phase 3 | Publish editions with the listing facts the app already shows and their own hosted photos, with every field's rights switch ready | P3.5 |

---

## 18. Risks and what we build against them

| Risk | What we build |
|---|---|
| Unraid, power or home internet fails | Editions, edge links, stored receipts (P3, P4) |
| Unraid's disk fails | Physical backups and WAL in R2, and a monthly tested restore (P3.2) |
| Commission or draft data leaks into a public file | Allowlist, and a test that fails on any new field (P3.5) |
| Links expire silently and earn nothing | 30-day renewal, and a health check on link age (P4.3) |
| While the Dropshipping app is in test status, access lasts 24 hours and can be refreshed only until 48 hours after connecting | Those fields are optional everywhere. Studio warns a day ahead. Apply to leave test status |
| Two systems both think they own a record | The ownership table in section 9, a loader that skips Go's rows, and a fence before the cutover |
| AliExpress refuses consent for re-hosting | Already the default: their servers for their photos, our photos for covers |
| The redesign breaks the visual editor | Editor and reader move together and share one package (P2.3) |
| Arabic treated as a translation | Arabic goldens and vectors come first, and release testing starts in Arabic |
| One person stops publishing | Evergreen covers, a 28-day bank, a quiet mode with an honest date |
| Email codes do not arrive | Passkeys as the main route, and delivery monitoring |
| Agents lose the thread in a long migration | Task IDs, short live plan, one ADR per decision, gates that are commands |
| `build_runner` stalls on the network share | Generate code on local disk or in CI. See the December notes in `plan.md` |

---

## 19. Corrections to the original brief

| The brief said | What we do, and why |
|---|---|
| Reads as a new project | Upgrade in place. The editor, provider code and tests are worth more than a clean folder |
| Create `PROJECT.md` | This file does that job. One document, not two |
| Backend in Phase 2, integration in Phase 3 | The redesigned reader ships first on existing data. Go arrives together with something readers feel |
| SvelteKit or Flutter Web for administration | Flutter Web, because the editor must show the real blocks |
| Geist, Inter or Manrope with an Arabic companion | One family drawn for both scripts |
| Optional pre-generated feed snapshots | The centre of the design, not an option |
| Self-hosted images on R2 | Only for images we own, until AliExpress agrees otherwise |
| Optional consumer accounts, method unspecified | Passkeys and emailed codes. The brief never named an email sender, and now needs one (D8) |
| Affiliate links, with no outage plan | Minted ahead and resolved at the edge |
| iOS and Android | The repository is Android only. iOS is real work, and starts in P2 |
| Notifications, with no stated limit | One a day at most, off by default, chosen by the reader |
| Marketplace trending suggestions | The current key does not have that permission. Studio ranks results it can fetch |
| Fixed durations for bookmarks, tabs and sheets | Springs tuned to land near those times, so gestures can be interrupted |
| No content plan | A launch gate. The app is only as good as Issue 01 |

---

## 20. Reference: versions, sources, unverified items

### Versions on 29 December 2026

Pin exact versions when each is adopted.

| Tool | Version | | Tool | Version |
|---|---|---|---|---|
| Go | 1.27.5 | | Flutter | 3.50.3 |
| Chi | 5.5.0 | | Widgetbook | 3.25.0 |
| Huma | 2.41.0 | | Alchemist (goldens) | 0.15.0 |
| pgx | 5.14.1 | | Rive | 0.15.0 |
| sqlc | 1.32.0 | | swagger_parser | 2.5.1 |
| Goose | 3.30.2 | | openapi_generator | 7.1.2 |
| River | 0.51.3 | | Next.js | 16.5.3 |
| go-webauthn | 0.18.2 | | OpenNext for Cloudflare | 1.21.2 |
| PostgreSQL | 18.7 | | passkeys (Dart) | 2.24.2 |

PostgreSQL 19.0 is out, but a first release is not where the only copy of the
data should live. Move after a few minor versions.

### Sources

- [AliExpress Affiliate Program Service
  Agreement](https://terms.alicdn.com/legal-agreement/terms/suit_bu1_aliexpress/suit_bu1_aliexpress202003132026_84536.html):
  clauses 1.7, 1.17, 5.4, 8.2, 8.4
- [AliExpress API Use
  Agreement](https://terms.alicdn.com/legal-agreement/terms/suit_bu1_aliexpress/suit_bu1_aliexpress202201220006_10755.html):
  clause 7.3.2
- [Cloudflare: Next.js on
  Workers](https://developers.cloudflare.com/workers/framework-guides/web-apps/nextjs/)
  and
  [OpenNext](https://developers.cloudflare.com/workers/framework-guides/web-apps/opennext/)
- [R2 conditional
  operations](https://developers.cloudflare.com/r2/api/workers/workers-api-reference/)
- Order feed fields:
  `aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/013_get-order-list-by-index_aliexpress.affiliate.order.listbyindex.md`

### Unverified, and where it gets settled

| Question | Settled in |
|---|---|
| Are there any public installs, accounts or push tokens? | P0.6 |
| Does the hosted database match the repository? | P0.6 |
| May we re-host, retouch or store provider content? | P0.7 |
| Which Dart generator handles Huma's output correctly? | P3.4 |
| Does the web catalogue run unchanged on Workers? | P3.8 |
| Link-minting quota for the whole catalogue and all countries | P4.3 |
| ~~Does the current key allow the order feed?~~ Yes. It answered "The result is empty" on 1 January 2027, not a permission refusal | Settled |
| Does a marker on a link come back on an order? | P4.8 |
| Does `croppy` work in a browser build? | P5.1 |
| Which transcription service handles Gulf Arabic well? | P5.5 |
| Can Cloudflare Email Service send sign-in codes reliably to GCC inboxes? | P6.1 |

---

## Appendix A: complete migration map

If something is missing from this map, stop and add it before migrating.

### Tables

| Supabase | Module | Becomes |
|---|---|---|
| `products`, `product_translations`, `product_specs`, `product_revisions` | `catalog` | `products`, `product_texts`, `product_specs`, `product_revisions` |
| `product_media` | `catalog` | `media` |
| `categories`, `category_translations`, `tags`, `product_tags` | `catalog` | Same, with one text table per kind |
| `templates`, `template_translations`, `template_fields`, `template_field_translations` | `catalog` | Same |
| `ali_source_categories` | `catalog` | `source_categories`, by marketplace |
| `product_variants` | `market` | `offer_variants` |
| `ali_product_snapshots` | `market` | `offer_baselines` |
| `ali_product_observations`, `ali_market_snapshots`, `ali_product_availability_state` | `market` | `offer_observations` |
| `product_live_cache` | `market` | `offer_live`, not copied |
| `affiliate_promotions` | `market` | `offer_promotions` |
| `fx_rates`, `private.fx_refresh_state` | `market` | `fx_rates`. Refresh state moves to `job_status` |
| `private.provider_configs` | `market`, `assist` | `provider_grants` and `provider_settings` |
| `homepage_layouts`, `homepage_blocks` | `editorial` | Same, with `issue_id` |
| `collections`, `collection_products` | `editorial` | Same |
| `product_campaigns`, `product_campaign_items` | `editorial` | Same |
| `affiliate_link_cache` | `outbound` | `links` |
| `affiliate_clicks` | `outbound` | `clicks` |
| `affiliate_orders`, `affiliate_order_status_history`, `affiliate_order_sync_state` | `outbound` | `orders`, `order_history`, `order_cursor` |
| `profiles` | `identity` | `accounts` and `preferences` |
| `audit_events` | `identity` | `audit_events`, append-only |
| `saved_products` | `engagement` | `saves` |
| `curator_follows` | `engagement` | `follows` |
| `product_watchlists`, `product_watchlist_items`, `saved_searches` | `engagement` | `alerts` |
| `product_watchlist_deliveries`, `saved_search_deliveries` | `engagement` | `alert_deliveries` |
| `notifications`, `notification_campaigns`, `push_tokens` | `engagement` | `notifications`, `broadcasts`, `push_tokens` |
| `product_events`, `page_events` | `insight` | `events` and daily totals |
| `affiliate_data_alerts`, `analytics_report_subscriptions` | `insight` | `data_alerts`, `report_subscriptions` |
| `job_runs` | `insight` | `job_status`. History is archived |
| `app_config`, `app_settings` | `insight` | `settings`, reviewed one key at a time |
| `homepage_sections`, `comparison_workspaces`, `comparison_workspace_items`, `smart_match_cache`, `ui_translations`, `translation_runs` | none | Archive only. First remove the old Home sections screen, its category checks and its public query (P5.4) |

### Edge Functions

| Function | Module | Task |
|---|---|---|
| `affiliate-link` | `outbound` | P4.6 |
| `ali-orders` | `outbound` | P4.7 |
| `ali-promotion` | `market` | P5.4 |
| `ali-ingest`, `ali-create-draft` | `market`, then `catalog` for the draft | P5.4 |
| `ali-discover`, `ali-live`, `ali-refresh-variants` | `market` | P5.4 |
| `ali-sync` | `market`, as a job | P5.7 |
| `ali-ds-grant` | `market` | P5.4 |
| `fx-refresh` | Retired. The SQL processor's sources are ported | P5.7 |
| `media-health` | `catalog`, as a job plus a confirmed removal | P5.7 |
| `ai-assist`, `translation`, `gemini-models` | `assist` | P5.5 |
| `image-edit` | `assist`, for our own images only until P0.7 is answered | P5.5 |
| `admin-users` | `identity` | P5.4 |
| `account-close` | `identity` | P6.1 |
| `notify` | `engagement` | P6.3 |

Before switching any function, list its callers and port its fixtures. Production
keeps using the old ones until the switch.

The app's direct `firebase_ai` calls move to `assist` too, and the package is
removed.

### Scheduled jobs

| Today | Module |
|---|---|
| `lookta-campaign-schedule` | `editorial` |
| `lookta-saved-search-deliveries`, `lookta-watchlist-deliveries` | `engagement` |
| `lookta-fx-refresh`, `lookta-provider-grant-alerts` | `market` |
| `lookta-analytics-reports`, `lookta-recompute-scores`, `lookta-data-retention` | `insight` |

### SQL functions

| Kind | Where it goes |
|---|---|
| Public reads (`*_locale`, `curator_public`) | The edition builder, checked by `lookta verify` |
| Signed-in reads (`saved_products_locale`, `following_feed_locale`) | `engagement` |
| Workflow (`save_product_draft`, `submit_product`, `review_product` and the rest) | Go commands |
| Admin and curator analytics, `system_health` | `insight`, as sqlc queries |
| `process_*`, `run_scheduled_job` | River jobs |
| Role helpers (`assert_*`, `is_*`, `can_edit_product`) | Go authorization |
| Validators (`is_country`, `slug_is_valid`, `is_approved_media_url`) | Kept as constraints, and repeated in the API contract |

---

## Appendix B: where each part of the brief went

| Original section | Here |
|---|---|
| 1 Overview, 2 Principles | [2](#2-the-product) |
| 3 Technology stack | [4](#4-target-architecture), [7](#7-backend-in-go), [20](#20-reference-versions-sources-unverified-items). Riverpod, go_router and Drift stay. Impeller is used wherever Flutter supports it |
| 4 System architecture | [4](#4-target-architecture), [7](#7-backend-in-go) |
| 5 Visual identity, 6 Design system | [11](#11-design-system) |
| 7 Motion | [12](#12-motion-and-touch) |
| 8 Navigation, configurable feed, presentation formats | [3](#worth-keeping), [10](#reader-navigation), [11](#components), [13](#13-discovery-and-personalization) |
| 9 Product detail | Below |
| 10 Discovery, personalization, Surprise Me | [13](#13-discovery-and-personalization) |
| 11 Curation and administration | [10](#studios-shape), [14](#14-curation-in-under-30-seconds) |
| 12 Marketplace integration | [6](#6-outbound-links), [7](#7-backend-in-go), [15](#15-security-privacy-and-compliance), P8.7 |
| 13 Data model | [8](#8-data-model), Appendix A |
| 14 AI-assisted curation | [14](#14-curation-in-under-30-seconds). Review summaries wait: no permitted API returns review text |
| 15 Performance | [16](#16-phases): P0.9, P2.2, P2.5 and the standing checks |
| 16 Resilience | [5](#5-editions-lookta-stays-up-when-the-server-is-down), [6](#6-outbound-links) |
| 17 Security, privacy, compliance | [15](#15-security-privacy-and-compliance) |
| 18 Phases | [16](#16-phases) |
| 19 Engineering standards | [1](#1-how-to-use-this-document), [16](#checks-that-run-from-now-on) |
| 20 Initial assignment | This document |

**Product page, in order:** photo gallery, title, price with its date, "Why we
picked it" with a signature, the detail that matters, description, attributes,
the four trust facts, the outbound button with its disclosure, related finds.
Save and share stay in reach throughout.

**Discover's sections** stay configurable from Studio without an app update. The
brief's list maps onto existing blocks: find of the day (cover), new arrivals,
editor's picks, trending, hidden gems, budget finds, themed collections,
recently viewed and "for you". Its formats stay too: full-width features,
masonry, carousels, mixed-size grids, collection previews and compact lists.

**Studio controls** the brief asks for and the console partly has today: drafts,
scheduling, collections, tags, featured finds, availability and price checks,
links, basic analytics and job status. All have a home in the five Studio areas.

**API lists** use cursor pagination with a stable sort and the ID as tie-breaker.
