# Lookta delivery plan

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
- Category, collection, campaign, and curator pages use generic editorial
  placeholders; role workspaces are not feature-complete surfaces.
- Role gating, restoration routing, notifications, saved searches, watchlists,
  follows, live market context, affiliate-link launch, Firebase runtime flows,
  and operational dashboards are not yet wired end to end.
- The public web catalogue is intentionally limited; it is not yet a complete
  route-for-route public experience.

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
| 3. Shopper discovery | In progress | Demo-backed Home, Explore, Search, Likes, Profile, product cards, canonical routes, and basic empty/loading states work. | Connect live data, server search/filter/pagination, real editorial pages, remote likes and guest merge, currency/country preferences, and complete restoration. |
| 4. Product and outbound | In progress | A responsive demo product page, separate feedback/order signals, local save, and deep-link sharing exist. | Expand the product model and gallery, add Curator rating and structured content, live market/shipping, server affiliate link, event logging, and image/text sharing. |
| 5. Authentication and roles | In progress | Config-aware Supabase auth, reactive session events, sign-in, registration, reset-email request, sign-out, validated `returnTo`, callback routing, and basic forms exist. | Add email verification, working password update, guest merge, role-aware routing, disabled-account handling, and shared-link resume. |
| 6. Engagement | Not started | Database tables and RLS scaffolding exist. | Build Flutter follows, notifications, push tokens, saved searches, watchlists, event queues, delivery processors, and deep-link handling. |
| 7. Curator Studio | In progress | Responsive workspace navigation, safe shared-URL intake, and live `ali-ingest` preview exist. | Implement dashboards, durable draft creation/editing, media/variants/templates, product lists, discovery, campaigns, submission/rejection/resubmission, and reviewed AI actions. |
| 8. Administrator | Not started | Responsive workspace navigation and backend user/review primitives exist. | Build moderation, taxonomy/templates/media, merchandising, analytics, operations, broadcasts, user management, settings, and audit views. |
| 9. Supabase and security | In progress | Declarative schemas, nine migrations, 57 tables, broad RLS/grants, core workflow/read RPCs, storage policies, and nine Edge Functions exist. Existing functions pass frozen type checking, formatting, and linting. | Add missing read/analytics/scheduled RPCs, reconcile generated types/contracts, run local reset and advisors, and add negative role/ownership tests against a running database. |
| 10. Integrations and jobs | In progress | AliExpress signing/ingest, draft creation, affiliate links, AI, translation, image editing, notifications, FX, and user administration have Edge Function implementations. Campaign transitions run every five minutes. | Add discovery/live/promotion/event/sync/order functions, remaining schedules, provider production tests, durable job reporting, retry/backoff, and replay procedures. |
| 11. Public web | In progress | Localized public routes, Supabase reads with fixture fallback, SEO product metadata, trust signals, signed media, and server-generated affiliate actions exist. Type checking and production build pass. | Complete parity/accessibility review, market-context controls, richer product/editorial content, sharing, and configured end-to-end verification. |
| 12. Quality and release | In progress | Dart analysis passes; all 24 Flutter tests pass; web type checking/build and Edge Function checks pass. | Add repository/guard/UI/integration/security tests, CI, Flutter build gates, local Supabase verification, observability, release configuration, rollback, and runbooks. |

### Current blockers and decisions

1. **Resolved scope decision:** Curator rating is a `0–5` internal Lookta
   evaluation. Migrate database/web/Flutter representations before expanding
   live models or analytics; user-facing text and accessibility semantics say
   “Curator rating.” Migration `20260724103007_migrate_curator_rating_scale`
   is applied and verified on the hosted `lookta` project.
2. The configured catalog now uses `search_products_locale`; richer detail,
   editorial, filtering, and paginated live read models remain to be wired.
3. Flutter's outbound AliExpress action is disabled, so the core
   discovery-to-affiliate journey is incomplete.
4. Curator and administrator routes are not protected by reactive role guards,
   and their navigation is currently visible without role filtering.
5. The password-update screen is disabled and authentication state is not
   driven by the Supabase auth event stream.
6. **Resolved scope decision:** retire product comparison. Do not create a
   Curator Compare route, comparison UI, comparison read/mutation contract, AI
   comparison action, or smart-match client feature. Existing legacy backend
   tables stay untouched until a separately approved deprecation migration.
7. **Resolved scope decision:** compact navigation has four destinations—Home,
   Explore, Likes, and Profile. Search remains available from Home/Explore and
   its supported route, not as a bottom-navigation destination.

### Missing backend contracts

The following specification contracts have no implementation yet:

- Edge Functions: `ali-discover`, `ali-live`, `ali-promotion`,
  `affiliate-event`, `ali-sync`, and `ali-orders`.
- Public/read RPCs: `home_sections_locale`, `trending_products_locale`,
  `category_facets_locale`, `curator_public`, `following_feed`, and
  `market_badges`.
- Curator/admin RPCs: curator statistics and performance, campaign performance,
  admin analytics/history/confidence, shop analytics,
  affiliate funnel/earnings, opportunity leaderboard, and promotion calendar.
- Scheduled RPCs: score recomputation, saved-search/watchlist processing,
  analytics reports, and campaign/broadcast dispatch.
- Scheduled jobs other than campaign transitions: catalog sync, scoring,
  affiliate orders, notifications, broadcasts, saved searches, watchlists, and
  reports.

### Latest verification

- `dart analyze`: passed with no diagnostics.
- `flutter test`: passed, 48 tests.
- Configured development Android build passed; the arm64 APK is at
  `build/app/outputs/flutter-apk/app-arm64-v8a-dev-debug.apk`.
- `web/npm run check`: passed.
- `web/npm run build`: passed, including localized public routes.
- Hosted `search_products_locale` now includes localized category names and
  Curator ratings; its definition was verified through Supabase MCP.
- Existing Edge Functions: frozen Deno type checks passed.
- `deno fmt --check supabase/functions`: passed, 26 files.
- `deno lint supabase/functions`: passed, 17 files.
- Contract JSON files parse successfully.
- Hosted Supabase migration `20260724103007_migrate_curator_rating_scale`
  is applied; its columns, affected RPCs, and generated TypeScript types were
  verified through Supabase MCP.
- Not yet verified: local Supabase reset/migrations, database advisors, live
  RLS/ownership tests, configured Flutter integration flows, and release builds.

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

- [ ] **Home:** utility/search row, hero, editorial sections, responsive
  product rails, curator stories, promotion accents, loading/empty/retry, and
  honest trending language.
- [ ] **Explore and Search:** categories, trending, 300ms debounced search,
  query cancellation, recent searches, filter summary, compact modal filters,
  wide inline filters, incoming tag filters, URL/deep-link state, and
  search-result/scroll restoration after a product-detail round trip.
- [ ] **Editorial destinations:** category, collection, public campaign, and
  public curator profile with real data, pagination, absent-data states, and
  correct navigation.
- [ ] **Likes:** guest-local saves, signed-in remote saves, guest-to-account
  merge, optimistic save/unsave, and an explanation of cross-device syncing.
- [ ] **Profile:** guest and signed-in states, language/theme/currency/shipping
  preferences, account actions, curator/admin entry points, and sign-out.
- [ ] Ensure all public routes work with canonical paths, locale-prefixed web
  paths where applicable, and an accessible not-found experience.

**Exit check:** a guest can discover, search, filter, save, share a product
page, and return to the same useful state after relaunch.

### 4. Product detail and outbound intent

- [ ] Build the complete product page: breadcrumb; full-screen gallery with
  explicit hero fallback, inspection, counter, and honest external-video
  treatment; editorial story; use cases; specifications; variants; source
  evidence; curator profile; related products; pros/cons; and graceful
  partial-data states.
- [ ] Render price, promotion, delivery, seller, positive feedback, recent
  order volume, and Curator rating as separate, descriptive blocks. Never show
  source feedback as Lookta reviews or stars.
- [ ] Add shipping-country selection to profile/preferences and fetch live
  availability, delivery, promotion, and display-currency context separately
  from editorial product data.
- [ ] Invoke `affiliate-link` with an idempotency key, market context, user or
  anonymous session, campaign attribution, and placement; launch only the
  validated destination returned by the server.
- [ ] Log product view, save, share, and outbound-buy intent without blocking
  the UI; prevent duplicate in-flight outbound actions.
- [ ] Share a product image, product name, price, and Lookta deep link; do not
  promise discount or shipping values that are not current.
- [ ] Preserve product-entry placement, campaign, shipping country, and
  display currency through detail and the outbound action. Include observed
  time with cached live-market data and remove cached public content when a
  product becomes unpublished.

**Exit check:** an outbound action creates one attributable server-side click,
opens only an approved destination, and a live-data failure leaves the
editorial page useful.

### 5. Authentication, account migration, and role access

- [ ] Complete sign in, registration, email verification state, password
  reset, password update, sign out, session expiry, and authentication errors.
- [x] Preserve a validated internal `returnTo` destination across every auth
  flow; reject external/open-redirect values.
- [ ] Merge guest likes and other permitted local state exactly once after
  sign-in, then resolve conflicts predictably.
- [ ] Implement route redirects and live role checks for shopper-owned,
  curator, and administrator destinations; show a useful forbidden state.
- [ ] Resume a shared AliExpress URL after successful curator sign-in,
  process recreation, and locale/theme changes.
- [ ] Keep account roles and active state server-authoritative; handle disabled
  accounts by invalidating access and removing protected navigation.

**Exit check:** authentication and role transitions are integration-tested,
including guest migration, a shared link, reset callback, and forbidden routes.

### 6. Engagement, retention, and messaging

- [ ] Implement follows, notifications inbox/read state, push-token
  registration, Firebase deep-link validation, and notification preferences.
- [ ] Implement saved searches: query/filter persistence, delivery settings,
  results, pause/delete, and notifications.
- [ ] Implement watchlists: item rules, delivery history, alerts, edit/delete,
  and empty states.
- [ ] Add campaign and event attribution to interactions; batch/retry queued
  anonymous and authenticated events safely.
- [ ] Present usefully worded empty and partial-success states rather than
  hiding unavailable monitoring data.

**Exit check:** a notification is received/opened into an internal validated
route, and saved-search/watchlist state survives restart and auth refresh.

### 7. Curator Studio

- [ ] Build a curator-specific responsive shell and dashboard scoped to only
  that curator's products, workload, catalog health, response, and earnings.
- [ ] **New product:** accept shared/manual AliExpress URLs; authorize curator;
  call `ali-ingest`; expose source facts, media selection/reorder, variants,
  category/template choice, Arabic editorial fields, price/trust previews,
  explicit partial-ingest outcomes, and a durable atomic saved draft.
- [ ] **Edit product:** structured specifications driven by templates, media
  upload/validation/reordering, variants, tags, translations, revision history,
  source-versus-editable field distinction, expected-revision conflict handling,
  non-destructive crop/edit staging that preserves originals, rejection
  feedback, submission blockers versus warnings, and resubmit.
- [ ] **My products:** filters by status, search, lifecycle counts, drafts,
  rejection/revision visibility, and clear next actions.
- [ ] **Discover products:** eligible AliExpress discovery results, filters,
  source category mapping, selected/bulk import controls (maximum ten items),
  per-item partial-success progress, ownership checks, and graceful provider
  errors.
- [ ] **Campaign management:** draft, schedule, active, completed, and failed
  workflows with server-time validation, product selection, metrics, and
  cancellation/rescheduling where permitted.
- [ ] Implement curator AI actions only as reviewed suggestions; preserve
  source facts and label generated content. Product comparison and smart-match
  features are retired scope and must not be reintroduced.

**Exit check:** a curator can share a URL, create/reopen/edit/submit a draft,
receive a rejection, repair it, and resubmit without losing source evidence.

### 8. Administrator experience

- [ ] Build an administrator shell with grouped, responsive navigation and
  permission checks on every destination/action.
- [ ] **Curation:** dashboard, product queue, full product review, approval,
  rejection with actionable feedback, publication controls, Curator rating
  override with rationale, automation as non-authoritative assistance, and audit
  history.
- [ ] **Catalog governance:** media health, categories, critical templates and
  translated fields, tags, collections, source-category mapping, and homepage
  sections.
- [ ] **Merchandising and insights:** product analytics, shop analytics,
  product history, promotion calendar, curator metrics, usage statistics,
  earnings, affiliate alerts, and snapshot-drift resolution.
- [ ] **Operations:** scheduled reports, broadcast notifications, user role/
  status management, interface/localization settings, AI service settings, and
  job/audit visibility.
- [ ] Preserve the administrator safety flows: confirm bulk/high-impact
  actions, prohibit self-role change and self-deactivation, scan media without
  deleting it, recheck references before cleanup, require two confirmations for
  cleanup, and safely unpublish/reject a product that loses its final image.
- [ ] Make destructive or high-impact changes explicit and reversible where
  possible; show ownership, timestamps, and server errors.

**Exit check:** an administrator can moderate a submission, manage the core
editorial taxonomy, send a safe broadcast, and inspect resulting audit data.

### 9. Supabase data, authorization, and server operations

- [ ] Reconcile declarative schemas, migrations, generated database types,
  contracts, Edge Function payloads, and Dart repositories after every change.
- [ ] Validate all read RPCs and mutations for locale fallback, pagination,
  ownership, role, status transitions, server timestamps, and idempotency.
- [ ] Preserve backend identities, public slugs, editor revisions, workflow
  timestamps, and legacy deep links. Give Flutter explicit domain types for
  positive feedback, 30-day order count, Curator rating, money, country,
  currency, and workflow status; tolerate unknown server enum values safely.
- [ ] Audit RLS on every exposed table, storage object, RPC, view, and
  `SECURITY DEFINER` function. Pair update `USING` and `WITH CHECK` policies;
  ensure public API grants are explicit and least-privilege.
- [ ] Keep roles in trusted profile/app metadata, never user-editable metadata;
  revoke/sign out disabled users according to the session policy.
- [ ] Enforce valid internal paths, external URL allowlists, image/media limits,
  host allowlists, AliExpress domain validation, and provider response bounds.
- [ ] Add operational health checks for RLS, schema drift, migration order,
  indexes, Edge Function type checking/linting, cron schedules, job failures,
  FX freshness, and provider configuration.
- [ ] Verify secret isolation: no AliExpress credentials, service-role keys, or
  provider secrets in Flutter, Next.js public environment variables, source,
  logs, or generated artifacts.

**Exit check:** local reset/migrate produces the expected schema, security
advisors are clean or explicitly accepted, and role/ownership negative tests
cannot read or mutate another user's protected data.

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
- [ ] Add dead-letter/error inspection through `job_runs`, alerts, and safe
  re-run procedures; make all scheduled operations idempotent.
- [ ] Maintain accurate AliExpress attribution and order-status history while
  never exposing private affiliate/order records to shoppers or curators.

**Exit check:** every function has pinned dependencies and a documented secret
set; scheduled actions report a durable success/failure record and can be
replayed safely.

### 11. Web catalogue parity

- [ ] Keep Next.js as a fast public discovery surface with locale routing,
  canonical/SEO metadata, sitemap/robots, locale-aware product/category/
  collection/campaign/curator routes, and robust 404s.
- [x] Replace demo-only catalog reads with safe public Supabase read models;
  retain fixtures when configuration is absent.
- [ ] Mirror public trust semantics, RTL layout, responsive cards, editorial
  visual language, product share/deep links, and affiliate boundaries.
- [x] Do not duplicate authenticated operations or expose server secrets in
  `NEXT_PUBLIC_` variables; route complex account/operations work to Flutter.

**Exit check:** web builds cleanly and public links resolve to the same content
and intent as their Flutter counterparts.

### 12. Quality, observability, and release

- [ ] Add unit tests for parsing, money/currency, repositories, route guards,
  local guest-state merge, mutations, and failure mapping.
- [ ] Add widget tests for public shell/navigation, RTL, product trust blocks,
  responsive grids, accessibility labels, auth errors, and curator forms.
- [ ] Add integration tests for the principal guest, shopper, curator, and
  administrator journeys, including live configured staging where safe. Cover
  shared-link resume, search round trip, partial bulk operations, destructive
  admin safeguards, and role/ownership denial paths.
- [ ] Run `dart format`, `dart analyze`, `flutter test`, Flutter builds,
  `npm run check`, `npm run build`, frozen Deno checks, Deno formatting/lint,
  schema reset/migration verification, and contract validation in CI.
- [ ] Instrument structured logs, Crashlytics/performance (when enabled),
  sanitized error reporting, and funnel metrics without leaking secrets or PII.
- [ ] Complete release checklists for Android flavors, store/privacy copy,
  remote configuration, rollback, monitoring, deep links, localization,
  accessibility, and support runbooks.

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
