import type { SupabaseClient } from "@supabase/supabase-js";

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

function approvedProviderUrl(environmentKey: string): URL {
  const value = Deno.env.get(environmentKey);
  if (!value) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `${environmentKey} is not configured.`,
    );
  }

  const url = new URL(value);
  const allowedHosts = new Set(
    (Deno.env.get("LOOKTA_PROVIDER_ALLOWED_HOSTS") ?? "")
      .split(",")
      .map((host) => host.trim().toLowerCase())
      .filter(Boolean),
  );
  if (
    url.protocol !== "https:" ||
    url.username ||
    url.password ||
    url.port ||
    !allowedHosts.has(url.hostname.toLowerCase())
  ) {
    throw new HttpError(
      500,
      "provider_misconfigured",
      "The configured provider endpoint is not allowlisted.",
    );
  }
  return url;
}

/// Calls the allowlisted gateway for one provider kind.
///
/// The key comes from what an administrator configured, falling back to the
/// environment secret when nothing is. The endpoint never does: an
/// administrator-settable URL would be a request-forgery surface that no
/// allowlist earns back, so the destination stays deployment configuration.
export async function callProviderGateway(
  supabaseAdmin: SupabaseClient<Database>,
  providerKind: string,
  endpointEnvironmentKey: string,
  apiKeyEnvironmentKey: string,
  payload: Record<string, unknown>,
): Promise<Record<string, unknown>> {
  const endpoint = approvedProviderUrl(endpointEnvironmentKey);
  const routing = await readProviderRouting(supabaseAdmin, providerKind);
  const apiKey = routing?.apiKey ?? Deno.env.get(apiKeyEnvironmentKey);
  if (!apiKey) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `No key is configured for ${providerKind}.`,
    );
  }

  const response = await fetch(endpoint, {
    method: "POST",
    headers: {
      authorization: `Bearer ${apiKey}`,
      "content-type": "application/json",
    },
    // Undefined routing drops out of the JSON, so a gateway that was never
    // told which model to use keeps choosing for itself.
    body: JSON.stringify({
      ...payload,
      provider: routing?.providerName ?? undefined,
      model: routing?.modelName ?? undefined,
      fallback_provider: routing?.fallbackProviderName ?? undefined,
      fallback_model: routing?.fallbackModelName ?? undefined,
    }),
    signal: AbortSignal.timeout(30_000),
  });

  if (!response.ok) {
    console.error("Provider gateway failed", response.status);
    throw new HttpError(
      502,
      "provider_error",
      "The configured provider could not complete the request.",
    );
  }
  const responseLength = Number(response.headers.get("content-length") ?? "0");
  if (responseLength > 16 * 1024 * 1024) {
    throw new HttpError(
      502,
      "provider_response_too_large",
      "The provider response exceeded the allowed size.",
    );
  }

  const value: unknown = await response.json();
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new HttpError(
      502,
      "provider_error",
      "The provider returned an invalid response.",
    );
  }
  return value as Record<string, unknown>;
}
