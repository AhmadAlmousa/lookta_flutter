import type { SupabaseClient } from "@supabase/supabase-js";

import { editImage } from "./ai_image.ts";
import { completeText, readEnv } from "./ai_text.ts";
import { translateContent } from "./azure_translate.ts";
import type { Database } from "./database.types.ts";
import { HttpError } from "./http.ts";

/// What an administrator configured for one provider kind, if anything.
///
/// The key and the routing arrive together because they are one row: asking
/// "which model" separately from "on whose key" would be a second round trip
/// for the same answer.
interface ProviderRouting {
  apiKey: string | null;
  providerName: string | null;
  modelName: string | null;
  fallbackProviderName: string | null;
  fallbackModelName: string | null;
}

function stringOrNull(value: unknown): string | null {
  return typeof value === "string" && value.length > 0 ? value : null;
}

/// Reads the administrator-configured key and routing for one provider kind.
///
/// Returns null when nothing is configured, which is the state every
/// deployment starts in and the reason the environment secret stays a
/// fallback rather than being replaced.
async function readProviderRouting(
  supabaseAdmin: SupabaseClient<Database>,
  providerKind: string,
): Promise<ProviderRouting | null> {
  const { data, error } = await supabaseAdmin.rpc("read_provider_grant", {
    p_provider_kind: providerKind,
  });
  if (error || !data || typeof data !== "object" || Array.isArray(data)) {
    return null;
  }
  const record = data as Record<string, unknown>;
  const tokens = record.tokens;
  const apiKey = tokens && typeof tokens === "object" && !Array.isArray(tokens)
    ? stringOrNull((tokens as Record<string, unknown>).api_key)
    : null;
  return {
    apiKey,
    providerName: stringOrNull(record.provider_name),
    modelName: stringOrNull(record.model_name),
    fallbackProviderName: stringOrNull(record.fallback_provider_name),
    fallbackModelName: stringOrNull(record.fallback_model_name),
  };
}

/// Which route one Lookta payload belongs to.
///
/// Dispatch is by body shape rather than by an explicit argument, so the three
/// callers keep sending exactly the semantic bodies they always sent: `image`
/// present means an image edit, `target_language` means translation, and
/// neither means text. The three are unambiguous.
function routeOf(
  payload: Record<string, unknown>,
): "image" | "translation" | "text" {
  if (payload.image !== undefined) return "image";
  if (payload.target_language !== undefined) return "translation";
  return "text";
}

/// Runs one AI request for a provider kind, in this process.
///
/// This used to POST to a separate Deno service on a machine of ours. The
/// adapter was real work — Lookta sends `{action, input, constraints}`, which
/// no vendor accepts — but it never needed a host of its own, and giving it one
/// meant a DNS name, a reverse proxy, a TLS certificate, a shared secret, and a
/// second copy of credentials Supabase already held. Decision 31 folded it back
/// in; the adapter now lives in `ai_text.ts` and `azure_translate.ts`.
///
/// The key comes from what an administrator configured on `/admin/ai`, falling
/// back to the deployment secret. The endpoint still never does: a provider is
/// chosen by *name* from a preset table, so no administrator can aim this at an
/// address of their choosing.
export async function callProviderGateway(
  supabaseAdmin: SupabaseClient<Database>,
  providerKind: string,
  apiKeyEnvironmentKey: string,
  payload: Record<string, unknown>,
): Promise<Record<string, unknown>> {
  const route = routeOf(payload);
  const routing = await readProviderRouting(supabaseAdmin, providerKind);
  const apiKey = routing?.apiKey ?? readEnv(apiKeyEnvironmentKey) ?? null;

  if (route === "image") {
    // C10 chose the chat-completions route rather than a vendor images
    // endpoint, so image editing reuses the same preset table, provider-name
    // refusal and fallback pair the text route uses. See `ai_image.ts`.
    if (!apiKey) {
      throw new HttpError(
        503,
        "provider_not_configured",
        `No key is configured for ${providerKind}.`,
      );
    }
    return editImage(payload, {
      providerName: routing?.providerName ?? null,
      modelName: routing?.modelName ?? null,
      fallbackProviderName: routing?.fallbackProviderName ?? null,
      fallbackModelName: routing?.fallbackModelName ?? null,
    }, apiKey);
  }

  if (route === "translation") {
    // Azure carries its own credentials and has no model to choose, so this
    // route needs neither a Lookta key nor the routing columns.
    return translateContent(payload, apiKey);
  }

  if (!apiKey) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `No key is configured for ${providerKind}.`,
    );
  }
  return completeText(payload, {
    providerName: routing?.providerName ?? null,
    modelName: routing?.modelName ?? null,
    fallbackProviderName: routing?.fallbackProviderName ?? null,
    fallbackModelName: routing?.fallbackModelName ?? null,
  }, apiKey);
}
