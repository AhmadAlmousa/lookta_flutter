import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database } from "./database.types.ts";
import { HttpError } from "./http.ts";

/// The AliExpress Dropshipping application.
///
/// This is a **second** application with its own key pair and an OAuth grant,
/// not a wider permission set on the affiliate one. Decision 26 divides them by
/// subject: Affiliate owns commission, eligibility and outbound destinations;
/// Dropshipping owns what a thing is. Nothing here may decide whether Lookta
/// may promote a product.
export const dsProviderKind = "aliexpress_ds";

const gatewayHosts = new Set([
  "api-sg.aliexpress.com",
  "api.aliexpress.com",
]);

/// Refresh this far ahead of the stated expiry.
///
/// Long enough that a slow call cannot start inside the margin and finish
/// outside it; short enough that an hourly-traffic catalogue still refreshes
/// about once per token lifetime rather than on every request.
const refreshMarginMs = 30 * 60 * 1_000;

interface Grant {
  accessToken: string;
  refreshToken: string;
  accessExpiresAt: number | null;
  refreshExpiresAt: number | null;
}

function gatewayOrigin(): string {
  const value = Deno.env.get("ALIEXPRESS_API_ENDPOINT") ??
    "https://api-sg.aliexpress.com/sync";
  const url = new URL(value);
  if (
    url.protocol !== "https:" ||
    url.username ||
    url.password ||
    url.port ||
    !gatewayHosts.has(url.hostname.toLowerCase())
  ) {
    throw new HttpError(
      500,
      "provider_misconfigured",
      "The configured AliExpress API endpoint is not approved.",
    );
  }
  return url.origin;
}

function credentials(): { appKey: string; appSecret: string } {
  const appKey = Deno.env.get("ALIEXPRESS_DS_APP_KEY");
  const appSecret = Deno.env.get("ALIEXPRESS_DS_APP_SECRET");
  if (!appKey || !appSecret) {
    throw new HttpError(
      503,
      "provider_not_configured",
      "AliExpress Dropshipping credentials are not configured.",
    );
  }
  return { appKey, appSecret };
}

async function hmacSha256Hex(secret: string, message: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "HMAC",
    key,
    new TextEncoder().encode(message),
  );
  return Array.from(new Uint8Array(signature))
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("")
    .toUpperCase();
}

/// Builds the string the gateway signs.
///
/// The signature-algorithm guide states the one difference between the two
/// interface families, and it is easy to miss because both otherwise look
/// identical:
///
/// - a **business** interface (`aliexpress.*`) passes `method` as an ordinary
///   sorted parameter and prefixes nothing;
/// - a **system** interface (`/auth/token/create`, `/auth/token/refresh`)
///   passes no `method` at all and **prepends its API path** to the
///   concatenation.
///
/// Signing a token call the business way fails as an opaque signature
/// rejection rather than as anything that names the cause, which is why this
/// takes the path explicitly instead of inferring it.
export function signatureBase(
  parameters: Record<string, string>,
  apiPath?: string,
): string {
  const sorted = Object.keys(parameters)
    .filter((key) => key !== "sign" && parameters[key] !== "")
    .sort((left, right) => (left < right ? -1 : left > right ? 1 : 0))
    .map((key) => `${key}${parameters[key]}`)
    .join("");
  return `${apiPath ?? ""}${sorted}`;
}

async function signed(
  parameters: Record<string, string>,
  appSecret: string,
  apiPath?: string,
): Promise<Record<string, string>> {
  const signature = await hmacSha256Hex(
    appSecret,
    signatureBase(parameters, apiPath),
  );
  return { ...parameters, sign: signature };
}

async function postForm(
  endpoint: string,
  parameters: Record<string, string>,
): Promise<Record<string, unknown>> {
  const response = await fetch(endpoint, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams(parameters),
    signal: AbortSignal.timeout(15_000),
  });
  if (!response.ok) {
    throw new HttpError(502, "provider_error", "AliExpress rejected the call.");
  }
  const value: unknown = await response.json();
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new HttpError(502, "provider_error", "AliExpress returned no data.");
  }
  return value as Record<string, unknown>;
}

/// Calls a system interface: `/auth/token/create` or `/auth/token/refresh`.
///
/// These live under `/rest`, not the `/sync` business gateway.
export async function callTokenEndpoint(
  apiPath: "/auth/token/create" | "/auth/token/refresh",
  parameters: Record<string, string>,
): Promise<Record<string, unknown>> {
  const { appKey, appSecret } = credentials();
  const body = await signed(
    {
      ...parameters,
      app_key: appKey,
      sign_method: "sha256",
      timestamp: Date.now().toString(),
    },
    appSecret,
    apiPath,
  );

  const result = await postForm(`${gatewayOrigin()}/rest${apiPath}`, body);
  // The token endpoints report refusal in-band with a non-zero `code`, and
  // `IllegalRefreshToken` is the one that matters: it means the grant is gone
  // and only a person can restore it.
  const code = result["code"];
  if (code !== undefined && code !== "0" && code !== 0) {
    const message = typeof result["message"] === "string"
      ? result["message"]
      : typeof result["error_message"] === "string"
      ? result["error_message"]
      : "AliExpress refused the authorization.";
    console.error("AliExpress token call refused", apiPath, code, message);
    throw new HttpError(502, "grant_refused", message);
  }
  return result;
}

/// Converts a token reply into the shape `write_provider_grant` stores.
///
/// Lifetimes are read from the reply rather than assumed, so a test-status
/// application and a production one need no code difference — and whether the
/// refresh token rotates is irrelevant, because whatever came back is what
/// gets stored.
export function grantFromTokenReply(
  reply: Record<string, unknown>,
  now: number = Date.now(),
): {
  tokens: Record<string, string>;
  accessExpiresAt: string | null;
  refreshExpiresAt: string | null;
  account: string | null;
} {
  const accessToken = reply["access_token"];
  const refreshToken = reply["refresh_token"];
  if (typeof accessToken !== "string" || typeof refreshToken !== "string") {
    throw new HttpError(
      502,
      "grant_refused",
      "AliExpress returned no usable token.",
    );
  }

  const seconds = (key: string): number | null => {
    const value = reply[key];
    const parsed = typeof value === "number" ? value : Number(value);
    return Number.isFinite(parsed) && parsed > 0 ? parsed : null;
  };
  const absolute = (key: string): number | null => {
    const value = reply[key];
    const parsed = typeof value === "number" ? value : Number(value);
    return Number.isFinite(parsed) && parsed > 0 ? parsed : null;
  };

  // Both forms are documented. The absolute one is preferred where present
  // because it does not depend on this host's clock agreeing with theirs.
  const accessAt = absolute("expire_time") ??
    (seconds("expires_in") === null
      ? null
      : now + seconds("expires_in")! * 1000);
  const refreshAt = absolute("refresh_token_valid_time") ??
    (seconds("refresh_expires_in") === null
      ? null
      : now + seconds("refresh_expires_in")! * 1000);

  const account = typeof reply["account"] === "string"
    ? reply["account"]
    : typeof reply["user_nick"] === "string"
    ? reply["user_nick"]
    : null;

  return {
    tokens: { access_token: accessToken, refresh_token: refreshToken },
    accessExpiresAt: accessAt === null
      ? null
      : new Date(accessAt).toISOString(),
    refreshExpiresAt: refreshAt === null
      ? null
      : new Date(refreshAt).toISOString(),
    account,
  };
}

async function storeGrant(
  client: SupabaseClient<Database>,
  reply: Record<string, unknown>,
): Promise<Grant> {
  const parsed = grantFromTokenReply(reply);
  const { error } = await client.rpc("write_provider_grant", {
    p_provider_kind: dsProviderKind,
    p_tokens: parsed.tokens,
    p_access_expires_at: parsed.accessExpiresAt,
    p_refresh_expires_at: parsed.refreshExpiresAt,
    p_connected_account: parsed.account,
  });
  if (error) {
    console.error("Storing the Dropshipping grant failed", error.message);
    throw new HttpError(
      500,
      "grant_not_stored",
      "The authorization could not be stored.",
    );
  }
  return {
    accessToken: parsed.tokens.access_token,
    refreshToken: parsed.tokens.refresh_token,
    accessExpiresAt: parsed.accessExpiresAt === null
      ? null
      : Date.parse(parsed.accessExpiresAt),
    refreshExpiresAt: parsed.refreshExpiresAt === null
      ? null
      : Date.parse(parsed.refreshExpiresAt),
  };
}

/// Builds the page an administrator authorizes the application on.
///
/// Nothing built this before, so `settingsProviderCodeHelp` said "open the
/// authorization page" and left the operator to know the address out of band —
/// which is a poor thing to rely on for a step that has to be repeated, under
/// time pressure, after a grant has already lapsed.
///
/// The application key is a public client identifier, not a secret: it travels
/// in the query string of a page the operator is about to open in their own
/// browser. The secret stays here.
export function authorizationUrl(): string {
  const { appKey } = credentials();
  const redirect = Deno.env.get("ALIEXPRESS_DS_REDIRECT_URI");
  const url = new URL("https://api-sg.aliexpress.com/oauth/authorize");
  url.searchParams.set("response_type", "code");
  url.searchParams.set("client_id", appKey);
  url.searchParams.set("force_auth", "true");
  // Optional because AliExpress falls back to the callback registered on the
  // application. Sending a mismatched one is refused, so an unset variable is
  // safer than a guessed value.
  if (redirect) url.searchParams.set("redirect_uri", redirect);
  return url.toString();
}

/// Reads the authorization code out of whatever the operator pasted.
///
/// The code arrives in the address bar of the page AliExpress redirects to, so
/// the natural gesture is to copy the whole URL — and the instruction to
/// extract one query parameter by hand, correctly, is exactly the kind of step
/// that gets fumbled at the moment the catalogue is already degraded.
export function authorizationCodeFrom(pasted: string): string {
  const trimmed = pasted.trim();
  if (!trimmed.includes("://")) return trimmed;
  try {
    const url = new URL(trimmed);
    return url.searchParams.get("code")?.trim() || trimmed;
  } catch {
    return trimmed;
  }
}

/// Exchanges an authorization code for the first grant.
export async function connectGrant(
  client: SupabaseClient<Database>,
  code: string,
): Promise<{ account: string | null; refreshExpiresAt: number | null }> {
  const reply = await callTokenEndpoint("/auth/token/create", { code });
  const grant = await storeGrant(client, reply);
  const account = typeof reply["account"] === "string"
    ? reply["account"]
    : null;
  return { account, refreshExpiresAt: grant.refreshExpiresAt };
}

async function loadGrant(
  client: SupabaseClient<Database>,
): Promise<Grant | null> {
  const { data, error } = await client.rpc("read_provider_grant", {
    p_provider_kind: dsProviderKind,
  });
  if (error || !data || typeof data !== "object") return null;

  const record = data as Record<string, unknown>;
  const tokens = record["tokens"];
  if (!tokens || typeof tokens !== "object") return null;
  const pair = tokens as Record<string, unknown>;
  if (
    typeof pair["access_token"] !== "string" ||
    typeof pair["refresh_token"] !== "string"
  ) {
    return null;
  }

  const at = (key: string): number | null => {
    const value = record[key];
    if (typeof value !== "string") return null;
    const parsed = Date.parse(value);
    return Number.isFinite(parsed) ? parsed : null;
  };
  return {
    accessToken: pair["access_token"],
    refreshToken: pair["refresh_token"],
    accessExpiresAt: at("access_expires_at"),
    refreshExpiresAt: at("refresh_expires_at"),
  };
}

/// Returns a usable access token, refreshing it in place when it is close to
/// expiry.
///
/// Decision 27 makes this the primary mechanism rather than a convenience.
/// `process_fx_refresh` dispatches now and collects next run, which is right
/// for a stale exchange rate and wrong for a credential that may consume
/// itself: if the refresh token rotates, a response lost between two runs
/// leaves no way back but a human re-grant. Refreshing inside the call that
/// needs the token keeps the old value until the new one is safely stored.
async function usableToken(
  client: SupabaseClient<Database>,
): Promise<string | null> {
  const grant = await loadGrant(client);
  if (!grant) return null;

  const fresh = grant.accessExpiresAt === null ||
    grant.accessExpiresAt - Date.now() > refreshMarginMs;
  if (fresh) return grant.accessToken;

  if (
    grant.refreshExpiresAt !== null && grant.refreshExpiresAt <= Date.now()
  ) {
    // Refreshing with a dead refresh token cannot succeed, and trying anyway
    // turns a clear "reconnect" into an opaque provider error.
    console.error("The Dropshipping grant has expired and needs reconnecting.");
    return null;
  }

  try {
    const reply = await callTokenEndpoint("/auth/token/refresh", {
      refresh_token: grant.refreshToken,
    });
    const refreshed = await storeGrant(client, reply);
    return refreshed.accessToken;
  } catch (error) {
    // A refresh that fails while the current token is still valid is not worth
    // failing the caller over — the alert processor will raise it, and the
    // margin exists precisely so there is time left to serve.
    console.error("Refreshing the Dropshipping grant failed", error);
    return grant.accessExpiresAt !== null && grant.accessExpiresAt > Date.now()
      ? grant.accessToken
      : null;
  }
}

/// True when the provider is not selling this product to this destination.
///
/// Documented as a message rather than a code, so both the documented text and
/// an unrecognised refusal on a known-good product have to be treated as an
/// answer about the product. Everything else stays a provider fault, because
/// reporting an outage as "not sold here" would quietly withdraw a catalogue.
export function isCountryRefusal(message: string): boolean {
  const normalized = message.toLowerCase();
  return normalized.includes("not allowed to this country") ||
    normalized.includes("item_id_not_found");
}

export class DsUnavailable extends Error {}

/// Calls a Dropshipping business method with the stored grant.
///
/// Returns `null` when there is no usable grant, which is what lets every
/// caller degrade to its affiliate path instead of failing. Throws
/// `DsUnavailable` when the provider answers that this product is not sold to
/// this destination — an answer about the product, not a fault.
export async function callDs(
  client: SupabaseClient<Database>,
  method: string,
  parameters: Record<string, string>,
): Promise<Record<string, unknown> | null> {
  const token = await usableToken(client);
  if (token === null) return null;

  const { appKey, appSecret } = credentials();
  const body = await signed({
    ...parameters,
    access_token: token,
    app_key: appKey,
    method,
    sign_method: "sha256",
    timestamp: Date.now().toString(),
  }, appSecret);

  const result = await postForm(`${gatewayOrigin()}/sync`, body);

  const failure = result["error_response"];
  if (failure && typeof failure === "object") {
    const detail = failure as Record<string, unknown>;
    const message = typeof detail["msg"] === "string" ? detail["msg"] : "";
    console.error(
      "AliExpress refused the call",
      method,
      detail["code"],
      message,
    );
    if (isCountryRefusal(message)) throw new DsUnavailable(message);
    throw new HttpError(502, "provider_error", "AliExpress refused the call.");
  }
  return result;
}
