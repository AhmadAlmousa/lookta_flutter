# Lookta environments

Each environment has an independent Supabase project and Firebase project.
Copy the matching `app_config.*.json.example` file to a non-versioned
`app_config.*.json` file, then pass it with `--dart-define-from-file`.

| Environment | Flutter config | Web config | Purpose |
|---|---|---|---|
| Development | `config/app_config.dev.json` | `web/.env.local` | Local fixtures or local Supabase. |
| Staging | `config/app_config.staging.json` | Hosted staging values | Role-based acceptance and release smoke tests. |
| Production | `config/app_config.production.json` | Hosted production values | Customer traffic only. |

Flutter and the public web may contain only the Supabase URL, publishable key,
site URL, and non-secret Firebase app configuration. Keep AliExpress, service
role, provider, and Firebase service-account credentials in Supabase secrets.
Never place a service role, database connection string, provider key, or
AliExpress credential in a Dart define or `NEXT_PUBLIC_` variable.

## Feature flags and fallbacks

`LOOKTA_ENABLE_FIREBASE` is the only current client flag. It requires the
platform Firebase configuration — `android/app/google-services.json` — and does
not authorize any Firebase operation by itself.

The assisted editorial actions need it. They call Gemini through the Firebase AI
Logic SDK, so with the flag off `Firebase.initializeApp` never runs and every
assist action refuses with a message saying so; translation still works, because
it goes through its own Edge Function. The examples here ship with the flag on
for that reason.

`LOOKTA_GEMINI_API_KEY` is **not** a Dart define. It is a Supabase secret read
only by the `gemini-models` function, which lists selectable models for
`/admin/ai`. The client never holds a Gemini key: it authenticates as the
Firebase app, proven by App Check.

When Supabase public configuration is absent, Flutter and web use local
editorial fixtures. If a configured nonessential live service fails, retain
cached or fixture editorial content and display an unavailable state for the
missing market module. Never fall back for authentication, role checks,
moderation, affiliate-link generation, or server mutations.

## Acceptance identities

Create unique, non-production accounts in the staging Supabase project for:

- shopper: public discovery, saves, and account settings;
- curator: draft ingest, edit, submit, rejection, and resubmission;
- administrator: moderation, governance, and operations.

Create the user through Supabase Auth, then assign the server-authoritative
`profiles.role` in a protected administrator workflow or the local test setup.
Do not use user metadata for roles. Keep account emails and passwords in the
team password manager, never this repository, issue tracker, screenshots, or
logs. Deactivate or rotate these identities after a release rehearsal.
