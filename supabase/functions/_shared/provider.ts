import { HttpError } from "./http.ts";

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

export async function callProviderGateway(
  endpointEnvironmentKey: string,
  apiKeyEnvironmentKey: string,
  payload: Record<string, unknown>,
): Promise<Record<string, unknown>> {
  const endpoint = approvedProviderUrl(endpointEnvironmentKey);
  const apiKey = Deno.env.get(apiKeyEnvironmentKey);
  if (!apiKey) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `${apiKeyEnvironmentKey} is not configured.`,
    );
  }

  const response = await fetch(endpoint, {
    method: "POST",
    headers: {
      authorization: `Bearer ${apiKey}`,
      "content-type": "application/json",
    },
    body: JSON.stringify(payload),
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
