/// The Lookta AI gateway.
///
/// `ai-assist`, `translation` and `image-edit` all POST a Lookta-shaped body to
/// an allowlisted HTTPS endpoint and read a JSON object back. This service is
/// that endpoint. It exists because the Edge Functions deliberately send a
/// semantic request — "draft_product with this input" — rather than a vendor
/// one, so the prompts and the choice of model live here instead of inside a
/// deployed function nobody can change without a redeploy.
///
/// Run it behind a TLS-terminating reverse proxy on port 443: the caller
/// refuses any URL carrying an explicit port.
import { translateContent } from "./azure.ts";
import { assertPublicHttpsUrl, providerBaseUrl } from "./routing.ts";

/// A refusal the caller can read, rather than an opaque 500.
class GatewayError extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
  }
}

/// The shared secret Lookta presents as its bearer token.
///
/// This is the value pasted on `/admin/ai` (or set as `LOOKTA_*_PROVIDER_KEY`).
/// It authenticates Lookta to this gateway and is never an upstream model key:
/// those stay on this machine, so a model credential never transits the
/// request path.
function expectedToken(): string {
  const token = Deno.env.get("GATEWAY_TOKEN");
  if (!token) {
    throw new GatewayError(503, "GATEWAY_TOKEN is not configured.");
  }
  return token;
}

/// Compares two secrets without leaking their common prefix through timing.
function secretsMatch(left: string, right: string): boolean {
  if (left.length !== right.length) {
    return false;
  }
  let difference = 0;
  for (let index = 0; index < left.length; index += 1) {
    difference |= left.charCodeAt(index) ^ right.charCodeAt(index);
  }
  return difference === 0;
}

function authorize(request: Request): void {
  const header = request.headers.get("authorization") ?? "";
  const presented = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!presented || !secretsMatch(presented, expectedToken())) {
    throw new GatewayError(401, "Unauthorized.");
  }
}

/// Which of the three callers sent this body.
///
/// Dispatch is by shape rather than by path so that the three
/// `LOOKTA_*_PROVIDER_URL` secrets can name any paths at all — including the
/// same one — without this service and the deployment agreeing on them first.
export function kindOf(
  body: Record<string, unknown>,
): "image" | "translation" | "text" {
  if (body.image !== undefined) return "image";
  if (body.target_language !== undefined) return "translation";
  return "text";
}

/// The JSON keys each action must answer with.
///
/// Stated here because this is where the prompts live: without it the reply
/// shape is whatever the model felt like on the day, and every caller — the
/// editor, the review panel, the template page — would be parsing a guess.
/// `contracts/schemas/ai_assist_response.schema.json` documents the same list
/// for the Dart side.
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

/// Calls an OpenAI-compatible chat completion and returns the parsed object.
///
/// Every provider worth presetting speaks this shape, which is why there is one
/// client here rather than one per vendor. A provider that does not can be
/// reached by pointing `CUSTOM_BASE_URL` at anything that does.
async function completeText(
  body: Record<string, unknown>,
): Promise<Record<string, unknown>> {
  const provider = typeof body.provider === "string" ? body.provider : "custom";
  const { baseUrl, apiKey } = providerBaseUrl(provider);
  assertPublicHttpsUrl(baseUrl);

  const model = typeof body.model === "string" && body.model
    ? body.model
    : Deno.env.get(`${provider.toUpperCase()}_MODEL`);
  if (!model) {
    throw new GatewayError(
      503,
      `No model is configured for ${provider}. Set it on /admin/ai.`,
    );
  }

  // The constraints ride in the system prompt verbatim: they are the Edge
  // Function's contract with the model, and restating them here in prose would
  // let the two drift apart silently.
  const shape = typeof body.action === "string"
    ? outputShapes[body.action]
    : undefined;
  const system = [
    "You are Lookta's editorial assistant for a curated AliExpress catalogue.",
    "Arabic is the catalogue's primary language.",
    "Never invent a product fact that is not present in the input.",
    `Honour these constraints exactly: ${
      JSON.stringify(body.constraints ?? {})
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
          content: JSON.stringify({
            action: body.action,
            input: body.input,
          }),
        },
      ],
      response_format: { type: "json_object" },
    }),
    signal: AbortSignal.timeout(25_000),
  });

  if (!response.ok) {
    console.error("upstream failed", provider, response.status);
    throw new GatewayError(502, "The model provider refused the request.");
  }

  const payload = await response.json() as {
    choices?: { message?: { content?: string } }[];
  };
  const content = payload.choices?.[0]?.message?.content ?? "";
  try {
    const parsed = JSON.parse(content);
    if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
      return parsed as Record<string, unknown>;
    }
  } catch {
    // Falls through: a model that ignored the JSON instruction is reported as
    // text rather than as a failure, so the editor can still show something.
  }
  return { text: content };
}

async function handle(request: Request): Promise<Response> {
  if (request.method !== "POST") {
    throw new GatewayError(405, "Only POST is accepted.");
  }
  authorize(request);

  const body = await request.json().catch(() => null);
  if (!body || typeof body !== "object" || Array.isArray(body)) {
    throw new GatewayError(400, "A JSON object body is required.");
  }
  const value = body as Record<string, unknown>;

  switch (kindOf(value)) {
    case "translation":
      return Response.json(await translateContent(value));
    case "text":
      return Response.json(await completeText(value));
    case "image":
      // C10 is the last item in the delivery waves and no image provider has
      // been chosen, so this refuses honestly instead of guessing a vendor's
      // edit API. `image-edit` already treats a non-conforming reply as 502.
      throw new GatewayError(
        501,
        "Image editing is not configured on this gateway yet.",
      );
  }
}

if (import.meta.main) {
  const port = Number(Deno.env.get("PORT") ?? "8787");
  Deno.serve({ port }, async (request) => {
    try {
      return await handle(request);
    } catch (error) {
      const status = error instanceof GatewayError ? error.status : 500;
      const message = error instanceof GatewayError
        ? error.message
        : "The gateway failed.";
      if (status >= 500) {
        console.error("gateway error", error);
      }
      return Response.json({ error: message }, { status });
    }
  });
}
