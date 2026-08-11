import {
  editImage,
  imageFromContent,
  imageFromMessage,
} from "./ai_image.ts";
import { presetProviderNames, providerBaseUrl } from "./ai_text.ts";
import { HttpError } from "./http.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

function assertTrue(value: boolean, label: string): void {
  if (!value) throw new Error(`${label}: expected true`);
}

/// Runs [action] and returns the `HttpError` it raised.
function refusalOf(action: () => unknown, label: string): HttpError {
  try {
    action();
  } catch (error) {
    if (error instanceof HttpError) return error;
    throw error;
  }
  throw new Error(`${label}: expected a refusal`);
}

/// Awaits [action] and returns the `HttpError` it rejected with.
async function asyncRefusalOf(
  action: () => Promise<unknown>,
  label: string,
): Promise<HttpError> {
  try {
    await action();
  } catch (error) {
    if (error instanceof HttpError) return error;
    throw error;
  }
  throw new Error(`${label}: expected a refusal`);
}

const routing = {
  providerName: "google",
  modelName: "gemini-2.5-flash-image",
};

const payload = {
  instruction: "Remove the background.",
  image: { mime_type: "image/jpeg", base64: "AAAA" },
  constraints: { human_fidelity_review_required: true },
};

interface SentRequest {
  url: string;
  body: Record<string, unknown>;
}

/// Replaces `fetch` for the duration of [run] and records what was sent.
async function withFetch(
  reply: () => Response,
  run: (sent: () => SentRequest) => Promise<void>,
): Promise<void> {
  const original = globalThis.fetch;
  let url = "";
  let body: Record<string, unknown> = {};
  globalThis.fetch = ((input: string | URL | Request, init?: RequestInit) => {
    url = String(input);
    body = JSON.parse(String(init?.body ?? "{}"));
    return Promise.resolve(reply());
  }) as typeof fetch;
  try {
    await run(() => ({ url, body }));
  } finally {
    globalThis.fetch = original;
  }
}

function completion(content: unknown): Response {
  return new Response(
    JSON.stringify({ choices: [{ message: { content } }] }),
    { status: 200, headers: { "content-type": "application/json" } },
  );
}

/// A reply carrying its image beside the prose, as Gemini's compatible layer
/// and OpenRouter both do.
function completionWithImages(content: unknown, images: unknown): Response {
  return new Response(
    JSON.stringify({ choices: [{ message: { content, images } }] }),
    { status: 200, headers: { "content-type": "application/json" } },
  );
}

Deno.test("a data URI image part is read back", () => {
  assertEqual(
    imageFromContent([
      { type: "text", text: "here you go" },
      { type: "image_url", image_url: { url: "data:image/png;base64,UUUU" } },
    ]),
    { mimeType: "image/png", base64: "UUUU" },
    "data uri",
  );
});

Deno.test("an inline_data image part is read back", () => {
  assertEqual(
    imageFromContent([
      { inline_data: { mime_type: "image/webp", data: "WWWW" } },
    ]),
    { mimeType: "image/webp", base64: "WWWW" },
    "inline data",
  );
});

Deno.test("prose alone carries no image", () => {
  assertEqual(imageFromContent([{ type: "text", text: "no" }]), null, "prose");
  assertEqual(imageFromContent("plain string"), null, "string");
});

Deno.test("an image beside the prose is read back", () => {
  // The shape that made this fail in production: `content` is the model's
  // sentence and the pixels ride in a sibling `images` array.
  assertEqual(
    imageFromMessage({
      content: "Here is the edited photograph.",
      images: [
        { type: "image_url", image_url: { url: "data:image/png;base64,PPPP" } },
      ],
    }),
    { mimeType: "image/png", base64: "PPPP" },
    "sibling images",
  );
  assertEqual(
    imageFromMessage({ content: "I cannot do that." }),
    null,
    "prose only",
  );
  assertEqual(imageFromMessage(undefined), null, "no message");
});

Deno.test("a bare b64_json payload is read back as a PNG", () => {
  assertEqual(
    imageFromContent([{ b64_json: "BBBB" }]),
    { mimeType: "image/png", base64: "BBBB" },
    "b64_json",
  );
});

Deno.test("the request is a multimodal chat completion", async () => {
  await withFetch(
    () =>
      completion([
        { type: "image_url", image_url: { url: "data:image/png;base64,ZZZZ" } },
      ]),
    async (sent) => {
      const result = await editImage(payload, routing, "key-1");
      const { url, body } = sent();

      assertEqual(
        url,
        `${providerBaseUrl("google")}/chat/completions`,
        "endpoint",
      );
      assertEqual(body.model, "gemini-2.5-flash-image", "model");
      // Both modalities: a surface asked for pixels alone may answer with
      // nothing rather than drop the prose it wanted to send with them.
      assertEqual(body.modalities, ["text", "image"], "modalities");
      const messages = body.messages as { role: string; content: unknown }[];
      const parts = messages[1].content as Record<string, unknown>[];
      assertEqual(
        parts[0],
        { type: "text", text: "Remove the background." },
        "instruction part",
      );
      assertEqual(
        (parts[1].image_url as { url: string }).url,
        "data:image/jpeg;base64,AAAA",
        "source image part",
      );
      // The source photograph is evidence of what a shopper receives, so the
      // prompt has to forbid altering the product itself.
      assertTrue(
        String(messages[0].content).includes("evidence of what a shopper"),
        "fidelity instruction",
      );
      assertEqual(result.image_base64, "ZZZZ", "image");
      assertEqual(result.mime_type, "image/png", "mime type");
      assertEqual(result.provider, "google", "provider");
    },
  );
});

Deno.test("a reply with no image is refused, not treated as partial", async () => {
  await withFetch(
    () => completion([{ type: "text", text: "I cannot" }]),
    async () => {
      const error = await asyncRefusalOf(
        () => editImage(payload, routing, "key-1"),
        "no image",
      );
      assertEqual(error.status, 502, "status");
      // The usual cause is a text-only model configured for `ai_image`, so the
      // refusal names the model and where to change it.
      assertTrue(error.message.includes("gemini-2.5-flash-image"), "names it");
      assertTrue(error.message.includes("/admin/ai"), "names the surface");
    },
  );
});

Deno.test("an image beside the prose is staged, not refused", async () => {
  await withFetch(
    () =>
      completionWithImages("Here it is.", [
        { type: "image_url", image_url: { url: "data:image/png;base64,YYYY" } },
      ]),
    async () => {
      const result = await editImage(payload, routing, "key-1");
      assertEqual(result.image_base64, "YYYY", "image");
      assertEqual(result.mime_type, "image/png", "mime type");
    },
  );
});

Deno.test("an upstream refusal is quoted rather than flattened", async () => {
  await withFetch(
    () =>
      new Response(
        JSON.stringify({
          error: { message: "Quota exceeded for image generation." },
        }),
        { status: 429, headers: { "content-type": "application/json" } },
      ),
    async () => {
      const error = await asyncRefusalOf(
        () => editImage(payload, routing, "key-1"),
        "quota",
      );
      assertEqual(error.status, 502, "status");
      assertTrue(error.message.includes("429"), "names the status");
      assertTrue(error.message.includes("Quota exceeded"), "names the reason");
    },
  );
});

Deno.test("an output type outside the three allowed is refused", async () => {
  await withFetch(
    () =>
      completion([{ inline_data: { mime_type: "image/gif", data: "GGGG" } }]),
    async () => {
      const error = await asyncRefusalOf(
        () => editImage(payload, routing, "key-1"),
        "gif",
      );
      assertEqual(error.status, 502, "status");
      assertTrue(error.message.includes("image/gif"), "names the type");
    },
  );
});

Deno.test("an oversized image is refused rather than staged", async () => {
  await withFetch(
    () =>
      completion([
        {
          inline_data: { mime_type: "image/png", data: "A".repeat(11_000_000) },
        },
      ]),
    async () => {
      const error = await asyncRefusalOf(
        () => editImage(payload, routing, "key-1"),
        "oversized",
      );
      assertEqual(error.status, 502, "status");
      assertTrue(error.message.includes("too large"), "names the reason");
    },
  );
});

Deno.test("a missing instruction is refused before any request", async () => {
  const error = await asyncRefusalOf(
    () => editImage({ image: payload.image }, routing, "key-1"),
    "no instruction",
  );
  assertEqual(error.status, 400, "status");
});

Deno.test("a URL is not a provider name, and the refusal says what is", () => {
  const error = refusalOf(
    () => providerBaseUrl("https://generativelanguage.googleapis.com"),
    "url",
  );
  assertEqual(error.status, 503, "status");
  for (const name of presetProviderNames) {
    assertTrue(error.message.includes(name), `names ${name}`);
  }
});

Deno.test("a seeded display label is refused too", () => {
  // The value `private.provider_configs` actually held for `ai_image`.
  // `provider_name` is written by a free-text field and rendered as a card
  // title, so a display label reaching the router is the expected failure
  // rather than a hypothetical one.
  const error = refusalOf(() => providerBaseUrl("AI image"), "label");
  assertEqual(error.status, 503, "status");
});

Deno.test("a bare preset name resolves", () => {
  assertEqual(
    providerBaseUrl("google"),
    "https://generativelanguage.googleapis.com/v1beta/openai",
    "preset",
  );
});
