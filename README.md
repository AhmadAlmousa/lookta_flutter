# Lookta

Lookta is an Arabic-first curated product-discovery experience for AliExpress.
The repository contains:

- A Flutter shopper and operations application in `lib/`.
- A Next.js public catalog in `web/`.
- Declarative Postgres schemas, versioned migrations, and Edge Functions in
  `supabase/`.
- Shared API contracts in `contracts/`.

Lookta is not a marketplace or checkout. Product pages preserve separate trust
signals for positive feedback, recent order volume, and Lookta's Curator rating,
then send purchase intent through a generated affiliate destination.

## Flutter application

Set up local public app configuration once. The file is ignored by Git;
it must contain only public client configuration, never server secrets.

```shell
cp config/app_config.json.example config/app_config.json
```

Update `config/app_config.json` with the Supabase project URL and its
publishable key. The AliExpress and Supabase secret/service-role keys belong
only in Supabase secrets, never in this file or a Flutter build.

Use the environment-specific templates and acceptance-identity guidance in
[`config/README.md`](config/README.md) for staging and production.

Install dependencies and run the development flavor:

```shell
flutter pub get
flutter run --flavor dev --dart-define-from-file=config/app_config.json
```

If Supabase configuration is omitted, the application starts with its local
editorial fixtures. Firebase also remains disabled unless
`LOOKTA_ENABLE_FIREBASE=true` and the platform configuration file is present.

Android has `dev`, `staging`, and `production` flavors. Always select one:

```shell
bash scripts/build-dev-apk.sh
```

The development artifact is written to
`build/app/outputs/flutter-apk/app-arm64-v8a-dev-debug.apk`.

### The new look

`packages/lookta_ui` is the design system for the redesign in `upgrade.md`, and
`apps/prototype` is a phone prototype of one complete issue built with it, on
invented data. The app in `lib/` does not use either yet. See
[`apps/prototype/README.md`](apps/prototype/README.md) to run it.

## Public web catalog

The web application requires Node.js 22 or newer:

```shell
cd web
cp .env.example .env.local
npm ci
npm run dev
```

Set `NEXT_PUBLIC_SUPABASE_URL` and
`NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` in `.env.local` to read the live public
catalog. Without them, the site uses the same editorial demonstration content.

## Supabase development

`supabase/schemas/` is the declarative source of truth. The files in
`supabase/migrations/` mirror the deployed `lookta` project migration history;
do not squash or rename them.

For a schema change, run these Supabase CLI 3.6.0 commands from the repository
root. The diff uses migra because it reads the configured schema files, which
include SQL data changes that pg-delta's declarative sync does not accept.

```shell
# Edit supabase/schemas/*.sql.
npx -y supabase@3.6.0 --workdir . stop
npx -y supabase@3.6.0 --workdir . db diff --use-migra -f descriptive_change_name
# Review the generated migration before applying it.
npx -y supabase@3.6.0 --workdir . start
npx -y supabase@3.6.0 --workdir . migration up
```

Each Edge Function owns a `deno.json` and integrity lockfile. Dependencies are
pinned exactly so deployments remain reproducible. Before deployment, configure
only the secrets required by the selected functions:

- AliExpress:
  `ALIEXPRESS_API_ENDPOINT`, `ALIEXPRESS_APP_KEY`,
  `ALIEXPRESS_APP_SECRET`, `ALIEXPRESS_PRODUCT_METHOD`,
  `ALIEXPRESS_AFFILIATE_LINK_METHOD`, and `ALIEXPRESS_TRACKING_ID`.
- AI providers:
  `LOOKTA_TEXT_PROVIDER_KEY` as the fallback model credential, and
  `AZURE_TRANSLATOR_ENDPOINT`/`_KEY`/`_REGION` for translation. A key pasted on
  `/admin/ai` takes precedence over both. The model *endpoint* is never a
  secret you set per deployment: an administrator picks a provider by name and
  it resolves to a preset, or to `<PROVIDER>_BASE_URL` if you are overriding
  one. `CUSTOM_BASE_URL` and `CUSTOM_MODEL` reach an OpenAI-compatible endpoint
  the preset table has never heard of.
- Optional services:
  `FIREBASE_SERVICE_ACCOUNT_JSON` and `LOOKTA_AUTH_REDIRECT_URL`.

Never commit these values. Supabase injects its own project URL and server keys
at runtime.

## Verification

Every command below also runs in CI on each push and pull request
(`.github/workflows/ci.yml`), in five jobs: analyze and test, an Android
build, the web catalogue, the Edge Functions, and a schema reset. The workflow
runs the same commands documented here rather than its own variants, so a
failure there reproduces locally by typing what this section says. Two gates
exist only in CI because neither is convenient by hand: the development APK
build, and a Docker-backed `supabase db reset` that applies all migrations to
an empty database in order.

Run the core checks before handing off a change:

```shell
(cd packages/lookta_ui && flutter pub get && flutter test)
(cd apps/prototype && flutter pub get && flutter test)
dart analyze
flutter test

cd web
npm run check
npm run build
```

After deploying a migration that adds or changes an RPC, regenerate the Edge
Function database types from the repository root. The `--remote` flag selects
the linked project, and `--schema public` limits output to the public schema.

```shell
npx -y supabase@3.6.0 --workdir . gen types typescript \
  --schema public --remote \
  > supabase/functions/_shared/database.types.ts
deno fmt supabase/functions/_shared/database.types.ts
```

**One edit must be re-applied by hand afterwards.** The generator describes
each RPC argument by its Postgres type and has no way to say that an argument
accepts `NULL`, so it emits `p_access_expires_at: string` for
`write_provider_grant`. That entry has to be widened back to `string | null`
for `p_access_expires_at`, `p_refresh_expires_at`, and `p_connected_account`.
Dropping the union does not type check, and `?? undefined` is not a substitute:
the two expiry arguments have no `DEFAULT` in the database, so they must appear
in the request body, and a token reply legitimately carries no refresh expiry.
The frozen type check below is what catches this — run it after regenerating.

Edge Functions should also pass frozen type checking, formatting, and linting:

```shell
for function_directory in supabase/functions/*; do
  if test -f "$function_directory/index.ts"; then
    (cd "$function_directory" && npx -y deno check --frozen index.ts)
  fi
done
npx -y deno fmt --check supabase/functions
npx -y deno lint supabase/functions
```

Their tests need no permissions at all, which is deliberate: a suite that has
to be granted something to pass will eventually be run without it and
misreport. Run them with

```shell
for function_directory in supabase/functions/*; do
  if ls "$function_directory"/*_test.ts >/dev/null 2>&1; then
    (cd "$function_directory" && npx -y deno test)
  fi
done
```

The complete product behavior, navigation, backend responsibilities, and parity
requirements are documented in
[`references/expo_to_flutter.md`](references/expo_to_flutter.md).

## Release

[`RELEASE.md`](RELEASE.md) is the checklist a build passes before it reaches a
shopper — flavors and signing, deep links, store and privacy copy, backend
configuration, monitoring, rollback, localization, accessibility — and the
support runbooks for the failures this project has actually seen. It names the
items that are known to be unmet, because none of them is visible from a green
test run.

## AliExpress Dropshipping grant: connect and reconnect

This is a **second** AliExpress application from the affiliate one, with its
own key pair and its own OAuth grant (decisions 25/26). AE-Affiliate owns
money and destinations — commission, eligibility, `link.generate`, outbound
URLs. AE-Dropshipper (`aliexpress_ds`) owns what a thing *is* — dispatch
country, shipping fee, delivery window, SKUs, and the two fields D6 added:
`avg_evaluation_rating` and `evaluation_count`. Exactly one grant exists, held
by one operations account, connected and reconnected from `/admin/settings`.
There is no public OAuth callback: an administrator authorizes in their own
browser and pastes the result back over their own authenticated session, so
the flow needs no `state` nonce and adds no unauthenticated surface that
touches a credential.

**Configuration**, set as Supabase secrets before the first connection:

- `ALIEXPRESS_DS_APP_KEY`, `ALIEXPRESS_DS_APP_SECRET` — the Dropshipping
  application's own key pair. Distinct from `ALIEXPRESS_APP_KEY`/`_SECRET`,
  which are the affiliate application's.
- `ALIEXPRESS_DS_REDIRECT_URI` — optional. Omit it and AliExpress falls back
  to the callback registered on the application; set it only to match that
  registration exactly, since a mismatch is refused outright.

**Launch the application first.** While it is in `test` status a connection
lasts two days at most. On <https://openservice.aliexpress.com>, open **App
Console**, choose the Dropshipping application and click **Apply Online**. Once
AliExpress has launched it, the access token lasts 30 days and the connection
60. Reconnect after the launch, not before it.

**To connect for the first time, or reconnect after the grant lapses:**

1. Open `/admin/settings` and find the Dropshipping row under provider
   connections. It reads `provider_grant_status()`'s
   `is_connected`/`connected_account`/`refresh_expires_at` — never the token
   itself, which the server never returns to any client.
2. Click **Open authorization**. This calls `ali-ds-grant` with
   `{"action": "authorization_url"}`, which builds
   `https://api-sg.aliexpress.com/oauth/authorize?client_id=…` server-side —
   the key is a public client identifier safe to put in a URL, so only the
   secret stays server-side — and opens it in a new tab.
3. Sign in as the one operations account this deployment authorizes as, and
   approve the application. AliExpress redirects to the configured callback
   with `?code=…` in the query string.
   That address is the page in [`infra/callback`](infra/callback/README.md). On
   Android, **Open Lookta** returns to the settings page with the code filled in;
   on a computer, **Copy code** copies it.
4. If the code is not already there, paste it, or **the whole redirect URL**,
   into the field on `/admin/settings`. Then click **Connect** (or
   **Reconnect**, if a grant already exists). The client extracts `code` from a pasted URL or accepts a
   bare code either way, because the natural gesture under time pressure is to
   copy the whole address bar, not to extract one query parameter by hand.
   Do it straight away: the code expires within 30 minutes.
5. This posts the code to `ali-ds-grant`, which exchanges it at
   `/auth/token/create` and calls `write_provider_grant` to store both tokens
   in Vault. The response carries only `connected_account` and
   `refresh_expires_at` — enough to confirm which account was authorized —
   never the tokens.

**Why this needs reconnecting at all, and how often.** The application was
launched on 1 January 2027, and the connection made that day lasts 30 days for
the access token and 60 for the refresh token. Before that it was in `test`
status, where the access token dies 24 hours after connection and the refresh
token dies 48 hours after connection — **not** 48 hours after each refresh. A
live probe confirmed this the hard way: a refresh
at connect + 30h returned a refresh-token expiry equal to the original
connect + 48h wall, so refreshing does not extend the deadline, and no
schedule can outrun it (decision 27). Three things follow:

- **Traffic keeps it alive, most of the time.** `ali-live` refreshes
  synchronously on use whenever the stored access token is within 30 minutes
  of expiry, so the access token renews itself. The refresh token does not:
  somebody reconnects every 60 days. This runs inline rather than on a schedule deliberately:
  if the refresh token rotates on use, synchronous refresh is the only safe
  shape — a scheduled refresher that lost its response after a spent token
  would leave no way back but a manual grant.
- **`process_provider_grant_alerts` watches the wall clock, not the traffic.**
  It runs on the `lookta-provider-grant-alerts` schedule and notifies every
  administrator a day before the refresh token expires, six hours before, on
  expiry, and then every week until somebody reconnects, so a
  quiet catalogue does not silently lose the grant over a weekend the way the
  FX rates once did (decision 17).
- **`/admin/health` (`system_health()`) carries its own `provider_grant`
  check**, which names an expired-or-expiring grant per `provider_kind`
  directly from `private.provider_configs`, independent of whether the alert
  RPC above ever ran. A lapsed connection is therefore visible on the
  dashboard an administrator would check anyway, not only in a notification
  that might have been missed.

**A lapsed grant is not an outage.** Every Dropshipping-sourced field —
dispatch country, shipping fee, delivery window, the marketplace rating and
review count — is additive to the affiliate price/eligibility read `ali-live`
already does, so those fields render their honest absence and the rest of the
product page is unaffected. Reconnecting is the only fix; nothing in the
client can do it, and no amount of retrying will either, since the token is
what expired, not the request.
