/// Lookta's semantic AI request, turned into a chat completion.
///
/// `ai-assist` sends `{action, input, constraints}` rather than a vendor body,
/// so an adapter has always been required. It lives here, in the Deno runtime
/// that already runs the Edge Functions, rather than on a separate host: the
/// only thing a separate host added was a hop, a DNS name, a TLS certificate
/// and a second copy of every credential.
import { readEnv } from "./env.ts";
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
  // Both languages in one pass, and the template's own fields with them.
  //
  // The source arrives in English and the catalogue is written in Arabic, so
  // asking for Arabic alone meant every product was later round-tripped —
  // English source, Arabic draft, English translated back *from* that draft.
  // Two model calls to arrive at a worse English than the provider's own
  // words, because the second pass never saw them. One call sees the source
  // once and writes each language from it.
  //
  // `specs` answers the template fields named in the input, keyed by
  // `field_key`, and only where the source actually says so — a specification
  // is a claim about what a shopper will receive, so an unanswered field must
  // come back absent rather than guessed. A `single_select` or `multi_select`
  // value must be one of the canonical options given for that field; anything
  // else is dropped by the client rather than stored.
  draft_product:
    '{"title_ar": string, "description_ar": string, "highlights": string[], "pros": string[], "cons": string[], "use_cases": string[], "tags": string[], "title_en": string, "description_en": string, "highlights_en": string[], "pros_en": string[], "cons_en": string[], "use_cases_en": string[], "specs": [{"field_key": string, "value": string|number|boolean|string[]}]}',
  improve_field: '{"value": string}',
  generate_pros_cons: '{"pros": string[], "cons": string[]}',
  generate_use_cases: '{"use_cases": string[]}',
  suggest_template:
    '{"fields": [{"key": string, "label_en": string, "label_ar": string, "field_type": "text"|"number"|"boolean"|"single_select"|"multi_select", "is_required": boolean, "options": string[]}]}',
  assist_review:
    '{"summary": string, "block": boolean, "findings": [{"severity": "info"|"warning"|"error", "message": string}]}',
  explain_opportunity:
    '{"summary": string, "strengths": string[], "risks": string[]}',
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
}

/// Calls an OpenAI-compatible chat completion.
///
/// There was a fallback pair here, and it is gone. It never paid for itself:
/// translation ignored it outright, text assistance moved to Gemini through
/// the Firebase SDK and stopped reaching this function at all, and what was
/// left was a cross-vendor retry that needed a *second* vendor's key in the
/// environment to work — four fields on `/admin/ai` for one live route. An
/// operator configuring a fallback was configuring something that would
/// almost certainly fail differently rather than succeed.
export function completeText(
  payload: Record<string, unknown>,
  routing: TextRouting,
  apiKey: string,
): Promise<Record<string, unknown>> {
  return attemptText(
    payload,
    routing.providerName ?? "custom",
    routing.modelName,
    apiKey,
  );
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
    // Said here as well as in the shape, because this is the rule the shape
    // cannot express: an absent key is a correct answer, and a plausible
    // invention is not. Everything written here becomes a claim about what a
    // shopper will receive.
    "Where the input does not establish a value, omit the key entirely",
    "rather than guessing, rounding, or repeating the product title.",
    "When the input names template fields, answer only those you can support",
    "from the source facts given, using each field's canonical options when",
    "it declares them.",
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
