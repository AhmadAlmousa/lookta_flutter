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
- Provider gateways:
  `LOOKTA_PROVIDER_ALLOWED_HOSTS` plus the URL/key pairs for text,
  translation, and image providers.
- Optional services:
  `FIREBASE_SERVICE_ACCOUNT_JSON` and `LOOKTA_AUTH_REDIRECT_URL`.

Never commit these values. Supabase injects its own project URL and server keys
at runtime.

## Verification

Run the core checks before handing off a change:

```shell
dart analyze
flutter test

cd web
npm run check
npm run build
```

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

Their tests need `--allow-env`, because the shared media guard reads
`SUPABASE_URL` to decide whether a storage host is its own. Without the flag
`Deno.env.get` throws a permission error that the guard reports as an
unapproved host, so the probe tests fail for a reason that has nothing to do
with the probe:

```shell
for function_directory in supabase/functions/*; do
  if ls "$function_directory"/*_test.ts >/dev/null 2>&1; then
    (cd "$function_directory" && npx -y deno test --allow-env)
  fi
done
```

The complete product behavior, navigation, backend responsibilities, and parity
requirements are documented in
[`references/expo_to_flutter.md`](references/expo_to_flutter.md).
