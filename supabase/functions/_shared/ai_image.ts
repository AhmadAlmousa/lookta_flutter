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
import {
  presetProviderNames,
  providerBaseUrl,
  readEnv,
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
}

/// Pulls `{mimeType, base64}` out of whatever shape the reply carried it in.
///
/// Two shapes are accepted because the OpenAI-compatible surfaces disagree:
/// some return a `data:` URI in an `image_url` part, others an `inline_data`
/// object. Both are unambiguous, so accepting both costs nothing and avoids a
/// second adapter for what is one response.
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
  }
  return null;
}

/// Edits one image through an OpenAI-compatible multimodal chat completion.
///
/// [payload] is the body `image-edit` already sends. [routing] and [apiKey]
/// come from `provider.ts`, which resolved them from what an administrator
/// configured for the `ai_image` provider kind.
///
/// Falls back once to the configured fallback provider and model, matching
/// `completeText`: a cross-vendor retry prefers `${PROVIDER}_API_KEY` and
/// reuses [apiKey] only when there is none, because one vendor's key presented
/// to another fails for a reason nobody can read from the logs.
export async function editImage(
  payload: Record<string, unknown>,
  routing: TextRouting,
  apiKey: string,
): Promise<Record<string, unknown>> {
  try {
    return await attemptImage(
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
    return attemptImage(
      payload,
      fallback,
      routing.fallbackModelName,
      readEnv(`${fallback.trim().toUpperCase()}_API_KEY`) ?? apiKey,
    );
  }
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
      modalities: ["image"],
    }),
    signal: AbortSignal.timeout(60_000),
  });

  if (!response.ok) {
    console.error("image provider failed", provider, response.status);
    throw new HttpError(
      502,
      "provider_error",
      "The image provider refused the request.",
    );
  }

  const body = await response.json() as {
    choices?: { message?: { content?: unknown } }[];
  };
  const edited = imageFromContent(body.choices?.[0]?.message?.content);
  if (!edited) {
    // A model that answered with prose instead of pixels is a refusal, not a
    // partial success: there is nothing to stage and nothing to show.
    throw new HttpError(
      502,
      "provider_error",
      "The image provider returned no image.",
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

/// Names an administrator may configure, for a message that can be acted on.
///
/// Re-exported so `provider.ts` can name the permitted set in its refusal
/// rather than leaving an administrator to guess what "not usable" meant.
export { presetProviderNames };
