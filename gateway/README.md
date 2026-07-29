# Lookta AI gateway

The endpoint `ai-assist`, `translation` and `image-edit` call. It runs on this
machine, behind a reverse proxy that terminates TLS for `lookta.almou.sa`.

It exists because the Edge Functions send a *semantic* request — "draft_product
with this input", "translate this content to `en`" — not a vendor one. Something
has to turn that into a model call, and that something owns the prompts. Keeping
it here means changing a prompt is a restart rather than a function redeploy.

## Why a gateway rather than calling a vendor directly

`_shared/provider.ts` refuses any endpoint that is not plain HTTPS on the
default port with its hostname in `LOOKTA_PROVIDER_ALLOWED_HOSTS`. That
allowlist is the point: the deployment decides where an AI call may go, and no
administrator can redirect it. See decision A12 in `plan.md`.

## Requests it answers

Dispatch is by body shape, not by path, so the three `LOOKTA_*_PROVIDER_URL`
secrets may name any paths at all — including the same one.

| Body carries | Handled as | Upstream |
|---|---|---|
| `image` | image edit | not configured yet — answers `501` |
| `target_language` | translation | Azure Translator |
| neither | text | an OpenAI-compatible chat completion |

## Configuration

Everything below is read from this machine's environment. **No model
credential is ever accepted from a request**, so a key cannot leak through the
hop from Supabase.

| Variable | Purpose |
|---|---|
| `GATEWAY_TOKEN` | **Required.** The shared secret Lookta presents as its bearer. Must equal what is pasted on `/admin/ai`, or `LOOKTA_*_PROVIDER_KEY` if you set those instead. |
| `PORT` | Listen port. Defaults to `8787`; the proxy publishes it on 443. |
| `AZURE_TRANSLATOR_ENDPOINT` | Translator resource endpoint. |
| `AZURE_TRANSLATOR_KEY` | Translator key. |
| `AZURE_TRANSLATOR_REGION` | Translator region, when the resource is regional. |
| `<PROVIDER>_API_KEY` | Key for a text provider, e.g. `OPENAI_API_KEY`. |
| `<PROVIDER>_MODEL` | Fallback model when `/admin/ai` names none. |
| `<PROVIDER>_BASE_URL` | Overrides the preset address for that provider. |
| `CUSTOM_BASE_URL` / `CUSTOM_API_KEY` | Any other OpenAI-compatible endpoint, selected by naming the provider `custom` on `/admin/ai`. |

`<PROVIDER>` is the provider name from `/admin/ai`, uppercased. Presets exist
for `openai`, `anthropic`, `groq`, `openrouter` and `together`; confirm each
address against the vendor's current documentation before relying on it.

## Running

```sh
deno task start      # honours PORT, defaults to 8787
deno task test       # the pure logic: dispatch, reshaping, the network guard
```

The reverse proxy must forward the `authorization` header unchanged, and must
not add a port to the public URL — `approvedProviderUrl` rejects one.

## The guard worth knowing about

This machine sits inside a home network, and `/admin/ai` can name a custom
endpoint. `assertPublicHttpsUrl` therefore refuses loopback, link-local and
every RFC 1918 range, so a custom endpoint cannot be pointed at a router, a NAS
share, or a metadata service. Run with `--allow-net` rather than unrestricted
permissions so the runtime enforces the same boundary for names that resolve
inward.
