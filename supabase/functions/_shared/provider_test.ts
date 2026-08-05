import { completeText, outputShapes, providerBaseUrl } from "./ai_text.ts";
import { applyStrings, collectStrings } from "./azure_translate.ts";
import { callProviderGateway } from "./provider.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

function assertThrows(action: () => unknown, label: string): void {
  try {
    action();
  } catch {
    return;
  }
  throw new Error(`${label}: expected a refusal`);
}

/// A client that answers `read_provider_grant` with whatever is handed in.
// deno-lint-ignore no-explicit-any
function fakeClient(grant: unknown): any {
  return { rpc: () => Promise.resolve({ data: grant, error: null }) };
}

interface SentRequest {
  url: string;
  authorization: string | null;
  body: Record<string, unknown>;
}

/// Runs one call against a stubbed fetch and reports every request that went
/// out, so a fallback attempt is visible rather than only its result.
async function capture(
  grant: unknown,
  environmentKey: string | null,
  payload: Record<string, unknown>,
  reply: (sent: SentRequest, index: number) => Response,
): Promise<SentRequest[]> {
  Deno.env.set("OPENAI_API_KEY", "sk-openai-env");
  if (environmentKey === null) {
    Deno.env.delete("PROBE_KEY");
  } else {
    Deno.env.set("PROBE_KEY", environmentKey);
  }

  const original = globalThis.fetch;
  const sent: SentRequest[] = [];
  globalThis.fetch = (input, init) => {
    const headers = new Headers(init?.headers);
    const request: SentRequest = {
      url: String(input),
      authorization: headers.get("authorization"),
      body: JSON.parse(String(init?.body)) as Record<string, unknown>,
    };
    sent.push(request);
    return Promise.resolve(reply(request, sent.length - 1));
  };
  try {
    await callProviderGateway(
      fakeClient(grant),
      "ai_text",
      "PROBE_KEY",
      payload,
    );
  } finally {
    globalThis.fetch = original;
  }
  return sent;
}

function modelReply(content: Record<string, unknown>): Response {
  return new Response(
    JSON.stringify({
      choices: [{ message: { content: JSON.stringify(content) } }],
    }),
    { headers: { "content-type": "application/json" } },
  );
}

Deno.test("a configured key and model reach the named provider", async () => {
  const sent = await capture(
    {
      tokens: { api_key: "sk-configured" },
      provider_name: "anthropic",
      model_name: "claude-opus-5",
    },
    "sk-from-environment",
    { action: "draft_product", input: { title: "lamp" } },
    () => modelReply({ title_ar: "مصباح" }),
  );

  assertEqual(sent.length, 1, "one attempt");
  assertEqual(
    sent[0].url,
    "https://api.anthropic.com/v1/chat/completions",
    "preset endpoint",
  );
  assertEqual(sent[0].authorization, "Bearer sk-configured", "key used");
  assertEqual(sent[0].body.model, "claude-opus-5", "model");
});

Deno.test("nothing configured falls back to the deployment secret", async () => {
  // This is every deployment's state until an administrator pastes a key, so
  // it has to keep working exactly as it did before the row existed.
  Deno.env.set("CUSTOM_BASE_URL", "https://models.example.com/v1");
  Deno.env.set("CUSTOM_MODEL", "house-model");
  const sent = await capture(
    null,
    "sk-from-environment",
    { action: "improve_field", input: {} },
    () => modelReply({ value: "better" }),
  );

  assertEqual(sent[0].authorization, "Bearer sk-from-environment", "key used");
  assertEqual(sent[0].body.model, "house-model", "environment model");
});

Deno.test("no key anywhere is refused before anything is called", async () => {
  let code = "";
  try {
    await capture(
      null,
      null,
      { action: "draft_product" },
      () => modelReply({}),
    );
  } catch (error) {
    code = (error as { code?: string }).code ?? String(error);
  }
  assertEqual(code, "provider_not_configured", "refusal");
});

Deno.test("a refused primary falls back to the configured second", async () => {
  // The fallback columns have been written by /admin/ai since 23 July and read
  // by nothing: the old gateway forwarded them and ignored them.
  const sent = await capture(
    {
      tokens: { api_key: "sk-configured" },
      provider_name: "anthropic",
      model_name: "claude-opus-5",
      fallback_provider_name: "openai",
      fallback_model_name: "gpt-5",
    },
    null,
    { action: "draft_product", input: {} },
    (_request, index) =>
      index === 0
        ? new Response("upstream is down", { status: 503 })
        : modelReply({ title_ar: "مصباح" }),
  );

  assertEqual(sent.length, 2, "the second attempt happened");
  assertEqual(
    sent[1].url,
    "https://api.openai.com/v1/chat/completions",
    "fallback endpoint",
  );
  // A cross-vendor fallback needs its own credential; the primary's key would
  // fail at the second vendor for a reason nobody could read from the logs.
  assertEqual(sent[1].authorization, "Bearer sk-openai-env", "fallback key");
  assertEqual(sent[1].body.model, "gpt-5", "fallback model");
});

Deno.test("a misconfiguration is not retried", async () => {
  // Only a provider refusal earns the second call. Retrying a missing model on
  // the fallback would hide the thing the administrator has to fix.
  let code = "";
  try {
    await capture(
      { tokens: { api_key: "sk" }, provider_name: "nowhere-at-all" },
      null,
      { action: "draft_product" },
      () => modelReply({}),
    );
  } catch (error) {
    code = (error as { code?: string }).code ?? String(error);
  }
  assertEqual(code, "provider_not_configured", "unknown provider is refused");
});

Deno.test("Google Flash Lite is reachable by name", async () => {
  // The configured provider for text. Its OpenAI compatibility layer takes a
  // Bearer key and serves /chat/completions, so it needs no separate client.
  const sent = await capture(
    {
      tokens: { api_key: "AIza-configured" },
      provider_name: "google",
      model_name: "gemini-flash-lite-latest",
    },
    null,
    { action: "draft_product", input: {} },
    () => modelReply({ title_ar: "مصباح" }),
  );

  assertEqual(
    sent[0].url,
    "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
    "compatibility endpoint",
  );
  assertEqual(sent[0].authorization, "Bearer AIza-configured", "key used");
});

Deno.test("a fenced reply is still read as JSON", async () => {
  // Gemini silently ignores response_format, so on that provider only the
  // system prompt asks for JSON — and a fenced object is the usual result.
  Deno.env.set("CUSTOM_BASE_URL", "https://models.example.com/v1");
  Deno.env.set("CUSTOM_MODEL", "house-model");
  const original = globalThis.fetch;
  globalThis.fetch = () =>
    Promise.resolve(
      new Response(
        JSON.stringify({
          choices: [{
            message: {
              content: '```json\n{"value": "أفضل"}\n```',
            },
          }],
        }),
        { headers: { "content-type": "application/json" } },
      ),
    );
  try {
    const result = await completeText({ action: "improve_field" }, {
      providerName: null,
      modelName: null,
      fallbackProviderName: null,
      fallbackModelName: null,
    }, "sk");
    assertEqual(result, { value: "أفضل" }, "fence stripped");
  } finally {
    globalThis.fetch = original;
  }
});

Deno.test("an administrator cannot name an address, only a provider", () => {
  // This is what replaces the old host allowlist: the endpoint comes from a
  // preset table or a deployment secret, never from the configured row.
  assertEqual(providerBaseUrl("openai"), "https://api.openai.com/v1", "preset");
  for (
    const hostile of [
      "https://169.254.169.254/latest",
      "http://localhost/v1",
      "../../etc",
      "openai evil",
      "",
    ]
  ) {
    assertThrows(() => providerBaseUrl(hostile), hostile);
  }
});

Deno.test("image editing refuses when no image model is configured", async () => {
  // This used to assert a blanket 501: C10 had chosen no vendor, so every
  // image payload was refused before any credential was read. It now routes
  // like the other two, and the refusal it keeps is the honest one — a grant
  // with a key but no image model cannot call anything.
  let code = "";
  try {
    await capture(
      { tokens: { api_key: "sk" } },
      null,
      { instruction: "brighten", image: { base64: "x" } },
      () => modelReply({}),
    );
  } catch (error) {
    code = (error as { code?: string }).code ?? String(error);
  }
  assertEqual(code, "provider_not_configured", "no image model");
});

Deno.test("an image payload with no key at all is refused", async () => {
  // The state `ai_image` is actually in on the live project: a row exists,
  // carries the seeded display label, and holds no key.
  let code = "";
  try {
    await capture(
      { provider_name: "AI image" },
      null,
      { instruction: "brighten", image: { base64: "x" } },
      () => modelReply({}),
    );
  } catch (error) {
    code = (error as { code?: string }).code ?? String(error);
  }
  assertEqual(code, "provider_not_configured", "no key");
});

Deno.test("every action ai-assist accepts has an answer shape", () => {
  // An accepted name this map has never heard of would reach a model with no
  // shape instruction at all, and the Dart side would parse whatever returned.
  for (
    const action of [
      "draft_product",
      "improve_field",
      "generate_pros_cons",
      "generate_use_cases",
      "suggest_template",
      "assist_review",
      "explain_opportunity",
    ]
  ) {
    assertEqual(typeof outputShapes[action], "string", action);
  }
});

Deno.test("a model that ignores the JSON instruction is reported, not failed", async () => {
  Deno.env.set("CUSTOM_BASE_URL", "https://models.example.com/v1");
  Deno.env.set("CUSTOM_MODEL", "house-model");
  const original = globalThis.fetch;
  globalThis.fetch = () =>
    Promise.resolve(
      new Response(
        JSON.stringify({ choices: [{ message: { content: "not json" } }] }),
        { headers: { "content-type": "application/json" } },
      ),
    );
  try {
    const result = await completeText(
      { action: "improve_field", input: {} },
      {
        providerName: null,
        modelName: null,
        fallbackProviderName: null,
        fallbackModelName: null,
      },
      "sk",
    );
    assertEqual(result, { text: "not json" }, "reported as text");
  } finally {
    globalThis.fetch = original;
  }
});

Deno.test("a translated reply keeps the shape it arrived in", () => {
  const content = {
    title: "مصباح",
    pros: ["خفيف", "أنيق"],
    nested: { note: "جيد", count: 3 },
  };

  assertEqual(
    collectStrings(content),
    ["مصباح", "خفيف", "أنيق", "جيد"],
    "walk order",
  );
  assertEqual(
    applyStrings(content, ["lamp", "light", "elegant", "good"]),
    {
      title: "lamp",
      pros: ["light", "elegant"],
      nested: { note: "good", count: 3 },
    },
    "rebuilt shape",
  );
});

Deno.test("a short reply leaves the untranslated strings alone", () => {
  // Azure returning fewer items than were sent must not blank the remainder.
  assertEqual(
    applyStrings({ a: "one", b: "two" }, ["واحد"]),
    { a: "واحد", b: "two" },
    "remainder kept",
  );
});
