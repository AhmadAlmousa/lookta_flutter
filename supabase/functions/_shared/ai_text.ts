/// Lookta's semantic AI request, turned into a chat completion.
///
/// `ai-assist` sends `{action, input, constraints}` rather than a vendor body,
/// so an adapter has always been required. It lives here, in the Deno runtime
/// that already runs the Edge Functions, rather than on a separate host: the
/// only thing a separate host added was a hop, a DNS name, a TLS certificate
/// and a second copy of every credential.
import { HttpError } from "./http.ts";

/// Base URLs for the providers an administrator can pick by name on `/admin/ai`.
///
/// Every entry speaks the OpenAI chat-completions shape, which is why there is
/// one client here rather than one per vendor. `custom` carries no address of
/// its own so an OpenAI-compatible endpoint this list has never heard of can be
/// reached by setting `CUSTOM_BASE_URL` as a deployment secret.
///
/// These are presets, not guarantees: confirm an address against the vendor's
/// current documentation before relying on it in production.
const presets: Record<string, string> = {
  google: "https://generativelanguage.googleapis.com/v1beta/openai",
  openai: "https://api.openai.com/v1",
  anthropic: "https://api.anthropic.com/v1",
  groq: "https://api.groq.com/openai/v1",
  openrouter: "https://openrouter.ai/api/v1",
  together: "https://api.together.xyz/v1",
};

/// Reads a deployment secret, tolerating a runtime that forbids the read.
///
/// `Deno.env.get` throws `NotCapable` without `--allow-env`, and the Edge
/// Function tests are run with **no permissions at all** on purpose — the
/// README's reasoning is that a suite which has to be granted something will
/// eventually be run without it and misreport. Before this existed, every test
/// that reached [providerBaseUrl] with a resolvable name died on that throw,
/// so ten of the thirty-six tests in this directory were failing on `main`
/// while appearing to be about provider routing.
///
/// An absent secret and an unreadable one mean the same thing to every caller
/// here: there is no configured value, fall back.
export function readEnv(name: string): string | undefined {
  try {
    return Deno.env.get(name);
  } catch {
    return undefined;
  }
}

/// Provider names an administrator may configure, in one place.
///
/// Exported because a refusal that does not name the permitted set is not
/// actionable: `/admin/ai` writes `provider_name` as free text, and the live
/// database has held both a URL and a display label in that column, neither of
/// which resolves. Anything naming the valid values — a message, a picker —
/// should read them from here rather than repeating the list.
export const presetProviderNames: readonly string[] = [
  ...Object.keys(presets),
  "custom",
];

/// The JSON keys each action must answer with.
///
/// Without this the reply shape is whatever the model chose on the day, and
/// every caller — the editor, the review panel, the template page — would be
/// parsing a guess. `contracts/schemas/ai_assist_response.schema.json` records
/// the same list for the Dart side.
export const outputShapes: Record<string, string> = {
  draft_product:
    '{"title_ar": string, "description_ar": string, "highlights": string[], "pros": string[], "cons": string[], "use_cases": string[], "tags": string[]}',
  improve_field: '{"value": string}',
  generate_pros_cons: '{"pros": string[], "cons": string[]}',
  generate_use_cases: '{"use_cases": string[]}',
  suggest_template:
    '{"fields": [{"key": string, "label_en": string, "label_ar": string, "field_type": "text"|"number"|"boolean"|"single_select"|"multi_select", "is_required": boolean, "options": string[]}]}',
  assist_review:
    '{"summary": string, "block": boolean, "findings": [{"severity": "info"|"warning"|"error", "message": string}]}',
  explain_opportunity: '{"summary": string}',
};

/// Resolves the upstream address for one provider name.
///
/// An administrator names a provider, never a URL. The name selects a preset or
/// a deployment secret, so `/admin/ai` cannot point this at an arbitrary host —
/// which is the request-forgery surface decision 31 refuses, and the reason no
/// address allowlist is needed to replace it.
export function providerBaseUrl(provider: string): string {
  const name = provider.trim().toLowerCase();
  if (!/^[a-z][a-z0-9_]{0,30}$/.test(name)) {
    // Naming the permitted set matters more here than anywhere else: this is
    // reached when an administrator typed something reasonable-looking into a
    // free-text field — a URL, or the display label the row was seeded with —
    // and the old message told them only that it was wrong.
    throw new HttpError(
      503,
      "provider_not_configured",
      `"${provider}" is not a provider name. Set one of ` +
        `${presetProviderNames.join(", ")} on /admin/ai.`,
    );
  }
  const baseUrl = name === "custom"
    ? readEnv("CUSTOM_BASE_URL") ?? ""
    : readEnv(`${name.toUpperCase()}_BASE_URL`) ?? presets[name] ?? "";
  if (!baseUrl) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `No endpoint is configured for provider "${name}".`,
    );
  }
  return baseUrl.replace(/\/+$/, "");
}

/// What an administrator chose on `/admin/ai`, if anything.
export interface TextRouting {
  providerName: string | null;
  modelName: string | null;
  fallbackProviderName: string | null;
  fallbackModelName: string | null;
}

/// Calls an OpenAI-compatible chat completion, falling back once if configured.
///
/// The fallback columns have existed on `provider_configs` since 23 July and
/// `/admin/ai` has been writing them, but nothing has ever read them — the old
/// gateway forwarded `fallback_provider`/`fallback_model` and then ignored
/// both. They are honoured here rather than removed, because the administrator
/// was already promised them on screen.
///
/// A cross-vendor fallback needs its own credential, so the second attempt
/// prefers `${PROVIDER}_API_KEY` and reuses [apiKey] only when there is none —
/// an OpenAI key presented to Anthropic would fail for a reason nobody could
/// read from the logs.
export async function completeText(
  payload: Record<string, unknown>,
  routing: TextRouting,
  apiKey: string,
): Promise<Record<string, unknown>> {
  try {
    return await attemptText(
      payload,
      routing.providerName ?? "custom",
      routing.modelName,
      apiKey,
    );
  } catch (error) {
    const fallback = routing.fallbackProviderName ?? routing.providerName;
    const retryable = error instanceof HttpError && error.status === 502;
    if (!retryable || !fallback || !routing.fallbackModelName) {
      throw error;
    }
    console.error("falling back to", fallback, routing.fallbackModelName);
    return attemptText(
      payload,
      fallback,
      routing.fallbackModelName,
      readEnv(`${fallback.trim().toUpperCase()}_API_KEY`) ?? apiKey,
    );
  }
}

async function attemptText(
  payload: Record<string, unknown>,
  provider: string,
  modelName: string | null,
  apiKey: string,
): Promise<Record<string, unknown>> {
  const baseUrl = providerBaseUrl(provider);
  const model = modelName ??
    readEnv(`${provider.trim().toUpperCase()}_MODEL`);
  if (!model) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `No model is configured for ${provider}. Set it on /admin/ai.`,
    );
  }

  // The constraints ride in the system prompt verbatim: they are the Edge
  // Function's contract with the model, and restating them here in prose would
  // let the two drift apart silently.
  const action = typeof payload.action === "string" ? payload.action : "";
  const shape = outputShapes[action];
  const system = [
    "You are Lookta's editorial assistant for a curated AliExpress catalogue.",
    "Arabic is the catalogue's primary language.",
    "Never invent a product fact that is not present in the input.",
    `Honour these constraints exactly: ${
      JSON.stringify(payload.constraints ?? {})
    }`,
    "Reply with a single JSON object and no prose around it.",
    ...(shape ? [`Answer with exactly these keys: ${shape}`] : []),
  ].join(" ");

  const response = await fetch(`${baseUrl}/chat/completions`, {
    method: "POST",
    headers: {
      authorization: `Bearer ${apiKey}`,
      "content-type": "application/json",
    },
    body: JSON.stringify({
      model,
      messages: [
        { role: "system", content: system },
        {
          role: "user",
          content: JSON.stringify({ action, input: payload.input }),
        },
      ],
      response_format: { type: "json_object" },
    }),
    signal: AbortSignal.timeout(25_000),
  });

  if (!response.ok) {
    console.error("model provider failed", provider, response.status);
    throw new HttpError(
      502,
      "provider_error",
      "The model provider refused the request.",
    );
  }

  const body = await response.json() as {
    choices?: { message?: { content?: string } }[];
  };
  const content = body.choices?.[0]?.message?.content ?? "";
  // Falls through to text: a model that ignored the JSON instruction entirely
  // is reported rather than failed, so the editor can still show something.
  return jsonObjectFrom(content) ?? { text: content };
}

/// Reads a JSON object out of a model reply, tolerating a code fence.
///
/// `response_format` is not honoured everywhere. Gemini's OpenAI compatibility
/// layer documents that unsupported parameters are **silently ignored**, so on
/// that provider the only thing asking for JSON is the system prompt — and a
/// model merely *asked* for JSON very often wraps it in a ```json fence.
/// Without this, every action would degrade to one raw text blob and every
/// field the Dart side reads would come back absent.
function jsonObjectFrom(content: string): Record<string, unknown> | null {
  const unfenced = content
    .trim()
    .replace(/^```[a-z]*\s*/i, "")
    .replace(/\s*```$/, "");
  try {
    const parsed = JSON.parse(unfenced);
    if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
      return parsed as Record<string, unknown>;
    }
  } catch {
    return null;
  }
  return null;
}
