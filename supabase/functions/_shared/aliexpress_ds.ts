import type { SupabaseClient } from "@supabase/supabase-js";

import {
  approvedGateway,
  callBusiness,
  postForm,
  signed,
} from "./aliexpress_gateway.ts";
import type { Database } from "./database.types.ts";
import { readEnv } from "./env.ts";
import { HttpError } from "./http.ts";

/// The AliExpress Dropshipping application.
///
/// This is a **second** application with its own key pair and an OAuth grant,
/// not a wider permission set on the affiliate one. Decision 26 divides them by
/// subject: Affiliate owns commission, eligibility and outbound destinations;
/// Dropshipping owns what a thing is. Nothing here may decide whether Lookta
/// may promote a product.
export const dsProviderKind = "aliexpress_ds";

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
  return approvedGateway(
    readEnv("ALIEXPRESS_API_ENDPOINT") ??
      "https://api-sg.aliexpress.com/sync",
  ).origin;
}

function credentials(): { appKey: string; appSecret: string } {
  const appKey = readEnv("ALIEXPRESS_DS_APP_KEY");
  const appSecret = readEnv("ALIEXPRESS_DS_APP_SECRET");
  if (!appKey || !appSecret) {
    throw new HttpError(
      503,
      "provider_not_configured",
      "AliExpress Dropshipping credentials are not configured.",
    );
  }
  return { appKey, appSecret };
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
  const redirect = readEnv("ALIEXPRESS_DS_REDIRECT_URI");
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
    // Two requests can reach the margin together, and the refresh token the
    // first one spends is the one the second is holding. Losing that race is
    // not a failure: the winner has stored a grant that works.
    const stored = await loadGrant(client);
    if (stored !== null && stored.accessToken !== grant.accessToken) {
      return stored.accessToken;
    }

    // A refresh that fails while the current token is still valid is not worth
    // failing the caller over — the alert processor will raise it, and the
    // margin exists precisely so there is time left to serve.
    console.error("Refreshing the Dropshipping grant failed", error);
    return grant.accessExpiresAt !== null && grant.accessExpiresAt > Date.now()
      ? grant.accessToken
      : null;
  }
}

/// Calls a Dropshipping business method with the stored grant.
///
/// Returns `null` when there is no usable grant, which is what lets every
/// caller degrade to its affiliate path instead of failing. Throws
/// `ProviderRefusal` otherwise, whose `kind` separates an answer about the
/// product (`not_sold_here`, `not_found`) from a fault.
export async function callDs(
  client: SupabaseClient<Database>,
  method: string,
  parameters: Record<string, string>,
): Promise<Record<string, unknown> | null> {
  const token = await usableToken(client);
  if (token === null) return null;

  const { appKey, appSecret } = credentials();
  return await callBusiness({
    endpoint: `${gatewayOrigin()}/sync`,
    appKey,
    appSecret,
    method,
    parameters,
    accessToken: token,
  });
}

/// Reads one product from the Dropshipping catalogue, for one market.
///
/// The single place this request is built, because the shopper's quote, the
/// curator's import and the option refresh must describe the same offer.
/// `remove_personal_benefit` keeps out promotions aimed at the account that
/// granted access: a price only the operations account could pay is not a
/// price to publish.
export function readDsProduct(
  client: SupabaseClient<Database>,
  market: {
    productId: string;
    country: string;
    currency: string;
    language: string;
  },
): Promise<Record<string, unknown> | null> {
  return callDs(client, "aliexpress.ds.product.get", {
    product_id: market.productId,
    ship_to_country: market.country,
    target_currency: market.currency,
    target_language: market.language.toLowerCase(),
    remove_personal_benefit: "true",
  });
}
