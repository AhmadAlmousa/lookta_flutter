import { HttpError } from "./http.ts";

const sourceHosts = new Set([
  "aliexpress.com",
  "www.aliexpress.com",
  "m.aliexpress.com",
  "s.click.aliexpress.com",
  "a.aliexpress.com",
]);

const apiHosts = new Set([
  "api-sg.aliexpress.com",
  "api.aliexpress.com",
]);

function approvedSourceUrl(value: string): URL {
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    throw new HttpError(400, "invalid_url", "The AliExpress URL is invalid.");
  }

  if (
    url.protocol !== "https:" ||
    url.username ||
    url.password ||
    url.port ||
    !sourceHosts.has(url.hostname.toLowerCase())
  ) {
    throw new HttpError(
      400,
      "unsafe_url",
      "Only approved AliExpress HTTPS links are supported.",
    );
  }
  url.hash = "";
  return url;
}

/// Validates a destination the affiliate provider generated for us.
///
/// `aliexpress.affiliate.link.generate` returns its promotion links over
/// `http://s.click.aliexpress.com/...`. The scheme is upgraded to https before
/// validation, but only once the hostname is already on the source allowlist,
/// so this never widens which hosts are accepted — it only refuses to hand an
/// approved host to the shopper over cleartext.
export function approvedDestination(value: string): URL {
  let parsed: URL;
  try {
    parsed = new URL(value);
  } catch {
    throw new HttpError(400, "invalid_url", "The AliExpress URL is invalid.");
  }
  if (
    parsed.protocol === "http:" &&
    !parsed.port &&
    sourceHosts.has(parsed.hostname.toLowerCase())
  ) {
    parsed.protocol = "https:";
  }
  return approvedSourceUrl(parsed.toString());
}

/// Unwraps the single `<method>_response` envelope the open platform wraps
/// every reply in, so callers can navigate the payload directly.
export function providerPayload(
  result: Record<string, unknown>,
): Record<string, unknown> {
  const keys = Object.keys(result);
  if (keys.length === 1 && keys[0].endsWith("_response")) {
    const inner = result[keys[0]];
    if (inner && typeof inner === "object" && !Array.isArray(inner)) {
      return inner as Record<string, unknown>;
    }
  }
  return result;
}

/// Returns the first value found under any of `keys`, at any depth.
///
/// The `productdetail.get` payload nests the record seven levels down
/// (`<method>_response.resp_result.result.products.product[0]`) and the
/// gateway has shipped both `products: [...]` and `products: {product: [...]}`
/// for the same method, so the scan must reach that far and not assume a
/// shape.
export function findProviderValue(
  value: unknown,
  keys: readonly string[],
  depth = 0,
): unknown {
  if (depth > 8 || !value || typeof value !== "object") return undefined;
  if (Array.isArray(value)) {
    for (const item of value.slice(0, 20)) {
      const found = findProviderValue(item, keys, depth + 1);
      if (found !== undefined) return found;
    }
    return undefined;
  }

  const record = value as Record<string, unknown>;
  for (const key of keys) {
    if (record[key] !== undefined) return record[key];
  }
  for (const child of Object.values(record).slice(0, 40)) {
    const found = findProviderValue(child, keys, depth + 1);
    if (found !== undefined) return found;
  }
  return undefined;
}

export async function resolveAliExpressUrl(value: string): Promise<URL> {
  let current = approvedSourceUrl(value);

  for (let redirect = 0; redirect < 4; redirect += 1) {
    if (
      !["s.click.aliexpress.com", "a.aliexpress.com"].includes(current.hostname)
    ) {
      return current;
    }

    const response = await fetch(current, {
      method: "GET",
      redirect: "manual",
      headers: { range: "bytes=0-0", "user-agent": "Lookta/1.0" },
      signal: AbortSignal.timeout(8_000),
    });
    const location = response.headers.get("location");
    if (!location) {
      throw new HttpError(
        422,
        "unresolved_share_link",
        "The shared AliExpress link could not be resolved.",
      );
    }
    current = approvedSourceUrl(new URL(location, current).toString());
  }

  throw new HttpError(
    422,
    "redirect_limit",
    "The AliExpress link redirected too many times.",
  );
}

export function productIdFromUrl(url: URL): string {
  const match = url.pathname.match(/\/item\/(?:[^/]+\/)?(\d+)\.html/i);
  if (!match) {
    throw new HttpError(
      422,
      "product_id_missing",
      "No supported AliExpress product identifier was found.",
    );
  }
  return match[1];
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

export async function signedAliExpressRequest(
  method: string,
  parameters: Record<string, string>,
): Promise<Record<string, unknown>> {
  const endpointValue = Deno.env.get("ALIEXPRESS_API_ENDPOINT");
  const appKey = Deno.env.get("ALIEXPRESS_APP_KEY");
  const appSecret = Deno.env.get("ALIEXPRESS_APP_SECRET");
  if (!endpointValue || !appKey || !appSecret) {
    throw new HttpError(
      503,
      "provider_not_configured",
      "AliExpress provider credentials are not configured.",
    );
  }

  const endpoint = new URL(endpointValue);
  if (
    endpoint.protocol !== "https:" ||
    endpoint.username ||
    endpoint.password ||
    endpoint.port ||
    !apiHosts.has(endpoint.hostname.toLowerCase())
  ) {
    throw new HttpError(
      500,
      "provider_misconfigured",
      "The configured AliExpress API endpoint is not approved.",
    );
  }

  // Epoch milliseconds is the GOP-protocol timestamp format accepted by the
  // `/sync` business gateway. The `yyyy-MM-dd HH:mm:ss` form belongs to the
  // older TOP protocol; both are documented as valid, so this is not a bug.
  const requestParameters: Record<string, string> = {
    ...parameters,
    app_key: appKey,
    method,
    sign_method: "sha256",
    timestamp: Date.now().toString(),
  };
  const signatureBase = Object.keys(requestParameters)
    .sort((left, right) => left.localeCompare(right, "en"))
    .map((key) => `${key}${requestParameters[key]}`)
    .join("");
  requestParameters.sign = await hmacSha256Hex(appSecret, signatureBase);

  const body = new URLSearchParams(requestParameters);
  const response = await fetch(endpoint, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body,
    signal: AbortSignal.timeout(15_000),
  });
  if (!response.ok) {
    throw new HttpError(
      502,
      "provider_error",
      "AliExpress rejected the request.",
    );
  }

  const value: unknown = await response.json();
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new HttpError(
      502,
      "provider_error",
      "AliExpress returned invalid data.",
    );
  }

  // The gateway answers 200 even when it refuses the call, wrapping the reason
  // in `error_response`. Without this the refusal reads as an empty payload and
  // every caller reports "no data" for what is really a provider fault.
  const failure = (value as Record<string, unknown>)["error_response"];
  if (failure && typeof failure === "object") {
    const detail = failure as Record<string, unknown>;
    console.error(
      "AliExpress refused the call",
      method,
      detail["code"],
      detail["msg"],
    );
    throw new HttpError(
      502,
      "provider_error",
      typeof detail["msg"] === "string"
        ? `AliExpress rejected the request: ${detail["msg"]}`
        : "AliExpress rejected the request.",
    );
  }
  return value as Record<string, unknown>;
}
