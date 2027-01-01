# Lookta delivery plan

> **From 29 December 2026, [`upgrade.md`](upgrade.md) is the base for new work**
> and wins over this file where the two disagree. Its section 3 lists which
> decisions below it changes. This file keeps the history and progress.

**Recovered:** 24 July 2026  
**Progress audited:** 24 July 2026  
**Overall status:** Foundation and prototype; core delivery remains in progress.  
**Source of truth:** `references/expo_to_flutter.md`  
**Goal:** deliver the Arabic-first, editorial AliExpress discovery product in
Flutter, with a parity public web catalogue and Supabase as the authoritative
backend.

This is the recovered full plan. It intentionally includes work beyond the
current Flutter screens so that the operations, security, and delivery scope is
not lost.

## Product guardrails

- Lookta is a curated discovery layer, not a marketplace. It has no cart,
  checkout, payments, seller claims, or shopper order tracking.
- Never construct affiliate URLs in a client. The `affiliate-link` Edge
  Function generates every outbound destination.
- Keep positive feedback, orders in 30 days, and Curator rating separate in the
  data model, UI labels, visual treatment, and accessibility semantics.
- Arabic, RTL, dark mode, display currency, and shipping country are product
  requirements, not final-stage polish.
- The backend authorizes roles and every sensitive mutation. Cached role UI
  must never be treated as authorization.

## Current baseline

### In place

- Flutter application shell with Riverpod, GoRouter, themes, English/Arabic
  localization, and optional Supabase/Firebase startup.
- Public routes for Home, Browse, Likes, Profile, Search, Product, Category,
  Collection, Campaign, and Curator profile.
- Initial catalog domain model, demo repository, product card/detail pages,
  authentication pages, profile settings, local Drift database, and incoming
  AliExpress-share coordinator.
- Declarative Supabase schemas, mirrored versioned migrations, RLS policies,
  RPCs, seed data, and Edge Functions for ingest, drafts, affiliate links,
  AI, translation, media editing, notifications, FX, and user administration.
- A Next.js Arabic/English public catalogue with demo-data fallback.
- A small but useful Flutter test suite for app bootstrap, local database,
  money formatting, incoming sharing, profile UI, and demo catalog behaviour.

### Still placeholder or incomplete

- Flutter catalog reads now select the localized Supabase RPC when configured,
  retain an intentional fixture fallback for failed public reads, preserve an
  authoritative empty live catalog, and validate typed public/Edge Function
  transport models. Startup restores safe local state before the main shell;
  authentication reacts to session changes and resumed lifecycle checks.
- Category, collection, campaign, and curator routes now use localized,
  paginated public read models with explicit absent-data states. Both role
  workspaces are real surfaces: Curator Studio runs the draft lifecycle end to
  end, and the administrator console moderates, governs the catalogue taxonomy,
  manages accounts, and reads its own audit trail.
- Merchandising analytics and scheduled reports **are** wired end to end, as of
  wave 7 on 5 August 2026: every RPC this row said did not exist was written,
  and `/admin/analytics`, `/admin/shop-analytics`, `/admin/promotion-calendar`
  and `/admin/reports` read them. What they wait on now is data, not code — the
  AliExpress order permission, and jobs that have not been run for real — and
  each names why it is empty instead of printing a zero.
- The AI surfaces are wired — drafting, per-field rewriting, Arabic ↔ English,
  assisted review, drafted template fields, batch catalogue translation, and
  image editing. **Every earlier note here about their credentials was wrong,
  and the error was the same each time: a key was read as a working
  configuration.** `ai_text` and `ai_image` were both enabled with resolving
  Vault secrets — and both had a *URL* in `provider_name`, which
  `providerBaseUrl` matches against `^[a-z][a-z0-9_]{0,30}$` and uses to
  *select* a preset, because an administrator may name a provider and never an
  address. Both therefore answered **503 on every call**, which the live
  edge-function log confirms for `image-edit` on 7 August 2026. Corrected the
  same day: both now read `google`, and `/admin/ai` is a picker rather than the
  free-text field that allowed a paste. `ai_translation` remains genuinely
  unconfigured — disabled, no secret — and does not need routing anyway, since
  the Azure path ignores the provider name. The standing caution still holds:
  a resolving key is not evidence any surface has been exercised against a
  model, and nothing in this database records a successful call either way.
- The public web catalogue covers every destination a shopper can be linked to
  — product, category, collection, campaign, and curator — in both languages,
  with market context and verified against the hosted project. It has no search
  or browse route; those stay in the app.

## Implementation progress

Status meanings:

- **Verified:** implemented and checked in the current workspace.
- **In progress:** useful implementation exists, but the phase exit check does
  not pass.
- **Not started:** only schema, navigation, or placeholder UI may exist.
- A checked task below is complete. An unchecked task can still be partially
  implemented; its phase row records the verified portion.

| Phase | Status | Verified progress | Principal work remaining |
|---|---|---|---|
| 0. Scope and environments | Verified | Product specification, README, public config example, four JSON contracts, typed Dart transport models, environment definitions, and test-user documentation exist. | Keep language-neutral schemas and typed consumers synchronized as contracts evolve. |
| 1. Application foundation | Verified | Layered feature folders, injected repositories, result/failure/logging primitives, migrated Drift persistence (likes, searches, events, mutations, preferences, cached reads), retry/pagination/idempotency/rollback utilities, reactive auth, and lifecycle-safe startup/deep-link/share restoration are implemented and tested. | Keep the foundation contracts synchronized as later features consume them. |
| 2. Design and accessibility | Verified | Complete light/dark Quiet Gallery roles, shared content/state/image controls, four-destination phone navigation, wide menu header, sticky product action, exact adaptive grids, RTL mirroring, reduced-motion behavior, and accessibility tests are implemented. | Keep shared tokens and components synchronized as later feature phases add data states. |
| 3. Shopper discovery | Verified | Config-aware Home, Explore, retained server search/filter/pagination, real editorial destinations, local and remote saves with guest merge, role-aware Profile, locale/currency/country preferences, canonical routes, and full loading/empty/retry handling are implemented and tested. | Keep the public read models, localized copy, and route state synchronized as product-detail and engagement phases expand them. |
| 4. Product and outbound | Verified | The complete product page (breadcrumb, gallery carousel with inspection/counter/dots/external-video pills, ambient backdrop, identity, separate trust cards, tag chips, price movement, highlights, pros/cons, variants, template specifications, curator card, internal related rail), currency-aware `product_detail_locale`, independent `ali-live`/`ali-promotion` market modules, the server affiliate action with duplicate-tap suppression and cached-destination fallback, queued event logging, and image sharing are implemented and tested. Every entry surface now names its placement, `campaign_public_locale` publishes the campaign identifier, and detail carries placement, campaign, shipping country, display currency, and live observation time into events, the related rail, and the outbound action. An authoritative withdrawal drops that product's locally cached destinations. | The one-attributable-click assertion **passed live** on 26 July 2026. Owner and administrator product actions are Curator Studio and administrator surfaces, tracked in phases 7 and 8. **The shipping and delivery nulls are no longer a provider limit**: decision 25's Dropshipping application carries dispatch country, delivery time and freight, so D2 reopens this phase's one named limitation as ordinary work. Variants become real in the same move (D4/C11). |
| 5. Authentication and roles | In progress | Config-aware Supabase auth, reactive session events, sign-in, registration with an explicit email-confirmation state, reset-email request, the five-state password-update screen, sign-out, validated `returnTo`, localized failure mapping, once-only guest merge, shared-URL resume through sign-in, and a `RoleGate` covering signed-out/loading/forbidden/disabled on every curator and administrator route are implemented. Every checklist item is complete and covered by unit or widget tests. | **Exit check met, with one live gap.** Eight whole-app journeys now drive the shipped router and guards: a signed-out visitor, a shopper refused a curator route, the server granting and later revoking a role, a disabled account, sign-out revoking a workspace mid-session, a shared curator link surviving the sign-in round trip with its query intact, and the password form appearing only with a recovery session. Still outstanding: a reset-callback round trip against a configured project, which needs a real email. |
| 6. Engagement | In progress | Curator follows were already live. The engagement feature now adds owner-scoped read models over the RLS-protected tables, a `/notifications` inbox that marks visible messages read and opens only validated internal paths, an unread bell in both headers, Firebase push-token registration behind an explicit Profile opt-in, `/saved-searches` with save-from-Search plus pause/delete, `/watchlists` with create, product and category rules, confirmed delete, and alert history, and a Watch action on product detail. `process_saved_search_deliveries` and `process_product_watchlists` are deployed and scheduled; a live transaction-scoped run produced exactly one saved-search notification and one price delivery, and no first-run noise. Event queueing, batching, retry, and campaign attribution landed in phase 4. Every checklist item is complete and covered by unit or widget tests. | **Exit check met, with one live gap.** Seven journeys now cover it: a delivered notification opens its validated internal route, an external destination stored on the same row is refused rather than followed, opening the inbox marks its messages read, a tapped device notification navigates while a hostile one does not, and both saved searches and watchlists survive a restart and an authentication refresh. The watchlist journey found a real defect on its first run — tappable rows painting ink behind a coloured card — now fixed. Still outstanding: device delivery end to end, since `notify` has never dispatched to a real token. |
| 7. Curator Studio | In progress | The dashboard now shows the curator's own reach — views, net saves, and outbound taps across their approved products, from `curator_product_stats`, hidden entirely when the window recorded nothing. Gallery staging is live: migrations `20260728110000`/`20260728120000` route the whole gallery through `save_product_draft`, closing the gap that made curator media impossible (`product_media` had no owner write policy at all). The editor moves, re-heroes, removes, and crops images, and refuses a gallery without exactly one hero. **Images are never stored**: provider photographs display from their own URLs and a crop is four fractions in `crop_metadata` applied on load, published by every read model. The draft lifecycle is live end to end: a workload dashboard scoped to the caller's own products, durable atomic draft creation from a validated `ali-ingest` preview, an editor with read-only source evidence, expected-revision conflict handling, rejection feedback, pre-checked submission blockers, and save-then-submit. `My products` filters by status with lifecycle counts, search, and one next action per row. Migration `20260727210000` fixed a defect that made a returned product **impossible to repair**. Templates and structured specifications now work end to end: migration `20260728090000` makes a draft adopt its category's active template and lets `save_product_draft` write validated `product_specs`, and the editor renders one typed input per template field with a required-field blocker. Tags and non-Arabic copy are live: migration `20260729090000` adds validated `tags` and `translations` patch keys, closing the same missing-owner-policy gap media had, and the editor assigns from the administrator-governed vocabulary and writes per-language copy. Arabic now has one source — the product's own columns — after the duplicate `ar` translation rows were removed. Discovery is built: the new `ali-discover` Edge Function searches the permitted `affiliate.product.query` feed, ranks candidates by the commission they pay in the curator's own market, and `/curator/discover` imports up to ten at a time with per-item imported/skipped/failed reporting, each landing in the Lookta category an administrator mapped its own AliExpress category to — `ali-ingest` records that category on the way past, which nothing did before, so `/admin/source-categories` finally has rows to map. The retired Compare destination is removed. | AI image editing (C10, wave 8). **The promotion calendar (A9) shipped 5 August 2026** as one screen serving both `/curator/promotion-calendar` and the administrator route, scoped inside the function rather than by row-level security. **C3 and C5 are done** (4 August 2026): `curator_performance` puts the own/administrator split inside its own authorisation check, and `campaign_performance` confirms what this row predicted — the campaign identifier phase 4 carries into `affiliate_clicks` means the click side of a campaign's metrics is real today, and only the order side waits on a permission this project does not have. **The AI editor surfaces are done**: an `_AiAssist` panel drafts a whole product from the frozen source facts (C1), rewrites one Arabic field at a time, and translates between Arabic and English in either direction (T1) — all into form state, so nothing reaches Postgres except through the save the curator was going to make anyway. **Variants (C11) are done**: the editor orders and prunes what an import brought in, and the patch carries identifiers only. C2, C4, C6, C7 and C8 are likewise done — this column had not been updated since they shipped. Revision restore/compare is **retired** by decision 20 — Expo has no revision interface, so Flutter is ahead here, not behind. The hot-product and promotion discovery tabs stay provider-refused. |
| 8. Administrator | In progress | The console is real. Grouped six-section navigation replaces the placeholder shell, and fourteen surfaces are wired: a dashboard that names governance gaps rather than only counting rows, the review queue, full product review in the specification's evidence order with an audited Curator-rating override, a products list with confirmed bulk approve/return/unpublish/delete reporting each product's own outcome, categories, templates and their fields, tags, collections and membership, homepage composition, source-category mapping, media health with its two-stage cleanup, curator metrics, users, broadcasts, settings, and audit history. **Almost none of this needed new backend**: every administrator table already carries an `*_admin_all` policy and `authenticated` already holds table grants, so governance is PostgREST over row-level security, exactly as the engagement feature reads its owner-scoped tables. Migration `20260730090000` adds only the five things row-level security cannot express, and `media-health` is the twelfth Edge Function. The console is now sixteen surfaces: `/admin/translations` batch-translates the catalogue as a client-side loop over `translation` + `save_product_draft`, reporting each product's own outcome (T2), and the review and template pages carry advisory assistance (A13, A14). | Merchandising and insights beyond curator counts (A4, A8, A9) and scheduled reports (A10). **A3, A5 and A6 shipped 4 August 2026** as three more surfaces, taking the console to twenty: `/admin/earnings` over two new RPCs, and `/admin/snapshots` and `/admin/affiliate-alerts` over no new SQL whatsoever — the prediction that A5 and A6 were plain PostgREST held, and the check found `products_admin_all` and `affiliate_data_alerts_admin_all` already in place. A7, A11, A12, A13, A14, T2 and A15 have shipped — A15 as a seventeenth surface, a "Jobs" section giving `ali-orders` and `ali-sync` their only caller (decision 22); its third button waits on a `recompute_scores` RPC that does not exist. A16 was already parity. **Wave 7 closed the merchandising and insights gap on 5 August 2026**, taking the console to twenty-four surfaces: `/admin/analytics` and its per-product history (A4), `/admin/shop-analytics` (A8), `/admin/promotion-calendar` (A9, shared with the curator workspace) and `/admin/reports` (A10). Every administrator item in the backlog is now built. What is left for this row is not client work at all — it is the deploy recorded on 5 August, and the AliExpress order permission the figures are waiting on. See "Parity gap backlog" for where each lands. **`/admin/jobs` (6 August 2026) and `/admin/health` (6 August 2026) take the console to twenty-six**, and both read tables that already had their `*_admin_all` policy, so neither needed a line of new authorization. **A4's fourth view mode and the export route landed 6 August 2026** without a new route or a migration: `/admin/analytics` gains a Funnel tab and an AI explanation per leaderboard row, and CSV export now serves six tables across analytics, shop analytics, earnings and product history — see the verification log for what the funnel refuses to draw. |
| 9. Supabase and security | In progress | Declarative schemas, 59 migrations, 56 tables, broad RLS/grants, core workflow/read/scheduled RPCs, storage policies, and nineteen Edge Functions exist. **Every migration is deployed and every Edge Function is `ACTIVE`, both verified 11 August 2026**: the two newest migrations (`20260815090000`, `20260816090000`) are applied, and the five functions changed or added that day were deployed and diffed against the working tree file by file. That check now also compares the version *strings*, not just the counts: `apply_migration` stamped D6 with the real clock (`20260806213811`) rather than its file name, which would have put it behind twelve applied migrations and made `supabase db push` re-run it; the row was corrected by hand. Every MCP-applied migration in this repository needs the same correction — **and `20260814090000` needed it too on 10 August 2026**, stamped `20260810082232`, so this is a standing defect of the tool rather than a one-off. The CLI, which records the version correctly, is not an alternative on this host: it answers `Access token not provided`. All pass frozen type checking, formatting, and linting; the 32 JSON contracts and the Dart consumers are reconciled. **The generated database types are reconciled again as of 6 August 2026, having silently drifted before that**: `database.types.ts` described 31 RPCs while the database had 57, so this row's claim of reconciliation was false for roughly a week. It now lists all 60 callable RPCs one for one — 57 then, plus `run_scheduled_job`, `system_health` and `process_data_retention` — and `README.md` documents how to regenerate it — which it never did before, which is how the drift went unnoticed. **The authorization audit ran against the live database and is clean:** no table without row-level security, no table with row-level security but no policy, no update or insert policy missing its `WITH CHECK`, no policy granted to `PUBLIC`, no write grant to `anon`, no function in `public` left on the PUBLIC execute default, and no `security definer` function without a pinned `search_path`. **The negative role and ownership tests are done**: 27 attempts by a shopper, a second curator, and an anonymous reader — reading and updating another user's draft, another user's saved search, `audit_events`, all five administrator RPCs, self-promotion to administrator, and creating a catalogue tag — every one refused, inside a rolled-back transaction. Secret isolation is verified by scanning all 1,760 tracked files and the built APK for the two real credentials: neither appears. The FX freshness defect is **fixed**: all 56 `fx_rates` rows had expired on 27 July and nothing refreshed them, so `catalog_search_locale` returned `null` for every price; `public.process_fx_refresh()` now republishes them hourly and a live anonymous read returns a price for all twelve items in SAR, AED, USD, and EUR. Still outstanding: a Docker-backed local reset, and enabling leaked-password protection (the one advisor item that is a console toggle, not code). **The analytics RPCs are no longer outstanding**: `recompute_scores` was the last unwritten name, and it landed 5 August 2026 as migration `20260808100000`. **The operational health checks landed 6 August 2026** as `public.system_health()` and `/admin/health` — thirteen checks run against the live database, not the declarative files. They immediately found that this row's own claim was stale: three functions (`log_page_event_context`, `product_detail_locale`, `related_products_locale`) sat on the PUBLIC execute default, because `create or replace` preserves an ACL and only a first `create` takes the default, so the 28 July audit was true when written and false a week later. Fixed in the same migration. The rest of the audit re-ran clean and now re-runs on demand rather than by hand. **The Edge Functions are deployed and verified as of 11 August 2026, and eight of the eighteen were not before**: this row had only ever checked migrations, so the other half of the backend went unchecked for the life of the project. Deployed source is now compared by downloading each bundle and diffing it, because a deploy leaves no trace in git. `database.types.ts` had drifted a third time — the 7 August price columns — which no gate could catch, since the file is a type-only import that the bundler strips from every bundle. |
| 10. Integrations and jobs | In progress | AliExpress signing/ingest, draft creation, affiliate links, live market data, promotions, AI, translation, image editing, notifications, FX, and user administration have Edge Function implementations. `affiliate-link` now sends the documented `link.generate` parameters. FX runs on frankfurter.dev plus published GCC pegs with no API key. Campaign transitions run every five minutes, and `process_fx_refresh` republishes all 56 currency pairs hourly. | `ali-ingest` is corrected and verified against the live provider; refused provider calls now surface as `provider_error` instead of empty payloads. `ali-discover` is implemented on the permitted `affiliate.product.query`, verified against the live gateway, and deployed. `media-health` is deployed and probes provider hosts server-side. **The FX schedule is live.** The expired-rate defect could not be fixed by scheduling `fx-refresh` — an Edge Function needs the service key in Vault, and Vault is empty — so the refresh moved into SQL as `public.process_fx_refresh()`, which needs no credential at all: the GCC quotes are central-bank pegs and frankfurter.dev is key-free. pg_net answers after commit, so it collects the previous run's response, publishes, then dispatches the next request; the pegs publish unconditionally, so a provider outage cannot leave the primary market unconverted. The Edge Function is superseded and recommended for retirement (decision 18). Add sync/order functions, durable job reporting, retry/backoff, and replay procedures. **`ali-live`'s missing entitlement is answered from the other side**: decision 25 acquires a Dropshipping application rather than `sku.detail.get`, which adds a second credential pair and an OAuth token to this phase's secret set — see D1. **Durable job reporting closed 6 August 2026 for the SQL half**: every schedule calls `public.run_scheduled_job`, which opens a `job_runs` row before the work, so the six cron processors stopped being invisible to `/admin/jobs`; scoring gained a nightly schedule at the same time. And the health check found what nothing was watching: **the Dropshipping refresh token expired 30 July 2026**, so D1/D2's live logistics have been null for a week while `process_provider_grant_alerts` wrote hourly notifications nobody read. Reconnecting the grant is an operator action, not code. |
| 11. Public web | Verified | Every public route now reads its own destination. Category, collection, campaign, and curator pages call `category_facets_locale`, `collection_public_locale`, `campaign_public_locale`, and `curator_public` instead of showing the whole catalogue on all four, so publication windows, visibility, and membership are applied by the server. Market context is live: a header currency and shipping-country picker writes one validated cookie that every read model and `affiliate-link` receives, so the catalogue quotes SAR, AED, QAR, OMR, BHD, USD, EUR, or GBP. The product page adds highlights, pros, cons, specifications, tags, "Sold by", an internal related rail, a share action on the browser's own share sheet, and a curator link; the campaign identifier travels with each product link so an outbound tap keeps its attribution. Fixtures now appear **only** when there is no Supabase configuration at all, rather than masking a live 404. Accessibility: a skip link, a labelled Curator rating beside the two marketplace signals instead of an unlabelled badge, gallery alt text on the first image only, `lang` on the locale switch. Sitemap covers every editorial route in both languages. **Verified against the hosted project end to end** (see the verification log). | Search and browse have no web route, deliberately — they are the app's, and neither is a link a shopper receives. **The other two closed 6 August 2026.** A web product view is now recorded with its campaign, so attribution is no longer click-only. And the digit gap was **not what this column said**: both surfaces already rendered Latin digits, and the difference was latent rather than live — see the verification entry. |
| 12. Quality and release | In progress | Dart analysis and formatting pass; all 839 Flutter tests pass, including **28 whole-app journeys** — two of which had been **failing on `main` since 7 August 2026** and were found on 10 August by running the suite before starting other work, so treat a test-count claim in this plan as evidence only from the date beside it. The journeys run over an in-memory harness that boots the real `LooktaApp` and replaces only the remote boundaries, each at its own repository interface, so the router, guards, parsing, and failure mapping still run for real. The journeys found three defects no widget test had: a watchlist card hiding its own ink, eleven dropdowns that could not shrink a long Arabic label, and — in the harness itself — that Drift's query streams never resolve under the test binding's fake clock. `flutter test integration_test` needs a device, so the journeys are libraries that two entry points call: `test/journeys_test.dart` for CI, `integration_test/app_test.dart` for a device. Earlier work covers the administrator overview parsing with its unknown-status tolerance, the curator approval ratio's exclusion of undecided work, the category outline and its cycle guard, slug generation, homepage-section completeness, the interface-settings check rules, the media-health contract, and three moderation widget behaviours; **102 Deno tests across eight functions, 55 of them in `_shared`** (counted 7 August 2026; the 47 this row claimed was several waves stale) cover the FX peg arithmetic, the discovery ranking rules, the media probe's refusal to call anything inconclusive "missing", the media guard's independence from the environment, the two Dropshipping signing rules, and the source-category reader. They need no permissions, deliberately — but `_shared` needed its own import map before the tests living there could run at all. The configured development Android build and Edge Function checks pass. Live negative RLS/ownership tests are **done** (see Phase 9). Observability landed 6 August 2026: uncaught framework and asynchronous failures now reach a reporter, every diagnostic is redacted at one boundary, two performance traces cover the paths a regression hides in, and `page_events` finally has a writer, so the funnel figures stop being zeros the moment the migration is deployed. `RELEASE.md` is the release and runbook checklist. | A run against configured staging (every journey today runs on the credential-free demo build), observability, release configuration, rollback, and runbooks. **CI, the Flutter build gates and the local Supabase reset landed 5 August 2026**; the curator-authoring journey landed 6 August 2026 and found an editor defect on its first run. |

## Agent feedback and remaining work by phase

Each entry is a candid assessment written by the agent that most recently
touched or audited that phase — what to trust, what to double-check, and the
concrete remaining items. This is opinion and risk flagging; the
Implementation-progress table above remains the factual record.

**Phase 0 — Scope and environments.** Low risk. The contracts are the one thing
that silently rots: a schema change that forgets to update its JSON contract or
Dart model fails loudly in tests, so this has stayed synchronized so far by
that pressure alone rather than by a process. Remaining: none beyond ongoing
synchronization.

**Phase 1 — Application foundation.** Solid and well-tested; this is the layer
everything else stands on and it has not needed rework. Remaining: none beyond
ongoing synchronization as later features consume it.

**Phase 2 — Design and accessibility.** Verified with real widget tests at both
breakpoints, in RTL, and at increased text scale — this is more thorough than
most Flutter projects bother with. Remaining: none beyond keeping shared tokens
synchronized as new data states are added.

**Phase 3 — Shopper discovery.** Verified and exercised live. Remaining: none
beyond synchronization with later phases.

**Phase 4 — Product and outbound.** The strongest-verified phase in the plan:
the one-attributable-click assertion passed against the live provider, not just
in tests. The product page gained its fourth trust signal on 7 August 2026
(D6) — the AliExpress shopper rating with its review count — and the thing
worth carrying forward is that the guardrail against overloading
`positive_feedback_percent` and `curator_rating` is now enforced in four
independent ways, because each one alone fails somebody: hue fails a screen
reader, position fails on a wide `Wrap`, and a shared Dart type is how a
marketplace average would eventually be rendered as Lookta's own verdict.
Remaining: shipping cost and delivery estimates stay null until AliExpress
grants the `sku.detail.get` entitlement — a provider limit, not something more
engineering fixes — and D6's own figures stay null until `ali-ingest` is
redeployed and the Dropshipping grant is reconnected.

**Phase 5 — Authentication and roles.** The `integration_test` gap is closed,
and closing it for phases 5, 6 and 8 together was the right call: one harness
served all three, and the second and third journeys cost a fraction of the
first. What the journeys do *not* prove is anything about Supabase Auth
itself — they drive a fake at the `AuthRepository` seam, so what is verified
is that the app's guards and router respond correctly to a session and a role,
not that a real token round trip behaves the same. Remaining: one live
reset-callback round trip against a configured project, which needs a real
email and cannot be faked.

**Phase 6 — Engagement.** The saved-search and watchlist delivery logic was
verified with a live transaction-scoped run that produced exactly the expected
one notification and one delivery — a genuinely useful check, since off-by-one
delivery bugs are easy to write and easy to miss in a mocked test. The
unverified edge is real, though: `notify` has never dispatched to an actual
device token, so device delivery is unproven beyond the code path that would
send it. The journeys now cover the client half — a delivered notification
opening its validated route, a hostile destination refused, and monitoring
state surviving restart and auth refresh — and the first watchlist run found a
real rendering defect, which is the clearest argument yet that widget tests
were not covering how these surfaces compose. Remaining: one real device
delivery through `notify` to a registered token.

**Phase 7 — Curator Studio.** The curator now sees their own reach on the
dashboard, and the design decision worth keeping is that the panel *hides*
when the window is empty: a new curator seeing three zeros would read it as a
verdict rather than as an absence of measurement. The counting rule lives in
the migration, not in the client, so an administrator looking at the same
products cannot be shown a different number.

The most heavily live-verified phase in the plan
— nearly every migration in this area was exercised inside a rolled-back
transaction with specific before/after row counts, which is a good habit and
caught at least one real defect (`20260727210000`, the unrepairable-rejection
bug) before it shipped. Variants are the one item that has sat unbuilt across
several passes for the same reason each time (`ali-ingest` returns none to
edit) — worth deciding explicitly whether hand-authored variants are wanted
before assuming the provider will start returning them. Source-category
mapping is now wired end to end, and the useful finding is that it was filed
as client wiring over a live table when the table had **no writer at all**:
the administrator side shipped in Phase 8 against rows that nothing inserted,
so it had always rendered empty. `ali-ingest` records the category now. Worth
generalising — an administrative surface over a table that nothing writes
looks finished and measures nothing, and this is the third time that shape has
appeared here after media and tags. The parity audit settled one
item by deleting it: revision restore/compare was carried here as a gap, but
Expo has no revision interface at all, so the read-only list already shipped is
*ahead* of the source product. Decision 20 retires it. Remaining, with backlog
identifiers: variants (C11), campaign metrics (C5) and the promotion calendar (A9, both needing RPCs
that do not exist), reviewed AI actions (C1), and the Wave 0 finishing items
C6, C7, and C8, none of which need any backend.

**Phase 8 — Administrator.** Self-assessment from the agent that built it this
pass. The backend RPCs and every governance table's RLS path were exercised
live inside a rolled-back transaction with specific outcomes checked, and the
domain logic has unit and widget test coverage. **What is genuinely unverified:
the Flutter UI itself has never been run against a real backend in a browser or
emulator.** No screenshot, no manual click-through, no `integration_test`. The
review-decision flow, the two-stage media cleanup confirmation, and the bulk
action reporting are the three surfaces most worth a manual pass before calling
this done, since they are the ones with the most state and the most ways a
widget rebuild could silently misbehave outside what a widget test happens to
assert. Merchandising analytics and AI service settings are correctly scoped
out — they need RPCs and a credential-safe config surface that do not exist —
but that also means the specification's Phase 8 exit check ("send a safe
broadcast" is met; "manage the core editorial taxonomy" is met) cannot be
called fully done while a third of the specification's operations group is
still missing. **The console pass has now happened**: a journey walks all
fifteen destinations with a signed-in administrator and asserts none renders
an error or a placeholder, and separate journeys cover the three surfaces this
note called out — the review decision, the bulk report, and the destructive
confirmation. The walk found a layout defect on Broadcasts that no widget test
had, which is exactly the class of "silently misbehaves outside what a widget
test happens to assert" this note predicted. One gap the walk also exposed but
did not fix: the console's navigation labels are hard-coded English, unlike
every other surface in the app. **Wave 1 of the intelligence group is now built**: a new Engagement page and a
rewritten Curator metrics page read server-aggregated figures rather than
counts derived from a product list, which they could not have produced —
`product_events` is readable only by the account that generated the event.
What remained was not blocked on effort but on data: earnings, funnels, product
history, drift resolution and the promotion calendar all waited on `ali-orders`
or `ali-sync`. **Both landed 30 July 2026**, so those screens are now blocked
only on being written — though the tables they read stay empty until the two
functions are deployed and triggered. Remaining: those screens, scheduled
reports (needs the report dispatcher), AI service settings (needs a
credential-safe config endpoint), the AI-assisted template draft, and
localizing the workspace navigation.

**Phase 9 — Supabase and security.** The audit is real and ran against the live
database, not against the declarative schema files, which matters because
drift between the two has bitten this project before (the migration-vs-schema
PUBLIC-execute-default class, twice). It is a targeted audit, not an exhaustive
one: it checked the specific failure classes this project has already hit
(missing `WITH CHECK`, PUBLIC grants, anon writes, unpinned `search_path`) plus
the negative-ownership scenarios that matter for this product's roles. It is
not a substitute for a fuzzing pass or a third-party review, and it did not
check every RPC's behavior under concurrent access. The FX expiry finding was
the most consequential thing this pass surfaced — a silent, live,
customer-facing defect (every price null) that nothing alerted on — and it is
now fixed, but the "nothing alerted on it" half is not: no check would catch
the same class of expiry in `product_live_cache` or a stalled processor.
The "nothing alerted on it" half is now closed: `system_health` runs the same
audit on demand, and it earned its keep on the first run by finding three
functions on the PUBLIC execute default and a provider grant that had been
dead for a week. What it still cannot do is *tell* anyone — it is a screen an
administrator opens, not a notification, so a defect is found when someone
looks. Remaining: a Docker-backed local reset, pushing a health failure at an
operator rather than waiting to be asked, and enabling leaked-password
protection in the Auth console.

**Phase 10 — Integrations and jobs.** The FX schedule gap jumped the queue
ahead of `ali-sync`/`ali-orders`, because it was not a missing feature but an
already-shipped feature that had silently stopped working. The lesson worth
keeping is that the blocker was never the cron line: it was that the refresh
had been built as an Edge Function, and this project cannot schedule an Edge
Function at all while Vault is empty. Rewriting it as an SQL processor deleted
the credential requirement instead of satisfying it — the pegs are constants
and frankfurter.dev takes no key — which is why it shipped in one session with
no secret provisioning. **Any future job that needs only public data or
in-database state belongs in SQL for the same reason.** `ali-sync` and
`ali-orders` landed 30 July 2026 as the *opposite* case — they need the app
secret, so SQL was never open to them, and per decision 22 they ship
manually-triggered rather than scheduled. Both write `job_runs` themselves in a
`try/catch/finally`, so durable job reporting and linear backoff came with them.
Remaining: replay procedures, and scheduling these two, which still waits on
Vault. The reporting gap closed 6 August 2026 the same way the FX one did — by
noticing the blocker was a shape, not a missing feature. Six processors could
not report their runs because nothing wrapped them, so one dispatcher gave all
six a durable record without touching any of them. The finding buried in that
work is worth more than the feature: the `current_user not in ('postgres',
'service_role')` guard those six carry **can never fire**, because
`current_user` inside a `security definer` function is always the owner. It is
harmless there — they are granted to `service_role` alone — but it is a guard
that reads as defence and is not, and the next function to copy it may be one
that `authenticated` can reach.
Cleanup closed 10 August 2026 by the same reading applied a third time: it was
the one remaining scheduled job that needs no credential at all, so it went
into SQL and needed nothing provisioned. What it found is the more useful
half. `job_runs` had become the **largest table in the database** — 1.8 MB
against a three-product catalogue — because the 6 August work gave six
processors a durable record and nothing was ever going to delete one. Every
feature that starts writing rows on a timer creates this, and the interval
between shipping the writer and noticing the absent reaper was four days here
only because somebody happened to look at table sizes. Remaining: replay
procedures, and scheduling the two Edge Functions, which still waits on Vault.

**Phase 11 — Public web.** The lesson of this pass is that the gap was never
missing server capability — it was the web reading the wrong things. Every
destination page called `getProducts()` and rendered the entire catalogue under
a category, collection, campaign, or curator heading, while four purpose-built
read models that already apply membership and publication windows sat unused
and already granted to `anon`. The whole correction is a smaller file than the
one it replaced. The same reading found a **live customer-facing defect that no
test could have caught, because both surfaces shared it**: `product_detail_locale`
inner-joined `public.profiles`, `is_public` defaults to false, and the seeded
owner was private — so every product page on the public web catalogue answered
404 and the signed-out app said "unavailable", for all twelve products. That is
now an outer join with a null curator, so attribution disappears with the
profile and the product does not.

Two things were deliberately left. The fixtures no longer stand in for a
configured read that returns nothing: on a configured deployment an absent slug
is a 404 and an empty catalogue is empty, because a fixture rendered in place of
live content is worse than an honest empty state. And the market picker makes
every price-bearing route render per request; the reads stay cached for 45
seconds per market, which is the right trade for a catalogue whose primary
audience does not price in the base currency.

Remaining: search and browse have no web route at all (the app's two busiest
discovery surfaces), which is deliberate — neither is a link a shopper
receives. The other two closed on 6 August 2026: a web product view is now
recorded with its campaign, and the digit question is settled and held by a
test on both sides. The digit gap turned out to be **mis-stated rather than
real** — see the verification entry for what was actually true.

**Phase 12 — Quality and release.** Test count and coverage breadth have grown
steadily and every pass adds tests for what it built, which is the right
habit. The structural gap named in phases 5, 6 and 8 is now
closed: 25 whole-app journeys boot the shipped `LooktaApp` and drive it through
the router and guards, and they earned their keep immediately by finding three
defects unit and widget tests had missed. Two honest limits remain. First, the
journeys replace every remote boundary, so they prove how the app composes, not
that the backend agrees — the live SQL verification in phases 6 to 10 is still
the only evidence for that half, and the two halves have never been run
together. Second, `flutter test` will not run anything under `integration_test/`
without a device, so the journeys are libraries called from `test/` for the
real runs; a device run exists as an entry point but has never been executed,
because this host has no emulator and the project has no desktop or web target.
Remaining: a curator-authoring journey, a run against configured staging, CI,
broader Flutter build gates, local Supabase verification, observability,
release configuration, rollback, and runbooks.

### Current blockers and decisions

1. **Resolved scope decision:** Curator rating is a `0–5` internal Lookta
   evaluation. Migrate database/web/Flutter representations before expanding
   live models or analytics; user-facing text and accessibility semantics say
   “Curator rating.” Migration `20260724103007_migrate_curator_rating_scale`
   is applied and verified on the hosted `lookta` project.
2. **Resolved Phase 3 decision:** public discovery uses dedicated localized
   Home, search/filter, trending, editorial, and saved-product read models.
   Rich product detail and live market context remain Phase 4 work.
3. **Resolved:** the outbound action is live. `OutboundController` invokes
   `affiliate-link`, suppresses duplicate in-flight taps, logs the intent with
   the same idempotency key used for the request, and opens only the validated
   destination. On failure it falls back solely to a previously server-validated
   cached destination.
4. **Resolved:** `/curator` and `/admin` are wrapped in `RoleGate`, which
   renders distinct signed-out, loading, forbidden, and disabled-account states
   and never shows protected content before the server-authoritative role
   resolves. Row-level security remains the authority.
5. **Resolved:** the password-update screen implements all five specification
   states. The auth event stream claim was stale; it was already wired.
6. **Resolved scope decision:** retire product comparison. Do not create a
   Curator Compare route, comparison UI, comparison read/mutation contract, AI
   comparison action, or smart-match client feature. Existing legacy backend
   tables stay untouched until a separately approved deprecation migration.
7. **Resolved scope decision:** compact navigation has four destinations—Home,
   Explore, Likes, and Profile. Search remains available from Home/Explore and
   its supported route, not as a bottom-navigation destination.
8. **Resolved scope decision:** display currencies are SAR, AED, QAR, OMR, BHD,
   USD, EUR, and GBP, seeded from the device region on first run and changeable
   in Profile. `fx-refresh` reads USD-base rates from frankfurter.dev (ECB,
   no API key) and derives the GCC currencies from their published central-bank
   pegs, so a provider outage never leaves the primary market unconverted.
   **KWD is excluded**: Kuwait pegs the dinar to an undisclosed currency basket
   rather than to the dollar, so its rate cannot be a constant. Adding it
   requires a basket-rate source. Kuwait remains a supported *shipping
   destination* — country and currency stay independent settings.
9. **Known provider limitation:** `aliexpress.affiliate.promotion.info.get`
   supports only AT, BE, CH, CZ, HU, SE, PT, DE, FR, NL, ES, IT, PL, UK, JP,
   US, and CL. No GCC market is on that list, so `ali-promotion` returns
   `is_supported_country: false` for the primary audience and the product page
   says so plainly rather than implying the product has no offers.
10. **Resolved by re-pointing, 27 July 2026; superseded in part by decision 25:**
   app key `521186` is not entitled
   to `sku.detail.get` — the gateway answers `InsufficientPermission`.
   `ALIEXPRESS_LIVE_METHOD` now runs on `aliexpress.affiliate.productdetail.get`,
   which is permitted, and `normalizeMarket` reads that payload. The cost is
   that this method carries **no shipping cost, delivery estimate or dispatch
   country**: those fields are null and the delivery module says the estimate
   is unavailable. Price, currency, tax rate and availability are live. If the
   `sku.detail.get` entitlement is ever granted, restore the SKU reader instead
   of extending this one. The same refusal applies to `promotion.info.get`,
   though `ali-promotion` never reaches it for GCC countries.
11. **Known provider limitation, possibly removable — see decision 25:**
   `productdetail.get` cannot quote in SAR or
   AED. `ali-live` therefore requests USD and converts through `fx_rates`,
   reporting the provider's own currency when no live rate exists rather than a
   silently wrong number. `aliexpress.ds.product.get` documents `target_currency`
   with **no currency whitelist at all**, unlike the affiliate method's list of
   fifteen. If a live probe quotes SAR natively, the primary market stops
   depending on `fx_rates` for live price — probe before assuming either way.
12. **Resolved, 29 July 2026 — Curator discovery is built.** `ali-discover`
   calls `aliexpress.affiliate.product.query`, then filters and ranks by
   commission inside the function, because the provider sorts only by price or
   by sales volume. Zero-commission candidates are excluded unless the curator
   asks for them. `relevant_market_commission_rate` is used in place of
   `commission_rate` for RU, AM, AZ, BY, GE, KG, KZ, MD, TJ, TM, and UZ.
   `hot_product_commission_rate` is reported beside the effective rate but
   never used as it: the payload never says whether a record is a hot product,
   so preferring the larger number would overstate the earnings. The ranking
   applies to the page the provider returned, not the whole catalogue — which
   is why the surface pages rather than scrolling.
13. **Resolved scope decision, 28 July 2026 — the language inventory stays as
   it is.** Reviewed after the codebase read as sprawling. The tracked source
   is Dart (164 files), SQL (32), TypeScript on Deno (22), TypeScript/TSX on
   Node (23), one seeding script, and one `MainActivity.kt` that
   `flutter create` generates. There is **no Python and no C in the
   repository**. Two of the three real languages are not a choice: Postgres
   speaks SQL, and Supabase Edge Functions only run Deno. The one genuine
   choice is `web/`, a second frontend in a second language, justified by SEO —
   Flutter web renders to canvas and indexes badly, and this is a discovery
   product that depends on product pages being indexable. The cost is that
   every public surface is implemented twice, which the crop work made
   concrete. **Decision: keep all of it unchanged**, including full Phase 11
   parity, rather than narrowing the web scope or enabling Flutter web.
14. **Accepted build dependency, 28 July 2026:** `croppy` compiles a C geometry
   solver through `native_toolchain_c` at build time. No C enters the
   repository, but **`clang` must be on any host that runs `flutter test`** —
   `gcc` is not accepted. The alternative, roughly eighty lines over Flutter's
   built-in `InteractiveViewer`, was considered and declined in favour of
   croppy's interaction. CI configuration in Phase 12 must install `clang`.
15. **Resolved scope decision, 28 July 2026 — administrator delete is guarded,
   not free.** `affiliate_clicks`, `collection_products`, and
   `product_campaign_items` all reference a product `on delete restrict`, so
   deleting a product that has ever been clicked would destroy outbound
   attribution. `delete_product` therefore catches the constraint and answers
   with the reversible alternative rather than cascading. Unpublish is offered
   beside delete everywhere delete appears. The specification's bulk Delete is
   built, but on a catalogue with any click history it will refuse — which is
   the intended behaviour, not a limitation.
16. **Resolved scope decision, 28 July 2026 — a media reference can only be
   removed after a server-side recheck.** `resolve_media_health` is granted to
   `service_role` alone and takes its actor as an argument, so the only caller
   is the `media-health` Edge Function, which re-probes every selected
   reference first. A scan never deletes, an inconclusive probe is never
   selectable, and an approved product that loses its last image is unpublished
   rather than left as a broken public page. This is the specification's
   "critical safety requirement" expressed as a grant instead of a convention.
17. **Resolved, 31 July 2026 — the refresh moved into SQL and every price is
   converted again.** Every `fx_rates` row had expired on 27 July at 21:26 UTC,
   so `catalog_search_locale` — the Flutter app's display-currency-converting
   read — returned `null` for every price. The public web catalogue was never
   affected: `search_products_locale` and `product_detail_locale`, the only two
   RPCs `web/lib/catalog.ts` calls, return each product's own frozen
   `price_amount`/`price_currency` directly with no `fx_rates` join. The cause
   was structural, not a missed cron entry: `fx-refresh` is an Edge Function
   with `auth: "secret"`, so scheduling it needs the service key in Vault, and
   this project's Vault is empty. `public.process_fx_refresh()` removes the
   credential from the problem entirely — the GCC quotes are central-bank pegs
   and frankfurter.dev needs no API key — so it schedules like the other three
   processors (`lookta-fx-refresh`, hourly at `:20`). Rates live 26 hours, so a
   full day of failed runs cannot expire them.
18. **Recommended retirement, awaiting confirmation — the `fx-refresh` Edge
   Function is superseded.** `process_fx_refresh()` publishes the same 56 pairs
   from the same two sources, so the function is now unscheduled and uncalled;
   its only repo reference is `[functions.fx-refresh] verify_jwt = false` in
   `supabase/config.toml`. It was left in place rather than deleted because
   removing a deployed function is outward-facing and the working rules require
   a recorded scope decision first. The only cost of keeping it is one
   duplicated copy of the peg constants, which change about once a decade.
   Deleting it means removing `supabase/functions/fx-refresh/`, its
   `index_test.ts`, the `config.toml` stanza, and the deployed function.
19. **Resolved scope decision, 28 July 2026 — `market_badges` is blocked, not
   missing. Unblocked the same day by decision 25.** The parity audit lists it
   as a gap, but its entire payload is
   shipping fee and delivery days, which decision 10 shows this app key cannot
   obtain. Building it would ship an RPC that can only return nulls. It moved
   out of "Missing backend contracts" pending an entitlement that carries
   logistics. The Dropshipping application is that entitlement: it returns
   both. `market_badges` is back in scope as D3.
20. **Resolved scope decision, 28 July 2026 — revision restore and compare are
   retired unless a curator asks.** They were carried as remaining Phase 7 work
   on the assumption they were parity items. They are not: the Expo tree has no
   revision interface at all, and its `editor_revision` is only the
   optimistic-lock token. Flutter's read-only revision list is therefore
   *ahead* of the source product, not behind it. Nothing to port.
21. **Resolved scope decision, 28 July 2026 — AI image editing is the feature
   that unlocks image storage.** The 28 July no-storage decision deferred
   storage "until a feature genuinely produces new pixels" and named this as the
   reversal condition; C10 is that feature. Wiring it is a **migration**, not a
   client change: narrow `save_product_draft`'s `storage_path` refusal so a
   generated, provenance-tagged object is accepted while an arbitrary
   client-supplied path is still refused, and restore an owner-scoped read
   policy on `storage.objects` — scoped by **ownership**, not
   `can_edit_product`, so a submitted product still previews in the read-only
   editor, which was the reasoning the first time that policy existed. Confirm
   the media-health scan covers the generated prefix; orphaned objects from
   abandoned drafts are acceptable precisely because that scan exists.
22. **Resolved scope decision, 28 July 2026 — `ali-sync` and `ali-orders` ship
   behind manual triggers, not a schedule.** Both need the AliExpress app
   secret, so neither can take decision 17's route of moving into SQL, and
   scheduling an Edge Function still needs the service key in Vault. Rather than
   provision Vault or hand job liveness to an external scheduler, the two
   functions ship with A15's administrator dashboard buttons as their only
   caller, each appending to `job_runs`. Scheduling stays a separate, later
   decision; until it is taken, manual triggers are how these jobs run at all,
   which is why A15 is part of shipping them rather than a nicety. **Shipped
   this way 30 July 2026** — two buttons, not three: the third would have
   triggered a `recompute_scores` RPC that has never existed, so nothing was
   scaffolded for it. One consequence worth naming: because A1 bounds itself to
   8 provider calls per invocation to stay inside the Edge Function time limit,
   an order backlog drains over several presses rather than one, which is
   tolerable for a manual trigger and would not be for a schedule.
23. **Resolved product decision, 28 July 2026 — the following feed is an
   explicit labelled rail.** Expo merges followed curators' products invisibly
   into the Home pool, so following quietly personalises the whole page. Flutter
   diverges deliberately: a labelled "From creators you follow" section is
   testable, is deduplicated against the editorial sections in one place instead
   of three, and lets a shopper see why a product is there. The `following_feed`
   RPC is unaffected either way.
24. **Resolved scope decision, 31 July 2026 — curator attribution is optional,
   the product is not.** `product_detail_locale` inner-joined `public.profiles`,
   and `profiles_public_read` requires `is_public`, which defaults to false. Every
   product page therefore 404'd for anonymous readers on both surfaces. Migration
   `20260731110000` makes the join outer and returns `curator: null` when the
   profile is invisible; the contract and `ProductDetail.curator` are nullable and
   both product pages hide the curator card rather than the product.
   **Resolved by the product owner, 31 July 2026 — a curator is public by
   default.** Migration `20260731130000` inverts the `is_public` default and
   publishes the existing active curator and administrator profiles. Shoppers
   are untouched: `profiles_public_read` also requires a curator or
   administrator role, so the new default exposes nothing about them. The
   consequence is that publishing a product now publishes its author's display
   name, avatar, and bio unless an administrator hides them — and **there is no
   surface that does**. `is_public` appears in no Flutter screen, and
   `profiles_protect_authorization` refuses the change from anyone but an
   administrator, so the opt-out belongs on `/admin/users` and does not exist
   yet. That is the one open item this decision creates.
25. **Resolved, 28 July 2026 — a Dropshipping application is acquired. It closes
   the logistics and product-content gaps; it closes none of the money ones.**
   `references/api_assessment.md` recommended two independent permission tracks.
   The Dropshipping track is the one that landed, so the plan's provider
   blockers split cleanly in two, and it is worth stating which is which before
   any of it is built.

   **What it closes.** `aliexpress.ds.product.get` is one call carrying, for one
   product and one destination country: the SKU list with per-SKU image, stock,
   sale price, tax and `sku_id`; the seller's own property table
   (`ae_item_properties`); the seller description (`detail`, `mobile_detail`);
   main images and video; `avg_evaluation_rating`, documented as 1–5, and
   `evaluation_count`; three store service ratings; `store_country_code`, which
   *is* the dispatch country; and `logistics_info_dto.delivery_time`.
   `aliexpress.ds.freight.query` adds per-option shipping fee, free-shipping
   flag, tracking, and minimum/maximum/guaranteed delivery for a chosen SKU.
   Together they retire the null logistics fields decision 10 accepted, unblock
   `market_badges` (decision 19), and end C11's stated reason for not existing.

   **What it does not close.** Hot products, featured promotions, real-time
   coupons and — the important one — the **affiliate order feed** are
   AE-Affiliate permissions, not Dropshipping ones. A1, A3, A4's attribution
   columns, A9, C3 and C5 are exactly as blocked as they were, and the affiliate
   permission request in the assessment is still worth submitting. Public review
   bodies, per-star breakdowns and review photos remain undocumented in every
   family. Nothing here changes decision 6, 9, or 12.

   **Dropshipping never decides eligibility.** DS payloads carry no commission
   rate and no affiliate eligibility. `productdetail.get` stays the gate at
   ingest and `link.generate` stays the only outbound boundary; DS supplies
   content for products that already passed both. Repointing `ali-discover` at
   `ds.text.search` would silently discard the commission ranking that is the
   entire point of decision 12 — do not.

   **The token is the real engineering problem, not the parsing.** Every DS
   method takes an `access_token` from an OAuth grant, and the documented reply
   gives `expires_in` 86400 with `refresh_expires_in` 172800 while an app is in
   *test* status, so an unattended grant can die over a weekend. Decision 27
   settles how it is kept alive.

   **Two things stay off, deliberately.** The DS order, payment and tracking
   methods are a marketplace, which the first guardrail forbids; they are out of
   scope permanently, not deferred. And the seller description ships as
   **extracted plain text held as source evidence**, not as rendered HTML: the
   field is seller-authored, arrives as HTML or as JSON containing HTML modules,
   and rendering it publicly means a sanitizer, an image-host policy, an RTL
   pass, and a second implementation in `web/` — for content that competes with
   the curator's Arabic copy, which is the product. Text is what the editor and
   `ai-assist` actually need from it.

   **One eligibility question stays open, and it wants an email rather than a
   refactor.** AliExpress documents Dropshipping as a buyer/reseller business;
   Lookta's use is read-only product content behind affiliate links. Get that
   confirmed in writing before D4 puts seller content in front of a shopper,
   because every surface below it would have to be withdrawn if the answer is
   no.
26. **Resolved product decision, 28 July 2026 — the two applications divide by
   subject, and AliExpress is not an identity provider.** Two questions, settled
   together because the second is what tempts you into blurring the first.

   **The division.** AE-Affiliate owns **money and destinations**: commission
   rates, eligibility, `link.generate`, share links, affiliate orders, and every
   administrator or curator figure derived from them. AE-Dropshipper owns
   **what a thing is**: detail, prices, SKUs, variants, colours, images, video,
   stock, dispatch country, shipping and delivery. A field belongs to exactly
   one side, and where both could answer, Affiliate wins for anything that
   decides whether Lookta may promote a product and DS wins for anything a
   shopper reads. This is the rule decision 25 stated narrowly for eligibility,
   generalised: `ali-ingest` still gates on `productdetail.get`, `ali-discover`
   still ranks on affiliate commission, and no DS field ever reaches
   `affiliate_orders`, a commission figure, or an outbound URL.

   **"Sign in with AliExpress" is declined.** The `/oauth/authorize` flow is
   OAuth 2.0, but the reference documents no `scope` parameter, no `id_token`,
   and no userinfo endpoint: `account`, `user_nick` and `havana_id` fall out of
   `/auth/token/create` as a by-product of a **business API** credential. Four
   concrete reasons, in the order they bite:

   - It **does not remove the service token**. Guests have no grant, the `web/`
     catalogue exists precisely to serve signed-out readers (decision 13), and
     `ali-sync` runs with nobody present. Serving one shopper's product page
     with another shopper's grant misuses that authorization. One authorized
     account for server reads is still required, so the trade returns nothing.
   - The **consent screen is the wrong ask**. It lists the permissions the
     application receives and there is no scope parameter to narrow them; for a
     Dropshipping-category application that set includes `ds.order.create`.
     Asking a shopper to grant order-placing rights in order to browse is a
     liability on a product whose first guardrail is that it has no checkout.
   - It **buys nothing at the buy moment**. Outbound is `link.generate` → the
     browser → AliExpress, where the shopper's own session applies and the
     grant is irrelevant. Attribution rides `tracking_id`, not shopper identity.
   - It **has no verified email**, which password reset, `notify`, saved-search
     delivery and broadcasts all key off, and it would mean a hand-written
     identity bridge into Supabase Auth plus one expiring credential per
     shopper.

   The OAuth callback is still written exactly once — as D1's administrator-only
   connect, of which a login flow would have been a superset. If registration
   friction is the real goal, Supabase's own Google and Apple providers are
   configuration rather than custom code on the authorization boundary.
27. **Resolved, 28 July 2026 — the DS grant is kept alive by traffic, watched by
   SQL, and rescued by an administrator. A scheduled refresher is possible but
   conditional.** Decision 25 named the token as the real work and assumed a
   scheduled refresh would mean scheduling an Edge Function, which decisions 17
   and 22 both refused for want of the service key in Vault. **That assumption
   was wrong**, and checking it against the live database changed the answer:

   - `pgcrypto` 1.3 is installed and `extensions.hmac(base, secret, 'sha256')`
     returns exactly the uppercase hex the GOP protocol wants — verified against
     the hosted project, not assumed;
   - `supabase_vault` 0.3.1 is installed, so `provider_configs.vault_secret_id`
     finally has somewhere to point;
   - `pg_net` 0.20.4 and `pg_cron` 1.6.4 already carry four SQL processors.

   Postgres can therefore sign and send an AliExpress request unaided. A
   scheduled refresh needs **no service key and no Edge Function**, and decision
   22 stays closed. Three layers, of which only the first two are built now:

   **L1 — refresh on use, in the DS client. Always.** Check the stored expiry
   before every call, refresh inside the margin, write back. Once D2 lands,
   `ali-live` calls DS on product-detail views, so a catalogue with traffic
   keeps its own grant alive. This is primary rather than a convenience for a
   structural reason: **if the refresh token rotates on use, synchronous refresh
   is the only safe shape.** `process_fx_refresh` dispatches now and collects
   next run, which is right for a stale rate and wrong for a credential that
   consumes itself — a lost response after a spent token leaves no way back but
   a manual grant.

   **L2 — expiry alerting, as a SQL processor. Always.** `access_expires_at` and
   `refresh_expires_at` are plain `timestamptz` columns on the `aliexpress_ds`
   row, not secrets, so nothing reads Vault: a processor notifies every
   administrator when the refresh token is within a day of death, through the
   path `process_saved_search_deliveries` already uses. This is decision 17's
   lesson applied rather than re-learned — the damage there was not the expiry
   but that **nothing alerted on it**, which phase 9 still carries as open work.
   A dead provider grant is the same failure class.

   **L3 — a scheduled SQL refresher. Struck, 6 August 2026.** It was
   conditional on traffic being unable to cover the lifetime, which framed the
   problem as a frequency question. It is not one: the live row shows a
   refresh at connect + 30h returned a refresh-token expiry equal to the
   original connect + 48h wall, so **refreshing does not extend it** and no
   schedule can. L3 would have bought a second implementation of the signature
   algorithm, in a second language, for a protocol with live footguns, and
   changed nothing. Do not build it. The wall moves only when the application
   leaves `test` status.

   The administrator Connect/Reconnect action in D1 is the floor under all
   three.

   **The token endpoints do not sign like the business endpoints.** Per the
   signature-algorithm guide: a *business* interface passes `method` as a sorted
   parameter with no path prefix, which is what `signedAliExpressRequest` does
   today; a *system* interface — `/auth/token/create`, `/auth/token/refresh`,
   endpoint `https://api-sg.aliexpress.com/rest` — **prepends the API path** to
   the concatenated string and passes no `method` at all. The existing signer
   cannot be reused for either token call, and getting it wrong produces an
   opaque signature rejection rather than a useful error.
28. **Resolved, 28 July 2026 — "verified inside a rolled-back transaction" and
   "shipped" are different claims, and this log had been treating them as one.**
   Deploying decision 27's migration triggered `supabase db push`, which
   refused: 20 local migration files had never reached the remote database,
   starting at `20260726090000`, six days earlier. `curator_metrics`,
   `set_campaign_status`, the administrator workflow functions, the wave-1
   analytics reads, and the live fix for the 31 July product-404 defect were
   all still absent from the database the app was actually running against —
   every one of them had only ever been exercised inside a transaction that
   was then rolled back, per this project's own stated verification habit, and
   never actually pushed. That habit is sound for *checking* a migration; it
   was silently doing double duty as evidence that the migration had *shipped*,
   which it had not. Nothing in this log distinguished the two claims before
   today, so earlier "Verified" rows for phases whose evidence is a
   rolled-back-transaction check are worth re-confirming against `supabase
   migration list` before being relied on, not re-trusted by default.

   The 20 files were applied for real, one at a time in chronological order,
   each verified against the live database before being marked applied, rather
   than following `db pull`'s own suggested repair — which would have marked
   all 20, including the not-yet-applied one this session was trying to ship,
   as already done without ever running them, permanently hiding them from
   every future `db push`. `supabase db push --dry-run` now reports `upToDate:
   true`.

   **Going forward: after writing a migration file, run `supabase db push`
   before calling the phase that motivated it done.** The rolled-back-transaction
   check stays valuable for catching a defect before it reaches production; it
   has never been evidence that production has the fix.

29. **Superseded by decision 31, 30 July 2026 — kept for the reasoning, not the
   conclusion.** The adapter argument below is sound and still holds; the claim
   that it needed a host of its own was not, and the product owner said so.
   **Resolved, 29 July 2026 — the AI gateway is ours, and it splits the
   endpoint question in two.** Wave 3 had been blocked on "choose a gateway"
   since A12, and the reason nothing off the shelf fitted is that the Edge
   Functions send a **semantic** request — `{action, input, constraints}`, or
   `{action, source_language, target_language, content}` — not a vendor one. No
   LLM router accepts that shape, so the adapter had to be written, and whoever
   writes it owns the prompts. It now lives in `gateway/`, a Deno service on the
   project machine published at `lookta.almou.sa`, and the four secrets are set.

   **A12's rule survives intact, because there are two boundaries and it only
   ever governed the first.** *Supabase → gateway* stays deployment
   configuration with a host allowlist: an administrator still cannot redirect
   where an AI call leaves Supabase. *Gateway → model provider* is a new
   boundary on our own machine, and an administrator naming a provider there is
   a choice about our infrastructure, not about Supabase's egress. The cost
   moves rather than disappearing: that machine sits inside a home network, so
   the gateway refuses loopback, link-local and every RFC 1918 range, or
   `/admin/ai` would become a way to read a router or a NAS share.

   **No model credential travels.** Lookta's bearer is a shared secret that
   authenticates Lookta to the gateway; the upstream keys stay in the gateway's
   own environment. A key forwarded per request would be exposed on every hop
   for no gain.

   Dispatch is by body shape rather than by path, so the three
   `LOOKTA_*_PROVIDER_URL` secrets may name any paths at all — including the
   same one — without the service and the deployment having to agree first.
   Image editing answers `501` deliberately: C10 is the last wave and no image
   provider is chosen, so guessing a vendor's edit API would have been the only
   alternative.

   **Amended 29 July 2026 — the gateway had to say what shape it wanted back.**
   `completeText` sent `{action, input}` under generic constraints and asked
   only for "a single JSON object", so the reply's keys were whatever the model
   chose on the day and all five wave-3 surfaces would have been parsing a
   guess. `outputShapes` names the keys per action, in the one place the prompts
   already live, and `contracts/schemas/ai_assist_response.schema.json` records
   the same list for the Dart side. A test holds every action `ai-assist`
   accepts against that map, because an accepted name the map has never heard of
   reaches a model with no shape instruction at all. The envelope is validated
   strictly and the `result` inside it is not: a model-authored object arriving
   with one key missing is a weaker suggestion, not an invalid reply.
30. **Resolved product decision, 29 July 2026 — the catalogue speaks Arabic and
   English, and translation is an assist rather than a language feature.** An
   earlier reading of this work had an administrator adding interface languages
   and a catalogue translated into any of eight. Both are dropped.

   **Interface languages stay Arabic and English, and are not administrable.**
   They are `.arb` files compiled by `flutter gen-l10n` into Dart, so adding one
   is a new file, a rebuild, and a store release — no runtime click can do it.
   The `generate_ui_strings` action stays unused. Product *content* is also
   fixed at Arabic and English, well inside `save_product_draft`'s cap of eight.

   **What is actually wanted is smaller and more useful: a translation between
   the two, in both directions.** `create_product_draft` is passed
   `titleAr: preview.sourceTitle`, so **the provider's English title is stored
   in the Arabic column on every import** — the code says as much, calling it
   "a placeholder the curator rewrites in Arabic". Translating it by hand is the
   step this closes, in the editor for one product and in a batch for the
   catalogue.

   **Neither half needs a migration.** Arabic is the product's own columns and
   English is a `product_translations` row, and one `save_product_draft` patch
   already carries both, so the editor writes form state and saves as it always
   did. The batch follows the console's existing bulk shape — a client-side loop
   reporting each product's own outcome — rather than implementing
   `backfill_catalog`, which is **an accepted action name in
   `translation/index.ts` with no machinery behind it**: the function relays to
   the gateway and returns the reply, and nothing iterates the catalogue or
   writes a translation row. Fifth instance of that shape in this project.

   **One consequence worth stating before the batch is built: "missing Arabic"
   cannot be detected by emptiness.** `title_ar` is `not null` and always holds
   the provider title, so a product needing Arabic looks exactly like one that
   has it. Missing *English* is a plain absent row; the Arabic direction needs a
   script heuristic — no Arabic letters in `title_ar` means it was never
   translated — which is a known ceiling, not a rule.
31. **Resolved by the product owner, 30 July 2026 — the AI adapter runs inside
   the Edge Functions. There is no separate service.** Decision 29 was right
   that an adapter had to be written and wrong that it needed a machine. The
   owner's objection was direct: they will not run a dedicated host to reach a
   translation API, and the project has done this before without one.

   **What settles it is a fact from this project's own history.**
   `AZURE_TRANSLATOR_ENDPOINT`/`_KEY`/`_REGION` were provisioned as Supabase
   secrets on 26 July *for a direct call from the Edge Function*. The gateway
   then required the same three values to be set again on a machine that also
   needed DNS, a reverse proxy, a TLS certificate and a shared bearer token. The
   credentials were already in the right place; the gateway moved the
   requirement somewhere harder, and that is the whole reason wave 3's surfaces
   had never once completed a call.

   **What survives the fold and what dies.** `completeText` and the Azure
   walker are the adapter and they move, to `_shared/ai_text.ts` and
   `_shared/azure_translate.ts`. The bearer token, `secretsMatch`, `Deno.serve`,
   the three `LOOKTA_*_PROVIDER_URL` secrets, `LOOKTA_PROVIDER_ALLOWED_HOSTS`
   and `approvedProviderUrl` all die. So does the RFC 1918 network guard — it
   existed because the machine sat inside a home network, and deleting the
   machine deletes its reason. Dispatch by body shape survives as `routeOf`,
   because the three callers still send the semantic bodies they always sent.

   **A12's rule is kept, by a different mechanism.** An administrator still
   cannot name an address: `provider_configs.provider_name` selects a *preset*
   or a `<PROVIDER>_BASE_URL` deployment secret, and a name outside
   `^[a-z][a-z0-9_]{0,30}$` is refused. A preset table is a stricter allowlist
   than a host list, because there is no URL to allow in the first place.

   **The one thing this found:** `fallback_provider_name` and
   `fallback_model_name` have been written by `/admin/ai` since 23 July and read
   by **nothing** — the old gateway forwarded both and then ignored them.
   Rather than delete two inputs an administrator was already promised, the
   fallback is now real: a `502` from the primary retries once on the configured
   second, using `<PROVIDER>_API_KEY` when the fallback is a different vendor,
   because one key per *kind* cannot authenticate at two vendors. A
   misconfiguration is deliberately not retried — that would hide the thing the
   administrator has to fix. Sixth instance of the finished-looking-name shape.
32. **Investigated and closed, 30 July 2026 — on-device AI is not used, and the
   architecture stays as it is.** Raised by the product owner with three
   candidate packages, then withdrawn by them in favour of a hosted API with a
   free tier. Kept because the investigation is the reason not to revisit it,
   and because one of my earlier statements was wrong.

   **The correction:** ML Kit as a whole *is* Android **and** iOS, including
   on-device Translation, which supports 92 languages with Arabic among them.
   Saying "ML Kit is Android-only" was too broad.

   **What is nonetheless disqualifying:** the **GenAI** subset — Rewriting,
   Summarization, Proofreading, Image Description, Prompt — is Android-only,
   runs on Gemini Nano through AICore, requires API 26+, is unavailable on an
   unlocked bootloader, caps input at 256 tokens, and supports **English,
   Japanese, French, German, Italian, Spanish and Korean**. Arabic is not on
   that list. For an Arabic-first catalogue that ends it for C1, A13 and A14
   regardless of platform.

   **The packages, checked on pub.dev.** `flutter_gemma` 1.4.1 is the serious
   one: verified publisher, 413 likes, actively released, Android/iOS/web/
   desktop, arbitrary prompts, and real models — but 2.4–4.3 GB for Gemma 4 and
   8 GB RAM for the multimodal variants. `flutter_local_ai` 0.0.16 wraps each
   OS's own model (Apple Foundation Models on iOS 26+, ML Kit GenAI on Android),
   so on Android it inherits exactly the language limit above. `onnx_translation`
   0.1.2 is 5 likes, 20 weekly downloads, an unverified uploader and eleven
   months stale; not a production dependency.

   **The architectural reason, which applies to all three.** They are
   client-side. T2 batch-translates the whole catalogue, `web/` is server-
   rendered, and any future non-Flutter caller needs the same capability — so
   on-device does not *replace* the Edge Function, it **adds a second
   implementation** with its own prompts and output shapes. That is the cost
   decision 13 already accepted once for `web/` and found expensive.

   **The shopper-side idea is retired too, and by a product rule rather than a
   cost one.** It was briefly filed as S4. The product owner settled it: product
   copy is **proofread in both languages and stored**, and the display language
   follows the reader's own setting. An Arabic-first editorial catalogue does not
   show machine output to a shopper, whatever it costs to produce. S4 is removed
   rather than deferred.
33. **Resolved by the product owner, 30 July 2026 — three credentials, one per
   job, and the implementation does not change to accommodate them.** Text goes
   to **Google Flash Lite**, chosen for its free tier; translation stays on
   **Azure Translator**; image editing gets its own key. All three are set on
   `/admin/ai`, which already holds one row per provider kind with
   `credential_kind = 'api_key'`.

   **Two small things were needed to make that configuration reachable, and
   nothing else was touched.** Google was not in the preset table, so naming it
   on `/admin/ai` would have failed the provider lookup; it is now
   `https://generativelanguage.googleapis.com/v1beta/openai`, which serves
   `/chat/completions` and takes `Authorization: Bearer`, so the existing client
   reaches it with no vendor branch. And Gemini's compatibility layer documents
   that **unsupported parameters are silently ignored** — `response_format:
   json_object` among them — so on this provider the only thing asking for JSON
   is the system prompt, and a model merely *asked* for JSON commonly returns a
   ```json fence. `JSON.parse` failed on that and fell through to
   `{ text: … }`, which meant every action would have degraded to one raw blob
   with every field reading as absent. The fence is stripped before parsing.

34. **Discovered while building A1, 30 July 2026 — per-click order attribution
   is not possible today, and `affiliate_orders.attributed_click_id` stays
   null.** `affiliate-link` signs every click with one static
   `ALIEXPRESS_TRACKING_ID` from the environment, not a per-click value, so an
   order coming back from `order.listbyindex` carries the same `tracking_id` as
   every other order and there is nothing in the response to join on. A1 leaves
   the column null rather than guessing: a fuzzy match on product and timestamp
   would produce a number that *looks* like attribution and silently
   misattributes revenue between curators, which is worse than an honest gap.

   **This is a ceiling on A3, A4, C3 and C5, not on A1.** Those screens can
   report earnings and funnels in aggregate, and per-product, from
   `affiliate_orders.product_id` — what they cannot do is say which click, or
   therefore which curator's placement, produced a given order. Lifting it needs
   a provider-side change: either a per-click tracking id, or `custom_parameters`
   carried through the link and echoed back on the order. Whichever is chosen
   is a change to `affiliate-link`, not to `ali-orders`.

   **The image row stores a key but the route still refuses.** `callProviderGateway`
   answers `501` for an image payload before it reads any credential, because
   C10 is wave 8 and no editing contract is written. Storing the key now is
   harmless and correct; it does nothing until C10. Worth noting that the same
   compatibility layer serves `/v1/images/generations`, so C10 no longer needs a
   second vendor — but image *editing* from a source URL is not that endpoint,
   so the wave-8 work is unchanged.

35. **Resolved by the product owner, 7 August 2026 — the product page carries
   both ratings, clearly separated.** D6 was the last open row in the parity
   backlog and the only one waiting on a person. The question was whether an
   AliExpress average of, say, 4.7 could sit on the same page as a Curator
   rating of 3.5 without the two reading as one contradictory measurement.
   This plan recommended avoiding it — publish the review **count** beside
   positive feedback and hold the average. **The owner chose to publish both**,
   visually and semantically distinct.

   That reverses the recommendation, so the separation became the deliverable
   rather than something the design sidestepped. It is enforced four ways,
   because each one alone fails a real reader: a fourth hue and icon (plum,
   measured at 5.81:1 light and 6.58:1 dark, the same value in the app token
   and the web CSS variable); a label on each signal naming whose rating it is,
   since a screen reader hears no colour; the pairing of the average with its
   sample size in one signal, since a `Wrap` would otherwise separate them on a
   wide screen; and a plain `double` for `marketplaceRating` against
   `CuratorRating` for Lookta's own, since a shared type is how the two would
   eventually be merged by someone who never read this entry.

   **One question this decision does not settle.** The web page's structured
   data still omits `aggregateRating`. Its old reason no longer applies — the
   Curator rating is not an average of shopper reviews, but
   `avg_evaluation_rating` is — and the new reason is different: emitting it
   would put AliExpress's stars on Lookta's own search result, against a review
   corpus Lookta neither hosts nor links to. That is a second product decision,
   recorded in the page's own comment, and nobody has made it.

36. **Resolved by the product owner, 11 August 2026 — Home is composed
   visually, on the real screen, by an administrator who may be holding a
   phone.** `/admin/homepage` is a list of rows behind a dialog, and
   `homepage_sections` is the table underneath it: a flat, ordered list in
   which every row is a full-width rail of N products. Its columns admit
   nothing else — `section_type`, `sort_order`, `product_limit`. There is
   nowhere to record how wide a block is, how tall it is, that it points at one
   specific product rather than a query, or that it belongs to a draft nobody
   has published. So this is not a screen that can be bolted onto the existing
   table; the block model, the revision model, and the read path change
   together, and that is the honest cost of the feature.

   Four choices were put to the owner and all four were made:

   - **Edit surface: an overlay on the real Home, plus a properties sheet.**
     Not a builder at a separate route. The blocks in edit mode are the *same
     widget classes* a shopper sees, wrapped in chrome — which is the entire
     argument for editing on Home rather than in a preview that can drift.
   - **Layout: twelve-column spans, collapsed by one rule.** Twelve divides by
     2, 3, 4 and 6, so halves, thirds and quarters are all expressible in one
     grid. Authored once at desktop; 8 columns at tablet
     (`ceil(span × 8 ÷ 12)`), 4 at phone (span ≥ 7 → full, else half), rails
     always full width. Narrow screens are *derived*, never drawn.
   - **Publishing: draft → publish, with restorable revisions.** A layout is
     rows with real foreign keys rather than a JSONB document, because blocks
     point at categories, collections, products and curators that get renamed
     and deleted. As rows, the database refuses to delete a referenced category
     — and the dialog shipped the same day already names homepage sections as a
     reason a category cannot go. As a blob, Home silently renders a hole.
   - **Scope: one layout per market, and curator pages later.**
     `country_code` on the layout, resolving country → default → trending, so a
     market nobody has authored is never empty. `owner_id` is nullable and
     present **from the first migration** although no curator sees any of it
     this year: retrofitting an owner into tables that assumed a single global
     Home means rebuilding every index and every RPC that reads them. Both
     nullable columns are coalesced inside the unique index, because Postgres
     treats two nulls as distinct and "the default Home" could otherwise
     quietly acquire a second draft with neither being wrong.

   **The vocabulary is two axes, not one enum.** Eight sources — category,
   collection, campaign, product, curator, tag, query, static — crossed with
   eight presentations — tile, rail, grid, banner, spotlight, carousel, list,
   marquee — governed by a small compatibility table. Enumerating the cross
   product as forty section types is the version of this that becomes
   unmaintainable. `product` and `campaign` are new capability: Home cannot
   feature one specific product today, which is the most basic thing an
   editorial front page does.

   **Styling was left to this plan, with "flexibility and creativity freedom"
   as the brief.** The answer is a wide vocabulary bought with one rule: every
   style value is an enum that resolves through `LooktaTokens` — never a raw
   hex, never a raw pixel. Accent picks among the six signal roles, each of
   which already clears 4.5:1 on both grounds; overlay direction is logical, so
   it mirrors in Arabic; text scale maps to the type scale rather than to point
   sizes. The constraint is on what can be *typed*, not on what can be
   *expressed*, which is what makes it safe to expose the whole set: an
   off-theme, low-contrast or RTL-broken Home is not reachable through the
   editor.

   **The phone editor is a requirement, not a later adaptation.** A resize grip
   is a mouse gesture — eight points across, needing pixel accuracy, entirely
   covered by a thumb. Touch therefore has no grip: tapping a block opens a
   sheet with size chips (Full/Half/Third/Quarter, heights S–XL), long-press
   lifts with edge auto-scroll, properties are a draggable bottom sheet, and
   Publish sits in an overflow rather than one stray tap from the handle just
   dragged. What makes phone editing *safe* is that it still edits the authored
   twelve-column layout — the phone is a viewport, not a second layout — so the
   Phone/Tablet/Desktop chips appear in edit mode on **every** platform.
   Without them, an administrator arranging Home on a phone authors something
   that reads correctly under their thumb and wrongly on every laptop, and
   nothing on screen would say so. One structural fact makes all of this
   tractable: blocks *flow* rather than being absolutely positioned, so
   reordering is a one-dimensional list operation even though the result reads
   as two-dimensional.

   **The web catalogue follows the same published layout.** Free on the server
   — `home_sections_locale` is already the single function both
   `supabase_discovery_repository.dart` and `web/lib/catalog.ts` call — and not
   free on the client, since the presentations get written a second time in
   React. The collapse rule is the part that must not drift, so it ships as a
   pure function with shared test vectors in both languages rather than as two
   independent readings of an English sentence. Taken last on purpose: the
   layout model should be settled by something real before it is implemented
   twice.

   **Phases, in dependency order.** (1) Schema, revisions, the three RPCs, the
   migration from `homepage_sections`, and the read path — Home renders
   identically and is served from the new tables. (2) The grid renderer with
   spans and the collapse rule, and four presentations: tile, rail, grid,
   banner. (3) Edit mode: arranging, on pointer and touch. (4) The properties
   sheet and the style vocabulary. (5) The remaining four presentations,
   revision history, and retiring `/admin/homepage`. (6) Web parity. Phase 3 is
   the largest single piece of UI work in this project so far, and supporting
   both input models properly is most of that phase rather than a detail inside
   it. Phases 2 and 5 deliberately split the presentations four and four:
   shipping all eight before the grid and the editor are proven is how this
   becomes a month.

   The full proposal, including the live collapse-rule demonstration and the
   editor anatomy, is at
   `https://claude.ai/code/artifact/0d5cf47e-a6ce-4786-a547-2464338b3fa3`.

37. **Evaluated and declined, 12 August 2026 — `nitro_http` is fast at
   something Lookta does not spend its time on.** A libcurl engine over Nitro
   FFI, owning its own transport instead of sitting on `dart:io` sockets:
   HTTP/3, TLS pinning, mTLS, RFC 9111 disk caching, and a claimed 1.75×
   requests per second on Android. Real engineering, and the wrong axis for
   this application.

   **What Lookta's client actually waits on.** Almost every request is a
   Supabase PostgREST read or an RPC, and the time in one is server work —
   `home_sections_locale` composing a page, `admin_stats` aggregating, a
   Postgres plan — not socket setup. The requests that genuinely take seconds
   are the Edge Functions that call AliExpress and the AI providers, where the
   client is waiting on a third party over a link it does not own. A faster
   local transport moves none of it. The measured wins in that benchmark are
   per-request overhead at high concurrency, which is a server's problem
   shape, not a shopping app's.

   **What it would cost.** `supabase_flutter` speaks through `package:http`
   via its own internal clients; there is no seam to hand a different
   transport to without either forking it or wrapping every call site, so the
   drop-in `NitroHttpCompatClient` is drop-in for code we do not control. It
   has no web support, and `web/` is a first-class catalogue here. It adds
   1.5–3 MB per ABI to an app whose only heavy payload is images. And it is
   `0.0.3`, published days ago by an unverified uploader: a transport is the
   one dependency where an unfixed bug is total, and this one owns TLS.

   **Where the client's real cost is**, if performance is the question:
   images. `cached_network_image` over provider CDNs, gallery decode, and the
   product grid — none of which a transport touches. Revisit only if Lookta
   ever needs HTTP/3 or certificate pinning as a *requirement*, which is the
   thing this package offers that nothing else in the ecosystem does.

### Missing backend contracts

The following specification contracts have no implementation yet:

- Edge Functions: **none.** `ali-sync` and `ali-orders` closed this list on
  30 July 2026, and both were **deployed 5 August 2026** — `ACTIVE`, and
  answering `401` unauthenticated rather than `404`. Neither has yet been run
  against the provider.
  `ali-live`, `ali-promotion`, `ali-discover`, and `media-health` are
  implemented and deployed.
  `affiliate-event` is **retired scope**: `log_product_event_context` is
  already an anon-granted, idempotency-keyed RPC that does exactly this job,
  and `affiliate-link` separately writes the authoritative `affiliate_clicks`
  row. A third write path would create a second source of truth for one tap.
- Public/read RPCs: `following_feed`. **`market_badges` is unblocked again by
  decision 25** and returns here as D3. `related_products_locale` and
  `trending_products_locale` are implemented; the second has no *direct* Dart
  caller only because `home_sections_locale` embeds it, which is how the Browse
  trending rail is already fed.
- Curator/admin RPCs, by exact name: `admin_analytics_products`,
  `admin_analytics_countries`, `admin_product_history`,
  `admin_product_confidence`, `admin_stats`, `shop_analytics`,
  `affiliate_earnings`, `affiliate_funnel`, `opportunity_leaderboard`,
  `promotion_expiry_calendar`, `curator_metrics`, `curator_product_stats`,
  `curator_performance` and `campaign_performance`. **All of them are now
  implemented**, `recompute_scores` last, on 5 August 2026;
  `admin_catalog_overview` covers only the counts the console acts on.
  `set_product_publication`, `override_curator_rating`, and `delete_product`
  are implemented.
- **Every table these RPCs read already exists**: `ali_product_snapshots`,
  `ali_product_observations`, `ali_market_snapshots`,
  `ali_product_availability_state`, `affiliate_clicks`, `affiliate_orders`,
  `affiliate_order_status_history`, `affiliate_order_sync_state`,
  `affiliate_data_alerts`, `analytics_report_subscriptions`, `product_events`,
  `page_events`, `job_runs`, and `audit_events`. They are empty because nothing
  writes to them yet, not because they are absent. No new table is required for
  anything in the backlog below.
- **`ai-assist` and `translation` now have a Dart caller** — `AiRepository`,
  four JSON contracts, and five surfaces over it (C1, T1, A13, A14, T2). They
  had been deployed with none at all since they shipped, and until decision 29
  they had no endpoint to call either. `image-edit` still has no caller: C10 is
  wave 8 and the gateway answers `501` for it on purpose. Every remaining AI
  gap is client work plus a contract schema, not new server code. Two actions below are **names without machinery**: `backfill_catalog`
  and `generate_ui_strings` are accepted and administrator-gated, but the
  function only relays to the gateway and returns the reply — nothing iterates
  the catalogue and nothing writes a translation row. `generate_ui_strings` is
  retired scope under decision 30. Supported actions: `ai-assist` — `draft_product`,
  `improve_field`, `generate_pros_cons`, `generate_use_cases`,
  `suggest_template`, `compare_products` (retired scope, decision 6),
  `assist_review`, `explain_opportunity`; `translation` — `translate_fields`,
  `translate_product`, `translate_template`, `generate_ui_strings` (admin),
  `backfill_catalog` (admin); `image-edit` — takes `product_id`, `source_url`,
  `instruction` and returns a `storage_path`, which decision 21 covers.
- Scheduled RPCs: score recomputation, analytics reports, and
  campaign/broadcast dispatch. `process_saved_search_deliveries`,
  `process_product_watchlists`, and `process_fx_refresh` are implemented and
  deployed.
- Scheduled jobs other than campaign transitions, saved searches, watchlists,
  FX refresh, provider-grant alerts, reports, scoring (since 6 August 2026)
  and cleanup (since 10 August 2026): catalog sync, affiliate orders,
  device-notification dispatch, and broadcasts. All four need the app secret
  or a provider credential, so none of them can take decision 17's route into
  SQL while Vault is empty. Cleanup did take that route — it reads and writes
  nothing outside Postgres — which is why it was the only one left that could
  be built without provisioning anything.

## Parity gap backlog

`benchmarking_areas_of_improvements.md` is the behaviour specification for every
item below: what each gap does, where its data comes from, its exact layout, and
its empty-state copy. It deliberately prescribes no file layout. This section is
the other half — where each one lands in *this* tree, what it must wait for, and
in what order — so the two documents never say the same thing twice.

Three rules apply to nearly every row and are stated once here rather than
thirty times:

- **Amounts arrive as text on purpose.** Several of these RPCs return money as
  strings to preserve decimal precision. Do not round-trip them through
  `double`; format from the string.
- **Currency is per row, never global.** Orders settle in the buyer's currency.
  Group GMV and commission by currency; never sum across them into one figure.
- **Empty is a first-class state.** Most of these screens ship before the jobs
  that fill their tables, so each empty state must name *why* it is empty
  ("Commissions appear here after the next order pull") rather than render a
  generic no-data illustration or a zero that reads as a measurement.

Two conventions carry over from the existing phases: every new Edge Function
call follows `lib/features/operations/data/ali_discover_repository.dart`, and
every new RPC gets a `contracts/schemas/*.schema.json` plus a strict transport
model, per the phase 0 rule.

### Tier 1 — shopper

| ID | Gap | Lands in | Needs first | Shape |
|---|---|---|---|---|
| S1 | Trending rail on Browse | — | — | **Already built.** `browse_page.dart` renders it with the honest label, empty state, and `browse_trending` placement, fed by `trending_products_locale` through `home_sections_locale`. The only open question is the window: Flutter ranks on `private.outbound_interest_7d`, Expo over 30 days. A parameter, not work. |
| S2 | ~~"From creators you follow"~~ | **Done 31 July 2026.** `following_feed_locale`; a rail on `home_page.dart` through the existing card pipeline | — | `security invoker` like every other locale read, so row-level security decides whose feed it is. Renders nothing for a guest or a shopper who follows nobody |
| S3 | ~~Owner/administrator actions on product detail~~ | **Done 31 July 2026.** `ProductRoleActions` above the highlights | — | role comes from the server-resolved profile, as required. An administrator gets the console link, unpublish, and delete; delete surfaces the server's own refusal rather than pre-empting it, because only the server knows whether an outbound tap was recorded |

S2 is an **explicit labelled rail**, not Expo's invisible merge into the Home
pool (decision 23). S3's Remove must reuse the admin products list's existing
refusal handling: `delete_product` is guarded by decision 15 and answers with
Unpublish once a product carries click history.

### Tier 2 — administrator

Roughly two thirds of the remaining gap. A1 and A2 have no screen of their own
but unblock most of the rest — both shipped 30 July 2026, so every row below
that reads "needs A1" or "needs A2" is now waiting on nothing but itself.

| ID | Gap | Lands in | Needs first | Shape |
|---|---|---|---|---|
| A1 | ~~`ali-orders` ingestion~~ | **Done 30 July 2026.** `supabase/functions/ali-orders`; writes `affiliate_orders`, `affiliate_order_status_history`, `affiliate_order_sync_state` | decision 22 (triggering) | four cursored status streams each with their own `stream_key` row, PST timestamps, linear backoff. `external_order_id` keys on `sub_order_id` (the line-item identifier the spec names), falling back to `order_id`. `attributed_click_id` stays **permanently null** — `affiliate-link` sends one static `tracking_id`, so no per-click match exists to make. Bounded to 8 provider calls per invocation, so a large backlog drains over several triggers |
| A2 | ~~`ali-sync` drift detection~~ | **Done 30 July 2026.** `supabase/functions/ali-sync`; sets `products.snapshot_has_drift`/`ali_change_diff`, appends `ali_product_observations`, raises `affiliate_data_alerts` + one notification per administrator | decision 22 | never overwrites the frozen snapshot — that is the whole design. Price materiality is ≥5%; availability alerts fire only on the *transition* into unavailable, not every run it stays that way. **Commission-drop detection is a gap**: nothing holds a frozen commission baseline to diff against |
| A3 | ~~Earnings and funnel~~ | **Done 4 August 2026.** Migration `20260806090000`; `/admin/earnings` under "Money and moderation" | A1 | two RPCs, one screen, six stat cards, three ranked lists, and the existing `runAliOrdersSync` behind "Pull latest orders". **Attribution is refused rather than reported as zero**: `attributed_click_id` is permanently null, so `affiliate_funnel` publishes `attribution_available: false` and the screen suppresses the attributed figures behind "Not measured: every affiliate link shares one tracking id" — a zero there would be a measurement claim the data cannot support. Money never leaves SQL as a float: every amount is `text`, and every total is an array of `{ currency_code, amount }`, so nothing can sum SAR into USD. Ranked lists order by **order count, never commission**, for the same reason. The one deviation from the behaviour doc: it opens on 30 days rather than 365, because `analyticsWindowProvider` is one shared controller and re-defaulting it would silently re-scope Engagement and Curator metrics too — the RPCs still default to 365 server-side |
| A4 | ~~Advanced product analytics~~ | **Done 5 August 2026; the fourth view 6 August 2026.** All five RPCs; `/admin/analytics` (four views: table, countries, opportunity leaderboard, funnel) + `/admin/analytics/:id` | A2 for growth/history, A1 for attribution | it was the largest item, and almost all of it is unmeasurable today: growth is null on every row until `ali-sync` runs twice, and the country view has no order to group. Every one of those nulls carries a reason code the screen renders as a sentence, so the emptiness is attributable rather than mysterious |
| A5 | ~~Snapshot drift queue~~ | **Done 4 August 2026.** `/admin/snapshots`, count badge on the dashboard | A2 | **No SQL at all, and this time that was checked rather than assumed**: `products_admin_all` and the blanket table grant already covered every read and both writes. The behaviour doc's schema is wrong here and the schema won — there is no `ali_changed` column and no `ali_sale_price`/`ali_feedback_pct`/`ali_orders_30d`; the flag is `snapshot_has_drift` and the diff is keyed by the frozen columns on `products` itself, so Accept writes back to `products`. The patch is built from a **closed `DriftField` enum**, so a diff key this build does not know is dropped rather than becoming an arbitrary column write, and `editor_revision` is absent by construction with two tests holding it there |
| A6 | ~~Affiliate data alerts~~ | **Done 4 August 2026.** `/admin/affiliate-alerts` | A2 | no RPC, no policy: `affiliate_data_alerts_admin_all` already existed. The screen renders all four constraint-legal types, but **`ali-sync` only ever writes two of them** — its `MaterialAlert` type is literally `"price" \| "availability"`, so `commission` and `promotion_expiry` stay empty until the commission-baseline gap A2 recorded is closed. An unrecognised type renders plainly rather than hiding, so a widened constraint cannot silently drop rows |
| A7 | ~~Engagement statistics~~ | **Done 31 July 2026.** `admin_stats` + `/admin/engagement` under Intelligence | — | it did have real data the day it shipped: the first live call returned 8 views and 1 outbound tap |
| A8 | ~~Shop analytics~~ | **Done 5 August 2026.** `shop_analytics` RPC; `/admin/shop-analytics` | partial — demand works without A1, commission does not | the demand half is real (12 shops, prices $4.45–$35.83, 677 orders on the leader) and the commission half **cannot be**: none of decision 12's three rates is stored anywhere in this database, so all three render as named absences with the reason `not_stored`. The contract types them `null` outright |
| A9 | ~~Promotion calendar~~ | **Done 5 August 2026.** `promotion_expiry_calendar` RPC; one screen at both `/admin/promotion-calendar` and `/curator/promotion-calendar` | the RPC | **RLS could not scope it**: `security definer` bypasses row-level security, so the administrator/curator split went inside the function and `scope` names which branch answered. Both source tables are empty, and the empty state says decision 9 is why a Gulf operator will only ever see campaigns |
| A10 | ~~Scheduled reports~~ | **Done 5 August 2026.** Three RPCs + `process_analytics_reports` on cron minute 50; `/admin/reports` | form builds today; content needs A1 | the specified upsert was **unwritable** as the table stood — no unique constraint on `user_id` to conflict on — so the migration adds one. `next_send_at` is the server's, because an hour in an IANA zone is not a fixed UTC offset. The digest reports catalogue counts and states that earnings are absent, rather than mailing zeroes on a schedule |
| A11 | ~~Curator performance columns~~ | **Done 31 July 2026.** `curator_metrics` RPC; `curator_metrics_page.dart` now reads it instead of deriving counts | — | the client keeps its own approval-ratio fallback, but the server's rate wins when present: the client can only see the products it loaded |
| A12 | ~~AI service settings~~ | **Built 29 July 2026, migration `20260802090000` live.** `write_provider_key` RPC, `provider_grant_status` extended, `callProviderGateway` reads the configured key, and a new `/admin/ai` | — | the client may replace a key and see *whether* one is configured; it never receives one back. **No new endpoint and no new table**: `private.provider_configs` already held one row per provider with `model_name`/`fallback_*` columns written for exactly this and null since 23 July, and the key goes to Vault. `ali-ds-grant` is an Edge Function only because it has to exchange a code with AliExpress; writing a key needs no network call, so this is a plain administrator-checked RPC like `provider_grant_status` beside it. One `credential_kind` column splits the two surfaces: a grant is reconnected with a pasted code on `/admin/settings`, a key is replaced on `/admin/ai`, and `write_provider_key` refuses a grant row outright. **The URL stayed in the environment** — an administrator-settable endpoint is a request-forgery surface no allowlist earns back |
| A13 | ~~AI-assisted review~~ | **Done 29 July 2026.** An opt-in panel on `product_review_page.dart` calling `assist_review` | — | **advisory only**, and a test holds that: a `block: true` verdict annotates loudly and leaves every decision control enabled, because `review_product` is the sole owner of a pending transition and a panel that gated Approve would be a second authority over it. Opt-in rather than on load: one model call per opened review, unasked, is not what that page is for |
| A14 | ~~AI-drafted template~~ | **Done 29 July 2026.** A staging panel on `template_fields_page.dart` calling `suggest_template` | — | proposals stage locally and Add commits through `saveTemplateField`, the same write the hand-authored form uses. Two client-side refusals keep a proposal from becoming a guaranteed failure: a `field_type` outside `public.template_field_type` is dropped rather than coerced, and a select with no permitted values cannot be added at all — the check constraint would refuse it, and guessing the options is invention |
| A15 | ~~Manual job triggers~~ | **Done 30 July 2026, completed 5 August 2026.** A "Jobs" section on `admin_dashboard.dart`, now three buttons | A1/A2 | two shipped first; the third waited on `recompute_scores`, which did not exist and is now migration `20260808100000`. It is an **RPC, not an Edge Function** — decision 22 sent the other two to Deno because both need the AliExpress app secret, and this one reads nothing outside Postgres — but it answers with the same completion payload, so `JobRunResult` needed no change and one reader serves all three. Each button is independently stateful, so running one never disables the other; every job appends to `job_runs` itself, so the client only reports what came back |
| A16 | Password reset | — | — | **Already parity.** `generateRecoveryLink` → `admin-users` `recovery_link` returns the link, and the email is on the row that triggered it. Nothing to build |
| T2 | ~~Batch catalogue translation~~ | **Done 29 July 2026.** `/admin/translations` under Intelligence; one read, then `translation` + `save_product_draft` per product | — | **No new server code and no `backfill_catalog`.** A client-side loop bounded by the console's existing `bulkLimit`, reporting each product's own `BulkOutcome` — a `40001` stale revision or a refused translation fails that product alone and the run continues. One read of `products` joined to `product_translations(language_code)` answers both buckets. The script heuristic is narrower than the Arabic block: it excludes `U+0660–U+066D` and `U+06F0–U+06F9`, because **Arabic-Indic digits live inside `U+0600–U+06FF`** and a title of `١٢٣` would otherwise read as Arabic copy. English writes a `translations` patch and never touches the Arabic columns; Arabic writes the columns and never emits a `translations` key, so an `ar` row is impossible by construction rather than by check |

Admin surfaces belong in `lib/features/admin/{domain,data,presentation}`, one
page per screen beside the existing fourteen, reusing `AdminCard`, `StatusPill`,
`runAdminAction`, and `admin_repository.dart`'s `_invokeFunction`/`_guard`.
Most admin reads need no RPC at all: every admin table carries an `*_admin_all`
policy and `authenticated` already holds table grants, so only aggregation
justifies a migration.

### Tier 3 — curator

| ID | Gap | Lands in | Needs first | Shape |
|---|---|---|---|---|
| C1 | ~~AI draft and per-field improve~~ | **Done 29 July 2026.** An `_AiAssist` panel on `product_editor_page.dart`; `draft_product` and a per-field `improve_field` | — | AI never writes to the database: output lands in form state and reaches Postgres only through the `save_product_draft` the curator was going to make anyway, so undo is typing over it. `resolveSuggestedTags` intersects the model's tag *strings* against the governed vocabulary on both name and slug, case-insensitively, and states how many were dropped — an unknown id would raise `22023`. Arabic goes to the product's own columns and `ar` is never written as a translation row |
| C2 | ~~Curator's own statistics~~ | **Done 31 July 2026.** `curator_product_stats` RPC; a panel on `curator_dashboard.dart` | — | hidden entirely when all three totals are zero, as specified. It agrees with A7 by construction: one counting rule, written once in the migration and shared by all three functions |
| C3 | ~~Affiliate performance panel~~ | **Done 4 August 2026.** Migration `20260806100000`; a panel on `curator_dashboard.dart` | A1 | the dual behaviour went where it belongs: `target := coalesce(p_curator_id, caller)`, and naming anyone but yourself calls `private.assert_administrator()`, so a curator needs no identity to read their own figures and cannot read another's. Labelled a 30-day **model**, and unlike C2 it renders an honest empty state rather than hiding — a curator who has earned nothing yet is being told the pull has not happened, not shown a verdict. **Its clicks come from a different table than C2's**: `affiliate_clicks` (the only one carrying `campaign_id`) rather than `product_events`. The counting rule agrees, but they are two independent writes, so the two panels can diverge if one lands and the other does not — recorded in the migration header |
| C4 | ~~Drift banner~~ | **Done 31 July 2026.** A banner on `curator_dashboard.dart` reading `snapshot_has_drift` | A2 for data | it was ~12 lines as estimated, and renders nothing today. The column was already selected; only the model field was missing |
| C5 | ~~Campaign metrics~~ | **Done 4 August 2026.** `campaign_performance` in migration `20260806100000`; a band on `campaign_editor_page.dart` | A1 | the click side was **already recorded correctly**, as this row predicted — phase 4 carries the campaign identifier into `affiliate_clicks`, so clicks are real today and only the order side waits. Authorisation reads `product_campaigns.owner_id` and refuses anyone else; a **non-existent** campaign gets the same `42501`, so the read cannot enumerate identifiers. The attribution model is stated on the band in plain words rather than left for the reader to infer |
| C6 | ~~Delete draft~~ | **Done 31 July 2026.** New `products_owner_delete_unpublished` policy + `curator_repository.deleteDraft` + an action on the owned-product tile | — | **it was not "plain delete under owner RLS": no owner write policy existed on `products` at all.** Same missing-owner-policy shape as media and tags. The client reads the deleted rows back, because row-level security refuses by deleting nothing rather than by raising |
| C7 | ~~Add gallery image by URL~~ | **Done 31 July 2026.** A field beneath the gallery + `private.is_approved_media_url` + a `product_media` check constraint | — | the host rule went on the **column**, not into `save_product_draft`: `create_product_draft` inserts media too and had no host check at all. All 77 existing rows already satisfied it, so it is validated rather than `not valid` |
| C8 | ~~"Submit anyway" over warnings~~ | **Done 31 July 2026.** New `SubmissionWarning` + a confirm on the editor's submit action | — | **the four existing blockers could not be split**: `submit_product` re-checks and refuses every one, so an override would only produce a `23514`. The warnings are new and advisory — no tags, a single image, Arabic-only copy — shown only when nothing is blocking |
| C9 | ~~Bulk import uses source-category mapping~~ | **Done 28 July 2026.** `ali-ingest` records the source category and answers with the mapped one; `discover_page.dart` prefers it over the batch choice | — | **the table was live and administered but empty: nothing wrote it.** Filed as client wiring, it needed the writer first, which is why the lookup lives in the Edge Function rather than in the client — the mapping table is administrator-only under row-level security |
| C10 | ~~AI image editing~~ | **Done 8 August 2026.** `_shared/ai_image.ts` + migration `20260808130000`; an action on the editor gallery | decision 21, A12 | the provider is **Gemini through the existing OpenAI-compatible layer**, as a multimodal chat completion rather than an images endpoint — so the preset table, the provider-name refusal and the fallback pair all applied unchanged and no second vendor was introduced. Decision 21's storage reversal needed **both** halves to be safe, proved live: the path must be the shape `image-edit` writes for *this* product, and the object must actually exist. The `ai_generated` provenance is written by the function, never carried in the patch. Three judgements are encoded: a generated image is never made hero, cannot itself be edited, and its fidelity caution is a standing submission warning rather than a dismissible notice. **It has still never met a real model** — `ai_image` holds no key and its `provider_name` is the seeded label `"AI image"`, which the router refuses |
| C11 | ~~Variants~~ | **Done 29 July 2026.** Migration `20260804090000` adds a `variants` key to `save_product_draft`; `CuratorVariant` + `normalizedVariants`/`movedVariant`/`removedVariant`/`variantsPatch`; `fetchVariants`; a `_Variants` panel on `product_editor_page.dart` | — | variants are **imported, not authored** per decision 25, so the patch carries **identifiers only** — a label or price able to travel from a client would be a way to rewrite what the provider said, which `source_variant_id` and `source_metadata` exist to preserve. Modelled on the gallery's id-preserving delete/update, **not** the tag set's delete-all, which would have discarded that identity on the first save. **The carry this row recorded was already gone**: D4 made `createDraft`'s `p_variants` a defaulted parameter and both call sites pass `preview.variants`, so only the editing surface was missing. **No new policy**: `product_variants_visible_read` already delegates to `products_public_or_owned_read`, so an owner could always *read* their own options; only the write was absent |

| T1 | ~~Arabic ↔ English in the editor~~ | **Done 29 July 2026.** A direction control on `product_editor_page.dart` calling `translate_fields` | — | **No migration.** A direction is chosen, one side is read out of form state, and the other is written back into it, because one `save_product_draft` patch already carries both. Blank fields are never sent, so a reply cannot blank the target, and an empty source side returns before the service is called. English → Arabic is offered first for the reason decision 30 gives: the provider's English title is stored in `title_ar` on every import |

### Tier 4 — provider (Dropshipping)

Created by decision 25. These are the only items the new application unlocks;
everything money-shaped stays in tier 2 waiting on AE-Affiliate order
permissions.

| ID | Gap | Lands in | Needs first | Shape |
|---|---|---|---|---|
| D0 | ~~Probe matrix~~ | **Run for real 28 July 2026**, as a side effect of connecting D1, not as a separate step. One approved product, `SA`/`SAR`: the provider sells it, `ds.freight.query` answered a real fee and a 6–10 day window, `ship_from_country` came back `CN`. See the verification log entry below for the exact numbers and what is still unanswered | — | Answered: the product is sold to SA (no country refusal on this item); DS freight populates cleanly. **Still open, because this one product's reply doesn't settle it for every product**: whether a delisted/undeliverable item answers with the documented `Item is not allowed to this country` text or an empty result: the app's `test`-status token lifetimes (`access_expires_at` 24h, `refresh_expires_at` 48h from connection — confirmed live, not documented-only); and whether a refresh rotates the token, which needs the grant to actually go through one refresh-on-use cycle to observe |
| D1 | ~~Shared DS client~~ | **Built, deployed, and connected 28 July 2026.** `_shared/aliexpress_ds.ts`, migration `20260801090000` (live), `ali-ds-grant` (`ACTIVE`), a Provider-connections card on `/admin/settings`, and a live grant — `provider_grant_status` reports `is_connected: true`, `connected_account: progware@gmail.com` | — | `signedAliExpressRequest` was left alone and a second client written, because the two token calls need a *third* signing rule again: system interfaces prepend the API path, which the affiliate signer does not do. Exactly one grant, held by one operations account. **There is no public callback**: an administrator pastes the code over their own authenticated session, which removes the `state` nonce, the redirect handling, and every unauthenticated surface that would have touched a credential. **The application is in `test` status** — access token dies in 24h, refresh token in 48h from connection — so decision 27's L1 (refresh-on-use) needs a product view roughly daily or the grant lapses and needs a manual reconnect; L2's alert is what will announce that if it happens |
| D2 | ~~Live logistics~~ | **Built, deployed, and confirmed live 28 July 2026.** `_shared/ds_logistics.ts`; `ali-live` merges it. A direct call against production returned `shipping_amount: 0.19`, `delivery_min_days: 6`, `delivery_max_days: 10`, `ship_from_country: "CN"` for a real product — all four fields decision 10 had accepted as permanently null. The row landed in `ali_market_snapshots` the same way every other observation does | — | **it augments rather than replaces.** `productdetail.get` stays the price, tax and eligibility source untouched; Dropshipping fills only the four fields decision 10 left null. No grant, a refusal, or an outage each leave those four null — that was this function's entire behavior for the six hours between deploy and connection, and nothing about it needed to change when the grant arrived. Two DS calls per cache miss — product detail for the lead time, dispatch country and a SKU, then freight for the real fee — which the existing 24-hour cache makes once a day per product/country/currency, not once a view |
| D3 | ~~Market badges~~ | **Built 29 July 2026.** No RPC: a filtered read of `product_live_cache` from `SupabaseMarketContextRepository.fetchMarketBadges`, one `marketBadgesProvider` family keyed on a whole surface's product identifiers, and a badge row on `ProductCard` carried by the grid and the home rail | — | decision 19's payload, now obtainable. **The proposed `market_badges` RPC was not written**: `product_live_cache_public_read` already restricts the table to unexpired rows of approved products — exactly the "only when there is current market data" rule — and `select` on it is already granted to `anon`, so a guest gets the same badges. A migration buys nothing a filter does not. Client-side it is one read per surface, not one per card. **Badges only what a product page already caused**: this never calls the provider, so a product nobody has opened in the shopper's country and currency simply has no badge |
| D4 | ~~Rich ingest~~ | **Built and deployed 29 July 2026**, migration `20260803090000` live, `ali-ingest` v7 `ACTIVE`. `_shared/ds_catalog.ts` normalizes `ds.product.get`; the preview carries variants, properties, video, store and the frozen payload; `create_product_draft` writes them and the snapshot in the one transaction it already owned | — | variants (C11), the property table, images, video, store ratings, dispatch country. Properties are read-only source evidence beside the template inputs — never `product_specs`, because `field_id` points at a governed template field. **The parked seller description was solved by not storing it**: `detail`/`mobile_detail` were only ever going to land in `source_payload` "because the whole payload does", so the payload is stored with exactly those two keys stripped. Nothing may parse, sanitize or display them, so keeping them would preserve that question forever and carry most of the bytes for a field no code may read. **The find:** `ali_product_snapshots` was empty in production — nothing had ever written it — so `ali-live`'s price-drop comparison had no baseline and decision 19's price-drop pill could never once have fired |
| D5 | ~~Better drift~~ | **Done 30 July 2026.** `ali-sync` (A2) reads DS `readLogistics` per still-available product | D1, A2 | folded into A2 as planned rather than sequenced after it, which is why it cost almost nothing. An affiliate refusal always outranks a DS one; a country refusal only narrows a product that is otherwise live, so "no longer ships to SA" never masks a plain delisting. The market is hardcoded `SA`/`USD`/`EN`, mirroring `ali-ingest` — a multi-market rollout would have to loop here |
| D6 | ~~AliExpress rating and review count~~ | **Done 7 August 2026.** Migration `20260812090000`; a fourth signal on product detail in the app and a fourth cell on the web catalogue | D4, and the product decision | the decision went **against** the recommendation this row carried: the product owner chose to render **both**, clearly separated, rather than publish the count and hold the average. So the separation had to be built rather than avoided — a fourth trust hue (plum, 5.81:1 light and 6.58:1 dark against its own tint), a different icon, and a label on each that names whose rating it is, because colour is invisible to a screen reader and a `Wrap` can put the two zero-to-five figures side by side. The rating and its sample size are **one** signal, not two: an average without the number of buyers behind it is the form of this figure that misleads, and two chips would let the layout separate them. `aggregateRating` stays out of the web page's structured data — publishing it would put AliExpress's stars on Lookta's own search result, which is a second decision nobody has made |
| — | DS search, wholesale, certifications | — | — | `ds.text.search`/`image.searchV2` are new features, not upgrades, and carry no commission eligibility; wholesale is not this product; `ds.product.specialinfo.get` certifications are a genuine curator-evidence idea worth revisiting after D4 |

### Delivery waves

Ordered by value per unit of work, respecting dependencies.

| Wave | Items | Why here |
|---|---|---|
| ~~0~~ | ~~C8, C7, C6, S3, C4~~ | **Done 31 July 2026.** Filed as UI-only against endpoints that already existed; three of the five were not. C6 needed a policy, C8's proposed split was impossible, and C7 needed a constraint. Each note above records why. |
| ~~1~~ | ~~A7, C2, A11, S2~~ | **Done 31 July 2026.** Four RPCs over `product_events`, `page_events`, and `curator_follows`; they did have real data on day one |
| ~~2~~ | ~~D1, D2, D3~~ | **Done.** D1 and D2 built, deployed, and confirmed live 28 July 2026, without ever waiting for a separate D0 pass — every question the probe was meant to answer was designed around instead, and D0 then ran for free the moment a real grant existed. D3 landed 29 July 2026 as a read model over the cache D2 fills, with no RPC and no second provider call |
| ~~3~~ | ~~A12, gateway, C1, A13, A14, T1, T2~~ | **Done 29 July 2026.** A12 led, because the key was deployment configuration an administrator could not reach; the gateway followed (decision 29); the five client surfaces closed it. The three functions had been deployed with **no Dart caller at all** since they shipped, so this wave was one boundary — `AiRepository`, two envelope contracts, four schemas — and then five surfaces over it. What was still left was one key pasted on `/admin/ai` and a deploy — decision 31 deleted the separate host, so there was no DNS, proxy, certificate or duplicated Azure credential between here and a working call. **That key was pasted on 30 July 2026**, and this row then read "no longer credential-blocked" from the fact that the secret resolved. It was wrong for eight days: `provider_name` held a URL, which the router refuses, so every text call answered 503. Corrected 7 August 2026 — see wave 11. The caution this row already carried turned out to be the important half: a resolving key is not evidence any surface has been exercised against a model, and nothing recorded a real call either way |
| ~~4~~ | ~~D4, C11~~ | **Done 29 July 2026.** D4 was taken ahead of the rest of wave 3 because wave 3 turned out to be gated on a gateway decision and this row was not gated on anything. C9 shipped ahead of this wave too: the mapping needed a writer, and `ali-ingest` was already the one call every import passes through. C11 then closed the surface D4 had made possible — and found that `product_variants` had never held a row in production, so what it built renders its empty state until an import runs |
| ~~5~~ | ~~A1, A2 + **D5**, **A15**~~ | **Done 30 July 2026.** Built as three parallel agents against one agreed response contract — `{ job_run_id, status, scanned_count, changed_count, skipped_count, failed_count }` — so neither function had to wait for the other or for the screen. Two schema surprises: the behaviour doc's `products.ali_changed` does not exist and never needed to (`snapshot_has_drift` was already there and already read by C4 and `admin_catalog_overview`), and `ali_product_snapshots` is **not** the history table — `ali_product_observations` already accumulates one row per write, so A2 needed exactly one new column and no key change. Still waiting on the AE-Affiliate order permission, which decision 25 does **not** provide, so A1 has run against no real order yet |
| ~~6~~ | ~~A3, A5, A6, C3, C5~~ | **Done 4 August 2026.** Three parallel agents in isolated worktrees, split so only additive edits met: A3, then A5+A6, then C3+C5. Four RPCs in two migrations, five surfaces, 363 → 428 tests. **Every one of the five renders its empty state against the live project today** — 0 affiliate orders, 0 alerts, 0 drifted products, and 0 `job_runs` rows, because wave 5's two jobs have still never been run for real and the AE-Affiliate order permission has still not arrived. That is the wave's honest result: the screens are correct and the tables are empty, so what each one had to get right was naming *why* it is empty rather than printing a zero |
| ~~7~~ | ~~A4, A8, A9, A10~~ | **Done 5 August 2026.** Four agents were dispatched in parallel and all four died on a spend limit; the wave was finished sequentially from what they left — one complete-but-uncommitted item, one migration with no client, and two that had left nothing. 428 → 506 tests, four new surfaces, seven RPCs and one cron processor in four migrations. The wave's own lesson is narrower than wave 6's: it is not enough for a screen to name why it is empty, the **contract** has to make the zero unrepresentable, which is why every unmeasurable figure here is null with a reason code and A8's commission rates are typed `null` outright |
| ~~8~~ | ~~C10, `recompute_scores`, CI, job visibility, curator journey, web parity~~ | **C10, `recompute_scores`, CI and job visibility done.** C10 closed the backlog's last curator item and Phase 7. Part one 5 August 2026: `recompute_scores` shipped and `ali-sync`/`ali-orders` were deployed. Dispatched as four parallel agents and **all four died on the monthly spend limit** — as wave 7's four did — so the rest is sequential work. CI landed 5 August 2026 and took phase 9's unrun schema reset with it. Three more parallel agents were then dispatched for job visibility, the curator journey and web parity, and **stopped by the operator mid-flight — parallel agents are not how this repository wants to be worked.** Their partial work is preserved on branches, recorded below. **The wave is closed as of 6 August 2026**: job visibility landed on the 6th, and the curator journey and web parity were finished the same day by two workers rather than four — two has not yet tripped the spend limit that took wave 7's four and this wave's first four |
| ~~9~~ | ~~A4's funnel view, `explain_opportunity`, CSV export~~ | **Done 6 August 2026.** The last three items in the behaviour document that were neither built nor refused: A4's fourth view mode, the one supported `ai-assist` action with no Dart caller, and the cross-cutting export gap. No migration, no deploy, no new route — 769 → 807 tests. Two workers again |
| ~~10~~ | ~~D6~~ | **Done 7 August 2026.** The last unbuilt row in the backlog, and the only one that was ever waiting on a person rather than on code. Two workers — the backend here, the two clients in parallel against a contract frozen before either started. 807 → 813 tests |
| 11 | Field report items 1–14 | **12 of 14 done 7 August 2026.** Not a backlog row — fourteen defects reported by the product owner from real use, which is a different kind of evidence from anything above and found things no test had. Four of them were one fault wearing different clothes: something failed and nothing said so. One was a database decision (item 1), one was configuration masquerading as a broken feature (item 7's 503), and one — item 3's Save button — had been unpressable for as long as the dialog had existed. Two workers; the second took items 3, 4 and 5 against a file split that gave it no overlap, and its half-written state still broke the first worker's test runs twice. Item 12 needed no code at all — both surfaces already render a variant image, and the only approved multi-variant product has none to render. **Open: 8, 14** |

| 12 | Phase 10's cleanup schedule | **Done 10 August 2026.** Not a backlog row either — the last scheduled job the plan named and nobody wrote, and the only one left that needs no credential. One migration, one processor, one dispatcher entry, one health-check list moved into a function, and one client catalogue entry. It found two things worth more than the feature: `job_runs` had become the largest table in the database four days after gaining its writers, and two whole-app journeys had been failing on `main` since 7 August because they asserted the behaviour a field-report fix had deliberately changed. **Open: field report 8 and 14** |

#### Wave 8's stopped agents, and where their work is

Three agents were dispatched in parallel for the wave's last three items and
stopped by the operator before any of them finished. Nothing is lost, but
none of it is on `main` and none of it has ever been analyzed, formatted or
tested — treat every branch below as a sketch to read, not a change to merge.
All three branched from `3357f37`, which is **nine commits behind** the `main`
they were meant to extend, so each needs rebasing before it means anything.

| Item | Branch | What exists | What is missing |
|---|---|---|---|
| ~~Job visibility~~ | ~~`worktree-agent-a5fe20b2a4078ba1d`~~ | **Landed 6 August 2026.** The sketch was cherry-picked onto `main` and finished; see the entry below for what it got right and what it had wrong | — |
| ~~Curator journey~~ | ~~`worktree-agent-a9587212e8ceca898`~~ | **Done 6 August 2026.** Three journeys pass; finishing the second found a real editor defect. See below | — |
| ~~Web parity~~ | ~~`worktree-agent-a149771134b8eef3c`~~ | **Done 6 August 2026** from scratch; the branch held nothing to salvage | — |

The **decision that outlived them** is made — **Latin digits everywhere** — and
it shipped 6 August 2026 as a shared helper on each side plus every
`NumberFormat`/`DateFormat` call site, not money alone. But the observation
that prompted it was wrong in both directions, and the correction is the more
useful record: **neither surface rendered Arabic-Indic digits.** The app's
locale is the bare `Locale('ar')`, which Dart's `intl` renders in Latin digits,
and the web's `Locale` type is the union `'ar' | 'en'`, which `Intl` also
renders in Latin digits. See the verification entry for what the real hazard
turned out to be.

The other thing to carry forward: `test/features/admin/presentation/admin_jobs_test.dart`
**already exists** and covers A15's three dashboard buttons. A job-visibility
surface extends that file's subject; it does not start from nothing.

**What finishing the job-visibility sketch found, 6 August 2026.** The branch
was worth keeping — its research was real, and two of its findings would have
been easy to miss: `error_samples` carries *two* shapes (`ali-sync` appends
plain strings, `ali-orders` and `recompute_scores` append `{"message": …}`),
and `process_provider_grant_alerts` exists as a seventh cron job. Both were
verified against the functions rather than taken on trust. Three things were
wrong or incomplete, and each is a rule now held by a test:

- **`recompute_scores` was missing from the job catalogue entirely.** It is
  the one SQL function that keeps a run record — it inserts its row `running`
  before the work, outside the exception block, so a run that fails still
  leaves evidence of having been attempted. Missing it would have rendered its
  runs as an unrecognized job name. This is also why `JobRunStatus` had to
  gain `queued` and `running`: `public.queue_status` has four values and the
  enum modelled two.
- **The attention predicate and the server filter selected different rows.**
  The client marked unknown-status runs and runs with error samples; the
  server asked for `status.eq.failed,failed_count.gt.0`. Either way round that
  is a screen whose "failures only" hides a row it has flagged. They are now
  one rule, with a test that fails if they diverge.
- **The default filter made an empty table lie.** The list opens narrowed to
  failures, so an empty result means either "nothing failed" or "nothing has
  ever run" — and against this project it is always the second, since
  `job_runs` has never held a row. It said "No run matches these filters",
  sending an operator hunting for rows that do not exist. One bounded
  unfiltered read now settles which sentence is true.

**The curator journey runs, one assertion short, 6 August 2026.** The stopped
agent's harness was sound and is on `main`: `fake_curator.dart` implements the
editorial workflow at the repository seam — including the server's own
refusals, so `submit_product`'s four blockers are re-checked in the fake
exactly as Postgres re-checks them — and `fake_ali_ingest.dart` answers a
preview only for a seeded source. **The first journey passes**: a shared
AliExpress URL is fetched, previewed, given a category, and becomes a durable
draft whose `ali_product_id` and `source_url` are the provider's own, with the
editor open on the server's row rather than a client-side sketch of it.

The second was `skip: true`, one step from green. **Both journeys pass as of
6 August 2026, and a third was added**; the answer is in the entry above — the
editor never rebuilt when the curator typed. The diagnosis below is kept
because each step of it was right and only the last inference was missing:

- **The harness needed no catalog seam.** The first diagnosis — that
  `homeDiscoveryProvider` had nothing to answer with — was wrong.
  `DemoDiscoveryRepository` seeds four categories and the harness reaches them
  already, because a build with no Supabase configuration falls back to the
  fixtures. The draft could not be created for an ordinary reason: the tap
  opening the category menu missed its target.
- **What was actually left.** The submit control stayed disabled after the
  Arabic description and rationale were written, and **`_busy` was not the
  reason**: it is set only inside the editor's action wrapper and cleared in
  that wrapper's `finally`, so at rest it is false. Both of those readings
  were correct. The inference that "a blocker is therefore still set" was the
  one wrong step: a blocker had *not* cleared on screen, because the screen
  had not been rebuilt since the typing. Printing the callout, as this bullet
  proposed, is exactly what found it.

Three things it established that are worth keeping. The app is **Arabic-first
and the journey does not override the locale**, so it drives the copy a curator
actually sees; the administrator journeys navigate by hardcoded English
destination labels and so never had to face this — they are, in that narrow
sense, weaker tests than this one already is. The blocker callout **joins its
messages into one string**, so a test asserting one blocker by exact text finds
nothing and has to match within. And the draft identifier is read back from the
repository rather than from the route, so what follows asserts about the row.

**And one the sketch had nothing to do with.** The console walk's list of
destinations is written by hand, so adding `/admin/jobs` left the new screen
unwalked while all 647 tests still passed — the same shape as wave 6's
duplicate heading, and invisible for the same reason. `adminDestinationNames`
is now exported beside `adminDestinationGroups`, and a test holds the walk to
the real navigation list. The dashboard's failed-job count also pointed at
`/admin/audit`, which records administrator actions and has never held a job
failure; it now opens the screen that reads the table it counts.

## Verification log

### Latest verification

**1 January 2027 — the Dropshipping application is launched**

- AliExpress shows the application online. The new connection lasts until
  1 March 2027: 60 days, with an access token that renews every 30.
- The live product's options were read again and are named Dark Gray, Navy, Smoky
  Pink and Ivory. It went through review and is approved.
- `ali-sync` ran once in production. It delisted nothing and raised the one price
  alert that was expected, from the old baseline.
- The UAE now shows free shipping, 8 to 15 days.
- AliExpress sometimes refuses a freight quote with a limit on that one product.
  It is now retried once, like any other limit. 144 Deno tests pass. Deployed to
  the nine functions that share the file, and all nine match the repository.
- Three fresh quotes afterwards, two for Saudi Arabia and one for the UAE, all
  showed free shipping.
- `ali-orders` ran once in production. All four order statuses answered, with no
  orders and no errors.

Outstanding:
- The first real order has to show what unit AliExpress states amounts in.

**1 January 2027 — the AliExpress callback address answers**

- `https://lookta.almou.sa/auth/ali/callback` is live, as a static page on a new
  Cloudflare Worker, `lookta-callback`. It has no server code. Source and notes
  are in `infra/callback`.
- Checked on the live address in Chrome, as an Android phone and as a computer,
  in Arabic and English, light and dark, with a made-up code. The code reached
  the clipboard intact.
- The rest of the domain answers "Nothing here yet" until the website exists.

Outstanding:
- **Open Lookta** has not been tapped on a real phone with the app installed.
- `assetlinks.json` is still not served. It waits for the release signing key.

**1 January 2027 — shipping is back, checked in production**

- The Dropshipping connection was restored. It lasts until 2 January 2027,
  22:06 UTC, because the application is still in `test` status.
- Saudi Arabia shows free shipping, 8 to 16 days, from China. The first live
  quotes showed no fee at all: a free option comes with no currency we could
  convert, and `ali-live` dropped any amount like that. Zero now needs no
  currency. Fixed and deployed.
- AliExpress says it does not deliver this product to Qatar or Kuwait, and the
  page now says so. Bahrain got the same answer from `ali-live`.
- The one live product was stored as rated 0.0 with 0 reviews when it has no
  rating. Both fields are now empty, cleared by hand with the owner's approval.
- 144 Deno tests pass.

Outstanding:
- A paid shipping fee has not been seen live yet, only a free one.

**1 January 2027 — the new AliExpress code against the real gateway (`P0.14`)**

- Run from this machine with the affiliate key: a live quote, a three-product
  sync, a product search, a buying link and the order feed all read correctly. A
  burst of four calls was throttled once and recovered by itself.
- All 19 functions pass the frozen type check, and all 142 Deno tests pass.
- `references/api_assessment.md` opens with what the calls showed.
- **Deployed.** Before: every hosted file traced to a commit, and 18 of 19
  functions were behind (`notify` was not). Migration `20270101090000` is applied
  and those 18 are deployed. After: all 19 downloaded again and identical to the
  repository, all 65 migrations hosted.
- In production, a live quote, a buying link and a promotion lookup answer a
  shopper. An unknown country is refused. The 17 functions called without a
  signed-in user all start and refuse; `notify` and `fx-refresh` were not called.
- That check left one click with the placement `deploy_check`.

**1 January 2027 — a connection that says it is dead (`P0.13`)**

- The Dropshipping connection expired on 21 August 2026. The last notice went out
  that day, and shipping stayed blank for four months in silence. Migration
  `20270101090000` repeats the expired notice every week until somebody
  reconnects. Checked in a rolled-back transaction: one notice, no duplicate,
  one more a week later, none once renewed.
- When two requests refresh the connection together, the one that loses now uses
  what the winner stored instead of failing.
- `ali-refresh-variants` says what went wrong. It used to tell the curator to
  reconnect even when AliExpress had only refused the product.
- 128 Deno tests pass. The migration is not applied yet.

**1 January 2027 — order and product sync that are safe to press (`P0.12`)**

Neither job had ever run in production. Both would have done damage the first
time.

- `ali-orders` could not read a wrapped list and moved its cursor past what it
  missed. It now re-reads a whole time window each run, at least 30 days, and
  the window moves only when every order in it was stored. The docs do not say
  which way the feed is sorted, so nothing is resumed from a query index any
  more; `cursor_value` is unused. Any order that fails makes the run a failure.
- **Order amounts stay empty.** The docs give no unit and the SDK types them as
  whole numbers. The full record is stored, so they can be filled in once one
  real order settles it.
- `ali-sync` matched products by a text identifier that arrives as a number, so
  every product would have been reported delisted.
- It also compared the Dropshipping option price with an affiliate quote. It now
  uses the accepted price in `ali_product_snapshots`, in the same currency, and
  skips any field either side leaves blank.
- `ali-ingest` names Saudi Arabia, so a new baseline matches later quotes. **The
  one product already imported keeps its old baseline** (54.99 USD, taken with no
  country), so its "price drop" label and first sync alert are not reliable until
  it is imported again.
- 126 Deno tests pass. Not deployed yet.

**1 January 2027 — what shoppers see from AliExpress (`P0.11`)**

- **Options carry the seller's own names.** The live product offered "Red",
  "green", "Blue" and "WHITE" for headphones that are Dark Gray, Smoky Pink, Navy
  and Ivory, each followed by "China Mainland". The warehouse is now named only
  when options differ by it. Stored options change when somebody refreshes them,
  which needs the Dropshipping connection.
- **Shipping is the fee AliExpress shows a buyer.** We divided `shipping_fee_cent`
  by 100, but the published samples carry whole units. The fee is now read from
  `shipping_fee_format` and shown only when the raw amount agrees with it. The
  0.19 recorded on 28 July was wrong by a hundred.
- A product nobody has rated answers `0.0`. The documented scale starts at 1, so
  that is now stored as no rating.
- `ali-live` keeps a quote without shipping for one hour, not a day, and no longer
  caches a fault as "unavailable".
- `ali-live`, `affiliate-link` and `ali-promotion` accept only the eight countries
  and eight currencies the app offers. A Dart test holds the two lists together.
- An import accepts any `aliexpress.com` site, as the share sheet already did.
- 118 Deno tests pass. The new label, fee and rating tests fail on the old code.
  Not deployed yet.

**1 January 2027 — the AliExpress code follows the official SDK (`P0.10`)**

A review of the backend against `aliexpress_open_platform_reference/` found that
signing was right and reading replies was not.

- `_shared/aliexpress_gateway.ts` is now the only place that signs, posts and
  reads a refusal. Both applications use it.
- Every call sends `simplify=true`, as the SDK does, so lists arrive as the plain
  arrays the docs show. That was the reason for "the gateway ships both shapes".
  It also removes the `<method>_response` envelope, which the docs do not say.
- A refusal is read wherever the reply puts it, and logged with its
  `request_id`. Only a throttled call is retried, once, after one to two seconds.
- Real read-only affiliate calls, answered and refused, became fixtures in
  `_shared/fixtures/`. The Dropshipping refusals and the order record are the
  documented samples, because neither can be called for real yet. A malformed request answers
  `resp_result: {}`, which used to read as "product unavailable". Four quick
  calls in a row were enough to be throttled.
- **The key can read the order feed.** It answered "The result is empty".
- **An import records the wrong baseline price.** The same product at the same
  moment was 46.17 USD for Saudi Arabia and 51.24 USD with no country, and
  `ali-ingest` sends no country. `P0.12` fixes it.
- 104 tests pass in the six folders that hold AliExpress tests; type checks,
  formatting and lint are clean. Not deployed yet.

**31 December 2026 — Explore, Saved, You, boards and Surprise Me (`P0.5`, `P2.4`, `P2.6`, `P2.7`)**

- Flutter 3.50.3 is installed in `~/flutter-3.50.3`, beside 3.47.6, because
  another project on this machine is pinned to the old one. Build with
  `FLUTTER_BIN=~/flutter-3.50.3/bin/flutter scripts/build-dev-apk.sh`.
- Explore, Search with its filters, Saved and You have their new layouts.
  Boards, notes, recently opened finds, chosen interests and Surprise Me moved
  from the prototype into the app. They are kept on the phone only.
- The local database is at version 4. Upgrading a copy of the phone's own
  version 3 file kept every row.
- Guest likes merge in batches of 200, and only the confirmed ones are cleared.
- On 3.50.3: 994 app, 13 design-system and 39 prototype tests pass, and
  `dart analyze --fatal-infos` is clean. Screens were looked at as test renders
  in Arabic, in dark English and in Arabic at 200% text. That turned up and
  fixed doubled sheet handles, stacked filter options, and words split in half
  at 200%.
- The dev APK is installed on the S918B over the previous one. It started
  without a crash behind the lock screen; no screen has been seen on it yet.

Outstanding:
- On the phone: smooth scrolling under the frosted bars, and the look of every
  new screen.
- ~~Past issues, the card-to-page flight and an interest switch on category
  pages~~ were left out of this pass. Past issues have no data yet.
- Ranking uses the discovery score in place of freshness, which the catalogue
  does not send.
- `P0.3` and `P0.4` are still open.

**31 December 2026 — the new look in the real app (`P1.1`, `P2.2`, `P2.4`, `D4`)**

The owner approved the prototype's look and asked for it in the app.

- `lib/` now takes its theme from `packages/lookta_ui`. The theme moved in one
  step, consoles included, rather than beside the old one, so the app never
  shows two looks at once.
- Rebuilt: the bottom bar, product cards, Discover and the product page. Every
  section has a named tab, and a product's price and headings share its
  category's ink. Bars and photo controls are frosted. The account avatar left
  Discover because You is a tab.
- Wallpaper colours are gone (`D4`), with their setting and the
  `dynamic_color` package.
- Gulf currency signs sit to the left of the figure.
- Not moved yet: new layouts for Explore, Saved and You, and Surprise Me, boards,
  notes and the card-to-page flight, which exist only in the prototype.
- All main-app tests pass, whole-app journeys included, as do 13 design-system
  and 39 prototype tests. `dart analyze --fatal-infos` is clean. Screens were
  looked at as Flutter test renders with demo data, in Arabic and English,
  light and dark, and Arabic at 200% text. All on Flutter 3.47.6, not CI's
  3.50.3, and not yet on a real phone.

**31 December 2026 — coloured words in the prototype (`P1.3`, `P1.7`)**

The owner found the text all shades of white, and wanted it livelier.

- Each of the eight interests now has a spot ink (`SpotInk` in
  `packages/lookta_ui`). Prices, story and collection titles, interest names,
  curators' names and section tabs are written in it, and a product page takes
  the ink of its find. Paragraphs, product names and secondary text stay
  neutral, and tangerine still belongs to actions and the frame.
- The palette test checks all eight inks at 4.5:1 on every paper, light and
  dark. 13 design-system and 39 prototype tests pass and
  `dart analyze --fatal-infos` is clean. Looked at in Chrome at phone size. All
  on Flutter 3.47.6, not CI's 3.50.3, and not yet on a real phone.

**31 December 2026 — blur, as frosted tracing paper, in the prototype (`P1.3`, `P1.7`)**

The owner asked for blur wherever it suits. It went to things that float, and
nothing that is read at length.

- `Vellum` in `packages/lookta_ui` is behind the bottom navigation, the buy bar,
  Discover's masthead, Explore's search bar, the bar and round controls on
  product and story pages, and a back bar that now stays put on collection,
  interest and board pages.
- The page drops out of focus behind a sheet, and a full-screen photograph
  lights its margins with its own blurred colours.
- Text on it keeps 4.5:1 over pure black or white, which the palette test now
  checks. A phone set to high contrast gets solid paper.
- Found and fixed on the way: tapping search halfway down Explore sent the page
  back to the top. New results now start at the top.
- 13 design-system and 38 prototype tests pass and `dart analyze --fatal-infos`
  is clean. Looked at in Chrome at phone size. All on Flutter 3.47.6, not CI's
  3.50.3.

Outstanding: blur costs drawing time, and that has not been measured on a real
phone. An older Android phone is the one to try.

**30 December 2026 — sections that name themselves in the prototype (`P1.3`, `P1.7`)**

The owner liked the look but could not tell headings from content, or where one
section ended, on Discover and the product page.

- Every section now opens with an ink rule and its name on a solid ink tab, and
  neighbours alternate between paper and a new, deeper `band` paper.
  `SliverSection` and `SectionHead` in `packages/lookta_ui` do both, so Discover,
  the product and story pages, Explore, Saved and You all match.
- On the product page, "Why we picked it" and "The detail that matters" were
  small grey labels and are now full headings. Discover's three stories are
  named too.
- The palette test now covers `band`. 10 design-system and 36 prototype tests
  pass, one of them new: every product section is named and differs from its
  neighbour. `dart analyze --fatal-infos` is clean. Looked at in Chrome at phone
  size. All on Flutter 3.47.6, not CI's 3.50.3, and not yet on a real phone.

**29 December 2026 — the new look, as a phone prototype (`P1.3`, `P1.7`; parts of `P1.1`, `P1.4`, `P1.5`, `P1.6`)**

The owner asked for the app to be redesigned. This is Phase 1 of `upgrade.md`:
the design system in `packages/lookta_ui`, and one complete issue built with it
in `apps/prototype`. The app in `lib/` is unchanged and uses neither yet.

- Discover, Explore, Saved, You, product, story, collection, interest and board
  pages, and Surprise Me, in Arabic and English, light and dark. All products,
  prices, ratings and editors are invented. Photographs are Unsplash stand-ins.
- 10 design-system tests recompute the palette's contrast and check that only
  the catch spring overshoots. 35 prototype tests read every tab and page to the
  end in five looks, including 200% text at 360 points, and check tap targets,
  labels, swipe direction in both languages, undo, and reduced motion.
- Looked at in Chrome at phone size. That found and fixed controls sitting on
  text after the photograph scrolled away, measurements reading backwards in
  Arabic, and an old-issue notice below the fold.
- `dart analyze --fatal-infos` is clean for the whole repository, `packages`,
  `apps`, `lib` and `test` are formatted, and an arm64 release APK builds
  (22.8 MB). All on Flutter 3.47.6, not CI's 3.50.3.
- CI resolves both packages before analysing and runs their tests. That
  workflow change has not run yet.

Outstanding:
- **Phase 1 gate:** the owner tries it on a real phone and approves the look.
  Nothing has been seen on a device, frame rate is unmeasured, and no iOS build
  was possible here.
- `P1.2` type proof sheets, the lint rule and CSS export, the tuning screen,
  Widgetbook, goldens, and loading and signed-in states.
- The main app's own test suite was not rerun, since nothing in it changed.

**29 December 2026 — `upgrade.md` rewritten as the upgrade document**

The owner's brief is now a full upgrade path for this repository, written with
Codex (gpt-6.2-sol, high) in three passes: its own independent proposal, a
review of the draft, and a final check. The original wording is in `3b19362`.

- Covers the product idea, design system, Go backend, public editions on R2, a
  separate Studio app, leaving Supabase, and nine phases (P0 to P8) of 69 tasks
  with exit gates.
- A script confirmed that every table, Edge Function and scheduled job in this
  repository has a destination, and that every link and task reference in the
  document resolves. Palette contrast and spring timings were computed, not
  judged by eye.
- Defects found in the current app while preparing it, none fixed yet: demo
  content shown when a live read fails, an outbound link cache that ignores the
  campaign and restarts its expiry, a hard-coded campaign on Home, and a guest
  merge that can lose likes. `P0.3`, `P0.4` and `P2.6` fix them.
- Documentation only. No code changed, so the test suites were not run. The
  hosted project was not inspected.

Outstanding:
- Owner's answers to D1 to D13 in section 17. Work proceeds on the defaults.
- Next task: `P0.1`, then `P0.5`.

**27 December 2026 — `material_ui` migration on Flutter 3.50.3, merged**

The owner chose the migration, so `upgrade/flutter-sdk-android` is finished
and merged into `main`. Nothing is pushed.

- Imports moved to `material_ui` and `cupertino_ui`, and `dynamic_color` to
  2.x. `croppy` still builds on the old library, so the app wraps its child in
  `MaterialUiCompatibilityBridge`. Remove it when `croppy` moves.
- This also fixes a defect `main` had since the package majors: `go_router` 18
  looks for `material_ui`'s `MaterialApp`, so routes were built without
  Material transitions. `test/app/design_library_test.dart` holds both that
  and the cropper's colours.
- On Flutter 3.50.3, build_runner, format, `dart analyze --fatal-infos`, all
  962 tests and the dev debug APK pass. The APK was not installed, so nothing
  here has been seen on a device.
- On Flutter 3.47.6, still the installed SDK, analyze and the APK pass but 8
  tests fail: `gen-l10n` rewrites `app_localizations.dart` with the old
  delegates, which carry no Arabic `material_ui` text. The app lists its
  delegates itself, so only tests are affected. Upgrade the SDK to 3.50.3.
- `build_runner` looped on this NFS share ("Starting build with updated
  builders", for two hours). Its `build.dart.aot.digest.stamp` had kept an old
  time, so newer inputs always looked changed mid-compile. Deleting
  `.dart_tool/build` fixes it.
- NDK 28.2.13676358 had lost its arm64 `libc++_shared.so` around 18:08, which
  stopped every arm64 build on this machine. It is restored from the copy the
  18:05 build of `main` had made. What removed it is not known.

Outstanding:
- Upgrade the installed Flutter SDK to 3.50.3.
- Check transitions, theme colours and the image cropper on a device.
- Redeploy all Edge Functions, then diff the downloaded bundles.
- Upgrade the system Supabase CLI (root-owned) to 3.x.

**27 December 2026 — CI pin, `main` APK build, and the Flutter 3.50.3 branch**

- **CI would have failed on the next push.** The upgraded `pubspec.lock` needs
  Flutter 3.47.0 or newer, and `ci.yml` still pinned 3.44.2. The pin is now
  3.47.6. Not yet seen running on GitHub.
- The last pushed CI runs failed in **Edge Functions**. On `7dd670d`,
  `deno fmt --check` rejects `_shared/ai_image_test.ts`; `3112923` already
  fixed it. On `main`, `deno check --frozen`, `fmt`, `lint` and bare
  `deno test` pass on Deno 2.9.9.
- On `main` with 3.47.6, `dart analyze --fatal-infos` is clean, all 960 tests
  pass, and the dev debug APK builds. This closes the APK step left open on
  12 December. The APK was not installed.
- `upgrade/flutter-sdk-android` is rebased onto `main` and **not merged**. On
  Flutter 3.50.3, build_runner, format, all 960 tests and the dev APK pass,
  but `dart analyze --fatal-infos` fails with 146 `deprecated_member_use`
  infos in 143 files: `material.dart`, `cupertino.dart` and the two
  `Global*Localizations` delegates. CI would stop at analyze.
- `share_handler_android` still applies the Kotlin Gradle Plugin, which a
  future Flutter version will refuse to build.

Outstanding:
- ~~Owner's decision on `material_ui`/`cupertino_ui`.~~ Migrated, see above.
- Redeploy all Edge Functions, then diff the downloaded bundles. The CLI on
  this host has no access token.
- Upgrade the system Supabase CLI (root-owned) to 3.x.

**12 December 2026 — stack upgrade, first four branches merged**

A stack-wide version check found every layer behind. Five branches were cut
from `2d5abfc`, each in its own worktree; four are merged.

- `upgrade/supabase-cli3`: config and documented commands for Supabase CLI
  3.6.0. Auth's `enable_signup` keys become `enabled`, with the same values.
  Remote commands use `--remote`, which replaces `--linked`. Offline
  `config validate` with the 3.6.0 binary is clean. The Docker-backed steps
  were not run, because Docker is not installed here.
- `upgrade/edge-libs`: supabase-js 2.120.0 and @supabase/server 1.10.0, with
  all 20 lockfiles regenerated. Server 1.10 pulls in `std-env`, which reads
  `NODE_ENV` on import, and the suites run with no permissions on purpose.
  Seven functions therefore move their tested helpers out of `index.ts`
  unchanged. `deno check --frozen`, `fmt`, `lint` and 110 bare `deno test`
  pass on Deno 2.9.9. **Nothing is deployed yet**: the live functions still
  run the old libraries.
- `upgrade/pub-codegen`: freezed 4.0.3 (off the dev release), drift 2.36,
  riverpod 3.5 / generator 4.0.10, build_runner 2.17, checks 0.4 (62 test
  files migrated), supabase_flutter 2.18.5 and the in-range minors.
  sqlite3 is capped below 3.6, because 3.6+ needs `hooks` ^2.2.0 and
  `dependency_overrides` pins 2.0.2 for croppy. Lift the cap with that
  override.
- `upgrade/pub-majors`: the FlutterFire set (core 5, ai 5, crashlytics 6,
  messaging 17, app_check 0.5, performance 0.12, on Firebase Android SDK 35
  with minSdk 24), go_router 18, cached_network_image 4 and unicode_emojis
  0.6. firebase_messaging 17 deprecates `getToken` in favour of Installation
  IDs, but the push sender addresses registration tokens, so the token API
  stays behind an explained ignore. dynamic_color stays on 1.9, because 2.x
  returns `material_ui`'s `ColorScheme`; it moves with the material_ui
  decision below.

On merged `main`, build_runner regenerates nothing, `dart format` and
`dart analyze --fatal-infos` are clean, and all 960 tests pass. The dev
debug APK built on the majors branch. On merged `main` the APK build is
**not yet run**, because the root disk filled up (0 bytes free) mid-build.
`template_fields_page.dart` was already failing `dart format` at `2d5abfc`
and is reflowed.

Outstanding:
- `upgrade/flutter-sdk-android` (`de0b0a9`): Flutter 3.50.3, AGP 9.5.3,
  Gradle 9.9.4, Kotlin 2.5.0, google-services 4.6.0, Crashlytics plugin
  3.0.8 and the CI pin. `gradlew help` passes. The Dart steps were blocked
  until freezed 4 landed; that has now landed. Next: rebase onto `main` and
  run the full gate with 3.50.3. The global SDK is still on 3.47.6.
- Flutter 3.50 deprecates `material.dart` and `cupertino.dart` in favour of
  `material_ui` and `cupertino_ui`; 142 files import them. Whether this
  breaks `--fatal-infos` is unknown until the step above runs. Owner's
  decision.
- Redeploy all Edge Functions, then diff the downloaded bundles. Upgrade
  the system Supabase CLI (root-owned, 2.110.0-beta.39) to 3.x.
- `flutter pub get` keeps adding `build/**` and `android/**` analyzer
  excludes to `analysis_options.yaml`. They are not committed yet.

**17 August 2026 — one card vocabulary for the consoles and Profile**

The boards' arrangement had landed on the five screens they draw, which left
the surfaces they *don't* draw — Profile, Curator Studio, the administrator
console — visibly out of step with everything around them. Reported as looking
"ugly, out of shape", and the diagnosis was two concrete things rather than
taste.

**Five card vocabularies were coexisting.** `AdminCard` at radius 22 with an
elevation-1 shadow on `surfaceContainerLow`; `AdminMetric` at 22/18 with a
shadow *and* an accent stripe; a bare `Card` at radius 12 with elevation 1;
Profile's `_WorkspaceLink` at 20 with an outline; its `_AccountCard` at 30 with
an outline *and* a shadow. Five radii and three fills for one idea. They now
share the boards' two: a flat `surfaceContainer` group at the extra-large
corner, and role-coloured stat tiles. Accent stripes are gone — the boards
separate figures by the surface they sit on, and at the compact measure the
stripe was more of the tile than the number was. The status and campaign pills
and the performance chip lost their outlines and their extra-bold weight for
the boards' badge geometry; the status *colour* stays, still paired with the
label, because the colour has never been allowed to carry the meaning alone.

**Fixed-width tiles in a `Wrap` left a ragged gutter at every width but one.**
`AdminMetric` was 210 pixels, or 118 compact, which at the console's 980-pixel
measure meant four across and 130 pixels of dead space down the right of every
figure row. It now measures itself: a `Wrap` hands each child the same maximum
width, so every tile computes the same column count and the same measure, and
the rows come out full without a single call site changing. The assumed gap is
the largest any caller uses — guessing high leaves a small space at the end of
a row, where guessing low would drop a tile onto the next.

Three arrangement fixes came with it. A module heading was printed
`headlineLarge` directly under the workspace name at `headlineSmall`, so the
child was bigger than its parent on every console screen; it now matches the
measure it is under. The governance gaps, the review queue, the engagement
breakdown, the twenty-six-entry destination list, and Profile's account tools
and workspace links were all loose rows or separately outlined tiles; each is
now one surface with hairlines, which is how the boards draw a list. And
Profile's identity block dropped the "You're signed in" eyebrow — the name, the
address, and the role badge beneath them already say it.

`cardTheme` itself moved to flat `surfaceContainer` at the extra-large corner.
That is a theme change rather than a screen one, taken deliberately: a bare
`Card` appears in exactly twenty-one files and every one of them is an
operational console, so the line that had them disagreeing with the grouped
surfaces beside them was cheaper to fix at the theme than in twenty-one places.

**17 August 2026 — the expressive boards' screen structure, not only their
colours**

Codex had already moved the theme onto Material 3 Expressive without touching
any screen's skeleton. This pass closes the other half: the *arrangement* the
Claude Design boards specify, screen by screen, against the same tokens.

- **Home starts at its content.** The wordmark-plus-icons app-bar row and the
  520-pixel editorial hero are gone. In their place is one pinned group — the
  search pill carrying the notification bell and an account monogram, and the
  category band directly under it — followed immediately by the feed. The
  categories are chips whose selected corner morphs from a stadium into a soft
  square (`LooktaExpressiveChip`), not the 126-pixel circular emoji rail, and
  "All" reads as selected because home *is* the unfiltered edit. The edit
  itself keeps its picture but is now the leading card of a 200-pixel snapping
  rail rather than half a screenful of image, so the first viewport carries the
  edit and the beginning of the feed together. A curator or administrator gets
  the boards' creation FAB, bottom-start, revealing New product, Discover, and
  My products; a shopper has nothing to create on home and gets no FAB.
  `LooktaSection` grew a `rail` density — `titleMedium` beside its action —
  because a feed of bands should not read as a stack of page headings.

- **The product page opens on the picture.** The gallery is now a collapsing
  320-pixel banner under a top bar that starts transparent and turns solid
  once the picture is gone, and the section tabs are pinned so they never
  scroll out from under the thumb. `ProductGallery` grew a `banner` shape for
  this — sized by its container, position feedback moved onto the picture —
  and the phone body became a sliver list. Above the tabs the page now says
  what the product *is*, in the boards' order: two badges, the title, the
  price range where there is one, and the curator card, which moved up from
  the foot of the page to sit directly under the title. Whose judgement this
  is belongs with the claim, not after the evidence. The single price left the
  identity block entirely: the floating action dock carries it, in view at
  every scroll position, so it is stated once. The tabs no longer scroll to a
  table of hard-coded offsets — they measure their anchors, because the live
  shipping and offer modules make the page a different height depending on
  what the provider answered.
- **Search states what it found before it repeats what was asked.** The result
  count sits above the query as its own headline, and the count that used to
  be printed a second time above the grid is gone. Sort, Filters, and Save
  search left the app bar and the field's suffix for the boards' floating
  inverse-surface toolbar (`LooktaFloatingToolbar`) over the results, and Sort
  gained its own sheet rather than being the first control inside Filters.
  Explore's read-only search field became the same pill home uses.
- **The workspace states its three roles instead of hiding two of them.** On a
  phone the app bar is gone; the page opens on a header block carrying the
  account name, the workspace name, the bell, and the destination list — and
  underneath, `LooktaSegmentedPill` showing Shopper, Curator, Administrator at
  once, in place of the dropdown that showed only whichever was already
  active. The dashboards' figures follow the boards' composition too: a lead
  figure on the primary container with the supporting counts smaller beside it
  (`WorkspaceMetricBoard`), rather than a Wrap of equals with accent stripes.
  Outbound taps lead the reach panel and settled commission leads the earnings
  panel — the two figures those panels exist for. The click ranking became a
  grouped card with hairlines instead of loose lines of text.
- **The product editor's two exits float.** Save draft and Submit for review
  left the middle of a long form for a dock over it, on the same shape as the
  product page's. The app bar carries the product's own name and its status
  pill, so the form no longer opens by repeating both.

The related products under a product became a rail rather than a second grid,
which is how the boards draw them — a sideways glance, not a second page of
results. `ProductRail` had two placement strings baked in, so it now takes
them, and the campaign that brought a shopper to a product travels through the
rail exactly as it travelled through the grid.

Not done, and deliberately, with the reason in each case:

- **The workspace's three content tabs.** The boards tab a workspace into
  Overview, Tools, and Queue. Lookta's workspace sections are *routes*, not
  tabs, so the destination list stays the navigation surface and no tab strip
  was invented to sit above it.
- **The filled text-field shape.** The boards draw fields with 16-pixel top
  corners, 4-pixel bottom, and an underline that thickens on focus; the
  migrated theme uses a fully rounded outline. That is one line of
  `inputDecorationTheme`, which belongs with the theme work rather than here.
- **The trust indicators as a progress card.** The boards show positive
  feedback as a filled card with a bar and the rest as stat tiles, and carry
  three signals where Lookta carries four. The chips state all four with a
  colour per kind and the marketplace rating fused to its sample size, which
  is a deliberate anti-misleading rule this pass would not silently undo.
- **The editor's media strip.** The boards show a row of 104-pixel tiles with
  a dashed add square. Lookta's gallery is a keyboard- and screen-reader
  operable list carrying hero, hide, crop, and reorder per image; the strip
  cannot express any of them.

**12 August 2026 — six reported defects, and the one thing three of them
shared**

Field reports rather than a phase. Three of the six turned out to be the same
mistake made in three places: a surface asking a person for something it could
work out, or could not act on.

- **A new category no longer asks for its own address.** The slug field is
  gone from the create dialog and derived from the English name — the one
  already written in the alphabet a URL is made of — with `uniqueSlug`
  settling a collision before the write instead of the unique index refusing
  it afterwards. It stays on the edit dialog, where an existing public URL is
  a thing to preserve deliberately. The derived address is shown under the
  English name rather than hidden.
- **The emoji picker offers all of Unicode.** `package:unicode_emojis`
  (MIT, pure data, no UI) supplies ~1,900 base emoji in nine categories built
  once and cached; Lookta's curated shortlist stays first, as "Suggested",
  because its editorial keywords — "sale", "shipping", "premium" — are ones
  no Unicode name carries. Skin-tone variations and superseded spellings are
  left out: they multiply the set for a distinction a category badge cannot
  express.
- **The picker's overflow was a measurement, not a layout.** The grid was
  sized at half the *screen* while the keyboard the search field autofocuses
  covered the bottom third. It now budgets what the keyboard leaves behind
  and the grid is `Flexible`, so the column gives way rather than overflows;
  the flat `Wrap` inside a `ListView` became sliver grids, because a `Wrap`
  lays out every child and two thousand is not a hundred. Covered by a test
  that pumps a 320px keyboard onto a 640px screen.
- **Assisted field drafting takes more than one URL.** The field was
  `TextInputType.url`, whose keyboard has no return key — its action is Go,
  which submitted instead of starting line two, in a field whose entire input
  format is one URL per line.
- **A product can be moved to the category it belonged in** (`save_product_draft`
  now reads `category_id`). The active template is resolved from the category
  the product moves *to*, so the delete already standing in that function
  drops every answer belonging to the template it is leaving: the
  specification structure moves with the product. Who may do it needed no new
  rule — `can_edit_product` already says a curator may change their own draft
  or a returned one and an administrator may change anything. The editor sends
  the move on its own, after saving, because a patch carrying both a new
  category and answers written against the old template is refused by the very
  check that makes specifications trustworthy.
- **A template activated after the import no longer refuses the submission.**
  The reported sequence: the editor is open on a product whose category has no
  live template, an administrator activates one, and Submit saves — which
  adopts the new template — then submits, and is refused for specifications
  the editor had never shown anybody while the panel above still said there
  was no template. The save now stands on its own when the template moves
  under it, and the reload it forces shows what is being asked.
- **AliExpress opens in its own task.** `url_launcher` calls
  `Activity.startActivity` with no flags, so the AliExpress activity was
  pushed onto Lookta's back stack: one Recents entry, Lookta's name on the
  task, and back returning to the catalogue. Lookta's own
  `android:taskAffinity=""` meant nothing separated them either. A method
  channel adds `FLAG_ACTIVITY_NEW_TASK` (never `MULTIPLE_TASK` — a second
  link joins the AliExpress task rather than stacking one per product) and
  keeps `REQUIRE_NON_BROWSER` for the first attempt, with `url_launcher` still
  the fallback and the only path on every other platform.
- **Verified live**, in rolled-back transactions against the linked project:
  a product moved to a second category adopted that category's template,
  dropped the answer recorded against the outgoing one, and advanced its
  revision; a malformed `category_id` was refused as `22023` rather than
  reaching the cast.
- `dart analyze`: passed. `dart format`: no changes. `flutter test`: 953
  passed. `supabase db push`: `20260819090000` applied.

**Not changed: `nitro_http`.** Evaluated at the same time and not adopted —
see the decision below.

**11 August 2026 — both clients draw the same authored layout (decision 36,
phase 6 of six — complete)**

The React catalogue now renders the published layout, and the collapse rule
exists twice without being written twice.

- **The rule is not in the stylesheet.** CSS could express the collapse in
  media queries on its own, and that is exactly what would drift — the rule
  would live somewhere nothing tests. Every span is computed by
  `web/lib/homepage-grid.ts`, emitted as three custom properties, and the media
  queries only choose which one applies. Both implementations read
  `contracts/homepage_grid_vectors.json`: eight assertions each, including the
  two properties the vectors cannot state — that collapsing never inverts two
  spans, and that a full row measures exactly the row.
- **The same RPC serves both**, which is what made the server side of this
  free: `home_sections_locale` was already the one function
  `supabase_discovery_repository.dart` and `web/lib/catalog.ts` both called. It
  now takes the shopper's country in both.
- **The same refusals, restated in the second renderer.** A carousel is a rail
  until its animation exists; an unrecognised presentation is a rail too; a
  marquee does not scroll; and the scrim behind overlaid text is unconditional
  and uses a logical gradient direction, mirrored for Arabic.
- **An unauthored Home changes nothing.** `HomeGrid` renders null on an empty
  layout, so the catalogue keeps the editorial sections it has always had.
- **Verified live**, in a rolled-back transaction: a four-block layout using
  banner, tile, list and rail, with accent, text scale, overlay, emphasis,
  aspect, focal point and `show_view_all` all set, saved → published → read
  back to `anon` with every style key intact.
- `web/npm run check`: passed. `web/npm test`: 16 passed. `web/npm run build`:
  passed. `dart analyze lib test integration_test`: passed. `dart format`: no
  changes. `flutter test`: 940 passed.

**Decision 36 is complete.** Six phases: tables and revisions; the grid and its
collapse rule; edit mode for pointer and touch; the properties surface and the
style vocabulary; the remaining presentations, revisions and the retirement of
`/admin/homepage`; and web parity. Home is composed on Home, by an
administrator who may be holding a phone, per market, behind a draft nobody
sees until it is published.


**11 August 2026 — the whole vocabulary, and the console page that composed
Home is retired (decision 36, phases 4 and 5 of six)**

- **The style vocabulary is validated in the database, not only in the
  editor.** `private.homepage_style_is_valid` refuses any key it does not know
  and any value outside its set, and backs a check constraint — so a script, a
  future client, or a revision restored from a build that allowed more are all
  refused at the boundary that stores the row. Verified live: a hex colour, a
  pixel length, an unknown value and a wrong type are each rejected; every one
  of the eleven keys accepts its whole set.
- **The rule that buys the freedom: every value is an enum resolving through
  the theme — never a colour, never a length.** Because no author can type a
  colour, contrast cannot be authored wrong; because no author can type a
  length, nothing breaks in Arabic, in dark mode, at a large text scale, or on
  a narrow phone. A test asserts no emittable value parses as a hex or a
  measurement, which is the property the whole design rests on.
- **One contrast failure is not authorable at all.** White type on a
  photograph nobody chose for its legibility is the thing a palette cannot
  prevent, so `effectiveOverlay` refuses to return `none` under a title that
  sits on the image, and the control offering it is disabled with the reason
  stated.
- **`contracts/homepage_style_vocabulary.json` holds the two copies
  together**, the same way the block matrix already does: generated from the
  validator, verified against it live, and asserted in Dart. Without it the
  first symptom of a drift is a block an administrator styled and then could
  not save.
- **A regression the tests caught, and it would have been permanent.** Adding
  `style` made the block payload nested, and `_sameBlock` compared it with
  `mapEquals`, which is shallow — so every block differed from itself. The
  editor would have claimed unsaved work forever and grown the undo stack on
  edits that changed nothing. Now compared through `jsonEncode`.
- **Two layout bugs, also caught by tests.** `_BlockArtwork` put a fixed-height
  image above a title in a Column, which overflowed anything that bounded it —
  the row span is the height of the *whole* block, so a title below now takes
  its share from the artwork. And the edit canvas was forcing every block to
  the placeholder's exact height with `Positioned.fill`; the placeholder is a
  floor, not a cage.
- **The remaining four presentations.** Spotlight and marquee are their own
  shapes; list is the answer for a narrow block that still has to say what is
  in it, because a grid at four columns gives a card eighty points and no
  title. A carousel renders as a rail until its animation exists — the same
  content and the same gesture without the timer, which is honest rather than
  absent. A marquee does **not** scroll: moving text is unreadable to some
  people and `prefers-reduced-motion` would disable it for others, leaving a
  design that only works for part of the audience.
- **Targets, titles, scheduling, markets and revisions.** One repository read
  serves six pickers, because the picker needs two strings from each of six
  unrelated tables. Scheduling is per block rather than per layout, so a
  Ramadan banner expires without anyone republishing the page around it.
  Switching market discards unsaved work and asks first — a draft belongs to
  one market. Restoring a revision copies it into the draft and is undoable,
  and deliberately never publishes.
- **`/admin/homepage` is retired.** The route is kept rather than deleted so a
  bookmark lands somewhere that explains itself instead of on a 404 that reads
  like the feature was removed.
- `dart analyze lib test integration_test`: passed. `dart format`: no changes.
  `flutter test`: 940 passed.

**11 August 2026 — Home becomes something you arrange (decision 36, phase 3 of
six)**

Edit mode: an overlay on the real Home with handles on it, for a pointer and
for a thumb. The largest single piece of UI work in this project so far, and
the phase where the feature becomes real.

- **The logic is in a controller with no widgets near it.** What a drop does,
  what a resize snaps to, what undo restores — all of it is arithmetic over an
  immutable list, so twenty-four tests cover the rules without pumping a
  canvas. Undo is free rather than clever: blocks are immutable, so a past
  state is just a past list, and every editing method funnels through one
  `_apply` that cannot be forgotten for a new one.
- **Dirtiness is compared by content, not tracked as a flag**, so an edit and
  its undo leave the editor genuinely clean instead of merely claiming unsaved
  work. Blocks are compared through `toJson`, because two blocks that
  serialize the same *are* the same edit.
- **One resize rule, two controls.** The pointer grip snaps to the same set of
  fractions the touch chips offer, so a layout reached by dragging and one
  reached by tapping are reachable from each other. The grip appears only on a
  platform with a pointer and is never the only way to a width.
- **A tie in the snapping rule was accidental and is now deliberate.** A span
  of five is equally far from four and six; it resolves to the wider, so a drag
  that lands exactly between two stops commits to its own direction. It had
  been falling out of the iteration order of the choice list, where reordering
  that list would have silently reversed it.
- **A drag handle rather than a long press**, which is a change from the
  proposal and a better one: Home scrolls, and long-press-to-drag fights the
  scroll it sits inside. A 44-point handle drags immediately on both input
  models, cannot be triggered by accident, and is one code path. Edge
  auto-scroll is implemented by hand because `Draggable` does not scroll its
  ancestor — without it a phone could only reorder within one screenful.
- **Two real bugs found by the widget tests before anyone saw them.** A
  `Spacer` inside a `Wrap` threw on every build of the edit bar. And more
  seriously: edit mode deliberately loads no products, so the presentations
  *made* of products — rail, grid, list — rendered nothing, leaving their
  chrome with no height and **no way to tap it**. An administrator could see a
  rail on the canvas and neither open nor delete it. Every block now draws a
  labelled floor first, and the shopper-facing widget paints over it.
- **The second copy of the compatibility matrix is now held to the first.**
  `contracts/homepage_block_matrix.json` was generated from
  `private.homepage_presentation_allowed` and a test asserts the Dart map
  matches it pair for pair. Without that, the first symptom of a drift would be
  an administrator picking a look the database then refuses.
- **Publishing saves first, deliberately.** Publishing promotes whatever the
  draft *row* holds, so publishing without saving would ship the last saved
  layout and leave the administrator looking at edits that silently did not go
  out.
- **Editing targets the default layout, not the administrator's own market.**
  Passing a country here would fork the Gulf Home away from the default the
  first time anyone saved. Choosing a market is a picker and belongs with the
  properties surface.
- **Verified live** in a rolled-back transaction: the exact JSON
  `HomepageDraftBlock.toJson()` emits — no `sort_order`, no null targets,
  `translations` only where an English title was typed — saved, published, and
  read back with positions derived from array order and the English title
  resolving.
- `dart analyze lib test integration_test`: passed. `dart format`: no changes.
  `flutter test`: 931 passed, 33 of them new.

**11 August 2026 — Home starts looking like a layout (decision 36, phase 2 of
six)**

The grid renderer, the collapse rule, and the first four presentations. Home
composed from `homepage_sections` still renders exactly as it did, because a
layout written before blocks existed *is* a column of full-width rails and now
says so in the data rather than by omission.

- **The collapse rule is a pure function in a domain library with no widgets in
  it**, and its vectors live in `contracts/homepage_grid_vectors.json` rather
  than in the test file. That is the whole point: the React catalogue renders
  the same authored layout in phase 6, and the one thing two renderers must
  never do is disagree about how wide a block is. Both implementations fail the
  same file or neither does.
- **Two properties are tested that the vectors cannot state.** Collapsing never
  inverts two spans — a block authored wider than another must never render
  narrower, which is easy to break by "improving" one branch — and a full row of
  blocks measures exactly the row, because gaps belong to a spanning block
  rather than being lost at its edges. The second is the difference between a
  grid that looks aligned and one that looks almost aligned.
- **Four presentations: tile, rail, grid, banner.** A rail ignores its authored
  span and always takes the whole row; a horizontal scroller inside a
  half-width box costs the shopper both scroll axes. Tile and banner carry
  their title over the artwork behind a directional scrim — the one contrast
  failure the theme cannot prevent on its own, since nobody chose that
  photograph for its legibility.
- **An unknown presentation renders as a rail rather than as a gap.** The
  vocabulary grows server-side before a client ships, so `spotlight` reaching
  this build shows its products plainly instead of nothing at all.
- **The matrix caught its first real mistake during verification.** A
  `query` block asked to render as a `tile` was refused by
  `homepage_blocks_presentation_allowed` — correctly, because a query has no
  artwork of its own. That was my test data being wrong, not the constraint,
  which is exactly the order those two should fail in.
- **Verified live end to end**, in a rolled-back transaction: a four-block
  layout mixing banner, tile, grid and rail at spans 12/6/6/12 saved,
  published, and read back to an `anon` shopper with `kind`, `presentation`,
  `column_span`, `row_span` and `destination` all resolving. The query rail
  correctly carries no destination — there is no canonical page to "view all"
  of a sort order.
- `dart analyze lib test integration_test`: passed. `dart format`: no changes.
  `flutter test`: 898 passed, 17 of them new.

**11 August 2026 — Home gets tables that can hold a layout (decision 36,
phase 1 of six)**

Nothing user-facing changes in this pass. That is the deliverable: Home renders
exactly what it rendered before and is served from new tables, so every later
phase builds on a read path that has already been exercised.

- **Two tables, and the indexes are the interesting part.**
  `homepage_layouts` carries `owner_id` and `country_code`, both nullable, both
  present now for reasons that only bite later — a curator surface and a
  per-market Home. The unique index that keeps one draft and one published
  layout per surface per market **coalesces both**, because Postgres treats two
  nulls as distinct: without it the default Home could quietly acquire a second
  draft and neither row would be wrong. `homepage_blocks` holds the two axes,
  the twelve-column span, seven possible targets and a `style` object.
- **Three check constraints, each refusing a different mistake.** Exactly one
  target; that target is the one `source_kind` names; and the presentation is
  one the source allows, via `private.homepage_presentation_allowed` — an
  immutable function, because a check constraint may only call one. Verified
  live in a rolled-back transaction: two targets, a mismatched kind, a tile of
  a query, a span of 13 and a second draft were each refused, and a valid block
  accepted.
- **The write surface is three functions and nothing else.**
  `save_homepage_draft` replaces the whole draft in one transaction and takes
  position from array order rather than a client-supplied `sort_order`;
  `publish_homepage_layout` archives, promotes and re-clones a draft
  atomically, so there is never a moment with no published layout for a shopper
  to land on; `restore_homepage_layout` copies an archived revision over the
  draft and deliberately does **not** publish. All three are
  `assert_administrator` first.
- **The read resolves country → default → trending.** `home_sections_locale`
  gained `p_country_code` and `p_layout_id` and was dropped and recreated
  rather than overloaded — a second function differing only by defaulted
  trailing arguments is what made `product_detail_locale` ambiguous for every
  two-argument caller, and that mistake is recorded above precisely so it is
  not made twice. A market nobody has authored still gets the default layout,
  and a catalogue with no layout at all still gets `trending`, which is what
  Home has been showing all along: `homepage_sections` is **empty**, so the
  migration's backfill correctly produced an empty published layout.
- **The draft is not readable by a shopper, and this took two attempts to
  prove.** The first test overrode `private.is_administrator()` to return true
  and then switched to the `anon` role — but a `security definer` function
  returning a literal answers "administrator" for anon too, so it defeated both
  the function's gate and the row-level security behind it and proved nothing.
  Re-run with the real authority restored *before* the anon read: an
  administrator previewing the draft saw 1 block, a shopper saw the published
  2, a shopper passing the draft's own identifier still saw 2, and `anon`
  selected 0 draft rows at all. Recorded because the invalid version looked
  exactly like a pass.
- **Dart passes the shipping country**, so changing where a shopper ships to
  recomposes Home rather than only reconverting its prices.
- `dart analyze lib test integration_test`: passed. `dart format`: no changes.
  `flutter test`: 881 passed. `deno test supabase/functions/_shared`: 61
  passed. `web/npm run check`: passed. Three migrations pushed to
  `bblputvpaalqekxxican`. Migration history had drifted — two changes applied
  through the MCP under generated versions, with the matching local files never
  recorded — and was repaired before pushing; both were idempotent
  `create or replace` definitions, so re-applying them changed nothing.
  `database.types.ts` regenerated, and the three hand-maintained nullable
  arguments on `write_provider_grant` restored, as the comment beside them
  instructs.

**11 August 2026 — every Arabic category asked for the same address, and the
image model was never an image model**

Six reported defects. Two of them were the same class of mistake made twice: a
value that looked configured and could not possibly work.

- **"The image provider returned no image."** Not a parsing failure and not a
  missing key. `private.provider_configs` had `ai_image.model_name` set to
  `gemini-3.6-flash` — a **text** model. It can only ever answer with prose, so
  the adapter's "no image" refusal was literally correct and told nobody
  anything. Confirmed against the live key: text completions succeed, and every
  image-capable Gemini model (`gemini-2.5-flash-image`, `gemini-3-pro-image`,
  `gemini-3.1-flash-image`) answers **429 with a free-tier limit of 0**. Image
  generation is not on the free tier at all, so this needs billing on the Google
  AI project *and* a model change; neither is a code fix. Three code faults were
  found while confirming it and are fixed: the adapter scanned only
  `message.content`, while Gemini's OpenAI-compatible layer and OpenRouter both
  return generated images in a sibling `message.images` array; it asked for
  `modalities: ["image"]` rather than text *and* image; and it flattened every
  upstream failure into one sentence, so a quota exhaustion and a refusal read
  identically. The refusal now names the model and points at `/admin/ai`, and
  quotes the vendor's own status and message.
- **Adding a second category refused with "the backend rejected these values".**
  `slugify` stripped every non-`[a-z0-9]` character, so *every* Arabic name
  reduced to the empty string and took the `item` fallback. The live table
  proves it: one row, `المنزل`, slug `item`. The second Arabic category
  therefore violated the unique index — reported as a validation failure about
  values with nothing wrong with them, and the slug field was hidden on create,
  so the colliding value was never on screen. Arabic is now romanized, the
  generated slug is made unique against its siblings before the write, the field
  is shown when creating, and a taken address is named in place with Save
  disabled.
- **Deleting a category in use said only that it could not be done.** Four
  tables reference `categories` with `on delete restrict`, and `23503` fell
  through the failure map to `unavailable`. Dependents are now counted *before*
  the delete is offered, and a blocked delete names each one — products,
  templates, subcategories, homepage sections — with what to do about it, and
  points out that hiding is what was usually wanted. `AppFailureCode` gained
  `duplicate` and `inUse` so the two rule violations stop borrowing advice
  written for malformed values.
- **The gallery's ordering arrows.** Replaced by a drag handle, which is what
  freed the width: star, crop, AI edit and hide now sit on one line. The hero
  star fills amber when it is the hero and keeps that colour while disabled —
  it is unpressable *because* it is already chosen, and dimming it said the
  opposite. The caption still states "Hero image" in words, so nothing is
  carried by colour alone.
- **Symbol fields.** One searchable emoji picker, keyworded rather than
  Unicode-named so "delivery" finds the truck, used by the category dialog.
- **Studio rails and the discovery import bar.** The rail was 286/220 for
  labels like "Promotion calendar"; it is 340/272 and wraps rather than
  ellipses. The discovery category and import button were below every candidate
  row — the only way to finish the task sat at the bottom of an arbitrarily long
  page — and are now a floating bar over the scroll, with the import state
  hoisted to the page that owns the selection.
- `dart analyze lib test integration_test`: passed. `dart format`: no changes.
  `flutter test`: 881 passed. `deno test supabase/functions/_shared`: 61 passed.
  `image-edit` deployed to `bblputvpaalqekxxican`.

**11 August 2026 — the back button was never asked, and three products told
the whole variant story**

Nine reported defects, and two of them were not what they looked like.

- **Back closing the app from a console or Studio subpage.** Two previous
  attempts fixed `popRoute`, and `popRoute` was never called. Since Android 13
  the platform routes the gesture into Flutter only while the framework has
  claimed it via `SystemNavigator.setFrameworkHandlesBack`, and every shell
  here puts its `PopScope` *above* a nested navigator holding one page. That
  navigator cannot pop and hosts no `PopScope`, so it announced "nothing to
  handle"; `Navigator`'s own listener forwards that unchanged while the root
  also cannot pop, and the last word Android heard was `false`. Proved by
  spying on the platform channel: the claim sequence ended `…, false`. Fixed
  at the one place that owns the signal — `MaterialApp.router`'s
  `onNavigationNotification` — and pinned by a test that fails on the old code
  with `Actual: <false>`. **The shopper shell had the same latent fault**, so
  its "ask before leaving" dialog was dead on the same devices.
- **"Unsupported image type" on every AI image edit.** Not an image problem.
  `downloadImage` sent `accept: image/avif,…` and `ae01.alicdn.com`
  content-negotiates on it, answering `content-type: image/avif` for a `.jpg`
  address — which the three-type allowlist then refused. Confirmed against the
  live CDN: the same URL returns `image/avif`, `image/webp` or `image/jpeg`
  depending only on what is asked for. The header no longer requests a type
  the deployment cannot use, and the file's own signature decides when a CDN
  mislabels the transfer.
- **Variant pictures.** The extraction was correct all along; the *data* told
  the story. Of four products, the only one with per-option photographs
  (soundcore, 3/3) is `unpublished`, and both approved products have none: the
  intel mini-PC's SKUs carry no `sku_image` at all — verified in the frozen
  snapshot — and the UGREEN headphones have **no options whatsoever**, because
  they were imported while the Dropshipping grant was lapsed. That is the real
  and previously unfixable gap: `create_product_draft` writes
  `product_variants` once, `dsCatalog` swallows every provider failure into the
  empty catalogue, and `update_product_draft` refuses to carry a label, price
  or image from a client. So there was no path back. `ali-refresh-variants`
  plus `replace_product_variants` is that path; it reconciles on the
  provider's own `source_variant_id` so `price_variant_id` survives, and never
  touches `translated_labels`. Verified live against the UGREEN product —
  added, updated in place with a new image and price, removed a withdrawn
  option, and kept the curator's Arabic through the update — then the probe
  rows and the price columns the trigger recomputed from them were removed.
- **The duplicate slug.** `products` is unique on both `slug` and
  `ali_product_id`, and the slug ends in the identifier, so a re-import
  violates both and Postgres named a column. The soundcore product was already
  there, `unpublished` — invisible to a catalogue search, which is why the
  error read as nonsense. `create_product_draft` now finds the collision
  first, through row-level security so it can see a product the caller cannot,
  and returns the existing draft's identifier only when the caller owns it.
- **Both languages and the template in one pass.** The source arrives in
  English; drafting Arabic alone meant English was produced by translating
  *back* from that draft — two calls to reach an English worse than the
  seller's own words. `draft_product` now answers both, plus `specs` keyed by
  `field_key`, given the template's fields and the attributes the import
  already froze. `resolveSuggestedSpecs` is the strict gate between a model's
  output and a published claim.
- **Deep links.** `lookta://` for the AliExpress grant callback, which needs no
  origin and no certificate, plus the App Links half. Android hands over the
  intent's whole URI, so `inboundDestination` reduces it and refuses anything
  that is not ours — an AliExpress link most of all. The code is prefilled,
  never exchanged: arriving at a URL is not consent.

**Both surfaces are deployed and verified.** Both migrations are applied, and
the five Edge Functions — `image-edit`, `media-health`, `ai-assist`,
`translation`, and the new `ali-refresh-variants` — are `ACTIVE`, taking the
deployed count from eighteen to nineteen. Verified the way the 11 August entry
below established: each bundle was downloaded and diffed against the working
tree, and every runtime file is byte-identical. `database.types.ts` is absent
from all of them, which is correct and is the same trap that hid a drift
before — it is a type-only import the bundler strips, so no bundle can ever
attest to it.

The CLI needed `supabase login` first; it answered `Access token not provided`
until then, and the MCP deploy path is not an alternative because it cannot
carry the 103 KB types file. Worth knowing before the next deploy.

**11 August 2026 — eight functions were running code the tree had replaced**

No migration. All 57 were already applied and nothing was pending; the drift
was entirely on the other half of the backend, which this plan has never had a
way to check. **Eight of the eighteen Edge Functions were serving code older
than the working tree**, and one of them had been for thirteen days.

- **Neither timestamps nor commit dates could settle it, and both nearly lied
  in each direction.** A deploy is not a commit, so `git log` cannot say what
  is running, and three functions were deployed *minutes before* the commit
  that changed them — `ali-ds-grant` at 13:11 against a 13:15 commit — which
  reads as staleness and is not. The only honest method is to download each
  deployed bundle and diff it against the tree, and that is what was done,
  before and after. Each function must be downloaded into **its own
  directory**: every bundle carries its own copy of `_shared`, and downloading
  them into one tree overwrites that copy eighteen times.
- **`ali-ingest` was the one with a shopper-visible consequence.** Last
  deployed 29 July, it missed both 7 August changes. `avg_evaluation_rating`
  and `evaluation_count` were never sent to `create_product_draft`, so the
  buyers' rating shipped as a migration, a column, a read model and a screen —
  and a null. The plan recorded that work as done on 7 August and it was, in
  every place except the one that runs. The second miss is the title fallback:
  a product outside the affiliate feed returns an empty affiliate reply, so
  the import arrived with no title at all and told the curator the provider
  had not returned one.
- **The other seven were behaviour-neutral, which is why nothing reported
  them.** Additive helpers their callers never call (`findProviderValue` in
  `aliexpress.ts` for `affiliate-link` and `ali-promotion`,
  `authorizationUrl`/`authorizationCodeFrom` in `aliexpress_ds.ts` for
  `ali-live` and `ali-sync`), the `readEnv` move from `ai_text.ts` to `env.ts`
  behind `ai-assist`, `image-edit` and `translation`, and a comment on
  `fx-refresh`. Only one carried a real change — `explain_opportunity`'s
  widened output shape — and that path no longer runs through the function at
  all, since `aiRepositoryProvider` returns `FirebaseAiRepository`. All nine
  were deployed anyway: a bundle that merely *matches* is worth more than an
  argument about which differences are safe.
- **`database.types.ts` had drifted again, and the reason it went unnoticed is
  structural.** It was missing `price_display`, `price_variant_id`,
  `variant_price_low`/`_high` and the `price_display_mode` enum — the three
  7 August price migrations, all deployed. The file is a **type-only import,
  so the bundler strips it**: no deployed bundle contains it, nothing
  downstream ever compiles against a stale copy, and no gate fails. That is
  also why regenerating it required no redeploy. Regenerated with the three
  `write_provider_grant` widenings re-applied by hand, exactly as the README
  says they must be.
- **A committed formatting break would have failed CI.**
  `ali-ingest/index_test.ts` had unwrapped imports on `main` since 7 August;
  `npx deno fmt --check supabase/functions` is one of the five CI jobs.
- **Verified after, not assumed.** All eighteen bundles re-downloaded and
  diffed byte for byte against the tree: in sync, every one. Eighteen frozen
  type checks, `fmt --check`, `lint`, and 104 Deno tests pass. `verify_jwt`
  is unchanged on all eighteen and still matches `config.toml`
  function-for-function, which matters because four of them are public. The
  three public functions were probed live and each reached its own validation
  refusal rather than a boot error. Security advisors re-run unchanged: the
  pre-existing accepted `security definer` class and the leaked-password
  console toggle.

**10 August 2026 — the only table nothing was allowed to delete from**

One migration, `20260814090000`, **applied to `bblputvpaalqekxxican`** and run
live. Phase 10's last unwritten schedule — the one this plan has carried as
"cleanup has no processor at all" since the job list was written.

- **The evidence was in the table sizes, not in the backlog.** `job_runs` held
  **1,723 rows and 1.8 MB and was the largest relation in the database**,
  against a catalogue of three products, growing by about 345 rows a day since
  the dispatcher landed on 6 August. Nothing had ever deleted a row from it.
  The two caches are the same defect in slower motion: every read of
  `product_live_cache` and `affiliate_link_cache` filters on `expires_at`, so
  a row past it is unreachable by every caller and permanent by default.
- **The list of tables it refuses to touch is longer than the list it prunes,
  and that is the honest proportion.** Audit events, affiliate clicks and
  orders, product and page events, the two delivery deduplication tables,
  provider snapshots and observations, and shopper notifications are each
  named in the function body with the reason. Two of those are worth stating
  here because deleting them looks harmless and is not: a
  `saved_search_deliveries` row is a deduplication key, so removing it does
  not free space, it **re-notifies a shopper** about something they were
  already told; and `ali_product_observations` is what A4's growth column
  reads, which needs two observations to say anything at all.
- **It answers with a breakdown rather than a count, and that changed the
  dispatcher.** Six processors return one integer, which is right for them.
  This one acts on four tables, and "6 rows deleted" without saying from
  where is the least useful thing a screen could report about a job whose
  work is deletion. `run_scheduled_job` now publishes the processor's own
  object as the run's `cursor_state`, and `reports` names which shape the row
  carries. A run that raises sets it back to null: a partial breakdown would
  describe work the failed subtransaction had just rolled back.
- **The run-history rule was rehearsed against synthetic rows, because the
  live data could not exercise it.** The first live rehearsal deleted 3 + 3
  cache rows and **zero** job runs — nothing is 30 days old yet — so the rule
  that matters most would have shipped unproven. Sixty planted rows inside a
  rolled-back transaction settled it: 50 of 55 old clean runs kept by the
  per-job floor, a 200-day clean run past the floor deleted, a 400-day
  **failed** run past the floor deleted, a 100-day failed run kept, and a
  120-day run that succeeded while counting three per-item failures kept.
  That last one is the important agreement: the rows retention protects are
  exactly the rows `JobRun.needsAttention` marks, so the screen and the timer
  cannot disagree about which run is worth keeping.
- **A run that never finished is kept unconditionally.** `JobRun.isStalled`
  surfaces exactly that row, and deleting it would erase the evidence that
  something started and stopped answering.
- **`system_health` would have gone red on its own first run.** Its
  expected-schedule check is two-sided — it fails on a schedule this build
  does not expect as well as on one it expects and cannot find — so adding a
  cron entry without updating the list turns the check red. The list moved
  into `private.expected_cron_jobs()` so the next schedule is a three-line
  change. Verified live as an administrator: `All 8 expected schedules exist
  and are active`, with `cron_execution` reporting the new one
  **unmeasurable** rather than failed, which is the "has never fired, so
  there is nothing to compare against yet" branch working as written.
- **This is the only migration in the repository that patches a function
  instead of replacing it.** `system_health` changes by exactly one line, and
  re-emitting its 700-line body to say so would have put a second copy of
  every check in the tree to rot against the first. The patch reads the
  definition the database holds, and refuses every way it could be wrong: it
  raises if the function is missing, raises if the literal it expects is
  absent, and returns unchanged if already applied.
- **The MCP version-stamp defect recurred, exactly as this plan warned.**
  `apply_migration` recorded the migration as `20260810082232` — the wall
  clock — rather than `20260814090000`, which would have placed it behind
  twelve applied migrations and made `supabase db push` re-run it. Corrected
  by hand in `schema_migrations`, the same repair D6 needed. The CLI could
  not be used instead: `supabase db push` on this host answers
  `Access token not provided`.
- **The live run deleted 6 rows and nothing else moved.** 3 expired
  `product_live_cache` rows, 3 expired `affiliate_link_cache` rows, 0 job
  runs, with `audit_events` at 20, `affiliate_clicks` at 4, `product_events`
  at 14 and `page_events` at 25 before and after. Security advisors re-run
  clean: only the pre-existing accepted `security definer` class and the
  leaked-password console toggle, with neither new function listed —
  `process_data_retention` is `service_role` only and
  `private.expected_cron_jobs` is revoked from every API role, explicitly,
  because a first `create function` takes PostgreSQL's `execute to PUBLIC`
  default and that is the drift migration `20260811090000` had to fix in
  three functions.

**10 August 2026 — two journeys had been failing on `main` since the 7th**

No migration. Found while verifying the tree before starting the work above,
and worth recording as its own entry because of how it hid.

- **The claim "all 813 tests pass" was three days stale.** `curator studio
  submission is refused until the editorial fields are written` and `a
  returned product is repaired and resubmitted` both failed on the exact
  assertion that the editor stays open and says the product is locked.
- **The journey was asserting the defect, not the fix.** Field report item 4
  (commit `c908a0a`) changed submission to close the editor, because a
  submitted product is no longer its curator's to write and staying on it
  left the curator holding a form whose Save had quietly stopped working.
  The journey was written against the old behaviour and never updated, so the
  two tests started failing the moment the fix shipped and stayed that way.
- **Leaving is now the assertion.** `_submit` checks that the editor is gone —
  no submit control, no source-evidence panel — and that the product's own
  list shows it pending. The `_editorLocked` constant is deleted rather than
  left unused, so nothing invites a future reader to assert it again.

**7 August 2026 — a product that sells options does not have a price**

Three migrations, `20260813100000`, `20260813110000` and `20260813120000`,
**applied to `bblputvpaalqekxxican`**. Field-report item 11, and the answer to
item 12, which turned out not to be a code question at all.

- **The report said "the editor does not fetch the price", and the database
  agreed.** Both multi-variant products carried `price_amount` null while their
  options carried real money: six colours from 194.31 to 309.17, and three
  colours flat at 75.94. The affiliate reply priced neither, and `ali-ingest`'s
  Dropshipping fallback only ever reached `variants[0].price_amount` — the
  first option's price, which is not the product's.
- **So the headline is derived rather than typed.** `variant_price_low` and
  `variant_price_high` record the spread; `price_display` decides which single
  number `price_amount` carries. That column is what every card, filter, sort
  and discovery score already reads, so nothing downstream had to learn a new
  shape — the backfill alone gave two products a price they had never had.
- **`private.refresh_product_price` is a no-op for a product with no priced
  option.** This is the load-bearing line in the whole change: without the early
  return it would have blanked the price of most of the catalogue with a null
  derived from an empty set. A curator's or a provider's own figure is the only
  thing known about a product without variants and must survive.
- **Pinning an option falls back rather than failing.** `price_variant_id` is
  `on delete set null`, so a pinned option that a seller retires would otherwise
  take the product's price with it; the recompute falls to the low instead.
  Rehearsed against the live project inside a rolled-back transaction: average
  resolved to 243.78, pinning resolved to 309.17, deleting the pinned option
  fell back to 194.31, and the rollback left all six variants in place.
- **The columns are named for their provenance on purpose.** `price_low` and
  `price_high` were already sort-key names in `public_product_search`, and two
  different things called the same thing in one schema is how the next reader
  loses an afternoon.
- **The spread is published only where it is real.** `product_detail_locale`
  returns null bounds when every option costs the same — that product has a
  price, not a range, and "76 – 76" would invent a choice the shopper does not
  have. The client refuses a degenerate or inverted pair as well, so the two
  renderers cannot disagree if a future read model stops being careful.
- **Widening the RPC was checked, not assumed.** `rejectUnknownFields` guards
  the Edge Function envelopes; the detail model reads the keys it knows and
  ignores the rest, so an unpatched client is unaffected rather than broken —
  the opposite of the `AliIngestTrust` trap recorded on 7 August.
- **The currency mark is repeated on both ends of the range.** It reads as
  redundant in English and is not: this renders right-to-left too, where a
  single mark shared across a dash attaches to whichever end the direction
  happens to put last. `moneySpans` is shared rather than copied, because for
  SAR the symbol is a literal `#` in any font but its own.
- **Item 12 needed no code.** Both the shopper's option card and the curator's
  variant row already render `image_url`. The reason none was visible: the one
  *approved* multi-variant product has six options and zero provider images,
  and the one product whose options all have images is `unpublished`. The
  pipeline works; that product's source has no pictures to pull.
- **A bookkeeping fault found on the way, and fixed.** The MCP migration tool
  records what it applies under its own generated version, not the filename —
  so three migrations sat in `schema_migrations` as `20260807015225`,
  `20260807125351` and `20260807125741` while their files showed as unapplied,
  and the first of those sorted *before* migrations that had been applied days
  earlier. A fresh replay would have run them out of order. Repaired to the
  real versions; `supabase migration list` now reports 56 migrations and zero
  out of sync.

**7 August 2026 — the catalogue governance dialogs stop asking for numbers**

No migration, and the reason is worth recording: `category_translations` and
`template_field_translations` already carry `_admin_all` policies for
`authenticated`, and the blanket table grant already covers them — checked
against `pg_policies` on the live project rather than inferred from the schema
file. Items 3, 4 and 5, built by a second worker against a file split that gave
it no overlap with the wave in progress.

- **The category Save button could never be pressed.** `onPressed` was gated on
  the name being non-empty, and nothing called `setState` when the name was
  typed into — so the dialog never rebuilt and the button stayed disabled
  forever. The same bug sat in the template field dialog. This, not the
  styling, is what "does not look nice / needs more work" was describing.
- **"Parent category dropdown shows no parent" had a second, sharper cause.**
  The Add button called `_edit(context, ref, null, const [])` — an *empty*
  sibling list, always, regardless of what had loaded. A brand-new category
  therefore had no candidate parents to offer at all. Editing an existing one
  passed the real list, which is why the fault looked intermittent.
- **The slug field is gone from the create path.** `slugify()` already ran on
  submit, so asking for it was asking the operator to duplicate what the code
  was about to do anyway. It survives only when *editing*, where changing a
  live slug breaks published URLs and must stay deliberate.
- **Ordering is dragged, not typed.** `ReorderableListView` per sibling group,
  persisted in one batch. `reorderedSortOrders` is deliberately written against
  `onReorderItem` rather than the obsolete `onReorder`: Flutter's own
  documentation states that the newer callback "adjusts the newIndex parameter
  for a removed item at the oldIndex", so the classic move-down off-by-one does
  not apply — and the unit test pins exactly that case, a `0 → 1` drag, because
  it is the one the old convention would have got wrong.
- **Both dialogs are bilingual, through tables that already existed.** English
  names and labels round-trip via `category_translations` and
  `template_field_translations`. A pre-existing gap the code's own comment had
  flagged closed with them: the AI-draft path wrote only the catalogue-language
  label and now writes the English one too.
- **`is_filterable` was already a column and is now a control.** Defaulted to
  true for new fields — read as "expose it and choose sensibly", not as "force
  every field filterable", which is not something a schema flag should decide
  on an operator's behalf.
- **Field drafting can be grounded in real products.** An optional box takes one
  or more AliExpress URLs, each validated by the existing
  `extractAliExpressUri`, ingested through the unmodified `ali-ingest` client,
  and the resulting titles and provider `properties` ride into
  `suggest_template` as a new `source_products` input key. No Edge Function and
  no `ali_ingest_contract.dart` change — `ai-assist` forwards `input` to the
  model as-is, which is what let this land without the contract-first dance a
  widened response would have required. Optional rather than mandatory, so
  drafting from a category alone still works; an unreadable URL is skipped and
  counted, never blocking the rest.
- **Verified independently of the worker's report**: project-wide analyzer
  clean, 261 admin tests pass, the RLS claim checked against `pg_policies`, the
  `onReorderItem` semantics checked against the Flutter source, and every new
  string present in Arabic — zero keys missing from `app_ar.arb`.
- **Left undone, and said so**: no drag-*gesture* test, because simulating a
  `ReorderableListView` drag in `flutter_test` is fragile; the ordering maths is
  covered by pure-function tests instead.

**7 August 2026 — an image edit is a proposal until somebody accepts it**

No migration. The second half of item 7: the flow around the image editor,
rather than the 503 underneath it.

- **The old dialog asked the curator to commit to an edit they had not seen.**
  One prompt, one call, and whatever came back went straight into the gallery;
  undoing it meant finding the new row and removing it. The complaint was not
  that the dialog was ugly. It was that there was no moment between generating
  and keeping.
- **`showImageStudio` is that moment.** A full-screen surface holding the
  original and every version generated from it, a `PageView` to compare them, a
  chip strip that names each one by the instruction that produced it, and an
  accept button. The gallery does not change until a version is accepted, and
  the accepted version still never becomes hero — promoting a generated
  photograph to the one a shopper sees first stays a judgement.
- **A second instruction edits the version on screen, not the original.** That
  is what makes it a refinement rather than a restart, and it is the reason the
  composer states which version it is about: it is the one thing the picture
  alone cannot tell you, and getting it wrong costs a provider call.
- **Accepting the original is refused rather than offered.** It is already in
  the gallery, so accepting it would add a duplicate — which is also the honest
  state of a studio nobody has generated anything in yet.
- **Rejected versions stay in storage, unreferenced.** `image-edit` stages the
  object before it answers, so nothing on the client can un-upload one. Said
  plainly in the doc comment rather than left for somebody to discover in a
  bucket listing.
- **Failures are reported inside the studio, which stays open.** They used to
  land on the page behind it, so reading why an attempt failed meant closing
  the surface you would have to reopen to try again.
- **Three existing tests described the old contract and now describe the new
  one** — generating no longer commits, so the gallery assertion moved behind an
  explicit "Use this version". A fourth thing had to be fixed to make them run
  at all: the studio renders through `LooktaImage.network`, whose placeholder
  animates for as long as the image has not loaded, and in a test it never
  loads — so `pumpAndSettle` timed out on a tree working exactly as intended.
  The frames are counted out instead. 147 curator and router tests pass.

**7 August 2026 — back stops closing the app, and three silences learn to
speak**

No migration. Items 2, 6, 7, 9, 10 and 13 of the fourteen-item field report.
Four of the six turned out to be the *same* defect wearing different clothes:
something failed, and nothing said so.

- **Back closed Lookta because six pages never claimed the gesture.**
  `GoRouterDelegate.popRoute` walks the navigators innermost-first and returns
  `false` when none will handle the pop; Android reads that `false` as "close
  the app". The six record pages — `/curator/new`, `/curator/edit/:id`,
  `/curator/campaigns/:id`, `/admin/review/:id`, `/admin/templates/:id`,
  `/admin/collections/:id` — are declared outside the shell and carried no
  `PopScope` at all, relying on having been `push`ed. **`/curator/new` is also
  a rail destination**, and the rail navigates with `context.go`, which
  replaces the root stack: reaching it the ordinary way guaranteed a stack of
  one and an exit. Each route now declares the list it belongs to and falls
  back to it.
- **The shell's own `PopScope` was inside the role gate, which is a window
  where it does not exist.** `RoleGate` renders its own scaffold *instead of*
  the workspace while the server-authoritative role resolves, so back during
  that check found nothing either. `handleWorkspaceBack` moved out of
  `RoleWorkspacePage` into a function precisely so the router can wrap the gate
  in it rather than the other way round.
- **The regression test asks the platform's question, not a proxy for it.**
  `check(await router.routerDelegate.popRoute()).isTrue()` at seven locations.
  Two things had to be got right for it to mean anything: it signs in as an
  administrator, because a signed-out workspace never mounts the shell
  navigator and `popRoute` throws instead of answering; and it settles rather
  than pumping a fixed number of frames, because `go` between two shells
  reparents a global-keyed `StatefulNavigationShell` and a single pump catches
  the tree mid-move.
- **`ali-ingest` had a Dropshipping title all along and never read it.** A
  product outside the affiliate feed returns an empty `productdetail.get`
  result for a share link that resolved perfectly well, and the curator was
  told "the provider did not return a source title" — the symptom, not the
  cause. `normalizeDsCatalog` now reads `subject`, and the handler falls back
  to it. There is deliberately no description counterpart: that reply carries
  the description only as `detail`/`mobile_detail`, seller HTML `evidenceFrom`
  strips and nothing may render. `stringOrNull` exists because the provider
  returns `""` as readily as it returns nothing, and `""` would have satisfied
  a `??` and shadowed the fallback.
- **The AI image editor did nothing because both provider rows held a URL where
  a name belongs.** `provider_name` was
  `https://generativelanguage.googleapis.com/v1beta/openai/` for `ai_image` and
  `https://generativelanguage.googleapis.com` for `ai_text`; `providerBaseUrl`
  matches `^[a-z][a-z0-9_]{0,30}$` and *selects* a preset, because an
  administrator may name a provider and never an address. Both answered 503 on
  every call — confirmed in the live edge-function log, not inferred. Set to
  `google`, and `/admin/ai` is now a picker over the preset names rather than
  the free-text field that allowed the paste in the first place.
- **A generated image could never be edited twice.** `_editImage` returned
  silently when `sourceUrl` was null, which is exactly the shape of every image
  it had just generated — those carry a storage path. It now falls back to the
  resolved preview address, and an entry with neither says so instead of
  returning.
- **Submitting for review left the curator on an editor whose Save button had
  quietly stopped working.** A submitted product is no longer theirs to write.
  `_run` returns whether it actually succeeded — every early return, including
  a failed validation and a rejected write, is a reason to *stay* — and the
  editor closes only on the success.
- **The review page's source address is a link.** It was a `SelectableText` a
  reviewer had to copy and paste. It stays visible in full rather than
  collapsing to a word, because half of reviewing a link is seeing where it
  points before following it. An unusable address renders without a tap target
  rather than inside a dead one.
- **The outbound button reported a refusal as a success.** `launchUrl` returns
  `false` when the platform finds nothing to hand the link to — no exception —
  and the caller only showed its message when `hasError` was set. So the tap
  was counted, the click was attributed, and no browser opened, silently. That
  `false` is now an `AppFailure`.

**7 August 2026 — a click outlives the product it was about**

One migration, `20260813090000`, **applied to `bblputvpaalqekxxican`**. First
item of a fourteen-item field report from the product owner; this is the only
one that was a database decision rather than a screen.

- **The refusal was real, the reason for it was not.** Four products could not
  be deleted — one `approved`, one `rejected`, two `unpublished` — each blocked
  by exactly **one** `affiliate_clicks` row, and **none** with an attributed
  order. They were the owner's own taps while testing their own drafts. The
  `on delete restrict` was written to stop a delete silently destroying
  outbound attribution, which is a real thing to protect; but the choice was
  never between keeping the product and losing the history, it was between
  keeping the product and keeping the *link*.
- **So the click now records what it was about instead of only pointing at
  it.** `source_ali_product_id` and `source_product_slug` are frozen at insert
  by `private.freeze_click_source`, a `before insert` trigger rather than a
  line in `affiliate-link`, so a second writer cannot forget it and the
  snapshot cannot disagree with the row it describes. The reference becomes
  `on delete set null`.
- **The per-product figures losing a detached click is the correct answer, not
  a regression.** Every analytics read — `curator_performance`,
  `product_analytics`, the discovery scorer — joins `products` inline, so a
  detached row drops out of anything keyed by product, which is right because
  the product is gone. The catalogue-wide click total in `admin_dashboard`
  never joins, so it keeps counting the tap that genuinely happened.
- **`collection_products` and `product_campaign_items` carried the same
  `restrict` and had nothing to protect.** They are membership rows; a product
  that no longer exists is not in a collection. Both cascade now. Three
  `RESTRICT` constraints on `products` before, zero after — verified by
  querying `information_schema` rather than by reading the schema file.
- **The one refusal worth keeping is now stated rather than caught.**
  `delete_product` used to wrap the delete in an exception handler and turn any
  `foreign_key_violation` into the same sentence. It now counts attributed
  orders first — `affiliate_orders.product_id` was *already* `on delete set
  null`, so a product that earned a commission would have been unlinked in
  silence, which is the one case the old handler never actually covered — and
  names the count in the refusal.
- **Verified by rehearsal, inside a transaction that was rolled back.** All
  four blocked products deleted without a `23503`; the clicks came back with
  `product_id` null and `source_ali_product_id` still set; the rollback left
  all four products in place, confirmed by a follow-up count. Nothing was
  destroyed to prove the fix.

**7 August 2026 — the product page carries a rating that is not Lookta's, and
says so four different ways**

807 → 813 tests. One migration, `20260812090000`, **applied to
`bblputvpaalqekxxican`**. D6 closes the parity backlog: it was the only row
left, and the only one that was ever waiting on a person rather than on code.
Two workers again — the backend and the two clients in parallel, against a
contract frozen before either started.

- **The decision went against the plan's own recommendation, and that made it
  the harder build.** This row recommended publishing the review *count* and
  holding the average, precisely to avoid a 4.7 sitting beside a 3.5 Curator
  rating. The product owner chose to render both, clearly separated. So the
  separation is the feature: a fourth trust hue, a fourth icon, and a label on
  each that names whose rating it is.
- **Four things keep them apart, because any one alone fails somebody.**
  Colour fails a screen reader, so both labels name their source in words
  (`4.7 / 5 on AliExpress` against `Curator rating: 3.5 / 5`). Position fails,
  because the block is a `Wrap` and a wide screen puts them side by side. And
  the type fails silently, so `marketplaceRating` is a plain `double` where
  `curatorRating` is a `CuratorRating` — a shared type is how a marketplace
  average would eventually be rendered as Lookta's own verdict.
- **The plum was measured, not chosen by eye.** 5.81:1 light and 6.58:1 dark
  against its own tinted background, in line with the three signals beside it
  (5.41/5.37/5.03 light). The same two values are a CSS variable on the web
  catalogue, so the two surfaces render the identical colour.
- **The rating and its count are one signal, not two.** An average without the
  number of buyers behind it is the form of this figure that misleads — 5.0
  from two buyers and 4.6 from nine thousand are not comparable — and separate
  chips would let the `Wrap` put them on different lines. The label has three
  forms, so a count with no rating and a rating with no count each still say
  only what they know.
- **An absent rating renders nothing at all, unlike the two cells beside it.**
  On the web page the positive-feedback and orders cells always render and
  show `—` when unreported; the marketplace cell is omitted entirely. The
  reason is that its absence today means something different: the Dropshipping
  grant lapsed on 30 July, so a dash there would claim AliExpress has no
  rating for a product when what happened is that nothing asked.
- **A latent break in the import path, found by reading rather than by a
  test.** `AliIngestTrust` calls `rejectUnknownFields`, so the moment the Edge
  Function started returning the two new keys, every unpatched client would
  have refused **every import outright** — not degraded, refused. The client
  half landed the widened field set before the function was deployed, which is
  the whole reason the contract was frozen first.
- **What the backend verification actually showed**, inside a rolled-back
  transaction against the live project: a draft created with `4.7`/`1286` read
  back `4.7`/`1286` through `product_detail_locale`, with `curator_rating`
  still its own separate key; the RPC clamps a `9` to `5.0` and a `-1` to `0`;
  a direct update of `9` or `-1` is refused `23514` by name. Confirmed
  independently afterwards on the applied migration: exactly **one**
  `create_product_draft` overload survives, at sixteen arguments, and both
  keys are present in the detail payload — `? 'avg_evaluation_rating'` is
  true — with null values, because no imported product has a rating yet.
- **Two finds that had nothing to do with D6.** The declarative grant in
  `05_policies_and_grants.sql` still named the **nine**-argument
  `create_product_draft`, a signature that stopped existing on 3 August;
  that file is not applied by `supabase db reset`, which is why nothing had
  caught it. And `apply_migration` stamped the version as `20260806213811` —
  behind twelve already-applied migrations — which would have made
  `supabase db push` re-run the file and fail on "column already exists". The
  row was corrected to `20260812090000`. **Both matter beyond this migration:**
  every MCP-applied migration in this repo will be stamped with the real clock
  while the file names run ahead of it.
- **One claim in the backend report was overstated and is corrected here.**
  It read that `products.positive_feedback_percent` and `orders_30d` "have
  been publishing null since July". They have no *writer* — `create_product_draft`
  puts those figures in `ali_product_snapshots`, not on `products` — but the
  live rows are not null: of 14 products, 4 carry feedback and 12 carry
  orders, written directly by `scripts/seed_catalog.mjs`. So the real state is
  narrower and stranger: a **seeded** product shows feedback and orders, and a
  **curator-imported** one will now show a rating while those two stay blank.
  Left as is deliberately — routing the older pair onto `products` would
  change what the frozen drift baseline means.
- Analysis, formatting and all 813 Flutter tests pass; `deno check --frozen`
  over every function, `deno fmt --check`, `deno lint` and the 55 `_shared`
  tests pass; the web catalogue typechecks, builds, and passes its 8 tests,
  and both locales were read out of a served build — `4.8 / 5 · 2,526 reviews`
  and `4.8 / 5 · 2,526 تقييماً`, Latin digits in both.
- **Not done:** `ali-ingest` is **not redeployed**, so the preview response
  does not yet carry the two keys and no import can populate them. And the
  Dropshipping grant is still lapsed, so even after that deploy the provider
  will answer null until an operator reconnects it on `/admin/settings`. The
  field mapping (`avg_evaluation_rating`, `evaluation_count` in
  `ae_item_base_info_dto`) comes from the reference documentation, never from
  a live reply.

**6 August 2026 — the analytics screen gets its fourth view, its explanation,
and the only door the data has out of the app**

769 → 807 tests. No migration, no deploy, no new route: three additions to
surfaces that already existed. Built by two workers — the analytics screen
here, the export boundary in parallel — the split that has not tripped the
spend limit.

- **A4's fourth view mode was never built**, and the row above said as much
  without anyone noticing it was the last unbuilt piece of the largest admin
  item. `/admin/analytics` now has a Funnel tab over the same
  `affiliate_funnel` the earnings screen lists, drawn as proportional stages
  rather than a row of figures.
- **Two rules keep the drawing from lying, and the second is not
  hypothetical.** A step whose stage above recorded nothing is not a rate —
  dividing by zero is not "0%" — and a stage that recorded *more* than the
  stage above it means the upper stage under-counts, which is the live case:
  `page_events` gained its first writer on 6 August while `affiliate_clicks`
  has had rows for weeks, so any window spanning that change records more taps
  than views. Rendering that as a 450% conversion would have been the screen's
  first confident falsehood. Bar widths are relative to the widest stage
  rather than to the first, for the same reason.
- **`explain_opportunity` had been deployed with no Dart caller at all** since
  the AI wave — the same shape this plan has now recorded five times, inverted:
  not an administrator surface over a table nothing writes, but a supported
  action nothing calls. It is now an opt-in panel per leaderboard row, sending
  the row's own facts with each unmeasured component beside its reason code, so
  the model cannot read a missing component as a weak one. Opt-in rather than
  on load, like `assist_review`: one model call per rendered card, unasked, is
  not what a leaderboard is for.
- **Its response shape could not have returned what the behaviour doc
  specifies.** `benchmarking_areas_of_improvements.md` describes
  `{headline, summary, strengths[], risks[]}`; both the Firebase response
  schema and `_shared/ai_text.ts` asked for `{summary}` alone, so a client
  reading strengths and risks leniently would have rendered nothing, for ever.
  The schema is widened to `{summary, strengths[], risks[]}` in all three
  places — `firebase_ai_repository.dart`, `ai_text.ts`, and the JSON
  contract — and `headline` was dropped rather than added, because the card
  already carries the title and the score. **Only the Dart half is live**:
  assist runs on Gemini through Firebase AI Logic, and `SupabaseAiRepository`
  is the translator alone, so `ai-assist` would need a redeploy to match and
  nothing calls it for assist today.
- **CSV export closes the last cross-cutting gap in the behaviour doc** — "the
  only route this data has out of the app". One pure encoder
  (`lib/features/admin/domain/csv_export.dart`) and one button
  (`csv_export_action.dart`) now serve six tables: the analytics products,
  countries and opportunity views, shop analytics, the two earnings rankings
  and the funnel, and the product history.
- **Three rules the encoder holds, each with a test.** Money never passes
  through a `double` — the string the server sent is the string the cell
  shows. Currency is never summed: `MoneyColumns` scans every row up front and
  emits one column per currency code that actually appears, blank for a row
  that carries none. And the spreadsheet-injection guard is applied to free
  text only, never to figures, because a negative amount legitimately begins
  with `-` and quoting it would corrupt the number the export exists to carry.
- **The products export says what it is.** It covers the loaded page rather
  than the whole filtered result, so it carries a sentence saying so instead of
  quietly exporting the first fifty rows of a thousand.
- **A trap worth recording for the next export test.** `SharePlus.instance`
  resolves the platform once per isolate and holds it, so replacing
  `SharePlatform.instance` per test is silently ignored and the second test
  reads the *first* test's file. One fake per test file, cleared in `setUp`.
- Two dev-only dependencies were added — `share_plus_platform_interface` and
  `plugin_platform_interface` — to fake the share channel in tests. Nothing new
  ships in the application, and `path_provider` was deliberately not added: the
  bytes go to the share sheet, never to a path.
- Analysis, formatting and all 807 tests pass; `deno check --frozen`, `deno
  fmt --check`, `deno lint` and the 51 `_shared` tests pass over the widened
  output shape.

**6 August 2026 — every scheduled run leaves a record, and something finally
checks the checks**

741 → 769 tests. One migration, `20260811090000`, **applied to
`bblputvpaalqekxxican`** and exercised live. One new contract
(`system_health.schema.json`), one new console surface (`/admin/health`, the
twenty-sixth), one new RPC pair and two helpers. Built by two workers — the
backend here, the Flutter surface in parallel against a contract frozen before
either started — which is the split that has never tripped the spend limit.

- **The six cron processors wrote nothing, and `pg_cron` cannot fill the gap.**
  `cron.job_run_details` records only that a statement did not raise, so a
  delivery processor that ran and delivered nothing looked exactly like one
  that ran and delivered everything. `/admin/jobs` had to say so in words:
  "only three of the nine jobs write a run row at all". Every schedule now
  calls `public.run_scheduled_job(name)`, which opens the `job_runs` row
  *before* the work — the subtransaction pattern `recompute_scores` already
  used, so a run that fails still leaves the evidence of having been
  attempted. Dispatch is a closed `case` over six names, not `execute` over a
  caller-supplied identifier, because dynamic SQL is how an allow-list becomes
  decorative. Verified live: a manual call and the next `*/5` cron firing both
  landed rows, and an unknown name is refused with `22023`.
- **Scoring got its schedule**, `lookta-recompute-scores` nightly at 03:10. It
  keeps its own run record, so it does not go through the dispatcher.
- **The obvious way to make it cron-reachable would have been a hole**, and
  this is the finding worth carrying forward. The six processors all guard
  with `current_user not in ('postgres', 'service_role')`, and that guard
  **can never fire**: inside a `security definer` function `current_user` is
  always the owner. It is harmless there because those six are granted to
  `service_role` alone — the grant is the whole protection — but
  `recompute_scores` is granted to `authenticated`, so copying the idiom would
  have skipped the administrator assertion for every signed-in shopper. It now
  takes the cron path only when `session_user` is `postgres` **and** there is
  no `request.jwt.claims`. Two conditions rather than one on purpose: each
  alone rests on an assumption about PostgREST that a test running as
  `postgres` cannot prove, and requiring both means either can be wrong
  without opening the function.
- **`system_health` is thirteen checks in five groups**, run against the live
  database rather than the declarative files: row-level security, write-policy
  `WITH CHECK`, `SECURITY DEFINER` `search_path`, PUBLIC execute grants,
  migration order, foreign-key indexes, cron schedules, cron execution, job
  failures, currency freshness, market-cache freshness, provider grants and
  provider configuration. It reports whether a credential *reference* exists
  and never reads one.
- **It found real drift on its first run, before it had a screen.**
  `log_page_event_context`, `product_detail_locale` and
  `related_products_locale` all sat on the PostgreSQL default of `execute` to
  `PUBLIC`, while phase 9's row recorded that no function did. The mechanism
  explains why the 28 July audit was true when written and false a week later:
  `create or replace` preserves an existing ACL, so only a *first* `create`
  takes the default — the drift appears one function at a time and never
  reappears in a re-run of the same file. All three are meant to be reachable
  by `anon` and were separately granted to it, so this was hygiene rather than
  escalation. Fixed in the same migration; the check now reports 59 of 59
  clean.
- **And a live customer-facing failure nothing had surfaced:** the AliExpress
  Dropshipping refresh token **expired 30 July 2026 at 19:31**, so D1/D2's
  live logistics — dispatch country, delivery window, real freight — have been
  silently null for a week. `process_provider_grant_alerts` has been running
  hourly the whole time and writing notifications nobody was reading. This is
  the same class as the FX expiry, which is exactly what the check was written
  to catch, and it caught it within minutes of existing.
- **The rest is clean and the numbers are worth keeping**: 56 of 56 tables
  enforce row-level security with a policy, 3 of 3 write policies carry
  `WITH CHECK`, 55 of 55 `SECURITY DEFINER` functions pin `search_path`, 76 of
  76 foreign keys are indexed, all 7 schedules exist and are active, and all
  56 currency pairs are current.
- **The check found two defects in itself on its first live run**, both fixed
  before the migration reached git. `format('%s', null)` yields an empty
  string rather than null, so a `coalesce` fallback for a job that had never
  fired never fired either — it printed "Last fired ; expected every 1440
  minutes." And a brand-new schedule that has never run was being reported
  `overdue`, which is a false alarm on day one and the fastest way to teach an
  operator to ignore a row. A schedule that has never fired is now
  `unmeasurable`, not failed.
- **`unmeasurable` is a first-class status and outranks `warning`.** Not
  knowing is worse than a known soft finding, and the whole reason this
  surface exists is that an absence of measurement — 56 expired rows returning
  null prices — went unnoticed for days while every screen looked calm. So an
  empty 24-hour job window reports `unmeasurable` with "check the schedules
  above rather than reading this as clean", never `ok`; and the Flutter page
  gives it its own icon, accent and word, distinct from both success and
  failure.
- **What `migration_order` can honestly check is narrow, and it says so.** The
  database cannot know which migration files exist locally, so it cannot
  detect a missing one; it checks the failure that actually breaks ordering, a
  version that is not a sortable 14-digit timestamp, and its own summary tells
  the reader the repository is the only thing that knows the rest.
- **Live negative tests**: a non-administrator was refused `system_health`,
  `recompute_scores` and `run_scheduled_job`, all three inside a rolled-back
  transaction. The first attempt was **inconclusive rather than passing** —
  the MCP harness connects as `postgres`, so `set local role authenticated`
  changes `current_user` and leaves `session_user` alone. Worth recording
  about the existing 27-attempt suite too: it shares that blind spot for any
  guard written against `session_user`. Adding the `request.jwt.claims`
  condition is what made the test meaningful from here.
- `database.types.ts` was regenerated after the deploy and lists 59 callable
  RPCs, with the documented `write_provider_grant` hand edit re-applied and
  the frozen Edge Function type check, format and lint passing over it — the
  step phase 9 recorded as a one-off and then let drift twenty-six functions.

**6 August 2026 — `page_events` gets its first writer, a month after its first
reader**

717 → 741 tests. One migration, `20260810090000`, **deployed 6 August 2026**
(see the deployment note at the end of this entry). Built in
parallel with the observability work above by a second worker, in an isolated
worktree; the two touched no common file, and two workers is still the number
that has never tripped the spend limit.

- **The fourth appearance of the same shape.** `page_events` has existed since
  23 July and `admin_stats.page_view_counts` has grouped it by `page_kind`
  since 31 July. Nothing has ever inserted a row: there was no RPC, and the
  table's only two policies read and administer it, so neither `anon` nor an
  ordinary signed-in shopper could write it directly. Every funnel number that
  depends on a page view has been a confident zero. Media, tags and source
  categories were the first three; the lesson has now been recorded four
  times, and the check it implies is mechanical — for every table an
  administrator reads, name the code that writes it.
- **`log_page_event_context` is shaped like its neighbour.** Security definer,
  a caller-minted idempotency key so a replayed queue entry cannot double
  count, and an anonymous session accepted in place of an account so a
  signed-out visit still counts. The one rule that is not
  `log_product_event_context`'s: `page_kind` is plain text with no check
  constraint, so the function's thirteen-value allowlist is the only thing
  keeping the column countable. An unrecognised kind is refused rather than
  stored, because `admin_stats` groups by that value and one typo would sit
  beside the real kinds as though it were a page.
- **The count is taken in the router**, which is the only place that sees every
  arrival including the first one and a deep link, and only the path is read —
  a search term, a tag filter, and a placement never leave the device. One
  visit per surface per app session, the same rule product views already use.
- **The workspace and the console count nothing at all.** Usage statistics
  describe the shopper funnel, and an administrator walking twenty-five
  destinations would otherwise dominate it. Held by two tests rather than by a
  comment.
- **Four of the five entity-bearing routes send a null identifier**, and this
  is a real limitation rather than an oversight: product, category, collection
  and campaign are addressed by slug, `entity_id` is a uuid column, and
  inventing one is worse than admitting none. Only `/creator/:id` carries an
  identifier. It costs nothing today — `admin_stats` groups by kind alone, and
  per-product interest is already measured properly by `product_events` — but
  per-category and per-collection page counts are not answerable until either
  the routes resolve their slug before recording or the column takes a slug
  beside the identifier.
- **The generated types were stale by far more than this function**, and the
  note that first said so understated it. `database.types.ts` listed 31 RPCs
  against the live database's 57: every analytics read from the wave-one and
  product-analytics work, `shop_analytics`, `promotion_expiry_calendar`,
  `recompute_scores`, `process_fx_refresh`, `following_feed_locale` and
  `write_provider_key` were all absent, along with the `is_hidden` and
  `ali_change_diff` columns. Regenerated against the hosted project; the
  change is purely additive at the function level, with nothing removed.
- **Regenerating clobbers a hand edit, and the type check is what catches
  it.** `write_provider_grant` had been given `string | null` arguments by
  hand in `6b5c26e`; the generator describes an argument by its Postgres type
  and cannot express that it accepts `NULL`, so it emitted plain `string` and
  four functions stopped compiling. The union was restored rather than the
  caller changed: `p_access_expires_at` and `p_refresh_expires_at` have no
  `DEFAULT`, so they must appear in the request body and `undefined` cannot
  stand in for a token reply that carries no refresh expiry. The regeneration
  command and this required follow-up edit are now in `README.md`, which had
  documented no way to produce this file at all — which is how it drifted
  twenty-six functions behind.
- **Deployed 6 August 2026**, by `supabase db push` rather than through the
  MCP tool, so the row in `supabase_migrations.schema_migrations` carries the
  file's own version `20260810090000`; `apply_migration` mints a fresh
  timestamp instead, which would have recorded the work under a version no
  file matches and left this migration looking pending forever. Verified
  against the live database: the function is `security definer` with an empty
  `search_path` and executable by `anon` and `authenticated`, the unknown kind
  and the missing-identity guards both raise, and a replayed idempotency key
  returns the first row's id rather than counting twice. The smoke test ran
  inside a block that aborts at the end, so `page_events` is still empty and
  the first real page view will be id 3 — the sequence is not transactional
  and advanced past the two rolled-back attempts.

**6 August 2026 — the crash service was configured and had never been handed
anything**

698 → 717 tests. Five new files under `lib/core/observability/`, no migration,
and **no new dependency**: `firebase_crashlytics` and `firebase_performance`
were already in `pubspec.yaml`, the Gradle file already applies both plugins
when `google-services.json` is present, and **nothing in `lib/` imported
either one**.

- **A quiet Crashlytics console was the expected output of a broken build.**
  `FlutterError.onError` and `PlatformDispatcher.instance.onError` were both
  untouched, so a build error inside a widget printed to the console of a
  device nobody is holding and an uncaught asynchronous failure was lost
  outright. Nothing was wrong with the configuration; there was no producer.
  `installUncaughtFailureHandlers()` runs before the first service starts,
  because a failure during initialization is exactly the class this build
  could never see.
- **Redaction lives at `AppLogger`, not at its callers.** Seven call sites
  already report there, so the boundary every failure passes through is the
  one place that can hold the rule. The message and the exception are both
  redacted — provider clients routinely put the failing request, headers and
  query string included, into `toString()`.
- **A URL keeps its origin and path and loses its query whole.** A query
  string carries the shopper's own search terms as often as it carries a key,
  and a crash report is stored by a third party for months. UUIDs survive
  deliberately: they are dashed, so the long-hex-run rule cannot match them,
  and an identifier that names a catalogue row is most of why a report is
  worth reading. **No account identifier is ever attached** —
  `setUserIdentifier` is called nowhere in this repository, and the data-safety
  entry in `RELEASE.md` says so.
- **Reporting is added to presentation, never substituted for it.** The
  framework handler calls the previous one first, and the platform handler
  returns `false` rather than claiming the error, so the platform's own dump
  still happens. Both rules are held by a test, along with restoring the
  previous handlers — otherwise one test's installation leaks into the next.
- **Performance is two traces and there is no third.** `app_startup`, which
  runs before the first frame and so can only ever look like a slow launch,
  and `outbound_affiliate_link`, the one path where a slow response costs an
  outbound tap rather than only patience. A trace carries a name and a
  duration; no product, account, query, or destination is attached. A
  measurement that cannot start is not a reason to skip the work, which is
  also a test.
- **`RELEASE.md` names two blockers no test can show.** `buildTypes.release`
  still signs with `signingConfigs.getByName("debug")`, so nothing built today
  can be promoted. And **nothing serves `assetlinks.json`** — `web/public/`
  holds fonts and one image — while the production flavor sets
  `appLinksAutoVerify="true"`, so App Links verification would fail and every
  product link a shopper receives would open the browser rather than the app.
  The checklist also carries the support runbooks for the failures this
  project has actually had: expired `fx_rates`, a lapsed Dropshipping grant,
  and `/admin/jobs` being empty because six of the nine jobs write no run row.

**6 August 2026 — the `_shared` Edge Function suite runs at zero permissions
for real**

`_shared` was 41 passed / 10 failed under the bare `deno test` CI runs; it is
now 51 passed / 0 failed under that same command. The whole `edge-functions`
job — frozen type-check, `deno fmt --check`, `deno lint`, and every directory's
tests — is green locally, 98 Deno tests in total.

- **The CI job was live-red, not merely awkward locally.** Every one of the ten
  failures was a `Deno.env.set` inside `provider_test.ts`, staging a fake key
  before the call under test. Writing an env var is permission-gated with no
  try/catch around it, unlike the read `readEnv` already absorbed — so the
  suite the README keeps at zero permissions could not pass at zero
  permissions. Confirmed by running the CI command verbatim, not inferred.
- **The fix is the injectable seam this plan already named as the follow-up**,
  rather than adding `--allow-env` to the one job whose value is not needing
  it. Granting the flag would have quietly retired the guarantee for exactly
  the tests that exist to hold it.
- **Secret reads moved to `_shared/env.ts`**, out of `ai_text.ts` — three
  modules read deployment secrets and none of them should import a
  chat-completion adapter to do it. `readEnv` keeps its signature and its
  production behaviour byte for byte; `stubEnvironment` returns a restore
  function that tests call in a `finally`.
- **Each test now states the whole environment it depends on.** Previously the
  values leaked between tests through the real process env, so a case could
  pass on a secret an earlier test happened to set. Nothing threads through
  production call signatures: `providerBaseUrl`, `completeText`, `editImage`
  and `callProviderGateway` are untouched, as are the three `index.ts` callers.
- **`OPENAI_API_KEY` was dead staging and is gone.** No test reads it — it was
  left over from the cross-vendor fallback decision 31 removed. Dropping it is
  confirmed by the suite staying green, not assumed.
- **`--allow-net` was never needed here.** An earlier note in this file paired
  it with `--allow-env`; the suite stubs `globalThis.fetch`, so no socket is
  ever opened.

**6 August 2026 — wave 9, W2: an account its holder can actually change**

694 → 698 tests. `account-close` is the thirteenth Edge Function;
`admin-users` redeployed. No migration — the policy and trigger this needs
were already right.

- **Profile was read-only.** The display name chosen at registration was
  permanent, a signed-in reader could change their password only by asking for
  a reset email and leaving the app, and there was no way to close an account
  at all. `/account` now holds all three.
- **No new policy was needed, and checking why is the point.**
  `profiles_self_update` already allows a self-update, and it looks alarmingly
  wide — it does not name columns. What actually holds the line is the
  `profiles_protect_authorization` trigger, which refuses a `role`,
  `is_active` or `is_public` change from anyone but an administrator, and
  refuses an administrator changing their own role. So a display-name write
  was always safe; the guardrail was already server-side, exactly where the
  product requires it.
- **A password change proves the current password first**, by signing in with
  it against the session's own email — Supabase has no reauthenticate
  primitive. Without that step an unlocked phone left on a table is enough to
  lock its owner out of their own account. The proof deliberately does not
  route through the controller's `AsyncError` state: a wrong password is a form
  error, not a lost session, and reporting it as one would sign the reader out
  of the screen they are standing on.
- **The server decides what closing an account means, from what it holds
  rather than what it is called.** Five tables are `on delete restrict`
  against `profiles` — products, campaigns, collections, broadcasts and
  translation runs — because a curator's products are the catalogue and losing
  the person must not withdraw them. `account-close` counts those: none, and
  the auth user is deleted outright with every cascade behind it; any, and the
  account is deactivated, its push tokens revoked, an audit event written, and
  every administrator told how many items need adopting. **Counting rather
  than reading the role matters**: somebody who curated last year and is a
  shopper today still holds products, and a delete that succeeded for them
  would be the same catastrophe under a different name.
- **`admin-users` gains `reassign_products`**, and `/admin/users` offers it on
  any inactive curator. It refuses a recipient who is inactive or a shopper —
  that would move the problem rather than solve it, leaving products nobody can
  edit — and refuses the departing owner as their own recipient.
- **`account-close` never takes a user identifier.** An administrator removing
  somebody else is a different action with a different audit trail and already
  exists; accepting an identifier here would have made this a second, weaker
  path to it.

**6 August 2026 — wave 9, W7: the grant cannot be kept alive by code, so make
losing it cheap and impossible to miss**

690 → 694 tests, 48 → 51 Deno tests. Migration `20260809110000` applied;
`ali-ds-grant` redeployed.

- **Decision 27's premise is disproved by its own data, and L3 should not be
  built.** The live row says: `connected_at` 28 Jul 19:31, `refresh_expires_at`
  30 Jul 19:31 — exactly connect + 48h — and `access_expires_at` 31 Jul 01:42,
  which is connect + 54h. So a refresh **did** fire around 30 Jul 01:42 and won
  a fresh 24-hour access token. `write_provider_grant` writes
  `refresh_expires_at` unconditionally, with no `coalesce`, so that refresh
  reply carried a refresh-token expiry equal to the *original* wall.
  **Refreshing does not move the wall.** L1 (refresh-on-use, built) therefore
  cannot keep the grant alive at any level of traffic, and L3 — a second
  implementation of the signature algorithm in SQL — would not have helped
  either. It is struck from the backlog rather than left pending.
- **The cure is a provider account action, not code:** promote the Dropshipping
  application out of `test` status. Everything already built then keeps the
  grant alive with no further work. Until then a human must re-grant every 48
  hours, and the rest of this entry is about making that cheap.
- **Nothing in the repository built the authorization URL**, so
  `settingsProviderCodeHelp` said "open the authorization page" and left the
  operator to know the address out of band — a poor dependency for a step
  repeated under time pressure after the catalogue has already gone dark.
  `ali-ds-grant` gains an `authorization_url` action behind the same
  administrator check, and `/admin/settings` an "Open authorization page"
  button. The application key is a public client identifier travelling in the
  query string of a page the operator is about to open; the secret stays
  server-side.
- **The code field now accepts the whole redirect URL**, because that is what
  is actually in the clipboard. An unparseable paste is handed on untouched, so
  AliExpress refuses it with its own message rather than this guessing.
- **The alarm was correct in July; nobody was listening.** One notification
  fired on schedule and was the only row in the entire `notifications` table.
  Two things made it easy to miss: a 24-hour threshold written for a
  long-lived credential is half the life of this one, and deduplicating on the
  expiry instant meant it could never repeat as the deadline closed. Now three
  stages — soon, urgent, expired — each with its own deduplication key and each
  queued `pending` for device delivery. Verified against the live expired grant
  inside a rolled-back transaction.
- **The louder half is on screen.** The console home names a dead or dying
  connection above everything else, with the hours remaining and what is dark
  while it lasts — shipping cost, delivery window and dispatch country, null on
  every product. That is the screen an administrator opens; the inbox is not.

**6 August 2026 — wave 9, W6: prices are written, not spelled out**

683 → 690 tests, `dart analyze` clean. No backend change.

- **The catalogue printed `123.00 SAR`, in Arabic too.** There was no symbol
  logic anywhere: `LatinDigits.currency` passes `symbol: ''` deliberately and
  the copy appended the ISO code. Correct, unambiguous, and it reads like a
  spreadsheet. `LooktaCurrencyText` now renders the amount and the currency's
  own written form, which is every shopper-facing price in the app.
- **`gulf_currency` was evaluated and declined as a dependency.** It covers
  three of the five GCC currencies this app displays (no QAR, no BHD, and KWD
  is excluded here anyway), has one like and an unverified publisher, and its
  value is the font files rather than the code. The three fonts are vendored
  into `assets/fonts/currency/` with an attribution file; none of the
  package's Dart is used and it is not in `pubspec.yaml`.
- **The Riyal's glyph is a literal `#` outside its font.** The symbol had no
  permanent codepoint when the font was cut, so it maps `U+0023`; the Dirham
  and Rial map `U+20C3`/`U+20C4`, confirmed by reading the cmaps rather than
  trusting the wrapper's documentation. `GccCurrency` is therefore the only
  thing that produces these characters and it always returns the family
  beside the text — a call site cannot take one without the other. The share
  sheet keeps the ISO code on purpose: that text leaves for a messaging client
  with no access to our bundled font.
- **The spoken price is always the code.** A screen reader cannot pronounce a
  symbol with no assigned name, and would read the Riyal's placeholder as
  "number sign". The visible change is visual only.
- **A correction to this session's own plan.** It recorded the hard-coded
  `decimalDigits: 2` as a live defect, on the grounds that BHD and OMR are
  three-decimal ISO currencies. Checking the database rather than the standard
  reverses that: **every** price column is `numeric(14, 2)` — `products`,
  `product_variants`, `ali_market_snapshots`, `ali_product_snapshots`,
  `ali_product_observations` — the conversion in every locale read model does
  `round(price_amount * rate, 2)`, `Money` holds hundredths, and the provider
  quotes two places. The third digit does not exist anywhere in the pipeline,
  so rendering `12.350` would be a fabricated digit that is always zero, not
  extra precision. Two places is the honest output; the limitation is the
  schema and it is recorded in `gcc_currency.dart` with what would have to
  change first. **No decimal-places field was shipped**, so nothing invites
  the false precision later.
- **One thing genuinely was wrong and is fixed**: `LooktaCurrencyText` passed
  `languageCode` alone to the formatter, dropping the country subtag that the
  rest of the market context carries — so `ar_SA` grouped as bare `ar`.

**6 August 2026 — wave 9, W5: the catalogue stops spending screen on itself**

678 → 683 tests, `dart analyze` clean. No backend change.

- **Search gave its first fifth to saying it was Search.** A headline, a
  standfirst, and — once a filter was set — a full-width strip restating a
  count the filter button already carries as a badge, with two buttons for
  actions that belong on the field. All three are gone; `_FilterSummary` and
  four l10n keys with them. Undoing a filter set is now an icon beside the
  search field, present at **every** width — the wide layout has no filter
  button at all, so it previously had no quick way back either.
- **The ambient backdrop followed nothing.** It swapped on `onPageChanged`,
  which meant a hard cut arriving only after a swipe had settled, and it did so
  through the page's own `setState` — rebuilding the entire product detail once
  per swipe to retint a blur. `ProductGallery` now publishes its fractional
  page to a `ValueNotifier`, and the backdrop cross-fades the two adjacent
  images by that fraction with a 28px counter-slide. Only the backdrop
  listens, so the per-swipe full-page rebuild is gone as well. Reduced motion
  gets the settled image and no movement, which is the honest answer for
  decoration.
- **The Curator rating left its pill.** At card size a bordered, tinted,
  44px-minimum chip was mostly chrome, and it sat beside the two marketplace
  signals the guardrail requires it to stay distinguishable from. It now reads
  `4.5 / 5` in the corner of the picture. **The accessible label is unchanged**
  and pinned by a test — moving it was a visual decision, not a semantic one.
- **The save control stopped putting a grey slab on the photograph.**
  `IconButton.filledTonal` painted `secondaryContainer` over the picture the
  card exists to show. A new `onImage` variant draws a white glyph with two
  shadows — a tight opaque core for bright images, a wide soft halo for busy
  ones — turning coral when saved. It has to override the global
  `iconButtonTheme`, which pins every icon to `ink`: correct on a surface,
  invisible on a dark photograph. The detail page's sticky bar keeps the tonal
  treatment, because it sits on a surface.

**6 August 2026 — wave 9, W4: the console fits a phone, and stops offering a
setting that could not work**

675 → 678 tests, 47 → 48 Deno tests, `dart analyze` clean, `deno fmt`/`lint`
clean. Migration `20260809100000` applied; `image-edit`, `translation` and
`ai-assist` redeployed.

- **The Test button's failure mode was silence.** `_test` caught `AiException`
  alone, over a `probe` with no timeout at all, so an unreachable network, App
  Check refusing the request, or a reply that never came each escaped uncaught
  with `_busy` still true — and the operator watched a spinner that would never
  stop. A twenty-second bound, a catch-all, and a `finally` that always clears
  the flag. A check whose failure mode is silence is worse than no check,
  because the person waits.
- **The editorial card now says why it has no key field**, rather than leaving
  an operator to conclude the field is missing by mistake. It authenticates as
  the Firebase app through AI Logic; every other card on the page takes a key,
  so the absence needed stating.
- **The fallback pair is gone, and it never worked.** `fallback_provider_name`
  and `fallback_model_name` have been on `provider_configs` since 23 July and
  `/admin/ai` has been writing both on every card. Translation ignored them
  outright — Azure carries its own credentials and has no model to choose. Text
  assistance moved to Gemini through the Firebase SDK and stopped reaching the
  gateway at all. What remained was a retry on the image route that could only
  succeed if a **second vendor's key** happened to be in the deployment
  environment, which no operator was ever told about. So two of the five fields
  on every provider card asked for a configuration that would fail differently
  rather than succeed. Removed from the UI, the repository, the model, the RPC
  signature, both columns, and the retry blocks in `_shared/ai_text.ts` and
  `_shared/ai_image.ts`. The Deno test that proved the fallback fired is
  replaced by one proving exactly one attempt happens and the upstream refusal
  is reported as itself.
- **The status tiles stopped being most of a phone screen.** Six 210px cards in
  a `Wrap` stack vertically below 760px, so the console said nothing until you
  had scrolled past its own counters. `AdminMetric` gains a compact measure —
  118px, no accent stripe, the number in the accent colour — and four fit
  across. Every tap target and the pending emphasis are unchanged.
- **A note on the local Deno suite:** ten `_shared` tests fail locally for want
  of `--allow-env`, and did so before this change too. CI runs bare `deno test`
  by design and passes, so this is a local runner difference, not a regression
  — recorded here so the next session does not chase it.

**6 August 2026 — wave 9, W3: the editor stops destroying work and stops
lying about who may edit**

665 → 675 tests, `dart analyze` clean. Migration `20260809090000` applied to
the hosted project and `image-edit` redeployed.

- **The console's "Edit directly" button promised a capability the editor then
  refused.** `private.can_edit_product` has always granted an administrator any
  status; `CuratorProduct.isEditable` was status-only and role-blind, so an
  administrator sent from `/admin/review/:id` landed on a lock screen. The
  client was stricter than the authority, which is the wrong direction for a
  rule to be wrong in. The editor now reads `accountProfileProvider`, and
  `image-edit` — the one server-side gate that hard-coded `draft|rejected` with
  no administrator escape — mirrors `can_edit_product` instead.
- **The lock became a notice rather than a replacement.** It used to hide the
  gallery, options, source evidence and history along with the form, so a
  curator opening a published product they may not change saw nothing at all.
  Those now render read-only beneath it, which is what opening it was for.
- **A deleted image could not be undone, so the editor stopped offering to
  delete one.** `save_product_draft` deletes any stored row the patch omits, so
  the trash can took the row, its position and its crop, and repairing that
  meant finding the address again and reframing by hand. `is_hidden` makes the
  same judgement reversible: the row stays, the patch carries it, and only the
  public read models skip it. **Verified live in a rolled-back transaction** —
  an approved product's gallery went 6 → 5 published while all 6 rows stayed
  stored.
- **The hero is never hidden, held in three places** because each catches a
  different mistake: a check constraint refuses the state, the writer coerces
  `is_hidden` off for whichever row is hero, and `toggledMediaVisibility`
  clears the hero flag as it hides and refuses to hide the last visible image.
  `submit_product` and the `approved_without_hero_count` governance gap now
  both require a *visible* hero, and the editor's own blocker counts visible
  images rather than rows.
- **The page reads top-down in the order the work happens.** Editorial content
  — the only part a curator writes rather than arranges — now leads, followed
  by specifications, tags and translations; the imported gallery and options,
  the source evidence and the history follow. Three image-editing tests broke
  on the move and were right to: they tapped a control that is now below the
  fold, and needed `ensureVisible` rather than a different page.
- **An administrator can add a tag without leaving the product.** The
  vocabulary stays governed — a curator still only chooses from it — and the
  new field writes through the same `tags` table under the same
  `tags_admin_all` policy `/admin/tags` uses. A shortcut to an authority the
  caller already holds, never a new one.

**6 August 2026 — wave 9, W1: back becomes an answer rather than an exit**

First of seven workstreams from fourteen defects found by using the shipped
app. 661 → 665 tests, `dart analyze` clean, `dart format` unchanged.

- **Nothing in `lib/` handled the platform back button — no `PopScope`, no
  `WillPopScope`, no `BackButtonListener`.** Every press fell through to the
  default pop, so back closed the app from wherever the reader stood. Two
  handlers now answer it: `ShopperShell` sends any destination other than Home
  to Home and asks before leaving from Home itself, and `RoleWorkspacePage`
  walks a module out through its own index before leaving the workspace.
- **The workspaces are no longer twenty-seven separate screens.** `/admin` and
  `/curator` are `ShellRoute`s, so the shell is built once and only the module
  swaps — which is what makes the rail's own scroll position survive a
  destination change, and what removes the page transition that made rail
  navigation read as leaving. The rail breakpoint drops 900 → 600 with a
  narrow 220px measure below 900, so only a phone in portrait falls back to a
  drawer; its opener is an action beside Home, because the leading slot is now
  the back button at every width.
- **Record pages moved out of the shell deliberately.** `/admin/review/:id`,
  `/admin/templates/:id`, `/admin/collections/:id`, `/curator/edit/:id`,
  `/curator/campaigns/:id` and `/curator/new` carry their own scaffold and back
  button, so they are declared beside the shell rather than inside it: a `push`
  puts them on the root navigator above the workspace, which is the stack they
  pop back to. Rail destinations keep `go`, which is now correct rather than a
  bug — a sibling replacing a sibling.
- **The curator profile was a dead end, and the cause was two-sided.**
  `product_content_blocks.dart` reached `/creator/:id` with `go`, and
  `EditorialPage` was a bare `AppBar()` whose leading slot could only imply
  itself from a stack that `go` had just cleared. Both are fixed, and the same
  `WorkspaceBackButton` fallback now covers Notifications, Saved searches,
  Watchlists and Search — every page reachable by `go` from at least one site.
- **`_WorkspaceContent` and `comingInPhase` are gone.** Every destination has
  a real module, so the placeholder was unreachable and the journey's
  `findsNothing` against it was vacuous. It now asserts the module rendered
  *inside* the console shell, which is a claim that can fail.
- **A fifth journey library, `navigation.dart`, drives the platform channel
  rather than a widget** — `popRoute` over `flutter/navigation`, so the real
  `PopScope` handlers run. Four journeys: a console module walking out through
  its index to Profile, a pushed record returning to the module that opened
  it, a curator profile opened from a product returning to that product, and
  Home asking before it leaves.

### Earlier verification

**6 August 2026 — wave 8 closes: the curator journey, web parity, and a gap
that was mis-stated in both directions**

The wave's last two items, worked by two workers rather than four — the wave 7
and wave 8 lesson about parallel agents on this account holds, and two is the
number that has not yet broken it. 647 → 661 tests, `dart analyze
--fatal-infos` clean, `dart format` unchanged, `npm run check` and `npm run
build` clean, `npm test` 3 → 8. **Phase 7's exit check is met** and every
`[ ]` in wave 8 is closed.

- **The curator journey was one assertion short because of a real defect in
  the editor, not a defect in the test.** The submit control stayed disabled
  after the Arabic description and rationale were written, and the previous
  pass had correctly ruled out `_busy`. The cause is that
  `_EditorFormState.build` reads its blocker list and its submit state
  straight off `_description` and `_editorialReason`, and **typing into a
  `TextFormField` rebuilds only that field.** So a curator wrote exactly what
  the callout asked for, and the callout went on asking: nothing marked the
  form dirty until some unrelated `setState` happened to run. Two controller
  listeners now watch the transition — not the keystroke — and the journey
  asserts the callout is gone, which is the assertion that would have caught
  it. The other two blockers were never affected: `_specs` and `_media` are
  already mutated inside `setState`. **It hid behind the AI paths**, which is
  part of why it lasted: `_runAi` ends in a `setState`, so a curator who
  drafted the copy with C1 or T1 rather than typing it never saw the bug.
- **Why two passes read the callout as gone when it was on screen.** The
  blocker callout renders its joined body in a **`SelectableText`**, chosen
  long ago so operational text stays copyable. `find.textContaining` matches
  it through the inner `EditableText`, but a `tester.widgetList<Text>()` dump
  does not — it shows the callout's title and nothing else. Both earlier
  diagnostic dumps were therefore truthful and misleading at once. Any future
  dump-based reading of that callout has to account for it.
- **A harness rule that generalises past this journey.** `AppHarness.settle()`
  advances the fake clock far enough to expire a four-second `SnackBar`, so
  asserting success on a confirmation notice after a settled reload is
  inherently flaky. Assert on the reloaded surface instead. No other journey
  asserts on a `SnackBar`, so this one was about to be the first.
- **An environment hazard, not a code one.** Every `flutter test` began
  failing with `FileSystemException: Deletion failed … .nfs002d…`. The cause
  was two orphaned `flutter_tester` processes reparented to init, holding
  `build/native_assets/linux/libsqlite3.so` open over NFS from a crashed run
  half an hour earlier. It presents as a Flutter tool bug and is a leaked test
  process; killing them cleared it.
- **This is the strongest argument yet for the journeys.** The defect is on
  the single most important curator screen, it survived every widget test the
  editor has, and it needed a test that *types like a curator and then looks
  at the screen* rather than one that sets state and pumps.
- **The journey also found what the original assertion had wrong.**
  Submitting this draft does not go straight through: it has no tags and no
  non-Arabic copy, so C8's "Submit anyway" confirm intervenes — which is the
  warning/blocker distinction working exactly as C8 built it. And success can
  not be read from the confirmation notice, because that notice is a
  four-second `SnackBar` that the settled reload outlives; it is read instead
  from the locked editor a pending product renders, which is true for as long
  as the product is pending.
- **A second journey now runs the rest of the exit check**: submitted →
  returned by a reviewer through `set_product_status` → the note visible both
  as feedback and as the revision it was recorded as → repaired → resubmitted,
  ending with two `submit:` mutations on one row, a cleared rejection note,
  and `ali_product_id`/`source_url` still the provider's own. That last check
  is the point of the whole journey: neither the curator nor the reviewer
  touched the source evidence.

- **The Arabic digit gap did not exist, and the two surfaces were never
  inconsistent.** Phase 11 recorded that Arabic prices render Latin digits on
  the web and Arabic-Indic in the app. Both halves are false. The app's locale
  is the bare `Locale('ar')` — `theme_controller.dart` builds it, and
  `AppLocalizations.supportedLocales` carries no country subtag — and Dart's
  `intl` renders `ar` in **Latin** digits. The web's `Locale` is the union
  `'ar' | 'en'` and JavaScript's `Intl` renders `ar` in **Latin** digits too.
  Probed rather than reasoned about: `NumberFormat.decimalPattern('ar')` and
  `new Intl.NumberFormat('ar')` both answer `1,234,567` in ASCII.
- **What was actually wrong is worth more than the reported gap: the two
  libraries disagree about the same subtag, in opposite directions.** Dart
  renders `ar_SA` in Latin digits and `ar_EG` in Arabic-Indic; JavaScript
  renders `ar-SA` in **Arabic-Indic** and `ar-EG` in Arabic-Indic. So `SA` —
  this catalogue's own default shipping country, already sitting in the market
  cookie beside the language — is the one subtag that would have split the two
  catalogues while leaving each internally consistent. Nothing in either tree
  composed language with country, so the bug was latent, not live; a market
  picker that learned to would have shipped it silently.
- **The rule is now held by construction rather than by default.**
  `lib/core/foundation/latin_digits.dart` and `web/lib/format.ts` are the only
  places either surface may format a number or a date, and each pins Latin
  digits — Dart by rewriting the two Arabic-Indic blocks and the `٫`/`٬`
  separators after formatting, JavaScript by appending `-u-nu-latn`. Both
  approaches keep the Arabic month name and the meridiem, which is the point:
  the copy is Arabic and only the numerals are pinned.
- **Three tests each side, and the two that matter are not the obvious ones.**
  Asserting Latin digits for `ar` proves nothing, because `ar` is Latin by
  default and the assertion passes on a build where the helper does nothing at
  all — so each side also asserts that the *unhelped* library still renders
  Arabic-Indic for its guard locale, and says in the failure message to pick
  another guard if that ever stops being true. The other is a coverage test:
  both suites walk their own source tree and fail on any `NumberFormat`,
  `DateFormat` or `Intl.NumberFormat` outside the helper, because a new call
  site is exactly how this rule gets lost and it would pass every other test.
- **Web attribution was click-only, and the arithmetic it produced was worse
  than a missing number.** The campaign identifier travelled with every product
  link and reached `affiliate-link`, so an outbound tap from the web was
  attributed correctly — but nothing ever wrote the *view* that preceded it.
  Every funnel over `product_events` was therefore dividing web clicks by
  app-only views: not an undercount but an unbounded overstatement of web
  conversion. `ProductView` now records it. **No migration and no new
  contract**: `log_product_event_context` is already granted to `anon` and
  already takes a campaign, a country and a currency.
- **Three things decided that component's shape.** It is a *client* component,
  because every price-bearing route is cached 45 seconds per market and a
  record written during render would count the cache fill and miss every hit
  served from it. It deduplicates once per browser session, matching the app's
  `viewedProducts` set, or the two surfaces would be counting different things
  under one column. And it fails silently with no local queue behind it —
  unlike the app, a lost web view is genuinely lost, which is the honest trade
  for a page that may be closed a second later.

**5 August 2026 — wave 8, part one: `recompute_scores` shipped, the last two
Edge Functions deployed, and four parallel agents lost to a spend limit**

Wave 8 was dispatched as four agents in isolated worktrees — C10, this item,
CI plus a curator journey, and the web parity gaps. **All four died on the
monthly spend limit**, the same failure that took wave 7's four agents, and
this time they died earlier: three had produced nothing at all, and the
fourth had written one migration file and not committed it. That file was
salvaged from its worktree and finished here. The lesson is now twice
recorded and worth acting on rather than re-learning: **parallel agents on
this account are a spend-limit gamble, and a wave that must land should be
sequential.**

- **`recompute_scores` is written, applied and verified live**, closing the
  last name on the "Missing backend contracts" list and shipping A15's third
  button. `products.discovery_score` had **never been written** — all fourteen
  rows sat at `0.00`, confirmed before the migration — so search, category
  listings, collection membership and the trending rail have all been ordering
  by a constant and falling through to their tiebreakers.
- **Two defects, both found by running it, neither findable by reading it.**
  The first live call failed all thirteen products with `malformed array
  literal`: `text[] || 'literal'` resolves to `anyarray || anyarray`, not
  `anyarray || anyelement`, so the uncast component names were parsed as array
  literals. This is the sharpest instance yet of the rule this log already
  carries — a `create or replace` **parses** a plpgsql body and does not
  compile it.
- **The second defect was a ranking flaw, not a crash, and it looked correct.**
  The run succeeded and scored all thirteen. Its top product, at 95.37, was the
  one product in the catalogue with **neither a curator rating nor a source
  order count** — ahead of a 4.3-rated listing at 77.65 and the 677-order
  leader at 53.33. Renormalizing per row took a missing component's weight out
  of *that row's* denominator, so the less evidence a product had, the smaller
  its denominator and the higher it scored. **Absence had become an
  advantage.** The denominator is now catalogue-wide: a component nobody can
  measure is dropped for everybody, and a component one row lacks stays in the
  denominator and contributes nothing. That product now sits sixth at 42.92 and
  the twelve fully evidenced rows did not move — one changed row out of
  thirteen, which is the blast radius the fix predicted. A second run changes
  nothing, so it is idempotent.
- **`ali-sync` and `ali-orders` are deployed**, closing the wave 5 gap this log
  has carried since 30 July. Both report `ACTIVE` and answer `401` unauthenticated
  rather than `404`, which is the distinction that matters: the entry below
  records that the "0 `job_runs` rows" figure was never about nobody pressing
  the buttons, it was that pressing them hit a missing function. The jobs were
  **not run** — that is a separate decision and was not taken here.
- **The Dropshipping grant lapsed on 30 July and nobody noticed for six days.**
  `refresh_expires_at` was `2026-07-30 19:31`; it is now 5 August. Since then
  `ali-live` has returned null for shipping cost, delivery window and dispatch
  country, and `ali-sync`'s DS reads would refuse — so D2 and D5 have been dark.
  It needs a manual reconnect on `/admin/settings`, which only the operator can
  do. **Decision 27's L2 alert worked exactly as designed**: `process_provider_grant_alerts`
  fired on schedule and wrote one `provider_grant` notification, which is the
  only row in the entire `notifications` table. The alarm was correct; nobody
  was listening.
- **A correction to a finding made earlier in this session.** `private.provider_configs`
  holds `provider_name = 'https://generativelanguage.googleapis.com'` for
  `ai_text`, which `providerBaseUrl` would refuse — but nothing reads it.
  `aiRepositoryProvider` returns a `FirebaseAiRepository`, so text assistance
  runs on Gemini through the Firebase AI Logic SDK client-side and only
  translation delegates to an Edge Function; `/admin/ai` already excludes
  `ai_text` from its key cards for that reason. The row is a **stale leftover**,
  not an outage. What is real is narrower: `ai_image` — the one row
  `callProviderGateway` still resolves through the preset table — holds the
  seeded display label `"AI image"` and no key, so **C10's route will be
  refused by its own configuration** before it reaches a provider. That belongs
  to C10, and `provider_name` doing double duty as both a display label and a
  routing key is the reason it can happen at all.
- **C10's server half is built and deployed.** `callProviderGateway` refused
  every image payload with a 501 because no vendor had been chosen; the choice
  is **Gemini through the existing OpenAI-compatible layer**, so `_shared/ai_image.ts`
  builds a multimodal chat completion rather than calling an images endpoint.
  That reuses the preset table, the provider-name refusal, the fallback pair
  and the key resolution unchanged — **no second vendor and no new credential
  kind**. Prose instead of pixels is a refusal rather than a partial success,
  and an output type outside the three allowed, or an oversized one, is refused
  at the boundary that spoke to the provider. Twelve new tests, all needing no
  permissions. `image-edit` redeployed.
- **Two gates were already red on `main`, and this work sits on both.**
  `providerBaseUrl` read `Deno.env.get`, which throws `NotCapable` without
  `--allow-env`, so **ten of the thirty-six `_shared` tests were failing** under
  the no-permissions command the README prescribes — while looking like
  provider-routing failures. Every deployment-secret read now goes through
  `readEnv`, which treats unreadable and absent alike. And `ds_catalog.ts` had
  drifted out of `deno fmt`, so the formatting gate was red too. The directory
  is now 49 green with `--allow-env`.
- **One claim in this plan was wrong and is corrected**: the Edge Function
  tests do *not* all run without permissions. `provider_test.ts` calls
  `Deno.env.set` itself, so it has always needed `--allow-env`. The principle
  is worth keeping and the file is the exception; making it injectable rather
  than env-driven is a follow-up, not a thing to assert.
- **C10's client half is built, and Phase 7 has no remaining item.** Migration
  `20260808130000` narrows the refusal decision 21 named; two contracts, a
  `GeneratedImage` transport model, `ImageEditRepository` and an editor action
  complete it. 527 tests pass.
- **Both halves of the storage rule were needed, and that was proved rather
  than argued.** Executed live as the owning curator through the real RPC: the
  staged object is accepted and lands with `source_url` null and a server-written
  `ai_generated` provenance; a well-formed path with no object, a
  non-generated prefix, and another product's folder are each refused `22023`.
  The pattern alone would let a client invent a plausible path; the existence
  check alone would let it attach any object in the bucket to a product it
  owns.
- **Three product judgements are encoded rather than left to the operator.** A
  generated image is never made hero — promoting one to the photograph a
  shopper sees first is a decision, and making it silently would be the worst
  thing this action could do. A generated image cannot itself be edited, which
  would compound one model's invention with another's. And the fidelity
  caution is a **standing submission warning**, not a dismissible notice,
  because it does not stop being true.
- **The provenance is written by the function, never carried in the patch.**
  Every surface marks the image by it, so a client able to set it could launder
  a generated photograph into an ordinary one.
- **A test-harness fact worth recording**: the first widget test to render a
  non-empty gallery never settled. `LooktaSkeleton`, the placeholder under
  `CachedNetworkImage`, repeats forever unless `MediaQuery.disableAnimationsOf`
  is true — so any test that renders a network image must run with reduced
  motion. No editor test had ever done it, because every existing one uses an
  empty gallery.
- **Still open in wave 8**: the `job_runs` reading surface, CI, the
  curator-authoring journey, and the two web parity gaps. **C10 still cannot be
  exercised against a real model**: `ai_image` holds no key, and its
  `provider_name` is the seeded display label `"AI image"`, which the router
  refuses. Both are settings on `/admin/ai`, not code.
- **The migration ledger needed repairing twice, for a reason worth naming.**
  `apply_migration` stamps a row with the *generation* timestamp, so three
  attempts at one file left `20260805143550`, `20260805143727` and
  `20260805144033` — versions that sort *below* `20260807120000`, which is why
  a `where version >= '20260808'` check found nothing and reported a clean
  ledger. `supabase db push --dry-run` found them by comparing against the
  files. The ledger now matches the migration directory exactly.
- **`supabase db push` still cannot deploy**: the dry run reads the ledger, but
  the real push fails at `Failed to connect`, so the direct Postgres route is
  still closed and the management API remains the only way in. Lifting that
  restriction would make a deploy one command and remove the ledger repair
  entirely.

**5 August 2026 — the deploy gap is closed for migrations. All seven
are live, and deploying found a defect nothing else could have.**

The seven pending migrations were applied to `bblputvpaalqekxxican` and
verified by execution, not by inspection. This supersedes the entry below,
which is kept because its lesson stands.

- **What is now live**: `ali_change_diff` on `products`; the sixteen functions
  of waves 5–7; the `analytics_report_subscriptions` unique constraint on
  `user_id`; and the `lookta-analytics-reports` cron job on minute 50, which
  makes six active processors.
- **Every function was executed, not merely created.** This is the point.
  `create or replace function` on a plpgsql body is a *parse*, not a
  compile — an unresolved column inside the body surfaces only when the
  function runs. Impersonating a real administrator through
  `request.jwt.claims` and calling each one returned: 14 tracked products and
  $8,810.16 estimated value from `admin_analytics_products`; 14 leaderboard
  rows with a top score of 50.00 over 2 of 6 measured components; 12 shops;
  3 affiliate clicks in the funnel; `orders_available` false; an
  administrator-scoped calendar with 0 entries; and 0 reports sent by
  `process_analytics_reports`. Every figure matches what the screens were
  built to render.
- **The defect only a deploy could find.** With the functions live,
  `opportunity_leaderboard` returned component reasons the client did not
  know — `no_commission_source`, `no_market_snapshot`,
  `needs_two_observations`, `no_order_reading`, `no_demand_ceiling`,
  `no_clicks` — all of which fell through `AnalyticsGap` to `unknown` and
  rendered the generic "Not measured" instead of the sentence naming the
  absence. The cause was writing the Dart model and the six contract schemas
  from wave 7's design notes rather than from the migration itself, including
  inventing a `no_attribution` code no function emits. Fixed, with a test
  that now locks the full emitted set. **A contract written from a plan and
  never checked against the producer is a guess.**
- **The migration ledger needed repairing, and would have bitten later.**
  Applying through the management API stamps each row with the *generation*
  timestamp, not the migration's filename version — so the ledger read
  `20260805093753` where the file is `20260805090000`, and the next
  `supabase db push` would have seen all seven as pending and tried to
  re-apply them. The versions were corrected to match the filenames exactly.
- **Why the API and not the CLI.** `supabase db push` cannot reach this
  project: the direct Postgres connection is refused by Network Restrictions,
  and no database password is available locally. **Allowing the IP in the
  dashboard would make every future deploy a single command from disk**, at a
  fraction of the cost and with correct ledger versions for free. Worth doing
  before the next wave.
- **Two things deliberately not done.** The Edge Functions `ali-orders` and
  `ali-sync` are still not deployed, so the "Jobs" buttons still 404 and the
  observation history stays empty — that was not part of this request. And
  the security advisor's `security definer` warnings were reviewed rather than
  acted on: every one is this codebase's established pattern — granted to
  `authenticated`, asserting authorisation inside its own body — and the seven
  new functions sit alongside roughly twenty-five pre-existing ones. No
  regression was introduced.

**5 August 2026 — the deploy gap: production was three migrations and
two Edge Functions behind this repository** *(superseded above for the
migrations; the Edge Functions are still outstanding)*

Found while setting up wave 7, by checking the live project rather than the
repository. It corrects the 4 August entry below, and it is the most important
thing recorded in this log right now.

- **Five already-shipped surfaces do not render an empty state against
  production. They raise.** The live migration ledger
  (`supabase_migrations.schema_migrations`) stops at `20260804090000`, and the
  deployed Edge Function list has fifteen entries with **`ali-orders` and
  `ali-sync` not among them**. Both proven directly against
  `bblputvpaalqekxxican`, not inferred:

  ```
  select id, ali_change_diff from public.products limit 1;
  → ERROR: 42703: column "ali_change_diff" does not exist

  select public.affiliate_earnings(30);
  → ERROR: 42883: function public.affiliate_earnings(integer) does not exist
  ```

  | Surface | Against production today |
  |---|---|
  | `/admin/snapshots` (A5) | `admin_repository.dart:1002` selects `ali_change_diff` → **42703** |
  | `/admin/earnings` (A3) | `affiliate_earnings`, `affiliate_funnel` absent → **42883** |
  | Curator dashboard panel (C3) | `curator_performance` absent → 42883 |
  | Campaign editor band (C5) | `campaign_performance` absent → 42883 |
  | Dashboard "Jobs" buttons (A15) | `ali-orders`, `ali-sync` never deployed → function not found |

- **Undeployed and waiting**: migrations `20260805090000` (wave 5's
  `ali_change_diff` column), `20260806090000` and `20260806100000` (wave 6),
  and `20260807090000`, `20260807100000`, `20260807110000` and
  `20260807120000` (wave 7, added after this entry was written — seven in
  total now); Edge Functions `ali-orders` and `ali-sync` (wave 5). Nothing here is broken
  code — every one of these is written, reviewed, tested and committed. The gap
  is entirely that no deploy has been run since 4 August.
- **The lesson, and it is not the one wave 6 recorded.** Wave 6 concluded that
  the interesting problem was naming *why* a screen is empty. That was true of
  the data and false of the deployment: validating a migration inside
  `begin; … rollback;` proves the SQL compiles, and proves nothing whatsoever
  about whether the function exists for the client that calls it. A wave is not
  verified against the live project until something has actually been deployed
  to it. **`begin; … rollback;` is a syntax check, not a verification.**
- **The 0 `job_runs` figure has a simpler explanation than the one below.** It
  is not that nobody has pressed the two Jobs buttons. It is that pressing
  either one gets a 404 from the functions gateway, because neither function
  was ever deployed.
- **Not fixed here, deliberately.** Deploying is an outward-facing action
  against the production project and needs a decision that has not been made.
  See "Wave 7 in flight" immediately below for what is queued behind it.

**5 August 2026 — wave 7 closed: A4, A8, A9 and A10 all shipped**

The four agents dispatched for wave 7 all died mid-flight when the session hit
its spend limit. What they left behind was uneven, and the recovery is worth
recording because the shapes recur: **A9** was complete but uncommitted and
failing three tests; **A4** had left a 1,239-line migration and no Dart at
all; **A8** and **A10** had left nothing. Everything below was finished in one
sequential session rather than four parallel ones.

| Item | Route | Migration | State |
|---|---|---|---|
| A4 product analytics | `/admin/analytics`, `/admin/analytics/:id` | `20260807090000` | shipped |
| A8 shop analytics | `/admin/shop-analytics` | `20260807100000` | shipped |
| A9 promotion calendar | `/admin/promotion-calendar` + `/curator/promotion-calendar` | `20260807110000` | shipped |
| A10 scheduled reports | `/admin/reports` | `20260807120000` | shipped |

The console is now twenty-four surfaces. 506 tests pass and `flutter analyze`
is clean.

- **The rule wave 7 turned out to be about: a null carries a reason, never a
  zero.** Wave 6 concluded the interesting problem was naming *why* a screen
  is empty. Wave 7 is the same lesson pushed down into the contracts. Every
  unmeasurable figure across A4 and A8 is null with a machine-readable reason
  beside it, and the six schemas type it that way, so a server that starts
  sending `0` fails against the contract rather than quietly on a screen.
  "Measured, and it was none" and "nobody has measured" are different facts
  and the whole of wave 7 depends on keeping them apart.
- **Two reason codes that behave differently.** `no_observations` closes the
  day `ali-sync` runs. `not_stored` never closes on its own, because the value
  has no source in this database at all. A8's three commission rates are the
  only `not_stored` figures that are also the *defining content* of their
  screen, which is why that screen leads with the refusal rather than burying
  it: printing 0% would tell an operator the shop pays nothing, and omitting
  the row would let them assume the question was never asked. Its contract
  types those three values `null`, not `["number", "null"]`.
- **Every schema fact recorded on this date held.** `source_shop_name` is the
  shop column; the observations table is empty; no commission rate is stored;
  `analytics_report_subscriptions` had no unique constraint on `user_id`, and
  A10's migration adds it — the specified upsert was not merely unimplemented,
  it was unwritable without it. A9's authorisation went inside the function as
  predicted, and `process_analytics_reports` took cron minute 50, the one the
  five existing processors left free.
- **A8 has real data, and it was checked by running the aggregate rather than
  reasoning about it**: twelve shops, prices from $4.45 to $35.83, demand led
  by 677 orders. A10's timezone arithmetic was checked the same way, five
  cases including the New York spring-forward, where Sunday 23:00 local
  correctly lands at 03:00 UTC on the Monday. This is the 4 August lesson
  applied: `begin; … rollback;` proves SQL compiles and nothing else, so both
  were exercised against live data instead.
- **A latent test defect wave 7 exposed rather than caused.** The console walk
  began failing on a pending image-cache timer the moment a twenty-second
  destination was added — and it failed the same way with *any* route
  substituted for the calendar, which is how it was confirmed latent. The
  harness had a drain for exactly this, in `_dispose`, registered through
  `addTearDown` — which runs *after* the pending-timer check, so it had never
  protected anything and the walk had been passing on luck.
  `AppHarness.drainBackgroundWork` now runs from the test body, where the
  check can see it. **A teardown cannot fix an assertion that fires before
  teardown.**
- **Two A9 test defects, both in the tests rather than the screen.** A text
  finder matched more than one widget because "Expired" is also a filter chip
  and an undated entry deliberately says "No end date" twice; the countdown is
  now keyed per entry. The duplication was correct and the assertion was
  wrong — worth remembering before "fixing" a screen to satisfy a test.
- **Deployed 5 August 2026, immediately after this wave closed.** All seven
  pending migrations are live and every function was executed against real
  data rather than merely created — see the deploy entry above, which also
  records the reason-code defect that only running them could surface. The
  two Edge Functions `ali-orders` and `ali-sync` remain undeployed, so the
  observation history stays empty and every growth figure still reads
  `no_observations`.
  **Corrected 6 August 2026:** both were deployed later the same day and all
  eighteen Edge Functions are now `ACTIVE`, so the deployment half of this is
  no longer true. The consequence is, for a different reason —
  `ali_product_observations` still holds zero rows, so the growth figures do
  still read `no_observations`. Deploying the writer was never the same thing
  as running it, which is the lesson `page_events` taught one line at a time.

**4 August 2026 — wave 6: five surfaces over tables that are all
still empty**

- **A3, A5, A6, C3 and C5 shipped**, built by three agents in parallel
  worktrees and merged in one pass. Four RPCs in two migrations
  (`20260806090000`, `20260806100000`), five surfaces, and 363 → 438 Flutter
  tests. `flutter analyze` clean.
- **The wave's real finding is what the live tables hold: nothing.** 0
  `affiliate_orders`, 0 `affiliate_data_alerts`, 0 products with
  `snapshot_has_drift`, and — the one nobody had checked — **0 `job_runs`
  rows**. Wave 5 shipped `ali-orders` and `ali-sync` and gave them a caller,
  and neither has ever been run for real. So all five surfaces render their
  empty state today, and the only thing each one could get right was naming
  *why* it is empty rather than printing a zero. Three affiliate clicks and
  eleven views are the entire live dataset any of this reads.
- **A5 and A6 needed no SQL at all, and this time it was checked rather than
  assumed.** `products_admin_all`, `affiliate_data_alerts_admin_all`, and the
  blanket table grant already covered every read and both writes, and
  `admin_catalog_overview` already returned both dashboard counts with
  `unacknowledgedAlertCount` already parsed. The prediction in the backlog held
  for once — the previous three times a surface was filed as "client wiring
  over a live table", the table had no writer, no policy, or no constraint.
- **The behaviour document's schema for A5 is wrong in three places** and the
  schema won each time: there is no `ali_changed` column, no `ali_sale_price`,
  and the alert vocabulary is four values, not six. Accept therefore writes
  back to `products` itself, through a **closed `DriftField` enum**, so a diff
  key this build does not recognise is dropped instead of becoming an arbitrary
  column write. `editor_revision` is absent from both patches by construction,
  with two tests holding it there.
- **Attribution is refused rather than reported as zero.** `attributed_click_id`
  is permanently null — `affiliate-link` sends one static tracking id — so
  `affiliate_funnel` publishes `attribution_available: false` and the earnings
  screen suppresses the attributed figures behind "Not measured: every
  affiliate link shares one tracking id". A zero there would have been a
  measurement claim the data cannot support.
- **A defect the console walk could not catch.** Appending the two new
  destinations to the end of the navigation list put a *second* "Money and
  moderation" heading below "App global settings", because the shell emits a
  heading wherever the group changes. Every destination still loaded, so all
  five administrator journeys still passed. Fixed by ordering;
  `adminDestinationGroups` now exposes the group sequence and a test holds the
  rule, because appending to the end of that list is simultaneously the natural
  way to add a destination and the natural way to break it.
- **The contract rule this plan states had been quietly skipped** — the backlog
  preamble requires a `contracts/schemas/*.schema.json` per new RPC, and all
  four shipped without one, each agent following the wave-1 analytics
  precedent instead. Closing it was not paperwork: **the money models were
  silently stringifying a numeric amount** (`'$amount'`) and fabricating `'0'`
  for a missing one, so a server that stopped casting `numeric(16,2)` to `text`
  would have rendered a figure that looked exact after the cent was already
  gone. Both now refuse the value. The schemas close `additionalProperties`
  while the models stay tolerant of unknown keys, so an additive server change
  fails at contract review rather than in an installed build.
- **C3 counts clicks from a different table than C2 does** — `affiliate_clicks`
  rather than `product_events`, because only the click registry carries
  `campaign_id`. The counting rule agrees, but they are two independent writes,
  so the two panels can diverge if one lands and the other does not. Recorded
  in the migration header rather than left for someone to discover from a
  mismatch.
- **Nothing is deployed.** Both migrations were validated against the live
  project inside `begin; … rollback;`, and `pg_proc` was checked afterwards to
  confirm neither function exists there. The four RPCs, and therefore all five
  surfaces, are unverified against a real database until that deploy happens.

**30 July 2026 — decision 32: assist moves to Gemini on the Firebase
SDK, and two workspace defects that were one cause each**

- **The AI settings page had no URL field.** The reported "filled in the url,
  model and key, and nothing worked" resolves to `/admin/ai` offering
  *Provider*, *Model* and *API key*, so a pasted endpoint landed in the provider
  name — and `providerBaseUrl` in `_shared/ai_text.ts` resolves a provider by
  name against a preset table, rejecting anything outside
  `^[a-z][a-z0-9_]{0,30}$` with a 503 that never mentions which field was
  wrong. The key and the model were never reached. Decision 31 chose that
  name-not-address design deliberately, to refuse request forgery; the defect
  was the interface offering four ways to be wrong on top of it.
- **Assist now runs on `firebase_ai` 3.14.1 against the Gemini Developer API**
  (`FirebaseAI.googleAI()`), one model, no credential in the app. `Schema`
  objects in `firebase_ai_repository.dart` mirror `outputShapes` in
  `ai_text.ts`, so the reply shape is *enforced* by the model rather than asked
  for in prose — which is all the OpenAI-compatibility path could do, since
  Gemini's compatibility layer silently ignores `response_format`.
- **Translation deliberately did not move.** It has its own provider and no
  model to choose, so `FirebaseAiRepository.translate` forwards to the existing
  `translation` function unchanged. `ai_translation` and `ai_image` keep their
  key cards; only `ai_text` loses one.
- **`models.list` is not an availability signal, and this is load-bearing.**
  Against `lookta-1fbf3` it returns 56 models, but `gemini-2.5-flash` and
  `gemini-2.5-flash-lite` answer `generateContent` with 404 "no longer
  available to new users", and `gemini-2.0-flash` with 429. Verified working:
  `gemini-3.6-flash` (the default), `gemini-3.5-flash`,
  `gemini-3.5-flash-lite`, `gemini-3.1-flash-lite`, and the two rolling
  aliases. So `/admin/ai` puts **Test before Save**: a listed model proves
  nothing, and saving one unverified reproduces the original defect one layer
  down.
- **Model choice lives in `app_config` under `ai.text_model`, not
  `provider_configs`.** A curator's editor has to *read* it and that table is
  administrator-only by design, while `app_config` already carries `is_public`
  and a policy that honours it. No migration.
- **`gemini-models` is a new administrator-only Edge Function** and exists only
  to populate the dropdown: `models.list` needs a Gemini key, and the key in
  the APK is restricted to Firebase APIs. Shipping a second unrestricted key
  would hand every install the ability to spend on the project. Generation does
  not pass through it.
- **App Check is wired** — debug provider under `kDebugMode`, Play Integrity in
  release — because a client-side model call means the config in the APK is the
  only thing between a stolen build and the Gemini quota.
- **Fields emptied on app switch because of identity equality on `AppUser`.**
  The resumed-app recheck and Supabase's own token-refresh event both re-map the
  same session into a fresh instance; with no `==` each read as a sign-in, which
  recomputed `accountProfileProvider`, which made `RoleGate` swap the workspace
  for its loading state and dispose every controller under it. Fixed at the
  cause with value equality, plus `skipLoadingOnReload: true` on the gate so a
  re-check never unmounts an open form again. RLS remains the authority.
- **The workspaces were a one-way door.** They sit outside the shopper shell so
  they carry no bottom navigation, and the destination list's `go` clears the
  stack that got you in — while `ProductReviewPage`, `TemplateFieldsPage` and
  `CollectionEditorPage` had a bare `AppBar` with no leading at all. Now:
  a home action on the workspace app bar, list→detail navigations use `push`
  (so the Android system-back gesture stops exiting the app), and
  `WorkspaceBackButton` pops when it can and falls back to a parent path when
  the page was reached directly.
- **`flutter analyze` clean, 363 tests pass** (357 → 363), and
  `scripts/build-dev-apk.sh` assembles `app-arm64-v8a-dev-debug.apk` with the
  two new Firebase plugins.
- **`gemini-models` is deployed and `LOOKTA_GEMINI_API_KEY` is set** on
  `bblputvpaalqekxxican`; the endpoint answers 401 unauthenticated, which is the
  `verify_jwt = true` gate doing its job.
- **A sibling directory is a deploy trap worth knowing about.**
  `/mnt/unraid/aliexpress_curator/lookta` is the older project and carries its
  own `supabase/config.toml` with an overlapping but *older* function set — no
  `gemini-models`. A `supabase functions deploy` run from there resolves that
  config root and fails with `failed to read file: open
  supabase/functions/gemini-models/index.ts: no such file or directory` followed
  by a 400 about a missing entrypoint, having already registered a broken
  version on the real project. Deploy from `lookta_flutter`, and pass
  `--project-ref bblputvpaalqekxxican` so the target is never inferred.
- **Not done here, and each is a deliberate stop:** the App Check debug token
  has to be registered from a real device log before assist will run in a debug
  build; App Check enforcement for AI Logic is a console toggle; and `ai-assist`
  plus `_shared/ai_text.ts` are now unreachable from Flutter but left in place,
  because deleting a tested server boundary is its own decision.

**30 July 2026 — a dev APK, and the failure was the host, not the code**

- **`scripts/build-dev-apk.sh` produced `app-arm64-v8a-dev-debug.apk`** with no
  source change: `flutter analyze` and all 357 Flutter tests were already clean
  going in, so this pass exists to confirm the config-driven `dev` flavour
  actually assembles, not to find a defect.
- **The first two attempts failed on a Gradle packaging error** —
  `assembleDevDebug` refused to overwrite `kernel_blob.bin` inside an existing
  APK. The repo sits on `/mnt/unraid`, a FUSE-backed network mount, and `ps`
  found the real cause: a live Gradle daemon and two `flutter_tester`
  processes **leaked from earlier `flutter test` runs on 29 July**, still
  holding file descriptors into `build/`. On this filesystem an unlink of a
  file another process holds open renames it to `.fuse_hidden*` instead of
  removing it, which is why `rm -rf build` kept reporting "Directory not
  empty" against the same paths with a new hidden-file suffix each attempt —
  the directory was never actually emptying.
- **The fix was `./gradlew --stop`, killing the two leaked `flutter_tester`
  PIDs, then `./gradlew clean`** rather than fighting `rm` against the mount.
  Gradle's own clean task succeeded once nothing held the tree open; a plain
  `rm -rf` had not been the right tool for a locking problem.
- **Worth carrying forward, not fixing now:** `flutter test` runs on this host
  can leave `flutter_tester` processes behind when a run is interrupted, and
  a leaked one is enough to corrupt the next Gradle build on this filesystem.
  No code change follows from one occurrence; a repeat is what would justify
  one (a wrapper that reaps them, or building in a location off the network
  mount).

**30 July 2026 — three providers chosen, and the one line that would have broken all of them**

- **Decision 33 settles the credentials**: Google Flash Lite for text, Azure for
  translation, a separate key for image editing, all set on `/admin/ai`. The
  implementation stays as it is; only two things were needed to make that
  configuration reachable, and both were real.
- **Google was not in the preset table.** Naming it on `/admin/ai` would have
  failed `providerBaseUrl` outright — the very guard added on 30 July to stop an
  administrator naming an address. One preset line fixes it, and the OpenAI
  compatibility layer needs no vendor branch: `/chat/completions`, Bearer auth.
- **The one that would have been a silent, total failure.** Gemini's
  compatibility layer documents that unsupported parameters are **silently
  ignored**, and `response_format: json_object` is not among the documented ones.
  So on this provider nothing enforces JSON but the system prompt — and a model
  merely *asked* for JSON commonly wraps it in a ```json fence. `JSON.parse`
  failed on that and fell through to `{ text: … }`, so every action on every one
  of the five surfaces would have "succeeded" and then reported nothing to
  apply, on every call, with no error anywhere to explain it. The fence is
  stripped before parsing, and a test holds a fenced Arabic reply.
- **This is the second time in two days that the failure mode was a reply shape
  nobody had specified.** The first was the gateway asking the model for no
  particular keys; this is a provider ignoring the parameter that was supposed
  to guarantee them. The lesson generalises: the JSON contract is the prompt plus
  a tolerant parser, never the vendor's flag.
- **The image key stores but does nothing yet**, by design: `callProviderGateway`
  refuses an image payload with `501` before reading a credential, because C10 is
  wave 8. Recorded so it does not read as a defect when an administrator sets it.
- **S4 is retired rather than deferred.** The product owner's rule ends it:
  product copy is proofread in both languages and stored, and the reader's
  setting picks which one shows. An Arabic-first editorial catalogue does not
  show machine output to a shopper at any price.
- 357 Flutter tests pass; 66 Deno tests pass. `flutter analyze` clean.

**30 July 2026 — the gateway is deleted, and on-device AI was checked rather than assumed**

- **The product owner rejected the separate host, and was right.** Decision 31
  records the reasoning; the decisive fact is that the Azure credentials had
  been Supabase secrets since 26 July, provisioned for a direct call, and the
  gateway required them a second time on a machine that also needed DNS, a
  proxy, a certificate and a bearer token. That duplication *was* the blocker
  wave 3 kept reporting as "operational, not code".
- **The fold is smaller than the thing it replaced.** `gateway/` was 430 lines
  across four files plus its own lockfile; what moved into
  `supabase/functions/_shared/` is the adapter and nothing else. Deleted
  outright: the bearer token and its constant-time compare, `Deno.serve`, the
  RFC 1918 network guard, `approvedProviderUrl`, `LOOKTA_PROVIDER_ALLOWED_HOSTS`
  and the three `LOOKTA_*_PROVIDER_URL` secrets. Nothing was deployed, so the
  deletion is local: `lookta.almou.sa` never resolved to the machine.
- **A12's refusal of an administrator-settable endpoint is stronger now, not
  weaker.** There is no URL to allowlist: a provider is chosen by *name*, the
  name must match `^[a-z][a-z0-9_]{0,30}$`, and it resolves to a preset or a
  deployment secret. A test drives five hostile values — a metadata address, a
  loopback URL, a traversal string, an injected space, and empty — through
  `providerBaseUrl` and each is refused.
- **Two inert inputs became real.** `fallback_provider_name` and
  `fallback_model_name` have been written by `/admin/ai` since 23 July and read
  by nothing; the old gateway forwarded and ignored both. A `502` now retries
  once on the configured fallback, preferring `<PROVIDER>_API_KEY` because one
  key per kind cannot authenticate at two vendors. A misconfiguration is not
  retried, so a missing model still surfaces instead of being masked.
- **Translation needs no Lookta key at all**, which the old shape could not
  express: Azure carries its own credential and has no model to choose, so that
  route skips the key refusal and the routing columns entirely. It is the one
  surface that could work the moment this deploys, on secrets already set.
- **On-device AI was investigated against current documentation, and it
  corrected me.** ML Kit is Android *and* iOS, and its on-device Translation
  covers 92 languages including Arabic — my earlier "Android-only" was too
  broad and the owner was right to push. What disqualifies it for the authoring
  tools is narrower and firmer: the **GenAI** APIs are Android-only, capped at
  256 input tokens, and support seven languages, **none of them Arabic**. See
  decision 32 for the three packages and why the client-side shape adds an
  implementation rather than removing one. The shopper-side half was briefly
  filed as S4 and is retired by the product rule above.
- **Not done, and not claimed:** still no real model call. What is left is now
  one key pasted on `/admin/ai` and a `supabase functions deploy` — no DNS, no
  proxy, no certificate, no second copy of the Azure values. 357 Flutter tests
  pass; 64 Deno tests pass (was 57, and the gateway's 5 became 11 here). Two
  pre-existing `_shared` files (`ds_catalog.ts`, `ds_catalog_test.ts`) are
  reported unformatted by this host's `deno fmt` and were left alone.

**29 July 2026 — wave 3's five surfaces, over a boundary that did not exist**

- **The wave was one boundary and then five screens.** `ai-assist`, `translation`
  and `image-edit` had been deployed since 26 July with **no Dart caller at
  all** — the plan recorded that as a line item and it was the whole of the
  work. `AiRepository`, `AiAssistResponse`/`TranslationResponse`, and four JSON
  contracts landed first; C1, T1, A13, A14 and T2 were then built in parallel
  over them, in one checkout, by three agents with disjoint file ownership.
- **The gateway was asking for nothing in particular, and nobody had noticed.**
  `completeText` sent `{action, input}` with generic constraints and "reply with
  a single JSON object" — no per-action keys. Every one of these five surfaces
  would have been parsing whatever the model felt like. `outputShapes` fixes it
  where the prompts already live, the response schema records the same list for
  Dart, and a test holds every action `ai-assist` accepts against the map. The
  envelope is validated strictly; the `result` inside is read leniently, because
  a model-authored object missing a key is a weaker suggestion, not a failure.
- **The rule that survives contact: nothing here writes.** All five surfaces put
  their output in form or staged state and commit through the write that already
  existed — `save_product_draft` for C1, T1 and T2, `saveTemplateField` for A14,
  and nothing at all for A13. So ownership, expected-revision conflict,
  validation and audit stay in exactly one place per table, and undo is typing
  over the field. A13's advisory rule is the one worth a test rather than a
  comment, and it has one: a `block: true` verdict leaves every decision control
  enabled, because `review_product` is the sole owner of a pending transition.
- **Arabic-Indic digits are inside the Arabic block, which the obvious heuristic
  gets wrong.** T2 must detect "this `title_ar` was never translated" by script,
  since the column is `not null` and holds the provider's English title on every
  import. A plain `U+0600–U+06FF` test reads `١٢٣` as Arabic copy and silently
  drops that product from the queue; the range excludes `U+0660–U+066D` and
  `U+06F0–U+06F9`. It is still script rather than language — Persian and Urdu
  read as Arabic — and the surface says so rather than only the comment.
- **`/admin/ai` had never been walked by the console journey.** The journey's
  section list is hard-coded, so A12's page shipped on 29 July into a test that
  could not see it, and T2's would have done the same. Both are in the list now
  and it walks eighteen destinations. This is the "finished-looking surface that
  nothing exercises" shape this log keeps recording, in its test-side form: the
  page was fine, the walk simply never visited it.
- **`FakeAdminRepository` implements the interface with no `noSuchMethod`**, so
  adding two repository methods broke all 25 journeys until they were faked.
  That is the correct trade — an unfaked method is a compile error rather than a
  runtime surprise — but it means every repository addition is a two-file change
  and is worth knowing before starting one.
- **Not done, and not claimed:** the gateway has still **never answered a real
  request**. `lookta.almou.sa` does not resolve to the machine, no
  `GATEWAY_TOKEN` or upstream key is set on it, and no key is pasted on
  `/admin/ai` — so all five surfaces have only ever met a fake `AiRepository` at
  its own interface, and the first real reply is what will confirm or correct
  every `outputShapes` entry. `image-edit` still has no caller: C10 is wave 8
  and the gateway answers `501` for it deliberately. 357 Flutter tests pass, 40
  of them new; 57 Deno function tests and 5 gateway tests pass; `flutter
  analyze` clean. Three files unrelated to this change
  (`product_card.dart`, `ai_services_test.dart`, `product_detail_test.dart`)
  are reported unformatted by this host's `dart format` and were left alone.

**29 July 2026 — the gateway wave 3 was waiting for**

- **The blocker was never "pick a vendor".** A12 left wave 3 needing "a gateway
  decision", which read like choosing between hosted routers. It was not:
  `ai-assist` sends `{action, input, constraints}` and `translation` sends
  `{action, source_language, target_language, content}`, and **no LLM router
  accepts either shape** — they all want OpenAI-compatible
  `{model, messages}`. The adapter always had to be written, and writing it is
  what decides where the prompts live. `gateway/` is that adapter: a Deno
  service on the project machine, published at `lookta.almou.sa`, with the four
  provider secrets now set on the project.
- **A12's refusal of an administrator-settable endpoint still holds**, because
  the request to make one settable turned out to be about a different boundary.
  Supabase → gateway stays env-configured and host-allowlisted; gateway →
  provider is on our own hardware. What that moves rather than removes is a
  network guard: the machine is inside a home network, so the gateway refuses
  loopback, link-local and every RFC 1918 range. Without it, `/admin/ai` would
  have become a way to read a router, a NAS share, or a metadata service. Eight
  hostile addresses are held by a test.
- **Azure is finally read.** `AZURE_TRANSLATOR_ENDPOINT`/`_KEY`/`_REGION` were
  provisioned on 26 July for a direct call and **no code has ever read them** —
  the generic gateway that shipped instead was never given an address. The
  translation route now calls them, which is the cheapest way to close that
  loop: machine translation is deterministic and per-field, which is what
  catalogue copy needs.
- **Dispatch is by body shape, not by path**, so the three
  `LOOKTA_*_PROVIDER_URL` secrets can name any paths — including the same one —
  and the deployment never had to tell this service what it chose. `image`
  present means an image edit, `target_language` means translation, neither
  means text; the three are unambiguous.
- **Image editing answers `501` on purpose.** C10 is the last delivery wave and
  no image provider has been chosen, so the alternative was guessing a vendor's
  edit API and failing opaquely. `image-edit` already treats a non-conforming
  reply as `502`, so an honest refusal is strictly better.
- **Scope shrank in the middle of this, and the plan is better for it.** The
  product decision (30) removed administrator-settable interface languages and
  the eight-language catalogue, leaving Arabic and English. That turned a large
  feature into two small ones, T1 and T2, neither of which needs a migration.
- **What that scoping exposed:** `create_product_draft` receives
  `titleAr: preview.sourceTitle`, so **the provider's English title is stored in
  the Arabic column on every import** — acknowledged in a comment as "a
  placeholder the curator rewrites in Arabic", but never given a tool. And
  `backfill_catalog`/`generate_ui_strings` are accepted, administrator-gated
  action names in `translation/index.ts` with **no machinery behind them**: the
  function relays to the gateway and returns the reply. Fifth instance in this
  project of a finished-looking name over nothing.
- **Not done, and not claimed:** the gateway has **never answered a real
  request**. `lookta.almou.sa` does not resolve to the machine yet, no
  `GATEWAY_TOKEN` or upstream key is set on it, and no key is pasted on
  `/admin/ai` — so all three functions still fail, now on the key check rather
  than the URL check. Only the pure logic is tested: dispatch, the reshaping
  that keeps a translated reply in its original shape, and the network guard.
  Nothing has been proven against Azure or any model provider. T1 and T2 are
  designed but unbuilt.

**29 July 2026 — C11, and a table D4 filled that has never held a row**

- **The write was the only thing missing, and it was the fourth table in this
  shape.** `public.product_variants` carried `product_variants_visible_read`
  and `product_variants_admin_all` and nothing else — the same
  missing-owner-write-policy gap `product_media` had before `20260728110000`
  and `product_tags`/`product_translations` had before `20260729090000`. The
  *read* side needed no SQL at all: the visible-read policy delegates to
  `products_public_or_owned_read`, so an owner could always see their own
  options; only the write was absent. Migration `20260804090000` routes it
  through `save_product_draft` rather than adding an owner policy, so it
  inherits that function's ownership check, expected-revision conflict, and
  transaction.
- **`product_variants` has zero rows in production.** D4 shipped the importer
  on 29 July and nothing has imported since, so its normalizer still has never
  met a real provider reply — exactly the gap D4's own entry left unclaimed.
  The consequence for this pass is worth stating plainly: **the surface built
  here renders its empty state on every existing product** until an import
  runs. This is the fourth table in this project to be found empty underneath
  a finished-looking surface, after media, tags and `ali_source_categories`,
  and the second one D4 itself surfaced. The generalisation the phase 7 note
  already drew now has four instances.
- **Identifiers only, and no insert branch.** Decision 25 settled that variants
  are imported rather than authored, which made the patch much smaller than the
  specification assumed: the client sends an ordered array of variant ids, the
  position *is* the sort order, and an id that is absent is deleted. Nothing
  else travels, so `source_variant_id`, `source_metadata`, the price and the
  availability are structurally beyond a client's reach. The gallery's
  id-preserving delete/update was copied rather than the tag set's delete-all,
  which would have discarded the provider's own SKU identity on the first save.
- **The three definitions were confirmed identical before anything was
  rewritten.** D4's lesson was that `schemas/04_functions.sql` had drifted from
  production and rebuilding from it silently reverted live behaviour. So the
  live `save_product_draft`, the schema file, and `20260729090000` were each
  hashed with comments and whitespace stripped: all three answered
  `aaf2d3a8fed663240582855a7c5b943b`, and only then was the block spliced in.
  The deployed function now hashes `96bfb789203d03ce337f89912f2492bf`, matching
  the migration and the schema file exactly.
- **Exercised against production after the push, on the owner path.** The
  hosted project has exactly one profile — an administrator — so testing the
  administrator bypass would have proved nothing about a curator. A second
  account was created inside the transaction, promoted by the administrator
  (the trigger refuses self-promotion, and refuses any promotion at all when
  `auth.uid()` is null), and every call below ran as that curator with
  `private.is_administrator()` false: a reorder-and-remove in one patch turned
  `a@0 b@1 c@2 d@3` into `c@0 a@1`; `source_variant_id`, `source_metadata`,
  price and availability all survived it; a foreign identifier, a malformed
  one, the same variant twice, and a JSON null were each refused `22023`; a
  stale revision still raised `40001`; an absent key left the set alone; an
  empty array cleared it. The rollback was then confirmed rather than assumed —
  no variants, no probe account, the product back at its original owner and
  revision.
- **`db push` first, and the bookkeeping checked the way the tool reads it.**
  Decision 28's rule was followed: `--dry-run` reported exactly one pending
  migration, the push applied it, and `supabase_migrations.schema_migrations`
  holds `20260804090000` exactly once — no phantom wall-clock row of the kind
  the A12 correction describes. Pushing before verifying was safe here for a
  specific reason worth recording: **the new block only executes when a patch
  carries a `variants` key, and no deployed client sends one**, so the change
  was inert until the Flutter side landed in the same pass.
- **A live cross-cutting defect found in passing, and fixed in its own
  commit.** `postgrest-dart`'s `.order()` defaults to **`ascending: false`**,
  not true. Eighteen call sites across `curator_repository.dart` and
  `admin_repository.dart` passed no `ascending`, so every one of them read
  **descending**: the curator gallery and its template fields, the tag
  vocabulary, campaign membership, the administrator category, template,
  collection and homepage-section lists, the source-category mapping, the user
  list, and the review queue. Eight were on `sort_order` — a column whose only
  purpose is to define ascending display order — so an administrator's chosen
  homepage order was being shown, and a curator's gallery presented, backwards.
  The intent was never ambiguous: **every place the author wanted descending,
  they wrote `ascending: false` explicitly** (`updated_at`, `revision`,
  `created_at`, `is_hero`, `version`), so the omissions are uniformly the bug.
  All eighteen now state `ascending: true`.
- **Nothing in the suite could have caught it, which is the more useful
  finding.** All 317 tests pass both before and after a change that reverses
  nine screens, because every test — including the 25 whole-app journeys —
  replaces each repository at its own interface, so no PostgREST query is ever
  constructed, let alone sent. The journeys' stated limit ("they prove how the
  app composes, not that the backend agrees") has a sharper edge than phase 12
  records: a defect in *how a query is written* is invisible to every layer of
  testing this project currently has, and this one had been shipped and live.
- **Not done, and not claimed:** no import has ever produced a variant, so the
  panel has never rendered a real row — only the domain helpers and the RPC are
  exercised. There is no widget test for `ProductEditorPage` at all (there was
  none before this either), so the panel's composition is unproven the way the
  watchlist card's was until a journey found it. 317 Flutter tests pass, 19 of
  them new; `flutter analyze` and `dart format` clean.

**29 July 2026 — closing the three open points from D4 and A12**

- **The schema drift was audited, and `create_product_draft` was the only
  one.** All 57 live functions in `public` and `private` were compared against
  `supabase/schemas/*.sql` by hashing each body with comments stripped and
  whitespace removed, so formatting differences could not hide a real one.
  **57 of 57 now match**; before the D4 fix, `create_product_draft` was the
  single mismatch. The first attempt reported 57 drifted, which was the
  comparison's own bug — one side trimmed and the other did not — and is worth
  recording, because an audit that flags everything is as useless as one that
  flags nothing. The script is not kept: it reads the live catalogue and the
  schema files and can be rewritten in a few minutes when it is next wanted.
- **The Dropshipping field mapping still cannot be exercised, so it now
  reports itself.** Invoking `ali-ingest` needs a curator's session, which no
  automated check here has. Instead, a reply that produced no variants, no
  properties and no media logs a warning with the reply's **top-level key
  names** — names only, never the payload. If AliExpress has renamed something
  the first real import says so in the function logs, with exactly the
  information a fix needs, instead of silently importing an affiliate-only
  product forever. Partial evidence already exists: `ali-live`'s live call on
  28 July found `sku_id` and `store_country_code` in the same reply, so the
  wrappers this normalizer unwraps are real and reachable.
- **A pasted key can now be taken back.** `write_provider_key` could replace a
  key but not remove one, and a stored key cannot be read to check it — so a
  typo on first setup left the AI surfaces pointed at a bad credential with no
  route back to the deployment secret except pasting another *working* key,
  which is exactly what someone setting one up for the first time may not
  have. This was filed as a deliberate deferral and was wrong to defer: it is
  the most likely single mistake on a brand-new configuration page.
  `clear_provider_key` (migration `20260803100000`, live) disables the row and
  deletes the Vault secret, so the gateway falls back to the environment
  exactly as before. It refuses the Dropshipping row, which is revoked by
  reconnecting rather than cleared. Exercised against production in a
  rolled-back transaction: connected before, not connected after, the Vault
  row gone, `read_provider_grant` null, and the live grant untouched.
- **Still open, and not mine to close:** no `LOOKTA_*_PROVIDER_URL` or
  `LOOKTA_PROVIDER_ALLOWED_HOSTS` is set, so wave 3 waits on a gateway
  decision. `package.json`/`package-lock.json` at the repository root remain
  untracked.

**29 July 2026 — D4, and a snapshot table nobody had ever written**

- **Taken out of order, deliberately.** Wave 3's remainder needs a gateway
  address that does not exist and a decision about which provider to use.
  D4 needed only D1, which is live. The wave-3 note already said to run C1
  after wave 4 if the two competed; they compete, so this went first.
- **`ali_product_snapshots` had zero rows in production.** Nothing has ever
  written it since it was created on 23 July. `ali-live` reads it on every
  product view to decide whether the price has fallen, so decision 19's
  price-drop pill has never been able to fire — not because the logic was
  wrong but because there was no baseline to compare against. The row belongs
  at import, the one moment a curator accepts a price, and it now lands inside
  `create_product_draft` rather than as a second client write that could leave
  a product with no baseline.
- **The schema file had drifted from production, and rewriting from it would
  have broken imports.** `schemas/04_functions.sql`'s `create_product_draft`
  names `curator_id` for a column called `owner_id`, drops the `trim()`
  production applies to the title and provider identifier, and raises `22023`
  where production raises `23514`. The first migration draft was written from
  that file and failed against production with `column "curator_id" does not
  exist` — which is the good outcome, because a version that *did* apply would
  have silently reverted three live behaviours. The migration was rebuilt from
  `pg_get_functiondef` and the schema file corrected to match.
- **Two null-handling bugs caught before they shipped.** `greatest(NULL, 0)`
  returns `0` in Postgres, so an absent feedback score would have been stored
  as a snapshot claiming the store had **0% positive feedback** — a number the
  drift comparison would then treat as real. Likewise an unparseable currency
  would have failed the constraint and taken the whole import down. Both now
  drop to null: a provider oddity is not a reason to refuse a good product.
- **Exercised against production, then pushed properly.** The whole migration
  ran in a rolled-back transaction as a real actor: two variants inserted, the
  snapshot written with price, currency, feedback and payload readable back,
  `trim()` still applied, an import with no payload creating **no** snapshot
  rather than an empty one, and a negative price plus a currency of `dollars`
  both landing as null without failing. Then `supabase db push`, and
  `db push --dry-run` reports `upToDate: true`.
- **The seller description question was dissolved rather than answered.**
  `detail` and `mobile_detail` were only ever going to be stored "because the
  whole payload does". They are stripped from the payload at normalization, so
  there is no sanitization question to keep parked and most of the payload's
  bytes never land.
- **Not done, and not claimed:** the normalizer's field mapping is written
  against the documented `ds.product.get` shape and **has not been checked
  against a real reply** — the endpoint needs a signed-in curator to invoke,
  which this session cannot do. The failure mode is safe by construction: an
  unexpected shape yields the empty catalogue, so the import still succeeds
  with affiliate data exactly as before. The first real import will confirm or
  correct the mapping — and it now announces itself in the logs rather than
  waiting to be asked (see the entry above). C11's curator surface for
  reordering and removing variants does not exist yet — variants import and
  store, but nothing displays them.

**29 July 2026 — A12, and the table that was already waiting for it**

- **No new table, no new endpoint.** `private.provider_configs` has held
  `model_name`, `fallback_provider_name` and `fallback_model_name` since
  23 July and every one of them was null: the columns were written for the AI
  services and only the Dropshipping grant ever used the table. A12 is three
  more rows in it. The credential-safe half was already built too —
  `provider_grant_status` reports that a credential exists and structurally
  cannot return it — so the only genuinely new thing is a writer.
- **A plain RPC, not an Edge Function.** `ali-ds-grant` is a function because
  it has to exchange a code with AliExpress before anything can be stored.
  Writing a key exchanges nothing, so `write_provider_key` asserts the
  administrator role itself and puts the key straight into Vault, exactly as
  `provider_grant_status` reads state without a function. A key never touches
  a client-writable table, and no surface can read one back.
- **One column splits two surfaces.** `credential_kind` is `oauth` or
  `api_key`. `/admin/settings` keeps the grant rows and their pasted-code
  action; `/admin/ai` takes the key rows and their pasted-key action;
  `write_provider_key` refuses a grant row with `22023`, so a code can never
  be stored where a key belongs. The alternative was hardcoding
  `kind == 'aliexpress_ds'` in the client, which breaks the day a second
  granted provider arrives.
- **Exercised against production before it shipped, then actually shipped.**
  The whole migration ran inside a rolled-back transaction impersonating a
  real administrator: a key wrote and read back, a model-only write left the
  stored key intact, the grant row refused a key, and the live Dropshipping
  grant still read `connected`. Then it was applied for real.
- **Correcting this entry, 29 July 2026.** It first claimed `apply_migration`
  recorded no bookkeeping row. It did: as version `20260729031034`, a
  wall-clock timestamp that sorts *below* `20260801090000` and so fell outside
  the three rows that were checked. A hand-inserted `20260802090000` was then
  added on top, leaving the same migration recorded twice. `db push` refused
  the next migration and named the phantom, which is how it surfaced. The
  statements were moved onto the version matching the local file and
  `migration repair --status reverted 20260729031034` removed the other. **The
  lesson is narrower than "check the table": check it the way the tool that
  will complain does.** Reading the top of a descending sort is not reading
  the table, and a tool that versions by wall clock will always sort under a
  project that versions by intent.
- **The key is preferred, the environment still works.** `callProviderGateway`
  reads the configured key and falls back to the deployment secret when
  nothing is configured — which is every deployment's state right now, so
  behaviour is unchanged until a key is pasted. Four Deno tests hold that
  boundary, including the one that matters most: a configured key must win
  over the environment, and a provider with routing but no key must not send
  an empty bearer token.
- **Deployed and confirmed.** `ai-assist` v5, `translation` v5 and
  `image-edit` v6 are `ACTIVE`, and the deployed `ai-assist` source was read
  back to check it actually carries `callProviderGateway(context.supabaseAdmin,
  "ai_text", …)` — the same list-and-verify the 28 July entry learned to do
  instead of trusting a successful deploy command.
- **What the secrets list then exposed, and it is bigger than A12.** Not one
  `LOOKTA_*_PROVIDER_*` secret exists on the project: no
  `LOOKTA_TEXT_PROVIDER_URL`, no translation or image equivalent, and no
  `LOOKTA_PROVIDER_ALLOWED_HOSTS`. `approvedProviderUrl` throws
  `provider_not_configured` **before** the key is ever consulted, so all three
  functions have returned 503 for their whole existence. `translation` and
  `image-edit` are not "deployed and waiting on wave 3" as this log has
  implied since 23 July — they have never once completed a call in
  production. `AZURE_TRANSLATOR_ENDPOINT`/`_KEY` are set and **no code reads
  them**, which is the shape of the mistake: the secrets were provisioned for
  a direct Azure call, and the code that shipped routes through a generic
  gateway that was never given an address.
- **Not done, and not claimed:** A12 makes the *key* administrator-settable
  and nothing more. The endpoint and its allowlist stay deployment
  configuration on purpose, so `/admin/ai` alone cannot turn an AI surface on:
  wave 3 additionally needs `LOOKTA_PROVIDER_ALLOWED_HOSTS` and one
  `LOOKTA_*_PROVIDER_URL` per kind set with `supabase secrets set`, and a
  gateway to point them at. **There is also no way to clear a stored key** —
  `write_provider_key` replaces one but cannot remove it, so a wrong key must
  be overwritten rather than reverted to the environment fallback. Left out
  deliberately; add it when a key first needs revoking. C1, A13 and A14 are
  untouched.

**29 July 2026 — D3 ships the badges, and the RPC it asked for was
not needed**

- **A filtered read replaced the planned `market_badges` RPC.** The backlog row
  proposed a migration. `product_live_cache_public_read` already restricts the
  table to unexpired rows of approved products, and `select` on it is already
  granted to `anon` — both verified in
  `supabase/schemas/05_policies_and_grants.sql` rather than assumed — so the
  "only when there is current market data" rule was already enforced by the
  database. `fetchMarketBadges` filters on product, country and currency and
  reads the same `payload` shape `ali-live` writes, merging the row's own
  `observed_at` column back in. No migration, no deploy: the badges work
  against production as it already stands.
- **One read per surface, not one per card.** `marketBadgesProvider` is keyed
  on the comma-joined identifiers of a whole grid or rail, so a screenful is a
  single query that re-keys itself when the surface's products change. Both
  card surfaces are covered: `ProductGrid` and the home rail are the only two
  `ProductCard` call sites in the app.
- **The badge row is measured, not guessed.** The grid and rail fix card height
  before a card renders, so the row has to be paid for in advance. A first pass
  budgeted a flat `30 * textScale`, which the widget test caught overflowing by
  5 pixels — and would have failed worse in Arabic at large text, where a
  fallback font's line box is taller and a `Wrap` could take a second line.
  `marketBadgeExtent` now lays out one glyph with a forced strut at the
  shopper's own text scale, and the badges sit in a `Row` that can never wrap.
  Two tests hold it: a badged grid reserves more height than a bare one, and a
  badged grid at Arabic 1.6× raises no overflow.
- **A cached quote can never read as a live one.** The observation time rides
  both the tooltip and the accessible label, and `hasMarketBadge` refuses to
  badge an unavailable product or an observation carrying neither a shipping
  cost nor an estimate. One unreadable cache row is logged and skipped rather
  than blanking every other card.
- **Not done, and not claimed:** this badges only what a product page already
  observed, so a product nobody has opened in the shopper's country and
  currency has no badge — backfilling that would mean a provider call per card,
  which decision 19 declined. Suite green: 288 tests, `flutter analyze` clean.

**28 July 2026 — connected, and D0 ran as a side effect**

- **The grant is live.** An administrator connected through the Provider
  connections card. `provider_grant_status` reports `is_connected: true`,
  `connected_account: progware@gmail.com`, `access_expires_at` 24 hours and
  `refresh_expires_at` 48 hours from connection — the documented `test`-status
  lifetimes, confirmed rather than assumed. Decision 27's L1/L2 are no longer
  theoretical: L1 has a real token to refresh on use, and L2 has a real
  deadline to watch.
- **D2 was called against the live gateway, not just deployed.** The stale
  `product_live_cache` row for a real approved product (`245e7a4a-…`, cached
  before the grant existed) was cleared and `ali-live` was called again
  directly. It answered `shipping_amount: 0.19`, `delivery_min_days: 6`,
  `delivery_max_days: 10`, `ship_from_country: "CN"` — the exact four fields
  decision 10 accepted as permanently null on 27 July, now populated from a
  real `aliexpress.ds.freight.query` reply. The row landed in
  `ali_market_snapshots` through the same insert every observation already
  used, so nothing downstream needed to know the source changed.
- **This is D0, run for free.** The probe row in the D backlog asked whether a
  product is sold to SA and whether DS freight actually populates for a GCC
  destination; both are now answered by a live reply instead of the
  documentation. What one product's success does not settle: what a
  *refused* product answers (the documented country-refusal text was never
  triggered, since this item ships fine), and whether a refresh actually
  rotates the token, which needs one refresh-on-use cycle to observe and
  cannot be checked on day one of a 24-hour access token.
- **Not done, and not claimed:** the connection is six hours old at the time
  of this entry, so L1's refresh-on-use path has not yet fired for real —
  today's access token is still valid. Whether it refreshes cleanly, and
  whether decision 27's rotation question resolves either way, is only
  observable once a call lands after the 24-hour mark. `ali-sync`/`ali-orders`
  (D5, A1, A2) still do not exist, so DS-informed drift detection remains
  exactly as far off as it was before connection.

**28 July 2026 — the Dropshipping grant is live, and so is six days of
backlog it was blocked behind**

- **`db push` refused outright, and the reason mattered more than the fix.**
  Pushing migration `20260801090000` surfaced 19 remote migration versions with
  no local file and 20 local files the remote had never seen — starting at
  `20260726090000`, six days before this session. The project's own habit of
  exercising every migration inside a rolled-back transaction before writing
  its file (visible throughout this log) had been mistaken for the migration
  actually shipping. It had not: `curator_metrics`, `set_campaign_status`, the
  administrator workflow functions, the wave-1 analytics reads, and the live
  fix for the 31 July product-404 defect were all still absent from the
  database an administrator was actually using. **Live verification and a live
  push are two different claims, and only the rollback habit had been checked
  for.**
- **The fix was not `db pull`'s own suggestion.** Its repair path would have
  marked all 20 pending migrations — including this session's own — as
  already applied without ever running them, which would have silently frozen
  the schema at its 26 July state forever: no future `db push` would ever see
  them as pending again. Declined. Instead each of the 20 files was applied for
  real, in chronological order, verified against the live database, and only
  then marked applied — the same discipline the CLI's bookkeeping demands,
  just done in the right order. `migration repair --status reverted` also
  cleaned up 18 further phantom entries the apply tool itself generated during
  this pass, so a future push starts clean: `db push --dry-run` now reports
  `upToDate: true` with zero pending migrations.
- **One of the six days of backlog was a live customer-facing defect, now
  actually fixed rather than only rolled back.** `20260731105000` — the
  product-detail 404 for products with a private curator — was applied for
  real in this pass. Every public product page had been carrying that bug in
  production since 31 July regardless of what this log recorded as verified.
- **`ali-live` and `ali-ds-grant` are deployed and `ACTIVE`.** D2's logistics
  merge is live in the same function that already serves every product-detail
  market read, with no client change; D1's grant client is behind a new
  function only an administrator's session can reach. Confirmed via
  `list_edge_functions`, not inferred from a successful deploy command.
- **Not done, and not claimed:** the Dropshipping application secrets
  (`ALIEXPRESS_DS_APP_KEY`/`ALIEXPRESS_DS_APP_SECRET`) are not set, so no grant
  exists yet and every DS call still returns null exactly as before this
  session — decision 27's L1/L2 have nothing to refresh or watch until an
  administrator connects one. D0 remains unrun for the same reason: the first
  real call happens the moment a grant exists, not before.

**28 July 2026 — C9, and the two DS test files that never ran**

- **The `_shared` tests were silently not running.** The previous entry's two
  new modules import `@supabase/supabase-js`, and `_shared` had no `deno.json`
  of its own, so the README's documented per-directory test loop entered it and
  failed type-checking — reporting an error about an import, not a test result.
  `media_test.ts` was collateral: it had passed there for weeks. A four-line
  import map beside them restores all three files. **17 tests in that directory
  now execute; before this change, none did.** Same failure class as the media
  guard in the entry below: a check that reports something other than what it
  measures.
- **C9 needed a writer before it needed a lookup.** The backlog filed it as
  client wiring over a live table, but `ali_source_categories` had **no writer
  at all** — `/admin/source-categories` reads and maps rows that nothing
  inserts, so the table was empty and every mapping screen was a blank page.
  `ali-ingest` now upserts each product's own AliExpress category on the way
  past, preserving `category_id` on conflict so an administrator's mapping
  survives every later ingest of the same category, and returns the mapped
  Lookta category. The bulk import files each product under its own mapped
  category and falls back to the curator's batch choice, which also picks the
  specification template the draft adopts.
- The provider names the category at two levels; the second is what a curator
  would recognise, so it wins and the first is the fallback. A reply carrying a
  category *name* but no identifier maps to nothing rather than to a name — the
  name cannot key the table. A failed upsert leaves the suggestion null rather
  than failing the preview.
- `mapped_category_id` is **optional** in the contract and validated as an
  identifier before it can reach `create_product_draft`. Optional because the
  closed transport model refuses unknown fields: an older deployment answering
  without it must still parse, which is what makes the client safe to ship
  ahead of the function.
- 47 Deno tests (17 of them in `_shared`, which is 17 more than were running),
  283 Flutter tests, clean `dart analyze`, `dart format`, `deno check --frozen`,
  `deno fmt` and `deno lint`.
- **Not done, and not claimed:** `ali-ingest` is not redeployed, so the live
  function still answers without `mapped_category_id` and no source category
  has been recorded yet. Until it is deployed, C9 changes nothing a curator
  sees.

**28 July 2026 — the Dropshipping grant, and the four null fields**

- **Migration `20260801090000` was exercised against the live database inside a
  rolled-back transaction**, the habit this project already uses. A grant
  round-tripped through Vault (`A1`/`R1` written, read back decrypted); a second
  write rotated the pair in place to `A2`/`R2` with **one** secret created, not
  two, which is what makes a rotating refresh token safe to store; a refresh
  passing a null account kept the original one rather than blanking it; an
  unknown provider kind read back null; the alert processor wrote exactly one
  notification for the one active administrator and **zero on a second run**,
  so an approaching expiry is announced once rather than hourly. Afterwards the
  database held no new secret, row, function or cron entry — the rollback was
  confirmed, not assumed.
- **The signing footgun was the reason for a separate client.** The
  signature-algorithm guide gives system interfaces a different rule than
  business ones: `/auth/token/create` and `/auth/token/refresh` prepend the API
  path and pass no `method`. `signedAliExpressRequest` does neither, so reusing
  it would have failed as an opaque signature rejection. Both rules are now
  covered by tests, which is the cheapest place for that difference to be
  visible.
- **`ali-live` augments rather than repoints.** The affiliate method keeps
  answering price, tax and eligibility exactly as it did; Dropshipping fills
  only `shipping_amount`, `delivery_min_days`, `delivery_max_days` and
  `ship_from_country`. Every failure path leaves those four null, so the change
  was safe to merge before the application had ever been connected. The one
  behaviour it does add: a product the provider refuses to sell to the
  destination is now marked unavailable rather than quoted at a price nobody
  can buy at.
- 14 Deno tests over the two new modules, 281 Flutter tests, clean
  `flutter analyze` and `dart format`, clean `deno check`/`deno fmt`.
- **Not done, and not claimed, at the time this entry was written:** nothing
  deployed, migration not applied. **Superseded the same day** — see the entry
  above, written after the migration backlog this one was blocked behind was
  discovered and cleared. The application still has never been connected, so
  no DS call has been made against the live gateway and D0 remains unrun —
  every parser here is tested against the documented envelope, not an observed
  one.

**31 July 2026 — a misreport in the shared media guard**

- **`approvedMediaUrl` conflated "I could not read the configuration" with
  "this host is not approved."** It read `SUPABASE_URL` to learn this
  deployment's own storage hostname and let any failure from that read escape.
  `media-health` catches every throw from the guard as `host_not_approved`, so
  a denied or malformed environment read would have marked **every image in
  the catalogue** as living on an unapproved host — and by decision 16 an
  inconclusive reference is never selectable for cleanup, so none of it could
  have been repaired from the console either.
- Found by running the Edge Function tests without `--allow-env`, where four
  media-health probe tests failed for a reason that had nothing to do with the
  probe. The first instinct was to document the flag; that would have left the
  production misreport in place and taught CI to grant a permission to make a
  symptom disappear.
- The read now resolves to "no storage host of our own" when it fails, which
  is the safe direction: provider images keep working and a storage address is
  refused rather than waved through. Three tests in
  `supabase/functions/_shared/media_test.ts` pin it — a provider host resolves
  with no permissions at all, the hostile variants are still refused, and the
  fragment is still dropped.
- All 30 Deno tests pass with no permission flags, and the README says why
  that is deliberate rather than incidental.
- **Both consumers redeployed:** `media-health` is version 2 and `image-edit`
  version 4, both `ACTIVE` with `verify_jwt` unchanged at `true`. The deployed
  `_shared/media.ts` was read back to confirm it carries the guard, and an
  anonymous call still answers `401`.

**31 July 2026 — Phase 11 web parity, and the 404 it uncovered**

- **Every public product page was returning 404, and had been.**
  `product_detail_locale` inner-joined `public.profiles`. `profiles_public_read`
  exposes a profile only when it is active, public, and held by a curator or
  administrator, and `is_public` **defaults to false** — the seeded owner of all
  twelve products has it false. So the join dropped the row and the read model
  answered `null` to every anonymous caller. Confirmed live before the fix: as
  `anon`, twelve approved products are readable but their owner profile is not,
  and `product_detail_locale` returned `null` for every slug. The same call is
  what the signed-out Flutter app makes, so the app's product page was equally
  dead. Nothing alerted, and no unit or widget test could have: both surfaces
  mock this boundary.
- Migration `20260731110000_publish_products_without_a_public_curator`, applied
  to the hosted project, makes the join outer and returns `curator: null` when
  the profile is invisible. **Attribution is the curator's to publish; the
  product is the catalogue's.** `contracts/schemas/product_detail.schema.json`
  drops `curator` from `required` and accepts null, `ProductDetail.curator` is
  nullable, and the product page renders the curator card only when there is
  one. Verified live as `anon` afterwards: the same slug returns its title,
  six media rows, `Sold by Luxus Store`, `76.95 SAR`, and `75.36 AED` from the
  same call, with `curator: null`.
- **The four editorial routes were showing the whole catalogue.** Category,
  collection, campaign, and curator pages each called `getProducts()` and
  ignored their own entity, so `/en/category/lighting` listed every product and
  `/en/curator/:id` listed products that curator never wrote. They now call
  `category_facets_locale`, `collection_public_locale`, `campaign_public_locale`,
  and `curator_public` — all four already granted to `anon`, all four already
  applying visibility, publication windows, and membership. One
  `getEditorialPage` covers them because all four return the same shape.
  Verified live: `/en/category/lighting` renders exactly its three products.
- **Market context is live.** `lib/market.ts` mirrors
  `MarketPreferences` (the same eight currencies, the same eight destinations,
  KWD still absent for the reason in decision 8). A header picker of two native
  selects writes one cookie; `readMarket` refuses anything not on the lists
  before it can reach an RPC parameter. Verified live: `AED-AE` renders AED
  prices and puts `AED` in the product's structured data, and a cookie of
  `XXX-ZZ` falls back to SAR. Three `node --test` cases cover that validation —
  no test dependency was added, Node runs the TypeScript directly.
- The product page gained highlights, pros, cons, specifications, tags, "Sold
  by", the internal related rail, and a share action on `navigator.share` with a
  clipboard fallback. `aggregateRating` is deliberately **not** in the
  structured data: the Curator rating is Lookta's own evaluation, not an average
  of shopper reviews. The card's unlabelled rating badge is gone — the rating is
  now the third labelled signal beside positive feedback and 30-day orders, with
  its own accent, per the product guardrail.
- **Fixtures no longer mask a configured deployment.** Every fallback is gated
  on there being no Supabase configuration at all. Before, a deleted product or
  an unknown category slug rendered demo content on a live site. Verified both
  ways: configured, an unknown slug is 404 and the home page lists the twelve
  real products; unconfigured, the same build serves three fixtures, its demo
  category, and a 10-URL sitemap.
- Sitemap covers products, categories, collections, campaigns, and curators in
  both languages with reciprocal `alternates`. Live: 34 URLs — twelve products
  and four categories in two languages, plus both home pages. Collections,
  campaigns, and curators contribute none because the project has no published
  collection or campaign, and its only profile is private. Canonical and
  `languages` metadata now exist on every editorial route, not only on product.
- Accessibility: a skip link, `lang` on the locale switch, visually hidden
  labels on both selects, gallery `alt` on the first image only rather than the
  product name five times, and the three-column signal row collapsing to one on
  a phone. The new accents use `border-inline-start`, so RTL mirrors.
- Reading the market cookie makes every price-bearing route render per request.
  The reads stay cached 45 seconds per market, so the cost is a render, not a
  round trip. Product pages are no longer prerendered at build.
- **Curator attribution is live, by the product owner's decision.** Migration
  `20260731130000_publish_curator_profiles_by_default` inverts the `is_public`
  default and publishes existing active curator and administrator profiles.
  `profiles_protect_authorization` refuses an `is_public` change unless
  `private.is_administrator()`, which reads `auth.uid()` and is false inside a
  migration, so the trigger is disabled for exactly that statement rather than
  weakened. Dry-run first inside a rolled-back transaction, then applied.
  Verified live as `anon`: `product_detail_locale` returns its curator,
  `curator_public` returns the profile with all twelve products, and the served
  page carries `Curated by progware` linking to `/en/curator/fb946118…`. The
  sitemap gained the curator route. **Open item:** no screen can hide a profile
  again — see decision 24.
- `web/npm run check`: passed. `web/npm test`: 3 passed. `web/npm run build`:
  passed, configured and unconfigured. `dart analyze lib test`: passed.
  `dart format`: no changes. `flutter test test/features/catalog`: 49 passed.
  The full Flutter suite was **not** green at the time of this entry, for an
  unrelated reason: `test/journeys_test.dart` fails to load because another
  session's in-flight `AdminRepository` additions are not yet reflected in its
  fake. Nothing in this pass touches that file.

**31 July 2026 — Wave 1 analytics, Phases 7 and 8**

- **Four RPCs, chosen because they were blocked on nothing.** The plan's own
  dependency table shows most analytics contracts wait on affiliate orders
  (A1) or drift detection (A2); `admin_stats`, `curator_product_stats`,
  `curator_metrics` and `following_feed_locale` wait on neither, because
  `product_events`, `page_events` and `curator_follows` have been written
  since phase 4. They had real data on the first live call.
- **One counting rule, written once.** A view is a view event, a save is saves
  minus unsaves floored at zero, and a click is an outbound buy tap — defined
  in the migration and shared by all three statistics functions rather than
  restated per surface. Verified live: `curator_metrics`,
  `curator_product_stats` and `admin_stats` all reported **8 views and 1 click**
  for the same catalogue, which is the specification's requirement that a
  curator and an administrator never read different numbers.
- **Authorization is in the function, not the grant.** `product_events` is
  readable only by the account that generated the event or by an
  administrator, so a curator — who owns the product but not the events about
  it — cannot reach these figures through row-level security. Verified live
  inside a rolled-back transaction: a shopper is refused `admin_stats` and
  `curator_metrics` with `42501` and sees only zeros from their own statistics;
  `anon` cannot execute any of the four. `following_feed_locale` stays
  `security invoker` like every other locale read, and returned **12 converted
  cards** for a follower inserted under test — converted because of the FX fix
  earlier the same day.
- Advisors after applying: no new class. The three `security definer` reads
  join the accepted "authenticated can execute" list alongside
  `admin_catalog_overview`; the invoker read does not appear at all.
- Surfaces: Curator metrics now reads the RPC instead of deriving counts, and
  gains views, net saves, outbound taps, followers, and last-submitted. A new
  `/admin/engagement` page reports the same figures catalogue-wide with
  country and placement breakdowns. The curator dashboard gains its own reach
  panel and Home gains a followed-curators rail — both render **nothing**
  rather than zeros when empty, because three zeros read as a measurement of
  failure rather than an absence of data.
- 272 tests pass; the console walk now covers sixteen destinations.

**31 July 2026 — Phase 12 whole-app journeys, and Phases 5, 6, 8**

- **Twenty-five journeys now drive the shipped app**, closing the exit check
  that phases 5, 6 and 8 had each recorded separately. The harness boots the
  real `LooktaApp` over an in-memory database and replaces only the remote
  boundaries — auth, account, engagement, administrator, saved products, and
  device messaging — each at its own repository interface rather than at the
  provider that reads it, so guards, parsing and failure mapping still run.
- **`flutter test` refuses to start anything under `integration_test/` without
  a connected device**, and this project has no desktop or web target. Rather
  than leave the journeys unrun, they are libraries that two entry points call:
  `test/journeys_test.dart` under the ordinary binding, which is what CI and
  every local run execute, and `integration_test/app_test.dart` under the
  integration binding for a device or emulator. Neither entry point holds test
  code, so a device run can never quietly cover more than everybody else's.
- Assertions read the rendered localization bundle rather than English
  literals. The shipped default language is Arabic, and journeys asserting
  `'Sign in to continue'` would have been testing a screen no shopper sees.
- **The journeys found three real defects on their first runs**, which is the
  argument for them:
  - the watchlist card was a coloured `Container`, so its tappable rows
    painted ink behind the card's own background and the framework asserted;
  - Broadcasts overflowed by 12 pixels because its fixed-width dropdowns had
    no `isExpanded`, so a long Arabic label could not shrink. Nine dropdowns
    elsewhere already set it; the eleven that did not now do;
  - and in the harness itself, Drift's query streams complete on the real
    event loop, which the test binding's fake clock never advances — so any
    screen reading local state sat in its loading state forever. Draining real
    async before settling fixed it, and then surfaced two plugin errors that
    fake async had been hiding.
- Coverage by phase: **5** — a signed-out visitor, a shopper refused a curator
  route, a role granted and later revoked by the server, a disabled account,
  sign-out revoking a workspace mid-session, a shared curator link surviving
  sign-in with its query intact, and the password form appearing only with a
  recovery session. **6** — a delivered notification opening its validated
  internal route, an external destination on the same row refused, the inbox
  marking messages read, a tapped device notification navigating while a
  hostile one does not, and saved searches and watchlists surviving restart and
  auth refresh. **8** — all fifteen console destinations loading, a partial
  bulk run reporting each product on its own, a destructive delete doing
  nothing until confirmed, an approval leaving an audit entry, and an
  administrator still unable to change their own authorization. **3 and 12** —
  a guest reaching a product with no account, a search round trip, a shortlist
  surviving restart, and that shortlist migrating into a new account exactly
  once, leaving nothing behind locally.
- 264 tests pass; `dart analyze` and `dart format` are clean.

**31 July 2026 — Phase 10 FX refresh, the one live regression**

- **The defect was structural, not a missing cron line.** All 56 `fx_rates`
  rows expired on 27 July at 21:26 UTC. `fx_rates_fresh_read` is
  `using (expires_at > now() or private.is_administrator())` and
  `catalog_search_locale` is `security invoker`, so an expired table is an
  *empty* table to a shopper and every converted price fell through to `null`.
  Confirmed live before the fix: `fresh = 0, total = 56`.
- The obvious fix — schedule the existing `fx-refresh` Edge Function — is not
  available. Calling an Edge Function from `pg_cron` means `pg_net` plus the
  service key read from Vault, and this project's Vault is empty; the only
  local secrets file holds the AliExpress and Azure keys, not a service role
  key. Installing the synchronous `http` extension was rejected instead of
  worked around: it defaults to PUBLIC execute and adds an SSRF surface, which
  would break two of the audit rules Phase 9 just verified clean.
- **So the refresh moved into SQL, where it needs no credential at all.**
  `public.process_fx_refresh()` publishes the GCC pegs from constants and reads
  only EUR/GBP from frankfurter.dev, which is key-free. It therefore schedules
  exactly like the other three processors — no Vault, no secret, no Edge
  Function invocation. The pegs are written unconditionally, so a provider
  outage can degrade EUR/GBP but can never leave the primary GCC market
  unconverted.
- pg_net is asynchronous: `net.http_get` returns an id and the response lands
  in `net._http_response` only after commit. The processor is two-phase across
  invocations — collect the previous run's answer, publish, dispatch the next
  request — with the in-flight id in a single-row `private.fx_refresh_state`.
  Verified in that order live: run one wrote **30** rows (pegs only, no
  response yet), run two wrote **56**.
- Verified after applying: `fresh = 56, total = 56`, 26 rows sourced
  `frankfurter.dev` and 30 `central_bank_peg`; `cron.job` lists
  `lookta-fx-refresh` at `20 * * * *`, active; execute is granted to
  `service_role` and `postgres` only. The end-to-end check that matters ran
  **as `anon`**: `catalog_search_locale` returned a non-null price for all
  twelve seeded products in SAR, AED, USD, and EUR.
- The dry run was done first, inside a transaction seeded with a real
  provider response and rolled back, so the logic was proven before anything
  was applied.
- `supabase/functions/fx-refresh/index.ts` is **kept but marked superseded**.
  Deleting a deployed function is outward-facing and the working rules require
  a recorded scope decision first, so the recommendation is written up as
  decision 18 for the user to confirm.

**28 July 2026 — Phase 8 administrator console and Phase 9 audit**

- **The console needed almost no backend, and that is the finding.** Every
  administrator table already carried an `*_admin_all` row-level policy and
  `authenticated` already held blanket table grants, so categories, tags,
  templates, template fields, collections and membership, homepage sections,
  source mapping, broadcasts, settings, and audit history are plain PostgREST
  reads and writes against row-level security — the same shape the engagement
  feature uses for its owner-scoped tables. No new policy, no new grant, and no
  new endpoint was written for any of them.
- Migration `20260730090000_add_administrator_workflow`, applied to the hosted
  project, adds only the five things row-level security cannot express:
  `admin_catalog_overview` (one round trip instead of a dashboard that opens a
  dozen), `set_product_publication`, `override_curator_rating`,
  `delete_product`, and `resolve_media_health`. Execute grants are explicit in
  the migration itself rather than assumed from the declarative schema — the
  same drift class fixed on 27 July — and were read back from `pg_proc.proacl`
  after applying.
- **`review_product` still owns every pending decision.**
  `set_product_publication` covers only what happens to a product that has
  already been published once (approved ↔ unpublished, and either back to
  rejected with a note), so the two paths can never disagree about what is in
  the queue.
- **A rating override does not bump `editor_revision`.** That column is the
  curator's edit-conflict token; bumping it would make an open editor conflict
  over a field the curator does not write. The rationale is required even when
  clearing an override, because recording the disagreement is the point of the
  field.
- **Delete is guarded rather than freely offered.** `affiliate_clicks`,
  `collection_products`, and `product_campaign_items` all reference a product
  with `on delete restrict`, so the RPC catches the refusal and answers with the
  reversible alternative: unpublish. Verified live against a product carrying
  click history.
- **Bulk moderation is sequential and per-product, not one transaction.** A
  batch where four succeed and one is refused should keep the four, so the
  client loops, collects each outcome, and names the product that failed and the
  server's reason — the same shape the curator's bulk import uses. Capped at 25.
- New `supabase/functions/media-health`, the twelfth Edge Function, deployed as
  version 1, `ACTIVE`, `verify_jwt = true`, and asserting `administrator` in its
  own body as well. It probes a bounded page of approved-product image
  references with `HEAD`, falling back to a one-byte ranged `GET` when a CDN
  refuses the method, six at a time, only on the approved media hosts. **Only a
  definite `404` or `410` counts as missing**: a timeout, an unapproved host, or
  a server error is `needs_review` and cannot be selected for cleanup at all.
  Cleanup re-probes every selected reference on the server first and skips
  anything that recovered; `resolve_media_health` then removes the survivors,
  renumbers gallery order, promotes a new hero if the old one went, and
  unpublishes an approved product that lost its last image. That RPC is granted
  to `service_role` **only**, so a reference cannot be removed without the
  server-side recheck.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`:
  approved → unpublished kept its original `approved_at` → republished stamped a
  fresh one → `approved → pending` refused `23514` → rejecting without a note
  refused `23514` → an override without a rationale refused `23514` → a rating
  of 7 refused `22023` → 3.5 stored with `editor_revision` unchanged → deleting
  a product with click history refused `23503` with the unpublish message →
  removing one image renumbered the gallery to `0:true,1,2,3,4` → removing the
  rest unpublished the product. Afterwards the project still held 13 products,
  77 media rows, and zero audit events.
- Flutter: new `lib/features/admin` with three domain files, one repository over
  row-level security plus the five RPCs and the two administrator Edge
  Functions, seventeen providers, and fourteen surfaces. Grouped navigation
  (Overview, Catalog, Intelligence, People, Money and moderation, App global
  settings) replaces the flat placeholder list, and labels stay visible at every
  width because the destinations are too numerous and too similar for icons
  alone. `AdminCard` is a `Material` rather than a decorated box so a `ListTile`
  inside it can still paint its own ink — caught by a widget test, not by eye.
- Reuse over reinvention: `ProductWorkflowStatus`, `statusLabel`,
  `statusAccent`, `StatusPill`, `curatorFailureMessage`, `curatorFailureCode`,
  `CuratorMedia`, `LooktaImage` with its crop, and every `Lookta*` state widget
  come from the existing curator and shared layers. Direct correction opens the
  curator editor rather than a second, divergent form, because an administrator
  already satisfies `private.can_edit_product`.
- 288 localized strings added to both bundles, Arabic included. Three English
  strings needed typographic apostrophes: `use-escaping: true` makes a straight
  quote an ICU escape and `gen-l10n` refuses it.
- **Phase 9 authorization audit, run against the live database.** Clean on every
  count: no table without row-level security, none with row-level security but
  no policy, no update or insert policy missing its `WITH CHECK`, no policy
  granted to `PUBLIC`, no write grant to `anon`, no function in `public` left on
  the PUBLIC execute default, no `security definer` function without a pinned
  `search_path`, and no foreign key without a covering index. The eleven
  `private` functions reachable by `anon` or `authenticated` are exactly the
  deliberate grants in `05_policies_and_grants.sql`.
- **Negative role and ownership tests: 27 attempts, all refused.** A shopper and
  a second curator each tried to read and update another user's draft product,
  read another user's saved search, read `audit_events`, call all five
  administrator RPCs, promote themselves to administrator, and create a
  catalogue tag; an anonymous reader tried the draft, the audit log, and the
  overview. Every ownership read returned zero rows and every privileged call
  raised `42501`. Self-promotion is refused twice over — by the profile update
  policy and by the `private.protect_profile_authorization` trigger, which also
  blocked the test's own setup until it acted as an administrator. All inside a
  rolled-back transaction; row counts were identical afterwards.
- **Secret isolation verified by scanning, not by assertion.** The 32-character
  AliExpress app secret and the 84-character Azure translator key appear in none
  of the 1,760 git-tracked files and in none of the built APK's bytes.
  `supabase/.env.local` is git-ignored, and `web/` declares only
  `NEXT_PUBLIC_SITE_URL`, `NEXT_PUBLIC_SUPABASE_URL`, and
  `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`.
- **A live defect the FX freshness check found.** All 56 `fx_rates` rows expired
  on 27 July at 21:26 UTC, and `catalog_search_locale` now returns `null` for
  every price — confirmed by calling it. `fx-refresh` has no `pg_cron` entry:
  the three scheduled jobs are all SQL processors, and scheduling an Edge
  Function needs `pg_net` with the service key in Vault, which is empty. Not
  fixed here — it is Phase 10 scope and needs a key this session does not hold.
- Security advisors report only the accepted "authenticated can execute this
  `security definer` function" class, now including the four new administrator
  RPCs. `resolve_media_health` is deliberately absent from that list, which
  confirms it is unreachable by `authenticated`. One genuinely new item:
  leaked-password protection is disabled — a console toggle, not code.
- Every unauthenticated shape at the deployed `media-health` gateway is refused
  with `401`: no token, a `GET`, the publishable key, and a malformed token all
  stop before the function body. The body itself still needs a signed-in
  administrator session, which is the `integration_test` gap in phase 12.
- `dart analyze`: passed, no issues. `dart format`: applied. `flutter test`:
  passed, 239 tests (was 197). `deno fmt --check`: 39 files. `deno lint`: 26
  files. Frozen `deno check`: all twelve functions. `deno test`: 27 across five
  functions, 7 of them new in `media-health`. Thirteen contract files parse.
  Configured development Android build (`assembleDevDebug`) passed — the build
  tree had to be renamed aside first, the NFS behaviour already recorded in
  `.gitignore`. The web catalogue was not rebuilt: no file under `web/` changed
  and no read-model shape moved.

**28 July 2026 — reported interface defects**

- **Product detail was unusable on a phone.** The sticky action bar wrapped its
  content in a plain `Center`. `Scaffold` lays a bottom bar out against the
  full screen height, and `Align` with no height factor fills a bounded
  constraint, so the bar measured the whole 844pt viewport, sat at offset zero,
  and covered the page with its own `BackdropFilter` and translucent surface.
  The buttons appeared floating mid-screen over a blurred layer with no visible
  app bar or content. Fixed with `heightFactor: 1`; the detail widget test now
  asserts the bar reaches the bottom edge and takes under half the screen, and
  fails at exactly 844 without the factor.
- The search placeholder is now `Find Lookta` / `ابحث في لقطة`. The previous
  editorial sentence forced the field to wrap.
- Arabic renders the product name as **لقطة**, not the transliteration لوكتا,
  across `app_ar.arb` and the four web strings.
- The type ramp is trimmed by roughly an eighth. `TextTheme.apply` with a font
  size factor cannot do this: `ThemeData.textTheme` carries null sizes until
  Material localizes its geometry, so the sizes are set per role, including
  `headlineMedium`, which previously came from that geometry and would
  otherwise have outgrown `headlineLarge`.
- Search filters gained a `RangeSlider` bound to the minimum and maximum price
  fields, so either can drive the other. Its range comes from the loaded
  results and widens as more pages arrive; with no price spread there is no
  slider rather than a fabricated range.

**29 July 2026 — Phase 7 curator discovery and bulk import**

- New `supabase/functions/ali-discover`, the first of the three missing Edge
  Functions to land. It calls `aliexpress.affiliate.product.query`, the only
  discovery method app key `521186` is entitled to, and answers with a bounded
  page of candidates. Registered in `config.toml` with `verify_jwt = true` and
  it asserts `curator`/`administrator` itself, the same double check
  `ali-ingest` uses.
- **Ranking and filtering happen in the function, not the client.** The
  provider sorts only by price or by sales volume, so commission ordering, the
  zero-commission exclusion, and the minimum orders/commission/discount
  thresholds are applied server-side over the returned page. Ordering is
  therefore within a page, which is why the surface pages rather than
  scrolling; the response carries the provider's own record count so the
  curator can see how much is behind it.
- Two provider realities are stated rather than hidden. The
  `relevant_market_commission_rate` substitution follows the provider's own
  documented rule, and `hot_product_commission_rate` is reported separately
  because the payload never flags which records are hot products. No GCC
  currency is quotable, so a SAR request is answered in USD and the surface
  says so instead of relabelling the number. The specification's hot-product
  and promotion discovery tabs are not built at all: both methods are refused
  for this key, and the page says that in one line.
- **A destination is never echoed from the payload.** `product_detail_url`
  arrives as provider text and is discarded; the candidate's address is built
  from its identifier as `https://www.aliexpress.com/item/<id>.html`, so this
  function cannot become a source of unapproved links. Covered by a test.
- Flutter: `contracts/schemas/ali_discover_{request,response}.schema.json`, a
  strict `AliDiscoverResponse` transport model, `DiscoveryQuery` with its
  repository, two providers, and `/curator/discover` — which the workspace
  navigation already listed and which previously opened a placeholder. Country
  and currency come from the curator's own market preferences.
- Bulk import takes at most ten and runs **sequentially**, re-fetching each
  candidate through `ali-ingest` before creating its draft, so a draft is built
  from server-validated source facts rather than a discovery row that may be
  minutes stale. Products already in the catalogue are found in one query
  before the loop and reported as **skipped** rather than paid for and refused
  by the unique constraint. The report separates imported, skipped, and failed,
  and names the server's reason for each failure. A batch takes one Lookta
  category the curator picks: source-category mapping is administrator
  governance and does not exist yet.
- Live verification against the AliExpress gateway using the repository's own
  signing and normalization code: `product.query` returned 48 candidates for
  `desk lamp` shipping to `SA`, all at 7% commission, with prices, discounts
  and 30-day order counts; the Arabic request returned Arabic titles; the
  commission ordering held across the whole page and every generated
  destination was on the approved host.
- Deployed to `bblputvpaalqekxxican` and `ALIEXPRESS_DISCOVER_METHOD` set;
  the function is version 1, `ACTIVE`, `verify_jwt = true`. Every
  unauthenticated shape is refused at the gateway with `401` — no token, a
  `GET`, the publishable key, and a malformed country all stop before the
  function body, the same posture `ali-ingest` has. The deployed body itself
  has not been exercised end to end: that needs a signed-in curator session,
  which is the `integration_test` gap already tracked in phase 12.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 197
  tests (was 193). `deno fmt --check`: 36 files. `deno lint`: 24 files. Frozen
  `deno check`: all twelve functions. `deno test` in `ali-discover`: 6 new
  tests covering envelope reading, the built destination, the relevant-market
  rate, derived discounts, and the ranking rules. Configured development
  Android build (`assembleDevDebug`) passed.
- A device APK built with a bare `flutter build apk --debug --flavor dev`
  reached the sign-in screen and answered every attempt with the network
  failure copy. It carried no `--dart-define-from-file`, so `hasSupabase` was
  false and `authRepositoryProvider` served `DemoAuthRepository`: a
  configuration gap that reads as a connectivity fault. Always build device
  APKs with `scripts/build-dev-apk.sh`; the configured artifact is
  `app-arm64-v8a-dev-debug.apk`, never `app-dev-debug.apk`.

**29 July 2026 — Phase 7 tags and non-Arabic catalogue copy**

- Migration `20260729090000_stage_tags_and_translations_in_editor`, applied to
  the hosted project, closes the same class of gap media had before
  `20260728110000`: `public.product_tags` and `public.product_translations`
  carried **only an administrator write policy**, so a curator could never tag
  or translate their own product. Both now travel with the draft through
  `save_product_draft` under `tags` and `translations` keys — the same
  complete-set shape `specs` and `media` use — so they inherit its ownership
  check, expected-revision conflict, and transaction. No new endpoint, no owner
  RLS policy. `create or replace` preserved the ACL
  (`postgres`, `service_role`, `authenticated`).
- **The tag vocabulary stays administrator-governed.** A tag is a shared public
  filter, not a per-product editorial decision, so the editor assigns from
  `public.tags` and cannot create one; tag authoring is phase 8 catalogue
  governance. The RPC refuses an unknown identifier and more than twelve tags
  (`22023`). Identifiers are compared as text rather than cast to `uuid`, so a
  malformed value is a curator-facing refusal instead of an opaque `22P02`.
- **`ar` is refused as a translation language, and the existing `ar` rows were
  removed.** The product's own `title_ar`/`description_ar` columns are the
  Arabic source, but every public read model prefers a `product_translations`
  row when one exists — so the twelve seeded `ar` rows shadowed them, and a
  seeded row's empty `description` meant the public Arabic description was
  always blank whatever the curator wrote. All twelve were verified first as
  exact duplicates of `title_ar` carrying nothing else, then deleted by a
  predicate that can only match a redundant row. `scripts/seed_catalog.mjs` no
  longer writes one.
- Flutter: new `ProductTag` and `ProductTranslation` models with a
  `translationsPatch` builder, three repository reads, an extended
  `ProductEditorData`, a tag chip selection, and one collapsed section per
  language in the editor. The offered languages are the app's own locales
  besides Arabic **plus any language already stored for the product** — the
  patch replaces the whole non-Arabic set, so a language with no form would be
  deleted by the next save. A language without a title is dropped rather than
  sent as a blank the server would refuse.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`:
  draft created → two tags assigned → the smaller complete set dropped one →
  an unknown tag refused `22023` → a malformed identifier refused `22023` with
  the same message → thirteen tags refused `22023` → English copy stored with
  its pros array → `ar` refused `22023` → an untitled translation refused
  `22023` → an empty set deleted the English row while an administrator-written
  `ar` row was left untouched → tags survived every translation save, five
  revisions recorded. A second run confirmed the public effect on an approved
  product: `product_card_locale` published the curator's English title while
  Arabic came from `title_ar`, `search_products_locale` found it, and
  `catalog_search_locale` filtered by the newly assigned tag slug and returned
  it in the card's `tags`.
- Security advisors report no new warnings; `save_product_draft` was already on
  the accepted "authenticated can execute this `security definer` function"
  list. `supabase/functions/_shared/database.types.ts` regenerated with **no
  drift** — the RPC signature is unchanged.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 193
  tests (was 188). `deno fmt --check`: 33 files. `deno lint`: 22 files.
  Configured development Android build (`assembleDevDebug`) passed. The web
  catalogue was not rebuilt: no file under `web/` changed and no read-model
  shape moved.

**28 July 2026 — Phase 7 crop as metadata, no image storage**

- **Scope decision, set by the product owner: Lookta does not store images.**
  Provider photographs are displayed from their own AliExpress URLs. A
  curator's crop is recorded as four fractions in
  `product_media.crop_metadata` and applied on load, so the original pixels
  stay the only source. Image storage is deferred until a feature genuinely
  produces new pixels — AI text or background removal. This reverses the upload
  path built earlier the same day.
- Migration `20260728120000_crop_media_without_storage` replaces
  `save_product_draft` so a new gallery row carrying a `storage_path` is
  refused (`22023`, "Stored images are not created from the editor"), and a
  `crop` key is validated and stored. It also drops
  `product_media_owner_storage_read`, which existed only to preview an uploaded
  image. A crop must be four numbers within the image's bounds; an
  out-of-bounds rectangle would render as a stretched edge, and a non-object
  value is refused rather than stored and silently ignored on read.
- Migration `20260728130000_expose_hero_crop_in_cards` adds `hero_crop` to
  `product_card_locale`, `products_by_ids_locale`, and
  `search_products_locale`. `product_detail_locale` already returned each
  image's `crop_metadata`, so without this a crop showed on the product page
  but not on the card that led to it.
- Cropping uses **`croppy` ^1.5.3**, restricted to `Transformation.panAndScale`
  and `Transformation.resize`. Those two only move `cropRect` and never touch
  `imageTransform`, so the result is always expressible as a stored rectangle.
  Rotation and mirroring are deliberately excluded: neither can be described by
  a rectangle, so offering them would silently discard the curator's work on
  save. The `ui.Image` croppy renders is disposed unused.
- New shared `MediaCrop` (`lib/core/domain/media_crop.dart`) is the single
  reader and writer of the fractions, with a matching `web/lib/crop.ts`.
  `LooktaImage` gained an optional `crop`, so the editor thumbnail, the product
  gallery, and the product card all frame identically through one widget. The
  full-screen inspector deliberately ignores the crop: it exists to examine the
  provider's own photograph.
- `croppy` compiles C through `native_toolchain_c`, so **`clang` is now
  required on any host that runs `flutter test`** — `gcc` is not accepted.
  Installed on the development machine; CI will need it too.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`:
  ingested images carried no crop → a crop stored on one image left the other
  untouched → clearing it returned `{}` → an out-of-bounds crop refused
  `22023` → a non-object crop refused `22023` → a new stored image refused
  `22023` → all four read models (`product_card_locale`,
  `search_products_locale`, `products_by_ids_locale`, `product_detail_locale`)
  published the same crop → the storage-read policy confirmed absent.
  Afterwards the project still held 12 products, 71 media rows, zero
  revisions, and zero stored crops.
- Security advisors report no new warnings; ACLs on `save_product_draft`
  unchanged. `database.types.ts` regenerated with **no drift**.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 188
  tests (was 177). `deno fmt --check`: 33 files. `deno lint`: 22 files.
  `npm run check` and `npm run build` passed. Configured development Android
  build (`assembleDevDebug`) passed.
- Known limitation: on web a cropped gallery figure is rendered square. The
  crop is a region of the provider image, not a shape the server can size a box
  from, and the web gallery is intrinsically sized by its image. Uncropped
  figures are untouched.

**28 July 2026 — Phase 7 gallery staging**

- Migration `20260728110000_stage_product_media_in_editor`, applied to the
  hosted project, closes two gaps that made curator media impossible.
  `public.product_media` had **no owner write policy at all** — only
  `product_media_admin_all` — so a curator could never add, reorder, or remove
  an image. And the `product-media` bucket is private with a read policy
  limited to `status = 'approved'`, so a curator could upload an object and
  then never sign a URL for it.
- The gallery is written through `save_product_draft` rather than a new
  endpoint or an owner RLS policy. Order, hero, removal, and a new upload are
  one editorial decision, so they inherit the existing ownership check,
  expected-revision conflict, and transaction. `create or replace` preserved
  the ACL (`postgres`, `service_role`, `authenticated`).
- The patch carries the complete set under a `media` key, the same shape
  `specs` already uses, so an image the curator dropped is simply absent. The
  RPC refuses a non-empty gallery without **exactly one** hero (`23514`), a
  `storage_path` outside the product's own storage folder (`22023`), and an
  identifier belonging to another product (`22023`) — the last would otherwise
  be silently discarded by the scoped update. Heroes are cleared in their own
  statement before being reassigned, because `product_media_one_hero_idx` is
  checked per row and a multi-row move would trip it.
- New `product_media_owner_storage_read` policy on `storage.objects`, scoped by
  ownership rather than by `can_edit_product`, so a submitted or published
  product still renders in the read-only editor.
- Flutter: `CuratorMedia` gains a nullable identifier for a staged upload, an
  `isUpload` flag, and a signed `previewUrl`; five pure staging functions
  (`normalizedMedia`, `movedMedia`, `promotedHero`, `removedMedia`,
  `appendedMedia`) keep the one-hero rule in a single place. The editor gains
  an editable gallery with move, make-hero, remove, and add actions, and a new
  `SubmissionBlocker.heroImage`. Ordering uses explicit buttons rather than a
  drag gesture: the editor is one long scrolling form, and buttons are keyboard
  and screen-reader usable without extra handling.
- An upload is stored before the draft is saved, so abandoning the editor
  leaves an unreferenced object. That is deliberate — the alternative holds a
  whole image in form state — and unreferenced objects are what the
  administrator media-health scan in phase 8 exists to find.
- `image_picker` was already a dependency and previously unused; no new package
  was added. Signing reuses the pattern in
  `SupabaseProductDetailRepository._resolveMedia`.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`:
  three ingested images with the first as hero → reordered with the hero moved
  to the former third → one image removed, two rows remained → an upload under
  the product's own folder inserted with `provenance.origin = curator_upload`
  and the hero moved to it → two heroes refused `23514` → a foreign storage
  folder refused `22023` → a foreign media identifier refused `22023` → the
  gallery emptied → submission still refused `23514` "A hero image is
  required." The unrelated product's six media rows were untouched, and
  afterwards the project still held 12 products, 71 media rows, and zero
  revisions.
- Security advisors report no new warnings; `save_product_draft` was already on
  the accepted "authenticated can execute this `security definer` function"
  list. `supabase/functions/_shared/database.types.ts` regenerated with **no
  drift** — the RPC signature is unchanged.
- The now-unused `sourceImages` string was removed from both ARB files; source
  facts stay in the evidence card and each gallery row states whether the image
  came from the provider or was uploaded.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 177
  tests (was 163). `deno fmt --check`: 33 files. `deno lint`: 22 files.
  Configured development Android build (`assembleDevDebug`) passed.

**28 July 2026 — Phase 7 curator campaign management**

- New `set_campaign_status` `security definer` RPC, migration
  `20260728100000_add_campaign_status_transition`, applied to the hosted
  project. Its execute grant is explicit (`authenticated` only, PUBLIC
  revoked) inside the migration itself rather than assumed from the
  declarative schema, the same drift class fixed on 27 July for the
  monitoring processors.
- Draft campaign creation, editing, and product placement need no RPC at all:
  `product_campaigns_owner_draft_all` and
  `product_campaign_items_owner_draft_all` already let an owning curator do
  all three directly while the row is `draft`, so the repository calls
  PostgREST like every other read in this feature. The RPC exists only for the
  four transitions RLS cannot express because they change which row a curator
  may still touch: schedule, cancel back to draft, and end early from either
  scheduled or published. Publishing itself, and archiving strictly by
  `ends_at`, stay `process_product_campaign_schedule`'s job; the RPC refuses a
  manual `published` target so the two paths cannot race.
- New `lib/features/curator/domain/campaign_models.dart`,
  `CuratorRepository` campaign methods, two Riverpod providers, and two
  surfaces: `/curator/campaigns` (list, create) and `/curator/campaigns/:id`
  (edit while draft, add/remove products from the curator's own approved
  list, and the status actions). The existing `campaigns` navigation
  destination pointed at a placeholder before this; it now opens the real
  surface.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`:
  created draft → scheduling without dates refused `23514` → dates set,
  scheduled → manual `published` refused `23514` → cancelled back to draft →
  rescheduled → archived early, `archived_at` set → archived campaign refused
  every further transition. Zero rows remained afterward.
- Security advisors report only the same accepted "authenticated can execute
  this `security definer` function" class already carried by
  `submit_product`, `save_product_draft`, `create_product_draft`, and
  `review_product` — not a new category.
- `supabase/functions/_shared/database.types.ts` regenerated; the only drift
  was the new `set_campaign_status` entry.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 163
  tests (was 150). `deno fmt --check`: 33 files. `deno lint`: 22 files.
  Configured development Android build (`assembleDevDebug`) passed.

**28 July 2026 (later) — Phase 7 revision history reading surface**

- The product editor now reads `product_revisions` directly: it is already
  owner-scoped by `product_revisions_owned_read`, granted to `authenticated`,
  so this needed no new RPC, RLS, or migration — only a Flutter read model,
  matching how the engagement feature reads its own owner-scoped tables.
- New `ProductRevision` domain model pulls status, Arabic title, and any
  rejection note out of each revision's stored `snapshot` (the full `products`
  row at that point), rather than storing those fields a second time.
- The editor lists every revision, most recent first, below source evidence:
  revision number, status, timestamp, and rejection note where one was
  recorded. This is read-only; restoring or diffing an earlier revision is not
  built and was not asked for.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 150
  tests (was 148).

**28 July 2026 — Phase 7 templates and structured specifications**

- Migration `20260728090000_adopt_category_template_and_save_specs` applied to
  the hosted project, mirroring `supabase/schemas/04_functions.sql`. It
  replaces two functions; `create or replace` preserved their ACLs
  (`postgres`, `service_role`, `authenticated`), so the migration-created
  PUBLIC-default drift seen on 27 July did not recur. Security advisors report
  no new warnings.
- **There is no template picker, by design.** `templates_one_active_per_category_idx`
  allows one active template per category, so the template is a property of the
  category, not a curator decision. `create_product_draft` adopts it when no
  template is passed, and `save_product_draft` re-adopts the *current* active
  template on every save. That is what lets a draft created before its category
  had a template ever be submitted, and it stops a draft from being reviewed
  against fields the catalogue has archived.
- `save_product_draft` now accepts a `specs` key: an array of
  `{field_id, value}` replacing the whole set, so clearing an answer is
  possible at all. A value whose JSON type does not match the field type, or a
  select value outside `canonical_options`, is refused with `22023` rather than
  stored and rendered wrongly. Values belonging to a template the product no
  longer follows are deleted as the template moves, because
  `product_detail_locale` joins every stored specification and would otherwise
  publish them.
- The editor renders one input per template field — text, number, yes/no,
  single select, multi-select chips — and an unknown server field type is
  listed rather than crashing the form. An unanswered field is left blank
  instead of defaulted, so a required boolean never silently reads as "no".
  A new `SubmissionBlocker.specifications` names the gap before submission.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`,
  with a seeded three-field template on the `audio` category: draft adopted the
  active template → submission without specifications refused `23514` → a
  string in a number field refused `22023` → an off-list select option refused
  `22023` → two values stored → submission succeeded at `status = pending` →
  after archiving the template a further save cleared `template_id` and dropped
  the now-orphaned value. Templates, template fields, and specifications were
  all back to zero rows afterwards and `products` still held 12 rows.
- `supabase/functions/_shared/database.types.ts` regenerated. The RPC
  signatures are unchanged; the only drift was `process_product_watchlists` and
  `process_saved_search_deliveries`, missing since 27 July, now present.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 148
  tests (was 141). `deno fmt --check`: 33 files. `deno lint`: 22 files.

**27 July 2026 (late) — Phase 7 draft lifecycle**

- New `lib/features/curator` feature: workflow domain models, one owner-scoped
  repository over the three `security definer` workflow RPCs, Riverpod read
  models, and three surfaces — the workload dashboard, `My products`, and the
  product editor. `New product` now creates the draft and opens the editor.
- The client never writes `public.products` directly. `create_product_draft`,
  `save_product_draft`, and `submit_product` are already granted to
  `authenticated` and assert the role themselves, so the workspace calls them
  as RPCs. `ali-create-draft` stays deployed for server-side callers.
- **Backend defect found and fixed.** `save_product_draft` set
  `rejection_note = null, rejected_at = null` while leaving `status` at
  `rejected`, which the `products` check constraint refuses with `23514`. A
  returned product therefore could not be edited at all, and the Phase 7 exit
  check was unreachable. Migration
  `20260727210000_keep_rejection_note_during_repair` removes that clearing:
  the administrator's feedback now stays visible for the whole repair, and
  `submit_product` clears it on resubmission, which it already did. Applied to
  the hosted project; execute grants unchanged
  (`postgres`, `service_role`, `authenticated`) and security advisors report
  no new warnings.
- Live journey inside a rolled-back transaction on `bblputvpaalqekxxican`:
  create draft → stale revision refused `40001` → submission without a
  rationale refused `23514` → repair → submit → reject with a note → edit while
  the note stays visible → resubmit. Ended `status = pending`, note cleared,
  six revisions recorded, and the ingested media row preserved throughout.
  All six engagement and catalog tables were unchanged afterwards
  (`products` still 12 rows, `product_revisions` still zero).
- `curator_rating` comes back from PostgREST as the string `"4.5"`, so the
  Dart parser accepts a numeric string as well as a number; this is covered by
  a unit test rather than left to chance.
- The retired Compare destination was removed from curator navigation, per the
  scope decision that product comparison must not be reintroduced.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 141
  tests (was 122).

**27 July 2026 (evening) — Phase 6 engagement**

- New `lib/features/engagement` feature with domain models, one owner-scoped
  Supabase repository, Riverpod read models, and four surfaces: the
  notifications inbox, the header bell, saved searches, and watchlists.
- Every engagement table is already owner-scoped by row-level security and
  covered by the blanket `authenticated` grant, so the feature needs no new
  RLS, grants, or Edge Functions — only the two scheduled processors.
- A notification's `internal_path` is validated before it becomes tappable, so
  a stored external destination is dropped rather than opened. The same
  validation guards a Firebase notification payload.
- Device delivery reports `true` only when a stored opt-in, an active session,
  and a current token all hold; a refused permission is shown, not swallowed.
- Migration `20260727180000_add_monitoring_delivery_processors` applied to the
  hosted project. It adds `process_saved_search_deliveries` (every 15 minutes)
  and `process_product_watchlists` (hourly); both cron entries are registered
  and active. Deduplication lives in the database: `saved_search_deliveries` is
  keyed by search and product, and `product_watchlist_deliveries` by item and a
  change key that encodes the observed value.
- **A function created by a migration keeps the PUBLIC execute default**, so
  the first apply left both processors callable by `anon` and `authenticated`.
  The declarative `revoke execute on all functions … from anon, authenticated`
  only covers a full schema apply. Fixed by
  `20260727181000_restrict_monitoring_processor_execution`; both now read
  `{postgres=X, service_role=X}`, matching `process_product_campaign_schedule`.
  Security advisors report no new warnings.
- Live smoke run inside a rolled-back transaction on `bblputvpaalqekxxican`:
  the saved-search first run recorded 12 products and sent **no** notification,
  the second run reported one genuinely new product as one notification; the
  watchlist first run alerted nothing and the second produced one delivery with
  `change_key = price:6.49` and internal path `/watchlists`. Row counts across
  all six engagement tables were zero afterwards.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 122
  tests (was 99).

**27 July 2026 — Phase 4 attribution and cache withdrawal**

- Migration `20260727120000_expose_public_campaign_identifier` applied to the
  hosted project. `campaign_public_locale` now returns `id`; `anon` and
  `authenticated` execute grants are unchanged and security advisors report no
  new warnings. The project holds no campaign rows yet, so the key was verified
  against the deployed function definition rather than a live row.
- Every product entry surface names its placement (`home_trending`,
  `home_section`, `home_rail`, `browse_trending`, `browse_results`,
  `search_results`, `likes`, `profile_saved`, the editorial kind, and
  `related`). `ProductCard` builds the canonical destination once, so the
  eight call sites no longer construct product URLs.
- A campaign identifier arriving from a public URL is accepted only when it is
  a real identifier, because `affiliate-link` and `log_product_event_context`
  both reject anything else; a pasted slug is dropped rather than sent.
- `FallbackProductDetailRepository` reports an authoritative withdrawal, and
  the detail provider drops that product's cached affiliate destinations. A
  failed live read still falls back to fixtures and keeps the cache.
- `dart analyze`: passed. `dart format`: applied. `flutter test`: passed, 99
  tests (was 94).

**26 July 2026 (evening) — first live provider run**

- Secrets set on `bblputvpaalqekxxican`; thirteen values accepted.
- **Root cause found for every Edge Function write:** `service_role` had no
  `usage` on schema `private` and no `execute` on `private.is_currency`,
  `is_country`, `is_language`, `slug_is_valid` or `is_internal_path`. Those
  five back check constraints on `fx_rates`, `affiliate_clicks`,
  `affiliate_link_cache`, `product_live_cache` and `product_events`, so every
  PostgREST write from a function failed `42501` and surfaced as an opaque
  500. Fixed in `05_policies_and_grants.sql` and migration
  `20260726200000_grant_check_validators_to_service_role`, applied to the
  hosted project.
- `ali-ingest` returned an empty preview for every product: it sent the
  singular `product_id` where `productdetail.get` requires `product_ids`, its
  recursive scan stopped two levels above the record, and it could not read the
  `{ "string": [...] }` image wrapper. All three fixed; live ingest now returns
  title, feedback rate, order count and five images.
- `signedAliExpressRequest` now raises the gateway's own `error_response`
  instead of returning it as an empty payload, so a refused call no longer
  reads as "no data".
- `fx-refresh` published only SAR-based rows while products carry the
  provider's USD prices, so no read model could convert. It now writes the full
  eight-currency matrix; `catalog_search_locale` returns SAR prices.
- Live results: `affiliate-link` one-click assertion passed, `fx-refresh` wrote
  56 rows, `ali-ingest` succeeded, `ali-promotion` correctly answered
  `is_supported_country: false` for SA, `ali-live` blocked on provider
  entitlement.
- `deno fmt --check`: 32 files. `deno lint`: 21 files. Frozen `deno check`:
  all eleven functions. `deno test`: 7 in `fx-refresh`, 3 new in `ali-ingest`.

**26 July 2026 — Phase 4 and Phase 5 security**

- `dart analyze`: passed with no diagnostics.
- `dart format`: applied to `lib` and `test`.
- `flutter test`: passed, 94 tests (was 63).
- `deno fmt --check supabase/functions`: passed, 31 files.
- `deno lint supabase/functions`: passed, 20 files.
- Frozen `deno check` passed for all eleven Edge Functions.
- `deno test` in `fx-refresh`: passed, 6 peg-arithmetic tests.
- Migration `20260726090000_add_currency_aware_product_detail` applied to the
  hosted `lookta` project; grants confirmed for `anon` and `authenticated`, and
  security advisors report no new warnings.
- `affiliate-link`, `ali-live`, `ali-promotion`, and `fx-refresh` deployed and
  smoke-tested live: method rejection (405), field validation, the
  anonymous-session requirement, unknown-product 404s, the ten-product
  promotion cap, and the honest unsupported-country result all behave as
  contracted.
- Configured development Android build passed; the arm64 APK is at
  `build/app/outputs/flutter-apk/app-arm64-v8a-dev-debug.apk`.
- Contract JSON files parse successfully, including the five new schemas.
- `supabase/functions/_shared/database.types.ts` regenerated against the hosted
  project, so `product_detail_locale` carries its currency argument and
  `related_products_locale` is present.
- **Not yet verified:** the AliExpress provider hop itself. The project has no
  secrets set and the database has zero products, so link generation, live
  market reads, and the `affiliate_clicks` idempotency check remain outstanding.
  See "Outstanding live verification" below.

**Earlier (24 July 2026)**

- `dart analyze`: passed with no diagnostics.
- `flutter test`: passed, 63 tests.
- Configured development Android build passed; the arm64 APK is at
  `build/app/outputs/flutter-apk/app-arm64-v8a-dev-debug.apk`.
- `web/npm run check`: passed.
- `web/npm run build`: passed, including localized public routes.
- Hosted `catalog_search_locale`, `home_sections_locale`, trending, editorial,
  and authenticated saved-product read models were migration-applied,
  privilege-inspected, and smoke-tested through Supabase MCP.
- Existing Edge Functions: frozen Deno type checks passed.
- `deno fmt --check supabase/functions`: passed, 26 files.
- `deno lint supabase/functions`: passed, 17 files.
- Contract JSON files parse successfully.
- Hosted Supabase migration `20260724103007_migrate_curator_rating_scale`
  is applied; its columns, affected RPCs, and generated TypeScript types were
  verified through Supabase MCP.
- Hosted migrations `20260724151709_add_public_shopper_discovery` and
  `20260724152448_link_curator_home_stories` are applied. Post-change security
  advisors report no new discovery warnings.
- Not yet verified: Docker-backed local Supabase reset, live negative
  RLS/ownership tests, configured Flutter integration flows with populated
  acceptance data, and release builds.

### Outstanding live verification

1. ~~Populate `supabase/.env.local` and set the secrets.~~ **Done 26 July
   2026**: thirteen secrets are set on `bblputvpaalqekxxican`.
2. ~~Seed the hosted project.~~ **Done**: four categories and twelve real,
   approved AliExpress products with Arabic and English translations and 71
   media rows, generated by `scripts/seed_catalog.mjs`.
3. ~~One attributable click.~~ **Done**: `affiliate-link` returned
   `https://s.click.aliexpress.com/e/_c3xsucfl`, wrote exactly one
   `affiliate_clicks` row, and the retry with the same idempotency key returned
   the cached destination and wrote **no** second row.
4. ~~`ali-live`.~~ **Done 27 July 2026** by re-pointing at the permitted
   `aliexpress.affiliate.productdetail.get` (version 4 on
   `bblputvpaalqekxxican`). Product `2a5bc17b` quoted `110.44 SAR` for `SA`,
   converted from the provider's USD quote through `fx_rates`, with
   `is_available: true` and a `product_live_cache` row written. Shipping and
   delivery are null because that method does not carry them.
5. ~~`fx-refresh`.~~ **Done**: 56 rows across eight bases and seven quote
   currencies each.

Permitted methods for app key `521186`, probed directly on 26 July 2026:
`affiliate.category.get`, `affiliate.product.query`,
`affiliate.productdetail.get` and `affiliate.link.generate`. Refused:
`affiliate.product.sku.detail.get` (`ali-live`),
`affiliate.promotion.info.get` (`ali-promotion`) and
`affiliate.hotproduct.query`.

6. ~~Live negative RLS/ownership tests.~~ **Done 28 July 2026**: 27 attempts by
   a shopper, a second curator, and an anonymous reader, every one refused,
   inside a rolled-back transaction.

7. ~~A schedule that keeps `fx_rates` fresh.~~ **Done 31 July 2026**:
   `public.process_fx_refresh()` is applied and scheduled as `lookta-fx-refresh`
   (hourly at `:20`). Two live runs published 30 peg rows then all 56 pairs;
   `fx_rates` reports `fresh = 56, total = 56`, and `catalog_search_locale`
   called **as `anon`** returned a non-null price for all twelve seeded products
   in SAR, AED, USD, and EUR. See decision 17.

8. ~~`integration_test` journeys.~~ **Done 31 July 2026**: 25 journeys across
   role transitions, engagement, the administrator console, and the
   guest/shopper path. They run on the credential-free demo build, so a run
   against configured staging is still outstanding.

9. ~~The public web catalogue against a configured project.~~ **Done 31 July
   2026**: built and served against `bblputvpaalqekxxican` with only the
   publishable key, then exercised as an anonymous visitor. Home listed the
   twelve real products with real category destinations; `/en/category/lighting`
   listed exactly its three; a product page returned its gallery, shop, related
   rail, and structured data; an `AED-AE` market cookie converted every price
   and reached the structured data, and a malformed one fell back to SAR; an
   unknown slug and an unpublished collection each returned 404; the sitemap
   listed 34 URLs. The same build unconfigured served its three fixtures. This
   is what surfaced the `product_detail_locale` 404 defect.

10. **The Dropshipping grant has lapsed again, and the 30 July reading here
   was stale.** It *was* reconnected — `private.provider_configs` shows the
   grant re-established on **7 August 2026 at 22:28**, which is not what this
   item said. It then died on **8 August at 22:28**, exactly 48 hours later,
   because the application is in `test` status and decision 27 established
   that refreshing does not move that wall. Checked live on 10 August 2026:
   `refresh_expires_at` is in the past, so every Dropshipping-sourced field —
   dispatch country, delivery window, real freight, and D6's rating and review
   count — is null again. **The lesson is that reconnecting is not a fix, it
   is a two-day extension**: this grant has now lapsed twice, and it will
   lapse every 48 hours until the application leaves `test` status. That is
   the item worth pursuing, not the reconnection. Reconnecting is an operator
   action on `/admin/settings`; nothing in the client can do it.

11. **`ali-ingest` is a version behind its own contract, since 7 August 2026.**
   D6 added `avg_evaluation_rating` and `evaluation_count` to the preview's
   `trust` object and to `create_product_draft`, and the database, the
   contracts and all three clients are live — but the function was **not
   redeployed**, so nothing populates the two columns yet. The deploy is safe
   in either order: the widened `AliIngestTrust` accepts a reply with or
   without the keys, and the RPC defaults both parameters to null. It is also
   not sufficient — the Dropshipping grant is expired again (item 10 above),
   and only Dropshipping carries these two fields, so a reconnected grant is
   needed before an import can return anything but null.
   **Still not deployed as of 10 August 2026, and the reason is the deploy
   path rather than the change.** `ali-ingest` needs nine files totalling
   155 KB, 101 KB of it the generated `database.types.ts`, and the MCP
   `deploy_edge_function` tool takes file contents inline; the CLI, which
   would read them from disk, answers `Access token not provided` on this
   host. Either `supabase login` or a `SUPABASE_ACCESS_TOKEN` in the
   environment closes it in one command. Nothing observable changes until the
   grant is reconnected either way, so this is not urgent — but it should be
   done in the same session as the next reconnection.

Still outstanding: a run against configured staging, a curator-authoring
journey, a Docker-backed local reset, release builds, and one real device
notification delivered through `notify` to a registered push token. Neither `ali-discover` nor `media-health` has been called
with a real signed-in session; their provider hops and gateway refusals are
verified, their bodies are not. No profile on the hosted project is public, so
the web catalogue's curator route and every product's attribution are
unexercised against real data.

### Theme rebuilds after the expressive migration

The migration moved the root from two `static final` themes to
`LooktaTheme.build(...)` called inside `DynamicColorBuilder`, which meant a
freshly constructed `ThemeData` on every build of `LooktaApp`. `MaterialApp`
animates between two themes it finds unequal, and this theme can never compare
equal to a rebuilt copy of itself: seven component themes carry
`WidgetStateProperty.resolveWith` closures, and closures compare by identity.
`LooktaSemanticColors` and `LooktaElevation` had no `==` either, so they failed
the same way.

Measured before the fix: a single root rebuild started a 500 ms theme
animation — 32 frames, each one paying a full `ThemeData.lerp` and rebuilding
every widget that reads the theme, of which this app has 677. Several root
rebuilds land in the first seconds of launch (startup restore settling,
`DynamicColorBuilder` resolving the wallpaper palette asynchronously, device
notifications registering), so each one cost half a second of full-tree
rebuilds. That is the launch sluggishness.

Fixed by memoizing `LooktaTheme.build` on `(ColorScheme, languageCode)` so the
same inputs return the same instance, and by giving both theme extensions value
equality so a rebuilt extension cannot defeat the cache. After: 0 animation
frames and 1 rebuild for the same root rebuild; construction went from ~266 µs
to a map lookup. `test/app/theme/lookta_theme_test.dart` guards all three
properties.

The paper background and the loading skeletons were the next two, and both are
now fixed.

`_PaperPainter` in `LooktaPage` drew one antialiased `drawCircle` per 23 px
cell across the *full scroll extent* rather than the viewport — roughly 4,500
calls for a 6,000 px page, re-recorded on every scroll frame, on 29 screens
including every admin console page. A `RepaintBoundary` is the wrong answer
here because the painter is inside the scrollable content, so isolating it
would allocate a layer the height of the whole page. Instead the grid repeats
exactly every 46 px in both axes (rows alternate their horizontal phase), so
one 46×46 tile is rasterized at device resolution and drawn through an
`ImageShader` with `TileMode.repeated`. The painter is now a single `drawRect`,
and the tile is cached app-wide on `(colour, devicePixelRatio)` — both of which
change only on a theme or display change. Verified against the original loop by
rendering both and comparing pixels: at device pixel ratios 2 and 3 every lit
pixel matches, and total ink differs by 1–3.4% from the tile resample.

`LooktaSkeleton` gave every block its own `AnimationController`, `Ticker`, and
`Opacity` compositing layer; `LooktaProductCardSkeleton` contains four, so a
loading grid ran dozens of tickers and offscreen layers at once. Every block
shows the same value, so they now share one process-wide ticker that runs only
while something is listening, and the pulse animates the fill colour's alpha
instead of wrapping the block in an `Opacity` — the same result with no layer.
`LooktaSkeleton` is a `StatelessWidget` again; reduced motion and an offscreen
`TickerMode` are honoured by listening to a held-still notifier instead, which
also leaves the shared ticker stopped. Three product-card skeletons — twelve
blocks — now cost one transient callback instead of twelve, guarded by a test
in `test/shared/widgets/lookta_widgets_test.dart`.

Still not addressed, in rough order of expected benefit — all measured or
counted but none changed:

1. No image is decoded at display size. `lookta_folio_hero.png` is 1448×1086
   (6.3 MB decoded) and is drawn into 300 px cards; network product images
   decode at source resolution in grids. `cacheWidth` on the asset and
   `memCacheWidth` on `CachedNetworkImage` would cut both memory and upload.
2. `LooktaEntrance` fades and slides a whole page body, which is a full-screen
   `saveLayer` for 500 ms on Home, Search, and the product editor.
3. `ProductGrid` uses `shrinkWrap: true` with `NeverScrollableScrollPhysics`
   inside an outer scroll view, so every card is built and laid out eagerly
   rather than lazily.
4. `_StartupSplash` builds a throwaway themed `MaterialApp`, and reaching
   `LooktaTheme.light`/`dark` forces two `ColorScheme.fromSeed` calls
   (~4.2 ms each on desktop, more on a phone) on the pre-first-frame path.

## Interaction-detail review

A `flutter-improve-design` pass scanned `lib/` against that skill's rule
catalogue. Rules the app already satisfies: network images fade in behind a
skeleton with a subtle failure state, every image has its box before the bytes
arrive, numbers and dates go through the shared locale-aware formatters in
`lib/core/foundation/latin_digits.dart`, tap targets are sized, and Home's
scrolling content is inset below the status bar. The web, desktop and iOS
rules do not apply: this app targets Android only, and the repository's `web/`
folder is the separate Next.js site rather than a Flutter web target.

Twenty-one rules it does not satisfy are written up as executable plans in
`docs/improvements/design/`, one document per finding, each carrying its
current-code excerpts, exact target code, and its own checks. They are
independent of one another and of this phase order; execute them one at a
time. Seventeen need no new dependency. The four that do are
`show-app-version` and `in-app-changelog` (`package_info_plus`, plus
`pub_semver` for the second) and `adaptive-sheet-route`
(`stupid_simple_sheet`) — that last one is written to evaluate the package on
one sheet first and revert if the Android result is not clearly better.

One finding is deliberately not a straight fix. The catalogue wants an
app-wide text-scale clamp, typically x1.1; this app instead *adapts* to large
text in 34 places, with explicit breakpoints at 1.35, 1.5, 1.6, 1.8, 2.0 and
2.4. Its plan therefore measures first and caps only what is proven to break,
because a blanket clamp would delete working accessibility support.

Executed so far, one commit each: `selection-color` — the single `ThemeData`
now carries a `textSelectionTheme`, so the caret, the drag handles and the
selection highlight take the generated primary in both brightnesses instead
of Flutter's defaults, and a theme test holds that.

## Delivery order

Work in the phases below in order. A phase is complete only when its checks
pass on both a configured Supabase build and the no-credentials demo build.

### 0. Scope, contracts, and environments

- [x] Treat `references/expo_to_flutter.md` as the detailed acceptance source;
  update it only when product intent changes.
- [x] Keep `contracts/schemas/` aligned with Edge Function request/response
  payloads and generate/maintain typed Dart boundary models. `CuratorRating`
  now protects the public product boundary, and all current contracts have
  strict, tested Flutter models.
- [x] Define dev, staging, and production Supabase/Firebase/AliExpress
  configuration, including public app config versus server-only secrets.
- [x] Document seed users for shopper, curator, and administrator acceptance
  testing without committing credentials.
- [x] Establish feature flags and a fallback policy: editorial fixtures remain
  usable when live configuration or nonessential market services are absent.
- [x] Apply and verify the non-destructive `0–100` to `0–5` Curator-rating
  migration against the hosted Supabase project, then regenerate database
  types.

**Exit check:** a new developer can run the Flutter app, web catalogue, local
Supabase stack, and checks using README instructions only.

### 1. Application foundation and architecture

- [x] Complete startup restoration: session, app settings, language, theme,
  display currency, shipping country, local guest state, incoming share, and
  requested deep link before showing the main shell.
- [x] Split each feature into presentation, application, domain, and data
  layers. Keep widgets free of direct Supabase calls and inject repositories.
- [x] Replace the demo-only public catalog provider with a
  configuration-aware localized RPC repository that deliberately falls back to
  fixtures only when a live read fails.
- [x] Finish local Drift persistence for guest likes, recent searches, pending
  events/mutations, preferences, and cached read models; define migrations and
  expiry rules.
- [x] Centralize result/error types, logging, retry policy, pagination cursors,
  optimistic-mutation rollback, and idempotency-key creation.
- [x] Add app lifecycle handling for deep links, authentication callbacks, and
  persisted pending destinations.

**Exit check:** cold start never flashes an incorrect locale/theme/auth shell,
and a restart retains safe local state.

### 2. Design system, shell, responsiveness, and accessibility

- [x] Finish the Quiet Gallery token system: warm surfaces, coral action,
  distinct olive/blue/terracotta trust signals, typography, elevation, and
  state colors in both themes.
- [x] Build reusable page, section, loading skeleton, empty, inline-error,
  retry, save, trust-signal, currency, and image widgets.
- [x] Implement four-destination phone navigation (Home, Explore, Likes, and
  Profile), product-detail sticky-action treatment, and the wide responsive
  header/menu. The product page must hide global navigation.
- [x] Implement two/three/four-column responsive editorial grids and wide
  product gallery/content split; respect RTL placement and icon direction.
- [x] Add semantic labels, focus management, non-color status labels, 44px
  targets, selectable operational fields, reduced-motion consideration, and
  large-text layouts.
- [x] Verify contrast and image loading/error states, including support for
  missing editorial and live data.

**Exit check:** the shared components pass focused widget tests at phone and
wide breakpoints, in Arabic RTL, dark mode, and increased text scale.

### 3. Public shopper discovery

- [x] **Home:** utility/search row, hero, editorial sections, responsive
  product rails, curator stories, promotion accents, loading/empty/retry, and
  honest trending language.
- [x] **Explore and Search:** categories, trending, 300ms debounced search,
  query cancellation, recent searches, filter summary, compact modal filters,
  wide inline filters, incoming tag filters, URL/deep-link state, and
  search-result/scroll restoration after a product-detail round trip.
- [x] **Editorial destinations:** category, collection, public campaign, and
  public curator profile with real data, pagination, absent-data states, and
  correct navigation.
- [x] **Likes:** guest-local saves, signed-in remote saves, guest-to-account
  merge, optimistic save/unsave, and an explanation of cross-device syncing.
- [x] **Profile:** guest and signed-in states, language/theme/currency/shipping
  preferences, account actions, curator/admin entry points, and sign-out.
- [x] Ensure all public routes work with canonical paths, locale-prefixed web
  paths where applicable, and an accessible not-found experience.

**Exit check:** a guest can discover, search, filter, save, share a product
page, and return to the same useful state after relaunch.

### 4. Product detail and outbound intent

- [x] Build the complete product page: breadcrumb; full-screen gallery with
  explicit hero fallback, inspection, counter, and honest external-video
  treatment; editorial story; use cases; specifications; variants; source
  evidence; curator profile; related products; pros/cons; and graceful
  partial-data states.
- [x] Render price, promotion, delivery, seller, positive feedback, recent
  order volume, and Curator rating as separate, descriptive blocks. Never show
  source feedback as Lookta reviews or stars.
- [x] Add shipping-country selection to profile/preferences and fetch live
  availability, delivery, promotion, and display-currency context separately
  from editorial product data.
- [x] Invoke `affiliate-link` with an idempotency key, market context, user or
  anonymous session, campaign attribution, and placement; launch only the
  validated destination returned by the server.
- [x] Log product view, save, share, and outbound-buy intent without blocking
  the UI; prevent duplicate in-flight outbound actions.
- [x] Share a product image, product name, price, and Lookta deep link; do not
  promise discount or shipping values that are not current.
- [x] Preserve product-entry placement, campaign, shipping country, and
  display currency through detail and the outbound action. Include observed
  time with cached live-market data and remove cached public content when a
  product becomes unpublished.

**Exit check:** an outbound action creates one attributable server-side click,
opens only an approved destination, and a live-data failure leaves the
editorial page useful.

### 5. Authentication, account migration, and role access

- [x] Complete sign in, registration, email verification state, password
  reset, password update, sign out, session expiry, and authentication errors.
- [x] Preserve a validated internal `returnTo` destination across every auth
  flow; reject external/open-redirect values.
- [x] Merge guest likes and other permitted local state exactly once after
  sign-in, then resolve conflicts predictably.
- [x] Implement route redirects and live role checks for shopper-owned,
  curator, and administrator destinations; show a useful forbidden state.
- [x] Resume a shared AliExpress URL after successful curator sign-in,
  process recreation, and locale/theme changes.
- [x] Keep account roles and active state server-authoritative; handle disabled
  accounts by invalidating access and removing protected navigation.

**Exit check:** authentication and role transitions are integration-tested,
including guest migration, a shared link, reset callback, and forbidden routes.

### 6. Engagement, retention, and messaging

- [x] Implement follows, notifications inbox/read state, push-token
  registration, Firebase deep-link validation, and notification preferences.
- [x] Implement saved searches: query/filter persistence, delivery settings,
  results, pause/delete, and notifications.
- [x] Implement watchlists: item rules, delivery history, alerts, edit/delete,
  and empty states.
- [x] Add campaign and event attribution to interactions; batch/retry queued
  anonymous and authenticated events safely.
- [x] Present usefully worded empty and partial-success states rather than
  hiding unavailable monitoring data.

**Exit check:** a notification is received/opened into an internal validated
route, and saved-search/watchlist state survives restart and auth refresh.

### 7. Curator Studio

- [x] Build a curator-specific responsive shell and dashboard scoped to only
  that curator's products, workload, catalog health, response, and earnings.
  Workload counts and returned-work triage are live; catalog health, response
  time, and earnings need the curator statistics RPCs listed under "Missing
  backend contracts".
- [ ] **New product:** accept shared/manual AliExpress URLs; authorize curator;
  call `ali-ingest`; expose source facts, media selection/reorder, variants,
  category/template choice, Arabic editorial fields, price/trust previews,
  explicit partial-ingest outcomes, and a durable atomic saved draft.
  Source facts, category choice, template adoption, the durable atomic draft,
  and media selection/reorder are done; variants are not. There is no template
  picker by design: a category has at most one active template, so the draft
  adopts it instead of asking. Media is never re-hosted: provider images are
  displayed from their own URLs and a crop is stored as metadata.
- [ ] **Edit product:** structured specifications driven by templates, media
  upload/validation/reordering, variants, tags, translations, revision history,
  source-versus-editable field distinction, expected-revision conflict handling,
  non-destructive crop/edit staging that preserves originals, rejection
  feedback, submission blockers versus warnings, and resubmit.
  Structured specifications, media selection/reordering/hero choice,
  non-destructive crop staging, tags, translations, the source/editable
  distinction, conflict handling, rejection feedback, blockers, and resubmit
  are done; a read-only revision history is now in the editor, and decision 20
  retires restore/compare. Variants (C11) are not built. Still open here:
  splitting blockers from warnings so "Submit anyway" can clear a warning (C8),
  adding a gallery image by URL (C7), and deleting a draft (C6). Image *upload*
  stays out of scope until AI editing needs stored pixels — decision 21 makes
  C10 the feature that reverses it. A curator assigns tags but cannot create
  one: the vocabulary is catalogue governance, tracked in phase 8.
- [x] **My products:** filters by status, search, lifecycle counts, drafts,
  rejection/revision visibility, and clear next actions.
- [ ] **Discover products:** eligible AliExpress discovery results, filters,
  source category mapping, selected/bulk import controls (maximum ten items),
  per-item partial-success progress, ownership checks, and graceful provider
  errors.
  The search feed, its thresholds, commission ranking, the ten-item selection,
  sequential import with imported/skipped/failed reporting, and provider-error
  handling are done. Source-category mapping now exists on the administrator
  side, so **C9** is the open wiring: read `ali_source_categories` per product
  and fall back to the curator's chosen category only where there is no mapping.
  That also improves template coverage, since a draft adopts its category's
  active template. The specification's hot-product and promotion tabs are **not
  buildable**: neither method is entitled to this app key, and the surface says
  so instead of showing empty tabs.
- [ ] **Campaign management:** draft, schedule, active, completed, and failed
  workflows with server-time validation, product selection, metrics, and
  cancellation/rescheduling where permitted.
  Draft create/edit, product selection, scheduling, cancelling back to draft,
  and ending a campaign early are done; metrics (**C5**) and the promotion
  calendar (**A9**) are not. C5's click side is already recorded correctly —
  phase 4 carries the campaign identifier into product events — so only the
  order side waits on A1.
- [x] Implement curator AI actions only as reviewed suggestions; preserve
  source facts and label generated content (**C1** draft and per-field improve,
  **C10** image editing). Both are built: C1/T1 write into form state, and C10
  stages a generated object that joins the gallery only through
  `save_product_draft`. Generated images are marked in words and carry a
  standing fidelity caution as a submission warning. Product comparison and
  smart-match features are retired scope and must not be reintroduced.

**Exit check:** a curator can share a URL, create/reopen/edit/submit a draft,
receive a rejection, repair it, and resubmit without losing source evidence.

**Exit check met, 6 August 2026.** Three journeys run it end to end on the
shipped app: a shared AliExpress URL becomes a durable draft carrying the
provider's own `ali_product_id` and `source_url`; submission is refused until
the Arabic description and rationale are written and offered the moment they
are; and a returned product is repaired and resubmitted with its rejection
note cleared and the source evidence untouched. Getting there found a real
defect on the editor — see the verification log.

**Deliberately skipped in the 27 July 2026 pass.** The draft lifecycle was
built as one working vertical slice; everything below was left out on purpose,
not overlooked. None of it is cancelled scope, and none of it is blocked by the
work that landed.

| Skipped | Why it was skipped | Build it when |
|---|---|---|
| ~~Media selection, reordering, hero selection, and non-destructive crop staging~~ | ~~The ingest media already satisfies the hero rule, so the lifecycle works without an editor for it.~~ | **Built 28 July 2026.** Crop is stored as metadata over the provider URL. Image *upload* is out of scope until AI editing needs new pixels. |
| Variants | `ali-ingest` returns an empty `variants` array, so there is nothing to edit. Drafts are created with none. | `ali-ingest` starts returning provider variants, or a curator needs to author them by hand. |
| ~~Templates and structured specifications~~ | ~~Drafts are created with `template_id` null, so `submit_product` never reaches its required-specification check.~~ | **Built 28 July 2026.** See the verification entry below. |
| ~~Tags and translations~~ | ~~Neither blocks submission, and both are separate editing surfaces.~~ | **Built 29 July 2026.** Tag *creation* stays administrator governance in phase 8. |
| ~~Revision history~~ | ~~`product_revisions` is written on every save and submit, so nothing is lost; only the reading surface is missing.~~ | **Reading surface built 28 July 2026.** Restore/compare still needs a curator ask. |
| ~~Discover products and bulk import~~ | ~~Needs the `ali-discover` Edge Function, which does not exist.~~ | **Built 29 July 2026** on the one entitled discovery method. Source-category mapping waits on phase 8. |
| ~~Campaign management~~ | ~~Independent of the draft lifecycle; `process_product_campaign_schedule` already runs.~~ | **Draft/schedule/cancel/end built 28 July 2026.** Metrics and the promotion calendar still need their own RPCs. |
| ~~Reviewed AI actions~~ | ~~`ai-assist` is deployed but unwired. Generated text must be labelled and reviewed, which is its own interface.~~ | **Text built 29 July 2026 (C1, T1); images built 8 August 2026 (C10).** Generated images are marked in words and carry a standing fidelity caution. |
| Dashboard catalog health, response time, and earnings | Every one needs a curator statistics RPC that does not exist yet. Workload counts are derived client-side from the products already loaded. | The curator statistics and performance RPCs listed under "Missing backend contracts" are implemented. |

### 8. Administrator experience

- [x] Build an administrator shell with grouped, responsive navigation and
  permission checks on every destination/action. Every `/admin` route is wrapped
  in `RoleGate`, and row-level security remains the authority behind it.
- [x] **Curation:** dashboard, product queue, full product review, approval,
  rejection with actionable feedback, publication controls, Curator rating
  override with rationale, automation as non-authoritative assistance, and audit
  history. The missing-content warnings are the advisory automation; reviewed AI
  policy assistance shares Phase 7's unwired `ai-assist` and is not built.
- [x] **Catalog governance:** media health, categories, critical templates and
  translated fields, tags, collections, source-category mapping, and homepage
  sections. Localized field labels are read where they exist; authoring a
  per-language override for a template field is not built.
- [x] **Merchandising and insights:** product analytics (**A4**), shop analytics
  (**A8**), product history (**A4** detail view), promotion calendar (**A9**),
  curator metrics (**A11**), usage statistics (**A7**), earnings (**A3**),
  affiliate alerts (**A6**), and snapshot-drift resolution (**A5**).
  **All of it is built as of 5 August 2026.** A5 and A6 needed no RPC at all,
  only A2's flag; A3 added `affiliate_earnings` and `affiliate_funnel`; wave 7
  added A4's five reads, A8's `shop_analytics` and A9's
  `promotion_expiry_calendar`. Every surface here reads empty or partial
  against the live project, and each says **why** rather than showing a zero
  that looks like a measurement — the tables are waiting on an order
  permission and on wave 5's jobs being run for real, not on more client work.
  A8's commission rates are the one gap no job will ever close: nothing in
  this database stores them.
- [ ] **Operations:** scheduled reports (**A10**), broadcast notifications, user
  role/status management, interface/localization settings, AI service settings
  (**A12**, with **A13** and **A14** riding on it), and job/audit visibility
  (**A15**).
  Broadcasts, user management, interface settings, audit history, the
  password-recovery link, and A15's job triggers are done — the recovery link
  was already parity, so A16 needs no work, and A15's third button shipped
  5 August 2026 with the `recompute_scores` RPC it had been waiting on. **Scheduled reports shipped
  5 August 2026**: the dispatcher went into **SQL** exactly as decision 17's
  lesson predicted — `process_analytics_reports` writes `notifications` with
  no external credential and runs on cron minute 50. The table existed but its
  specified upsert did not work, because there was no unique constraint on
  `user_id` to conflict on; the migration adds one. What it reports is
  catalogue counts, because there is no measured earnings figure to send. A12 needs `private.provider_configs` exposed
  through an endpoint that never returns a credential; a key must never transit
  a client-writable table.
- [x] Preserve the administrator safety flows: confirm bulk/high-impact
  actions, prohibit self-role change and self-deactivation, scan media without
  deleting it, recheck references before cleanup, require two confirmations for
  cleanup, and safely unpublish/reject a product that loses its final image.
- [x] Make destructive or high-impact changes explicit and reversible where
  possible; show ownership, timestamps, and server errors. Unpublish is offered
  wherever delete is, and delete is refused outright once a product carries
  attribution history.

**Exit check:** an administrator can moderate a submission, manage the core
editorial taxonomy, send a safe broadcast, and inspect resulting audit data.

**Exit check met.** Five journeys now run with a signed-in administrator: all
**twenty-one** console destinations load without an error state or a
placeholder, a
bulk approval where the server refuses one product reports one applied and one
refused rather than abandoning the batch, a destructive bulk delete changes
nothing until it is confirmed, an approval from the review queue leaves an
audit entry, and an administrator still cannot change their own authorization.
Walking every destination found a real layout defect on Broadcasts — fixed
along with the ten other dropdowns that shared its cause. The remaining gap is
not coverage but scope: A4, A8, A9 and A10 still need analytics RPCs that do
not exist. **Closed 5 August 2026** — wave 7 wrote all seven of them, and the
walk now covers twenty-four destinations. Adding the twenty-second exposed a
latent pending-timer failure in the harness itself, recorded in the wave 7
entry above.

Wave 6 added three of those destinations and, in doing so, produced a defect
the walk could **not** catch: appending to the end of the navigation list put a
second "Money and moderation" heading below "App global settings", because the
shell emits a heading wherever the group changes. Every destination still
loaded, so every journey still passed. It is fixed by ordering, and
`adminDestinationGroups` now exposes the group sequence so a test holds the
rule — appending to the end of that list is both the natural way to add a
destination and the natural way to break it.

### 9. Supabase data, authorization, and server operations

- [x] Reconcile declarative schemas, migrations, generated database types,
  contracts, Edge Function payloads, and Dart repositories after every change.
  `database.types.ts` was regenerated after `20260811090000` and lists all 59
  callable RPCs. Treat the previous note here — regenerated after
  `20260730090000`, drift of five functions — as the warning it turned out to
  be: reconciliation was recorded as a one-off rather than as a step that
  follows every deployed migration, and the file then fell twenty-six
  functions behind without any check failing. `README.md` now carries the
  command and the one hand edit that must survive it.
- [ ] Validate all read RPCs and mutations for locale fallback, pagination,
  ownership, role, status transitions, server timestamps, and idempotency.
  Ownership, role, and status transitions are validated live for every workflow
  and administrator RPC. Locale fallback, pagination, and idempotency are
  covered by unit tests but not by a live matrix.
- [x] Preserve backend identities, public slugs, editor revisions, workflow
  timestamps, and legacy deep links. Give Flutter explicit domain types for
  positive feedback, 30-day order count, Curator rating, money, country,
  currency, and workflow status; tolerate unknown server enum values safely.
  Every server enum this build reads defaults an unrecognized value to the
  safest state, including `MediaHealth`, which defaults to the one state that
  can never be cleaned up.
- [x] Audit RLS on every exposed table, storage object, RPC, view, and
  `SECURITY DEFINER` function. Pair update `USING` and `WITH CHECK` policies;
  ensure public API grants are explicit and least-privilege. Run live against
  the hosted project with no findings; see the 28 July verification entry.
- [x] Keep roles in trusted profile/app metadata, never user-editable metadata;
  revoke/sign out disabled users according to the session policy. Verified
  live: a shopper and a curator both failed to promote themselves, refused by
  the update policy and again by `private.protect_profile_authorization`.
- [x] Enforce valid internal paths, external URL allowlists, image/media limits,
  host allowlists, AliExpress domain validation, and provider response bounds.
  The broadcast composer refuses an external destination before storing it, and
  `media-health` will not probe a host outside the approved media suffixes.
- [x] Add operational health checks for RLS, schema drift, migration order,
  indexes, Edge Function type checking/linting, cron schedules, job failures,
  FX freshness, and provider configuration.
  **Done 6 August 2026** as `public.system_health()` and `/admin/health`:
  thirteen checks in five groups, run against the live database rather than
  the declarative files, each answering `unmeasurable` rather than `ok` when
  it cannot run. Edge Function type checking and linting are the two that stay
  outside it — they are not database state, and CI has run them on every push
  since 5 August. Schema *drift* is the one clause only partly met: the
  database can check that every recorded migration version sorts, but it
  cannot know which files should be present, and the check's own summary says
  so. It found real drift on its first run — three functions on the PUBLIC
  execute default — and a week-old expired provider grant.
- [x] Verify secret isolation: no AliExpress credentials, service-role keys, or
  provider secrets in Flutter, Next.js public environment variables, source,
  logs, or generated artifacts. Verified by scanning all tracked files and the
  built APK for the two real credential values.

**Exit check:** local reset/migrate produces the expected schema, security
advisors are clean or explicitly accepted, and role/ownership negative tests
cannot read or mutate another user's protected data.

**Exit check partly met:** the negative tests pass and the advisors report only
the accepted `security definer` class plus one console toggle
(leaked-password protection). The Docker-backed local reset is still unrun, so
"local reset/migrate produces the expected schema" is unverified.

### 10. External integrations and scheduled work

- [ ] Wire AliExpress signing and endpoint configuration for ingest, discovery,
  affiliate links, live product context, promotions, catalogue synchronization,
  and affiliate-order synchronization.
- [ ] Exercise provider gateways for text assistance, translation, image
  editing, FX, and Firebase; define request limits, timeout/retry/backoff,
  observability, cost controls, and disabled-service fallback.
- [ ] Configure and verify scheduled jobs for catalogue sync, market/snapshot
  refresh, campaign transitions, saved-search/watchlist delivery, reports,
  notifications, affiliate sync, FX refresh, and cleanup.
  **Cleanup closed 10 August 2026** — the last item in this line that could be
  scheduled at all. It stays unchecked because catalogue sync, affiliate sync,
  notification dispatch and broadcasts are still manual, and every one of
  those needs a credential in Vault rather than code.
  Eight are scheduled and every one of them now leaves a durable `job_runs`
  row: campaign transitions, saved searches, watchlists, FX refresh, provider
  grant alerts, reports, scoring (added 6 August 2026) and — added 10 August
  2026 — cleanup. The seven SQL processors reach `job_runs` through
  `public.run_scheduled_job`, which opens the run row before the work.
  **Cleanup is no longer the gap this line recorded**: `process_data_retention`
  runs daily at 04:25, deletes only expired cache rows and ageing finished run
  history, and names in its own body the ten tables it refuses to touch. Still
  unscheduled: catalogue sync and affiliate sync, which need the app secret
  and so cannot move into SQL, and stay manually triggered per decision 22
  until Vault holds a service key; and device notification dispatch and
  broadcasts, which need the same.
- [x] Add dead-letter/error inspection through `job_runs`, alerts, and safe
  re-run procedures; make all scheduled operations idempotent.
  **Done 6 August 2026.** `/admin/jobs` is the console's twenty-fifth surface
  and the first thing ever to read `job_runs` — the table had been written by
  three jobs and read by nobody but the dashboard's failed-count. **No
  migration**: `job_runs_admin_all` and the blanket `authenticated` grant
  already covered it, checked in `05_policies_and_grants.sql` rather than
  assumed. Two halves, because the table answers only half the question. The
  run list triages — filters by job, by status, and a failures-only default,
  all applied by the server, with error samples and `cursor_state` behind a
  disclosure. The catalogue beneath it states what the table cannot: **only
  three of the nine jobs write a run row at all**, and they are exactly the
  three the dashboard can trigger. The six cron processors report to `pg_cron`
  and leave nothing, so a failure of one is invisible here — which is why an
  empty list must not read as "the schedules are healthy". Re-runs reuse the
  dashboard's own `JobTriggerButton`, lifted into `admin_widgets.dart`, so the
  two surfaces cannot drift in how they report a run.
- [ ] Maintain accurate AliExpress attribution and order-status history while
  never exposing private affiliate/order records to shoppers or curators.

**Exit check:** every function has pinned dependencies and a documented secret
set; scheduled actions report a durable success/failure record and can be
replayed safely.

### 11. Web catalogue parity

- [x] Keep Next.js as a fast public discovery surface with locale routing,
  canonical/SEO metadata, sitemap/robots, locale-aware product/category/
  collection/campaign/curator routes, and robust 404s. Each of the four
  editorial routes now reads its own destination through its own public RPC,
  carries canonical and `languages` metadata, and 404s on an absent or
  unpublished key. The sitemap covers all five route families in both
  languages. Search and browse have no web route; they are the app's, and
  neither is a link a shopper receives.
- [x] Replace demo-only catalog reads with safe public Supabase read models;
  retain fixtures when configuration is absent. Fixtures now appear **only**
  when configuration is absent — a configured deployment answers 404 rather
  than rendering a fixture over a live gap.
- [x] Mirror public trust semantics, RTL layout, responsive cards, editorial
  visual language, product share/deep links, and affiliate boundaries. The
  three signals are separately labelled with the Curator rating visually
  distinct; the share action uses the browser's own share sheet; the campaign
  identifier reaches `affiliate-link`, which still generates every destination.
  **Since 6 August 2026 it also reaches the view**: `ProductView` records a web
  product view through `log_product_event_context`, so attribution is no longer
  click-only and no funnel divides web clicks by app-only views. Number and
  date formatting is pinned to Latin digits on both surfaces by one helper each,
  with a test on each side that fails on a call site outside it.
- [x] Do not duplicate authenticated operations or expose server secrets in
  `NEXT_PUBLIC_` variables; route complex account/operations work to Flutter.

**Exit check:** web builds cleanly and public links resolve to the same content
and intent as their Flutter counterparts. **Met, 31 July 2026**, and it was not
met before: the four editorial routes resolved to the whole catalogue and every
product link resolved to a 404. Verified against the hosted project.

### 12. Quality, observability, and release

- [ ] Add unit tests for parsing, money/currency, repositories, route guards,
  local guest-state merge, mutations, and failure mapping.
- [ ] Add widget tests for public shell/navigation, RTL, product trust blocks,
  responsive grids, accessibility labels, auth errors, and curator forms.
- [x] Add integration tests for the principal guest, shopper, curator, and
  administrator journeys, including live configured staging where safe. Cover
  shared-link resume, search round trip, partial bulk operations, destructive
  admin safeguards, and role/ownership denial paths. **Twenty-eight journeys
  run in five groups** (role transitions, engagement, administrator console,
  curator studio, guest/shopper) over a harness that boots the real
  `LooktaApp`. The curator-authoring group closed 6 August 2026 and earned its
  keep on the first run, finding a defect on the editor that every widget test
  had missed. Still to do: a run against configured staging — every journey
  today runs on the credential-free demo build.
- [x] Run `dart format`, `dart analyze`, `flutter test`, Flutter builds,
  `npm run check`, `npm run build`, frozen Deno checks, Deno formatting/lint,
  schema reset/migration verification, and contract validation in CI. The
  runner must install `clang`: `croppy` builds a native asset for the host and
  `flutter test` fails without it. See decision 14. The Deno tests
  need no permissions, which is deliberate — see the 28 July media-guard
  entry. The command is in the README.
  **Done 5 August 2026.** `.github/workflows/ci.yml` runs five jobs on every
  push and pull request: analyze/test (with `clang` installed and
  `--fatal-infos`, which the tree already passes), the development APK build,
  the web catalogue, the Edge Functions, and a Docker-backed schema reset.
  Each job runs the command the README documents rather than a CI-only
  variant. Two of these had **never been run at all**: the APK build needs
  `config/app_config.json`, which is deliberately untracked, so the job stages
  the committed example — a build gate only needs the file to parse; and
  `supabase db start && db reset && db lint` applies all 46 migrations to an
  empty database in order, which closes the last unmet clause of phase 9's
  exit check. Contract validation became a **test**, not a CI-only script:
  `test/core/transport/contract_schemas_test.dart` walks
  `contracts/schemas` and holds that each of the 32 documents parses, declares
  the 2020-12 vocabulary, and carries an `$id` matching its own file name — 97
  checks. A schema copied without changing its `$id` was the one drift nothing
  caught, because the identifier is what a consumer resolves and no other file
  reads it. Node is pinned to 24 rather than the `engines` floor of 22:
  `npm test` is `node --test lib/*.test.ts`, which needs unflagged type
  stripping.
- [x] Instrument structured logs, Crashlytics/performance (when enabled),
  sanitized error reporting, and funnel metrics without leaking secrets or PII.
  **Done 6 August 2026.** Both halves were missing in the same way — a
  configured service with no producer. `FlutterError.onError` and
  `PlatformDispatcher.onError` were untouched, so nothing ever reached the
  Crashlytics and Performance plugins the build already carried; and
  `page_events` had a reader but no writer, so every funnel figure over it was
  a zero. Redaction is held at `AppLogger`, the one boundary every failure
  already passes through: a URL loses its query whole, an account identifier
  is never attached to a report, and a page view carries a kind and an
  optional identifier and nothing a shopper typed.
- [ ] Complete release checklists for Android flavors, store/privacy copy,
  remote configuration, rollback, monitoring, deep links, localization,
  accessibility, and support runbooks.
  **The checklist is written** — `RELEASE.md`, linked from the README, with
  the support runbooks for the failures this project has actually had. It
  stays unchecked because two of its items are known blockers that no test can
  show: `buildTypes.release` still signs with the debug configuration, and
  nothing serves `assetlinks.json` while the production flavor auto-verifies
  App Links, so every product link a shopper receives would open the browser.
  Neither is client work; both need a decision and a deployment.

**Exit check:** the acceptance checklist in the product specification passes;
staging smoke tests cover each role and critical outbound purchase path before
production promotion.

## Specification traceability

`references/expo_to_flutter.md` remains the detailed acceptance source. This
table makes each part of that document an explicit delivery obligation rather
than treating the phase summaries as a reduced product scope.

| Specification sections | Accountable plan phases | Non-negotiable delivery evidence |
|---|---|---|
| 1–2: product identity and experience principles | Guardrails; 3–4; 11–12 | No commerce features, separate trust vocabulary, editorial-first hierarchy, and useful editorial fallback during live-service failure. |
| 3–4: Quiet Gallery and shell | 1–3; 12 | Light/dark token roles, responsive/RTL layouts, touch and semantics checks, restoration without a wrong initial shell, role-aware navigation, and validated deep links. |
| 5–6: routes and shopper screens | 1; 3–6; 11–12 | Each public, account, notification, saved-search, and watchlist route has loading, empty, error, access, pagination, and return-state behavior. |
| 7: product detail | 2; 4; 12 | Gallery, evidence, variants/specifications, independently refreshed market modules, country/currency separation, disclosure, share, deduplicated event logging, and server-generated outbound action. |
| 8: authentication | 1; 5; 12 | Email confirmation/recovery lifecycle, validated return destinations, guest merge, shared-URL resume, fresh role state, and disabled-account enforcement. |
| 9: Curator Studio | 7; 9–10; 12 | Safe ingest, atomic drafts, template editing, revisions, source/editable distinction, reviewed AI/media output, workflow locks, discovery, and campaigns; no product-comparison feature. |
| 10: administrator experience | 8–10; 12 | Moderation, governance, analytics, reporting, broadcasts, users/settings, auditability, and explicit destructive-media safeguards. |
| 11: end-to-end journeys | 3–8; 12 | Automated role-based scenarios for journeys 11.1–11.14, including rejection/resubmission, campaign, snapshot-drift, and media-cleanup paths. |
| 12–14: backend, integrations, and schedules | 9–10; 12 | Typed read/mutation contracts, RLS/role enforcement, canonical workflow transitions, safe provider boundaries, durable job runs, schedules, retry/replay, and partial-result reporting. |
| 15–16: Flutter data and workflows | 1; 5–10; 12 | Context-keyed cache, pagination/concurrency behavior, deliberate offline rules, atomic mutations, and testable product/campaign/notification/order state machines. |
| 17–18: security and state UX | 2; 5; 8–10; 12 | Secret isolation, URL/media validation, least-privilege data access, privacy-safe attribution, skeletons, action-local loading, actionable empty states, and honest partial success. |
| 19–21: localization, architecture, and migration | 0–2; 9; 11–12 | Arabic-first fallback rules, RTL exceptions, currency/time/unit formatting, layered Flutter boundaries, identity/deep-link/local-data preservation, and dual-client rollout checks. |
| 22–23: acceptance and final product rule | All phases; 12 | Every unchecked item in the specification checklist passes before release, and each screen communicates purpose, source of judgment, and effect of its primary action. |

## Definition of done

The project is done when a guest can discover a calm, Arabic-first editorial
catalogue; a shopper can retain preferences and saves across devices; a curator
can safely turn an AliExpress URL into a moderated product; an administrator
can operate the catalogue and its workflows; and every outbound purchase is a
server-generated, attributable AliExpress destination. The application must
remain useful with cached editorial data when live commercial services fail,
and must never compromise role, secret, or customer-data boundaries.

## Working rules

- Keep migrations as generated mirrors of changes in `supabase/schemas/`; do
  not hand-edit historical migrations or squash deployment history.
- Treat the source specification's acceptance checklist as release-gating
  scope. Changes to the plan do not silently change product requirements.
- Prefer a vertical slice through Flutter, backend, and tests over completing
  disconnected UI placeholders.
- Document intentional scope decisions here and in the specification before
  removal; do not delete legacy backend data without separately approved work.
