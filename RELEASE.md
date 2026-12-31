# Lookta release checklist

What has to be true before a build reaches a shopper, and what to do when
something goes wrong afterwards. Every item names the file or command that
settles it, so a checklist item is verified rather than remembered.

Items marked **BLOCKER** are known to be unmet today. They are listed here
rather than left implicit, because each one is invisible from a passing test
suite.

## 1. Android flavors and signing

The three flavors are defined in `android/app/build.gradle.kts` on the
`environment` dimension, and each carries its own application id, name, and
App Links host.

| Flavor | Application id | Deep-link host | Auto-verified |
|---|---|---|---|
| `dev` | `…lookta.dev` | `dev.$LOOKTA_APP_HOST` | no |
| `staging` | `…lookta.staging` | `staging.$LOOKTA_APP_HOST` | no |
| `production` | `…lookta` | `$LOOKTA_APP_HOST` | yes |

- [ ] `LOOKTA_APPLICATION_ID` and `LOOKTA_APP_HOST` are set as Gradle
      properties or environment variables. Without them the build falls back
      to `dev.lookta.lookta` and the deliberately unroutable `lookta.invalid`,
      which is safe but is not a release.
- [ ] `config/app_config.json` carries the target environment's own
      `LOOKTA_SUPABASE_URL`, `LOOKTA_SUPABASE_PUBLISHABLE_KEY`,
      `LOOKTA_SITE_URL`, and `LOOKTA_ENABLE_FIREBASE`. The file is untracked
      on purpose; `config/app_config.json.example` is its shape.
- [ ] `android/app/google-services.json` is present for any flavor that
      enables Firebase. Its absence silently disables Crashlytics,
      Performance, and messaging — the Gradle file logs a line and carries on.
- [ ] **BLOCKER — release signing.** `buildTypes.release` still uses
      `signingConfigs.getByName("debug")`. A debug-signed artifact cannot be
      promoted, and replacing it after a first upload is not possible without
      a new listing. Supply the upload key before the first production build.

Build:

```shell
flutter build appbundle --flavor production \
  --dart-define-from-file=config/app_config.json
```

## 2. Deep links

- [ ] `assetlinks.json` is served at
      `https://$LOOKTA_APP_HOST/.well-known/assetlinks.json` with the release
      signing certificate's SHA-256 fingerprint.
      `web/app/.well-known/assetlinks.json/route.ts` serves it, but only once
      `LOOKTA_ANDROID_CERT_FINGERPRINTS` is set in the web deployment's
      environment — comma-separated, and it must include the **Play app
      signing** fingerprint, not only the upload key, because that is the
      certificate a device actually installs. Unset, the route answers 404 on
      purpose: an empty statement list is a deliberate "this origin vouches
      for no application", which Android caches as a refusal.
      **BLOCKER until the release signing key exists** (see §1): the
      production flavor sets `appLinksAutoVerify="true"`, so until the
      fingerprint is real, verification fails and every `https` link opens the
      browser. `lookta://` is unaffected and is the fallback the AliExpress
      grant flow relies on.
- [ ] `LOOKTA_APP_HOST` (Gradle) and `LOOKTA_SITE_URL` (`app_config.json`)
      name the **same** host. Android verifies App Links against the first and
      the app only unwraps an inbound `https://` URI whose host matches the
      second; disagreeing values mean verified links land on the start screen.
- [x] `ALIEXPRESS_DS_REDIRECT_URI` is set as a Supabase secret to
      `https://$LOOKTA_APP_HOST/auth/ali/callback`, and the same address is
      registered as the callback on the AliExpress application. `infra/callback`
      serves it, until the public website takes the domain over. The redirect
      lands on `/admin/settings` with the code prefilled; it is never
      exchanged automatically, because arriving at a URL is not consent.
      When the origin is unreachable, an operator can paste the whole
      `lookta://auth/ali/callback?code=…` address into the same field —
      `authorizationCodeFrom` extracts the code from either spelling.
- [ ] Each public route family resolves in the app and on the web to the same
      content: product, category, collection, campaign, curator. The sitemap
      in the web catalogue is the list to walk.
- [ ] A shared AliExpress URL still reaches Curator Studio after a sign-in
      round trip. Covered by a journey, but worth one manual pass on a device
      because `share_handler` is a platform channel no test exercises.
- [ ] The Supabase authentication redirect (`LOOKTA_AUTH_REDIRECT_URL`) points
      at the environment being released, and the same value is on the
      project's allowed redirect list.

## 3. Store listing and privacy copy

- [ ] Arabic listing is primary; English is the secondary listing. The product
      is Arabic-first, and a store page that opens in English misrepresents it.
- [ ] The listing describes Lookta as a **discovery and curation** product. It
      must not claim a cart, checkout, payments, order tracking, or shopper
      reviews — none exist, and the guardrails in `plan.md` forbid them.
- [ ] Data safety form matches what the build actually collects:
      - account email and display name (Supabase Auth), when signed in;
      - saved products, saved searches, and watchlists, when signed in;
      - an anonymous session identifier that survives restarts, used to
        attribute outbound taps;
      - shipping country and display currency preferences;
      - crash diagnostics and two performance traces, only when a flavor has
        Firebase configured.
      No account identifier is ever attached to a crash report —
      `setUserIdentifier` is called nowhere in this repository.
- [ ] The privacy policy names AliExpress as the outbound destination and
      states that every outbound link is generated server-side with an
      affiliate attribution.
- [ ] Screenshots are taken in Arabic, right-to-left, in both themes.

## 4. Remote and backend configuration

- [ ] Every migration in `supabase/migrations/` is applied to the target
      project, in order. Run `supabase --workdir . migration list --remote`
      from the repository root with CLI 3.x to check the linked project.
      CI checks that the migrations apply to an empty local database.
- [ ] Every Edge Function in `supabase/functions/` is deployed and `ACTIVE`,
      and each one's secret set exists in the project. A function deployed
      without its secret answers an error a client reports as a provider
      failure.
- [ ] Scheduled work is present in `cron.job` — campaign transitions, FX
      refresh, saved-search and watchlist delivery, analytics reports, and
      provider-grant alerts.
- [ ] `fx_rates` is fresh. An expired table returns a null price for every
      product; it has happened once, silently, in production.
- [ ] The AliExpress Dropshipping grant is connected — `/admin/settings`
      reports it. In `test` application status the access token expires in
      24 hours and the refresh token in 48, so a release week without traffic
      lapses the grant.
- [ ] Security advisors are clean or explicitly accepted, including the
      leaked-password protection toggle in the Auth console.

## 5. Monitoring after release

- [ ] Crashlytics receives its first report from the release flavor. Until one
      arrives, a quiet dashboard proves nothing — the handlers in
      `lib/core/observability/uncaught_failures.dart` were absent entirely
      before 6 August 2026, so a healthy-looking console was the expected
      output of a broken build.
- [ ] Performance shows the `app_startup` and `outbound_affiliate_link`
      traces. Those two are the whole instrumentation; there is no third.
- [ ] `/admin/jobs` is checked for failed runs. Only three jobs write a run
      row; the cron processors report to `pg_cron` and leave nothing there, so
      an empty list means "nothing recorded", never "everything is healthy".
- [ ] `/admin/affiliate-alerts` and `/admin/snapshots` are checked for
      provider drift after the first `ali-sync` run.

## 6. Rollback

- [ ] The previous app bundle is still available in the Play Console. Client
      rollback is a staged-rollout halt plus a re-promotion of the previous
      release; there is no in-app kill switch.
- [ ] **Migrations are forward-only.** Never revert a migration to roll back;
      write a new one. The working rules in `plan.md` make this explicit
      because historical migrations are a deployment record.
- [ ] An Edge Function rolls back by redeploying the previous source from git,
      not by deleting the function — deleting it removes its secrets.
- [ ] A release that breaks a read model can be softened without a new build:
      the app keeps its cached editorial content and its fixtures when a live
      read fails, so a failing RPC degrades rather than blanks the catalogue.

## 7. Localization and accessibility

- [ ] `lib/l10n/app_ar.arb` and `app_en.arb` have no missing keys; the
      generated delegates are current (`flutter gen-l10n` runs as part of the
      build).
- [ ] No user-visible English string is hard-coded. The administrator console
      navigation is the known exception and is deliberate — it is an operator
      surface, not a shopper one.
- [ ] Numbers and dates render in Latin digits on both surfaces. Held by a
      test on each side; a call site that formats outside the shared helper
      fails them.
- [ ] A pass at 200% text scale in Arabic on a phone breakpoint. Widget tests
      cover the shared components at increased scale; the composed screens are
      where a long Arabic label has broken layout twice before.
- [ ] TalkBack reads the three trust signals as three separate labelled
      values. Positive feedback, 30-day orders, and Curator rating must never
      merge into one number or read as stars.

## 8. Support runbooks

**A shopper reports that every price is missing.** Check `fx_rates` freshness
first. `public.process_fx_refresh()` republishes all 56 pairs and needs no
credential; the GCC quotes are pegs and frankfurter.dev takes no key.

**A shopper reports that a product link opens the browser instead of the app.**
App Links verification, not routing: confirm `assetlinks.json` is served over
HTTPS with no redirect and carries the release certificate fingerprint.

**A curator cannot submit a draft.** Submission blockers are re-checked by
`submit_product` in Postgres, not only in the editor, so a refused submission
is usually a missing Arabic description, a missing rationale, a gallery
without exactly one hero, or a required template field. The editor names which.

**An outbound tap opens nothing.** The client never builds a URL. Check
`affiliate-link` logs and the AliExpress application status; a previously
generated destination is cached for 23 hours and is used when the call fails,
so a total outage still opens the last approved destination.

**A curator's imports stop arriving.** The Dropshipping grant has probably
lapsed. Reconnect from `/admin/settings`; an administrator pastes the code
over their own authenticated session, and there is no public callback to fix.

**A job appears not to have run.** Only `ali-sync`, `ali-orders`, and
`recompute_scores` write `job_runs`. For the six cron processors, query
`cron.job_run_details` — absence from `/admin/jobs` is not evidence.
