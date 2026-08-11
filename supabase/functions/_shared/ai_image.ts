/// Lookta's semantic image-edit request, turned into a chat completion.
///
/// `image-edit` sends `{instruction, image, constraints}` rather than a vendor
/// body, so an adapter is required here for the same reason `ai_text.ts` needs
/// one. It lives beside that adapter, in the Deno runtime the Edge Functions
/// already run in, and reuses its provider-name resolution rather than
/// introducing a second way to reach a vendor.
///
/// **The route is chat completions, not an images endpoint.** An image *edit*
/// takes a source photograph and an instruction, which the OpenAI-compatible
/// `/images/edits` endpoint expresses as multipart form data and the
/// chat-completions endpoint expresses as a multimodal message. Choosing the
/// latter means the preset table, the provider-name refusal, the fallback pair
/// and the key resolution in `provider.ts` all apply unchanged, and no second
/// vendor or credential is introduced. See decision 31 for why an
/// administrator may name a provider but never an address.
import { HttpError } from "./http.ts";
import { readEnv } from "./env.ts";
import {
  presetProviderNames,
  providerBaseUrl,
  type TextRouting,
} from "./ai_text.ts";

/// Output types a generated image is allowed to come back as.
///
/// The same three `image-edit` already enforces before it uploads. Repeated
/// here so a vendor returning something else is refused at the boundary that
/// spoke to it, rather than one layer later where the reason is less obvious.
const allowedMimeTypes = ["image/jpeg", "image/png", "image/webp"];

/// Largest generated image this will accept back, in bytes of base64.
///
/// A provider that streams back something enormous would otherwise be uploaded
/// to storage unchecked. Ten megabytes of base64 is roughly seven of image,
/// far above any product photograph and far below anything alarming.
const maximumEncodedBytes = 10 * 1024 * 1024;

/// One image part of a multimodal reply, in the shape the compatible API uses.
interface ImagePart {
  type?: string;
  image_url?: { url?: string };
  inline_data?: { mime_type?: string; data?: string };
  b64_json?: string;
}

/// One assistant message, which may carry its images beside its content.
interface ImageMessage {
  content?: unknown;
  images?: unknown;
}

/// Pulls `{mimeType, base64}` out of whatever shape the reply carried it in.
///
/// Three shapes are accepted because the OpenAI-compatible surfaces disagree:
/// a `data:` URI in an `image_url` part, an `inline_data` object, or a bare
/// `b64_json` string. All three are unambiguous, so accepting them costs
/// nothing and avoids a second adapter for what is one response.
export function imageFromContent(
  content: unknown,
): { mimeType: string; base64: string } | null {
  const parts: ImagePart[] = Array.isArray(content)
    ? content as ImagePart[]
    : [];
  for (const part of parts) {
    const inline = part.inline_data;
    if (
      inline && typeof inline.mime_type === "string" &&
      typeof inline.data === "string" && inline.data.length > 0
    ) {
      return { mimeType: inline.mime_type, base64: inline.data };
    }
    const url = part.image_url?.url;
    if (typeof url === "string") {
      const match = /^data:([^;,]+);base64,(.+)$/s.exec(url);
      if (match) return { mimeType: match[1], base64: match[2] };
    }
    if (typeof part.b64_json === "string" && part.b64_json.length > 0) {
      // No type is declared alongside a bare payload, and PNG is what every
      // compatible surface returns here. Declaring it lets the allowed-type
      // check below run on something rather than rejecting a good image.
      return { mimeType: "image/png", base64: part.b64_json };
    }
  }
  return null;
}

/// Reads the edited image out of one assistant message.
///
/// A generated image does not always ride in `content`. Gemini's OpenAI
/// compatibility layer — and OpenRouter, on the same shape — put it in a
/// sibling `images` array while `content` holds the model's prose, so scanning
/// `content` alone reported "returned no image" for replies that carried one.
export function imageFromMessage(
  message: ImageMessage | undefined,
): { mimeType: string; base64: string } | null {
  return imageFromContent(message?.content) ??
    imageFromContent(message?.images);
}

/// Edits one image through an OpenAI-compatible multimodal chat completion.
///
/// [payload] is the body `image-edit` already sends. [routing] and [apiKey]
/// come from `provider.ts`, which resolved them from what an administrator
/// configured for the `ai_image` provider kind.
///
/// The fallback retry this used to carry is gone, for the reason given in
/// `completeText`: it needed a second vendor's key in the environment to do
/// anything but fail twice.
export function editImage(
  payload: Record<string, unknown>,
  routing: TextRouting,
  apiKey: string,
): Promise<Record<string, unknown>> {
  return attemptImage(
    payload,
    routing.providerName ?? "custom",
    routing.modelName,
    apiKey,
  );
}

async function attemptImage(
  payload: Record<string, unknown>,
  provider: string,
  modelName: string | null,
  apiKey: string,
): Promise<Record<string, unknown>> {
  const baseUrl = providerBaseUrl(provider);
  const model = modelName ??
    readEnv(`${provider.trim().toUpperCase()}_IMAGE_MODEL`);
  if (!model) {
    throw new HttpError(
      503,
      "provider_not_configured",
      `No image model is configured for ${provider}. Set it on /admin/ai.`,
    );
  }

  const image = payload.image as { mime_type?: string; base64?: string };
  const instruction = typeof payload.instruction === "string"
    ? payload.instruction
    : "";
  if (!image?.base64 || !image.mime_type || instruction.length === 0) {
    throw new HttpError(
      400,
      "invalid_request",
      "An image edit needs a source image and an instruction.",
    );
  }

  // The constraints ride in the prompt verbatim, as they do for text: they are
  // the Edge Function's contract with the model, and restating them in prose
  // would let the two drift apart silently.
  const system = [
    "You edit product photographs for a curated AliExpress catalogue.",
    "Apply only the requested edit. Never add, remove or alter a product",
    "feature, a logo, or any text printed on the item: the photograph is",
    "evidence of what a shopper will receive.",
    `Honour these constraints exactly: ${
      JSON.stringify(payload.constraints ?? {})
    }`,
    "Reply with the edited image and no prose.",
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
          content: [
            { type: "text", text: instruction },
            {
              type: "image_url",
              image_url: {
                url: `data:${image.mime_type};base64,${image.base64}`,
              },
            },
          ],
        },
      ],
      // Both, not `["image"]` alone. An image edit that also explains itself is
      // a normal reply, and a surface asked for pixels only may answer with
      // nothing at all rather than drop the prose.
      modalities: ["text", "image"],
    }),
    signal: AbortSignal.timeout(60_000),
  });

  if (!response.ok) {
    // The upstream reason is quoted rather than flattened. A missing image
    // model, an exhausted quota and a genuine refusal are three different
    // things for whoever has to fix it, and a single sentence naming none of
    // them sent an operator to the wrong place every time.
    const detail = await providerFailureDetail(response);
    console.error("image provider failed", provider, response.status, detail);
    throw new HttpError(
      502,
      "provider_error",
      `The image provider refused the request (${response.status}): ${detail}`,
    );
  }

  const body = await response.json() as {
    choices?: { message?: { content?: unknown; images?: unknown } }[];
  };
  const message = body.choices?.[0]?.message;
  const edited = imageFromMessage(message);
  if (!edited) {
    // A model that answered with prose instead of pixels is a refusal, not a
    // partial success: there is nothing to stage and nothing to show. Naming
    // the model matters here because the usual cause is a text-only one
    // configured for `ai_image`, which can never answer any other way.
    throw new HttpError(
      502,
      "provider_error",
      `${model} returned no image. Confirm it is an image-capable model on ` +
        "/admin/ai.",
    );
  }
  if (!allowedMimeTypes.includes(edited.mimeType)) {
    throw new HttpError(
      502,
      "provider_error",
      `The image provider returned ${edited.mimeType}.`,
    );
  }
  if (edited.base64.length > maximumEncodedBytes) {
    throw new HttpError(
      502,
      "provider_error",
      "The image provider returned an image that is too large.",
    );
  }

  return {
    image_base64: edited.base64,
    mime_type: edited.mimeType,
    provider,
    model,
  };
}

/// Largest upstream refusal this will quote back, in characters.
///
/// Long enough for a vendor's own sentence and its quota name, short enough
/// that a stack trace or an HTML error page cannot become the message.
const maximumDetailLength = 300;

/// Summarises why the upstream call failed, in one line.
///
/// Reads the body at most once and never throws: this runs on a path that is
/// already failing, and a parse error here would replace a useful reason with
/// an unrelated one.
async function providerFailureDetail(response: Response): Promise<string> {
  let text: string;
  try {
    text = await response.text();
  } catch {
    return "no response body";
  }
  try {
    const parsed = JSON.parse(text) as
      | { error?: { message?: string } }
      | { error?: { message?: string } }[];
    const error = Array.isArray(parsed) ? parsed[0]?.error : parsed.error;
    if (typeof error?.message === "string" && error.message.length > 0) {
      return error.message.slice(0, maximumDetailLength);
    }
  } catch {
    // Not JSON. The raw text is still the best evidence available.
  }
  return text.slice(0, maximumDetailLength);
}

/// Names an administrator may configure, for a message that can be acted on.
///
/// Re-exported so `provider.ts` can name the permitted set in its refusal
/// rather than leaving an administrator to guess what "not usable" meant.
export { presetProviderNames };
