import { approvedGateway, callBusiness } from "./aliexpress_gateway.ts";
import { HttpError } from "./http.ts";

/// Hosts a shopper may be sent to.
const destinationHosts = new Set([
  "aliexpress.com",
  "www.aliexpress.com",
  "m.aliexpress.com",
  "s.click.aliexpress.com",
  "a.aliexpress.com",
]);

function isDestinationHost(hostname: string): boolean {
  return destinationHosts.has(hostname.toLowerCase());
}

/// Hosts a curator may import from: AliExpress and its regional sites, such as
/// `ar.aliexpress.com`. The app's share sheet accepts the same set.
function isImportHost(hostname: string): boolean {
  const host = hostname.toLowerCase();
  return host === "aliexpress.com" || host.endsWith(".aliexpress.com");
}

function approvedUrl(
  value: string,
  isApprovedHost: (hostname: string) => boolean,
): URL {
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
    !isApprovedHost(url.hostname)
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
/// validation, but only once the hostname is already on the allowlist,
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
    isDestinationHost(parsed.hostname)
  ) {
    parsed.protocol = "https:";
  }
  return approvedUrl(parsed.toString(), isDestinationHost);
}

export async function resolveAliExpressUrl(value: string): Promise<URL> {
  let current = approvedUrl(value, isImportHost);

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
    current = approvedUrl(
      new URL(location, current).toString(),
      isImportHost,
    );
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

/// Calls an affiliate method with the affiliate application's own key pair.
///
/// Throws `ProviderRefusal` when AliExpress refuses, so an empty reply always
/// means an empty answer.
export async function signedAliExpressRequest(
  method: string,
  parameters: Record<string, string>,
): Promise<Record<string, unknown>> {
  const endpoint = Deno.env.get("ALIEXPRESS_API_ENDPOINT");
  const appKey = Deno.env.get("ALIEXPRESS_APP_KEY");
  const appSecret = Deno.env.get("ALIEXPRESS_APP_SECRET");
  if (!endpoint || !appKey || !appSecret) {
    throw new HttpError(
      503,
      "provider_not_configured",
      "AliExpress provider credentials are not configured.",
    );
  }
  return await callBusiness({
    endpoint: approvedGateway(endpoint),
    appKey,
    appSecret,
    method,
    parameters,
  });
}
