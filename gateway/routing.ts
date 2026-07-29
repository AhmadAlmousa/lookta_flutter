/// Where each provider lives, and what this machine refuses to call.

/// Base URLs for the providers an administrator can pick by name.
///
/// Every entry speaks the OpenAI chat-completions shape. `custom` carries no
/// address of its own so that an OpenAI-compatible endpoint this list has never
/// heard of can be reached by setting `CUSTOM_BASE_URL`.
///
/// These are presets, not guarantees: confirm an address against the vendor's
/// current documentation before relying on it in production.
const presets: Record<string, string> = {
  openai: "https://api.openai.com/v1",
  anthropic: "https://api.anthropic.com/v1",
  groq: "https://api.groq.com/openai/v1",
  openrouter: "https://openrouter.ai/api/v1",
  together: "https://api.together.xyz/v1",
};

/// Resolves the upstream address and credential for one provider name.
///
/// The key is read from this machine's environment rather than accepted from
/// the request: Lookta's bearer token authenticates Lookta to this gateway, and
/// a model credential that travelled in the request body would be exposed on
/// every hop between them for no gain.
export function providerBaseUrl(
  provider: string,
): { baseUrl: string; apiKey: string } {
  const name = provider.trim().toLowerCase();
  const baseUrl = name === "custom"
    ? Deno.env.get("CUSTOM_BASE_URL") ?? ""
    : Deno.env.get(`${name.toUpperCase()}_BASE_URL`) ?? presets[name] ?? "";
  const apiKey = Deno.env.get(`${name.toUpperCase()}_API_KEY`) ?? "";

  if (!baseUrl) {
    throw new Error(
      `No endpoint is configured for provider "${provider}".`,
    );
  }
  if (!apiKey) {
    throw new Error(
      `No API key is configured for provider "${provider}".`,
    );
  }
  return { baseUrl: baseUrl.replace(/\/+$/, ""), apiKey };
}

/// Addresses that must never be reachable through an administrator's choice.
///
/// `/admin/ai` can name a custom endpoint, and this machine sits inside a home
/// network, so without this an administrator could aim the gateway at a router,
/// a NAS share, or a cloud metadata service and read the reply. Literal hosts
/// only: a name that resolves to a private address is caught by the runtime's
/// own network permissions, which is why this service should be granted
/// `--allow-net` for its upstreams rather than run unrestricted.
const forbiddenHostPatterns = [
  /^localhost$/i,
  /^127\./,
  /^0\./,
  /^10\./,
  /^192\.168\./,
  /^172\.(1[6-9]|2\d|3[01])\./,
  /^169\.254\./,
  /^\[?::1\]?$/,
  /^\[?f[cd][0-9a-f]{2}:/i,
];

/// Refuses anything that is not a plain public HTTPS address.
export function assertPublicHttpsUrl(value: string): URL {
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    throw new Error("The configured endpoint is not a valid URL.");
  }
  if (url.protocol !== "https:" || url.username || url.password) {
    throw new Error("The configured endpoint must be plain HTTPS.");
  }
  if (forbiddenHostPatterns.some((pattern) => pattern.test(url.hostname))) {
    throw new Error("The configured endpoint resolves inside this network.");
  }
  return url;
}
