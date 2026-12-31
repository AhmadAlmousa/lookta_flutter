import { approvedGateway, callBusiness } from "./aliexpress_gateway.ts";
import { HttpError } from "./http.ts";

const sourceHosts = new Set([
  "aliexpress.com",
  "www.aliexpress.com",
  "m.aliexpress.com",
  "s.click.aliexpress.com",
  "a.aliexpress.com",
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
