/// Translation through Azure Translator.
///
/// Machine translation rather than a language model, because the `translation`
/// function's job is field-by-field catalogue copy: it is cheaper, faster, and
/// deterministic, and the project has held Azure credentials since 26 July that
/// no code had ever read.
import { HttpError } from "./http.ts";

/// Every string inside [value], in a stable order.
///
/// Structure is walked rather than flattened so a translated reply can be
/// rebuilt in the caller's own shape: `pros`, `cons` and `use_cases` are arrays
/// of strings, and the rest are plain fields.
export function collectStrings(value: unknown, into: string[] = []): string[] {
  if (typeof value === "string") {
    into.push(value);
  } else if (Array.isArray(value)) {
    for (const item of value) collectStrings(item, into);
  } else if (value && typeof value === "object") {
    for (const item of Object.values(value)) collectStrings(item, into);
  }
  return into;
}

/// Rebuilds [value] with each string replaced by the next of [replacements].
///
/// Walks in exactly the order [collectStrings] produced, so the two stay in
/// step without carrying paths around.
export function applyStrings(
  value: unknown,
  replacements: string[],
  cursor = { index: 0 },
): unknown {
  if (typeof value === "string") {
    return replacements[cursor.index++] ?? value;
  }
  if (Array.isArray(value)) {
    return value.map((item) => applyStrings(item, replacements, cursor));
  }
  if (value && typeof value === "object") {
    return Object.fromEntries(
      Object.entries(value).map((
        [key, item],
      ) => [key, applyStrings(item, replacements, cursor)]),
    );
  }
  return value;
}

/// Azure accepts at most 100 elements in one request.
const batchSize = 100;

async function translateBatch(
  texts: string[],
  target: string,
  source: string | null,
  apiKey: string | null,
): Promise<string[]> {
  const endpoint = Deno.env.get("AZURE_TRANSLATOR_ENDPOINT");
  const key = apiKey ?? Deno.env.get("AZURE_TRANSLATOR_KEY");
  const region = Deno.env.get("AZURE_TRANSLATOR_REGION");
  if (!endpoint || !key) {
    throw new HttpError(
      503,
      "provider_not_configured",
      "Azure Translator is not configured.",
    );
  }

  const url = new URL("/translate", endpoint.replace(/\/+$/, ""));
  url.searchParams.set("api-version", "3.0");
  url.searchParams.set("to", target);
  // "auto" is Lookta's word for "let the service decide"; Azure expresses that
  // by the parameter being absent rather than by a value.
  if (source && source !== "auto") {
    url.searchParams.set("from", source);
  }

  const headers: Record<string, string> = {
    "Ocp-Apim-Subscription-Key": key,
    "content-type": "application/json",
  };
  if (region) {
    headers["Ocp-Apim-Subscription-Region"] = region;
  }

  const response = await fetch(url, {
    method: "POST",
    headers,
    body: JSON.stringify(texts.map((text) => ({ Text: text }))),
    signal: AbortSignal.timeout(25_000),
  });
  if (!response.ok) {
    console.error("azure translate failed", response.status);
    throw new HttpError(
      502,
      "provider_error",
      "The translation provider refused the request.",
    );
  }

  const payload = await response.json() as {
    translations?: { text?: string }[];
  }[];
  return payload.map((item, index) =>
    item.translations?.[0]?.text ?? texts[index]
  );
}

/// Translates every string in the request's `content`, keeping its shape.
///
/// [apiKey] is what an administrator pasted on `/admin/ai`, falling back to the
/// deployment secret. Azure has no model to choose, so the provider and model
/// fields on that row do not apply to this route.
export async function translateContent(
  body: Record<string, unknown>,
  apiKey: string | null,
): Promise<Record<string, unknown>> {
  const target = typeof body.target_language === "string"
    ? body.target_language
    : "";
  if (!target) {
    throw new HttpError(
      400,
      "invalid_input",
      "A target language is required.",
    );
  }
  const source = typeof body.source_language === "string"
    ? body.source_language
    : null;

  const content = body.content;
  const texts = collectStrings(content);
  if (texts.length === 0) {
    return { content: content ?? {} };
  }

  const translated: string[] = [];
  for (let start = 0; start < texts.length; start += batchSize) {
    translated.push(
      ...await translateBatch(
        texts.slice(start, start + batchSize),
        target,
        source,
        apiKey,
      ),
    );
  }
  return {
    content: applyStrings(content, translated) as Record<string, unknown>,
  };
}
