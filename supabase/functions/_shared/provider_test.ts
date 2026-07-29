import { callProviderGateway } from "./provider.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

/// A client that answers `read_provider_grant` with whatever is handed in.
// deno-lint-ignore no-explicit-any
function fakeClient(grant: unknown): any {
  return { rpc: () => Promise.resolve({ data: grant, error: null }) };
}

interface SentRequest {
  authorization: string | null;
  body: Record<string, unknown>;
}

/// Runs one gateway call against a stubbed fetch and reports what went out.
async function capture(
  grant: unknown,
  environmentKey: string | null,
): Promise<SentRequest> {
  Deno.env.set("LOOKTA_PROVIDER_ALLOWED_HOSTS", "gateway.example.com");
  Deno.env.set("PROBE_URL", "https://gateway.example.com/v1");
  if (environmentKey === null) {
    Deno.env.delete("PROBE_KEY");
  } else {
    Deno.env.set("PROBE_KEY", environmentKey);
  }

  const original = globalThis.fetch;
  let sent: SentRequest | null = null;
  globalThis.fetch = (_input, init) => {
    const headers = new Headers(init?.headers);
    sent = {
      authorization: headers.get("authorization"),
      body: JSON.parse(String(init?.body)) as Record<string, unknown>,
    };
    return Promise.resolve(
      new Response(JSON.stringify({ ok: true }), {
        headers: { "content-type": "application/json" },
      }),
    );
  };
  try {
    await callProviderGateway(
      fakeClient(grant),
      "ai_text",
      "PROBE_URL",
      "PROBE_KEY",
      { action: "draft_product" },
    );
  } finally {
    globalThis.fetch = original;
  }
  if (sent === null) {
    throw new Error("the gateway was never called");
  }
  return sent;
}

Deno.test("a configured key wins over the deployment secret", async () => {
  const sent = await capture({
    tokens: { api_key: "sk-configured" },
    provider_name: "Anthropic",
    model_name: "claude-opus-5",
    fallback_provider_name: "OpenAI",
    fallback_model_name: "gpt-5",
  }, "sk-from-environment");

  assertEqual(sent.authorization, "Bearer sk-configured", "key used");
  assertEqual(sent.body.model, "claude-opus-5", "model");
  assertEqual(sent.body.fallback_model, "gpt-5", "fallback model");
  assertEqual(sent.body.action, "draft_product", "caller payload survives");
});

Deno.test("nothing configured falls back to the deployment secret", async () => {
  // This is every deployment's state until an administrator pastes a key, so
  // it has to keep working exactly as it did before the row existed.
  const sent = await capture(null, "sk-from-environment");

  assertEqual(sent.authorization, "Bearer sk-from-environment", "key used");
  assertEqual("model" in sent.body, false, "no model is sent");
  assertEqual("provider" in sent.body, false, "no provider is sent");
});

Deno.test("a routed provider with no key still uses the environment", async () => {
  // A mangled Vault secret reads as no key rather than an empty one, and an
  // empty bearer token would fail at the gateway for no reason.
  const sent = await capture({ tokens: {}, model_name: "claude-opus-5" }, "sk-env");

  assertEqual(sent.authorization, "Bearer sk-env", "key used");
  assertEqual(sent.body.model, "claude-opus-5", "routing still applies");
});

Deno.test("no key anywhere is refused before the gateway is called", async () => {
  let message = "";
  try {
    await capture(null, null);
  } catch (error) {
    message = (error as { code?: string }).code ?? String(error);
  }
  assertEqual(message, "provider_not_configured", "refusal");
});
