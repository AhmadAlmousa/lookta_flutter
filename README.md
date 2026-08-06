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

For a schema change:

```shell
npx -y supabase@latest start
npx -y supabase@latest db reset --local
# Edit supabase/schemas/*.sql.
npx -y supabase@latest db diff -f descriptive_change_name
npx -y supabase@latest migration up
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
dart analyze
flutter test

cd web
npm run check
npm run build
```

After deploying a migration that adds or changes an RPC, regenerate the
database types the Edge Functions compile against. The `--schema public` is
required: without it the generator also emits `graphql_public`, which this file
has never carried.

```shell
supabase gen types typescript --linked --schema public \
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
