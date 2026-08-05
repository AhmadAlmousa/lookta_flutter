# Codex implementation evaluation

**Date:** 2026-07-30  
**Scope:** Read-only review of the Flutter app, Supabase schema and Edge
Functions, web workspace, tests, release configuration, and `plan.md`.
No application, configuration, migration, or deployment files were changed.
Hosted Supabase/Firebase state was not contacted, so observations about deployed
state are limited to the repository and its own documentation.

## Verdict

The implementation is substantial, carefully layered in many areas, and has a
solid automated-test base. It is **not ready for production release** yet. No
confirmed P0 issue was identified in the static review, but multiple P1
security, correctness, migration, and release blockers need resolution before
new feature work expands the surface area.

## Verification performed

| Check | Result |
| --- | --- |
| Dart static analysis | Clean |
| Flutter tests | 363 passed |
| Web type check | Passed |
| Production npm audit | 0 known vulnerabilities |
| Deno lint | Passed |
| Edge job helper tests | 17 passed |
| Git diff whitespace check | Passed |
| Dart formatting | 5 files need formatting |
| Deno formatting | 2 files need formatting |
| Web TypeScript test script | Fails: Node cannot execute the `.ts` test file as configured, including under Node 22 |

No committed secret value was found by the repository scan. At review time, the
existing worktree changes were `web/next-env.d.ts` modified and root
`package.json` / `package-lock.json` untracked; they were preserved.

## P1: fix before release

### 1. Public Edge Functions can drive unbounded provider cost and database growth

`affiliate-link`, `ali-live`, and `ali-promotion` accept publishable-key
callers, then make privileged database writes and/or provider calls. There is
no application-level per-IP, device, session, user, or global quota. Random
idempotency keys bypass the small replay protection.

Evidence: `supabase/config.toml:422`,
`supabase/functions/affiliate-link/index.ts:81`,
`supabase/functions/ali-live/index.ts:181`, and
`supabase/functions/ali-promotion/index.ts:134`.

Recommended fix: add gateway/WAF controls plus database-backed quotas,
provider circuit breakers, promotion caching/deduplication, retention, and
monitoring. A publishable key is an identifier, not an abuse-control boundary.

### 2. Anonymous callers can poison administrator analytics

`log_product_event_context` lets anonymous callers select events such as save,
share, outbound-buy, and view using arbitrary session UUIDs; these rows feed
administrator reach, placement, country, product, save, and click metrics.

Evidence: `supabase/schemas/04_functions.sql:1123` and
`supabase/schemas/05_policies_and_grants.sql:1350`.

Recommended fix: record only low-trust anonymous views; derive saved state from
`saved_products` and outbound taps from `affiliate_clicks`; rate-limit and
separate untrusted telemetry from decision-grade metrics.

### 3. Service-role Edge writes conflict with database authorization triggers

`admin-users` authorizes the caller and then uses `supabaseAdmin` to update a
profile. The profile trigger bases its authorization on `auth.uid()`, which is
not the original administrator for the service-role database operation. Role
and active-state administration should therefore fail.

The `notify` worker has the same trigger identity issue, ignores update errors,
and does not claim pending rows atomically. It can send a notification while
leaving it pending, leading to repeated delivery.

Evidence: `supabase/functions/admin-users/index.ts:26`,
`supabase/schemas/01_identity_catalog.sql:330`,
`supabase/functions/notify/index.ts:7`, and
`supabase/schemas/03_engagement_monitoring_config.sql:58`.

Recommended fix: use the actor-scoped client for profile changes; explicitly
allow service role only for narrow notification-delivery fields; check every
database result; atomically claim work with a transaction and `SKIP LOCKED`.

### 4. `ali-sync` only processes the first page of approved products

The function accepts offsets and computes `nextOffset`, but retains it only in
job metadata. The HTTP response omits it, and Flutter always invokes the job
with an empty request. Repeated dashboard runs resync the first 25 products.

Evidence: `supabase/functions/ali-sync/index.ts:318`,
`supabase/functions/ali-sync/index.ts:525`, and
`lib/features/admin/data/admin_repository.dart:959`.

Recommended fix: run all pages within a protected server job, or return and
consume a cursor until completion. Add orchestration, pagination, failure, and
concurrency tests.

### 5. Email-confirmation signup is treated as a valid authenticated session

Supabase can return a user without a session when email confirmation is enabled.
The app tests `response.user`, marks the user signed in, and directs them into
protected pages where subsequent operations fail.

Evidence: `lib/features/auth/data/supabase_auth_repository.dart:75`,
`lib/features/auth/application/auth_controller.dart:85`, and
`lib/features/auth/presentation/auth_page.dart:48`.

Recommended fix: base the signed-in result on `response.session != null` and
test the exact `(user != null, session == null)` adapter case.

### 6. Direct Firebase AI calls no longer have server-enforced staff roles

Flutter now calls Firebase AI directly. The previous `ai-assist` Edge Function
enforced active curator/administrator roles. UI visibility checks do not
provide the same authorization boundary; App Check enforcement is documented as
outstanding and startup continues after activation errors.

Evidence: `lib/features/operations/data/firebase_ai_repository.dart:46`,
`supabase/functions/ai-assist/index.ts:30`, `lib/main.dart:42`, and
`plan.md:1140`.

Recommended fix: preserve an equivalent server-side authorization boundary,
enforce App Check before production, and put spend limits, rate limits,
monitoring, and alerts around AI. Firebase's production checklist recommends
these controls: <https://firebase.google.com/docs/ai-logic/production-checklist>.

### 7. Declarative schema and generated types are inconsistent

The current function definition has 14 arguments, while the declarative grant
names a removed 9-argument signature. Generated Edge types still expose the
old signature. A clean declarative setup should fail at the obsolete grant.

Evidence: `supabase/schemas/04_functions.sql:89`,
`supabase/schemas/05_policies_and_grants.sql:1362`, and
`supabase/functions/_shared/database.types.ts:2564`.

Recommended fix: reconcile schema, grant, migrations, and generated types from
a clean reset; make reset and schema-diff checks mandatory in CI.

### 8. Android release/environment setup is unsafe

Release builds are debug-signed. Production can inherit a development app ID
and invalid host defaults. Current Firebase configuration does not match the
documentation's promised environment isolation, and no CI configuration exists.

Evidence: `android/app/build.gradle.kts:14`,
`android/app/build.gradle.kts:73`, and `config/README.md:1`.

Recommended fix: fail production builds without an explicit signing key, app
ID, host, and environment file. Establish separate Firebase projects/configs as
intended and add CI gates.

## P2: important correctness and resilience work

- Password recovery accepts every normal signed-in session:
  `lib/features/auth/data/supabase_auth_repository.dart:125`.
- Forgot-password always displays a sent-email success state:
  `lib/features/auth/presentation/auth_page.dart:225`.
- The product gallery can access an invalid media index after a refresh:
  `lib/features/catalog/presentation/widgets/product_gallery.dart:150`.
- Editorial pagination can remain loading indefinitely and has stale-response
  races: `lib/features/discovery/application/discovery_providers.dart:443`.
- Concurrent optimistic saves can undo another successful save:
  `lib/features/catalog/application/catalog_providers.dart:107`.
- User-controlled monitoring JSON can abort or starve global scheduled work:
  `supabase/schemas/04_functions.sql:1831`.
- Shared AliExpress grant refresh lacks locking and can corrupt rotating tokens:
  `supabase/functions/_shared/aliexpress_ds.ts:324`.
- Curators can submit fabricated provider evidence through the draft RPC:
  `supabase/schemas/04_functions.sql:89`.
- The 128 KiB body limit trusts `Content-Length` and can be bypassed:
  `supabase/functions/_shared/http.ts:21`.
- New functions/RPCs do not consistently have the JSON schemas and strict
  transport models required by the plan. Job parsers silently default missing
  data, masking API drift.

## Plan and delivery assessment

`plan.md` should not currently be used as a release dashboard without a
reconciliation pass.

- It contains future-dated verification claims and migrations relative to this
  repository review date: `plan.md:1808`.
- Several phases marked verified explicitly state that their exit evidence is
  still absent.
- Its inventory count is stale: current source has 38 migrations, 58 table
  creations, 17 Edge Function registrations, and 17 JSON schemas, rather than
  the 37/57/12/13 stated in `plan.md:90`.
- Credential-free integration journeys are marked as live staging work:
  `integration_test/harness/app_harness.dart:53` and `plan.md:3172`.
- `ali-orders` and `ali-sync` are exposed in the dashboard though the plan says
  they are not deployed or provider-tested: `plan.md:883`.
- Offline draft and pending-mutation storage exists without production callers.
- Curator profiles default public but there is no interface to control
  visibility. The promotion calendar is visible in navigation but routes to a
  generic placeholder.

Before further migrations, reconcile remote migration/function state and the
future-dated version ordering. Because deployed migrations must not be renamed,
new database work is risky until that is understood.

## Strengths worth preserving

- Feature-oriented Flutter structure, strict Dart analysis settings, dependency
  injection, typed `Result`/`AppFailure` handling, and substantial tests.
- Accessibility foundations: semantic loading/error states, text scaling,
  reduced-motion support, and RTL-aware layouts.
- All declarative public tables have RLS enabled.
- Function execution is revoked globally before selective grants.
- Security-definer functions pin `search_path`.
- Roles derive from active profile rows rather than editable JWT metadata.
- AliExpress/media validation uses HTTPS allowlists and redirect revalidation.
- Private media storage has MIME and size limits, and no committed secret value
  was found.

## Recommended execution order

1. **Evidence and migration gate.** Reconcile remote migrations/functions and
   replace the append-only plan with a current-state acceptance matrix linking
   each requirement to code, tests, deployment state, and evidence.
2. **Release/security stabilization.** Resolve all P1 issues above, including
   public abuse controls, analytics integrity, trigger identity, auth lifecycle,
   AI authorization, `ali-sync`, schema reset, and signing/environment safety.
3. **Configured staging vertical slice.** Deploy and test `ali-orders`,
   `ali-sync`, and `gemini-models`; run a real curator author/edit/review flow;
   verify reset callback, App Check, and one delivered notification.
4. **Operational reliability.** Add schedules/runbooks, job replay, locking,
   failure monitoring, freshness alerts, and spend monitoring. Retire
   superseded paths only after explicit approval.
5. **Small product work that is unblocked.** Profile visibility control,
   snapshot-drift queue, affiliate alerts, workspace localization, and either
   hide or implement the promotion calendar.
6. **Data-dependent analytics last.** Build analytics only after provider jobs
   and telemetry integrity are proven. Defer product-decision work such as image
   editing/storage changes and ratings until their requirements are decided.

## Maintainability backlog

The largest files should be split by workflow once release blockers are closed:

- `lib/features/curator/presentation/product_editor_page.dart` (~1,957 lines)
- `lib/features/admin/domain/admin_models.dart` (~1,126 lines)
- `lib/features/admin/data/admin_repository.dart` (~1,110 lines)
- `lib/features/curator/domain/curator_models.dart` (~1,072 lines)

The next cleanup pass should also format the five Dart and two Deno files and
repair the web TypeScript test runner.
