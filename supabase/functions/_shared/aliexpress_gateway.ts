import { HttpError } from "./http.ts";

/// The one implementation of AliExpress's request protocol.
///
/// Lookta holds two AliExpress applications (decision 26) and they speak the
/// same protocol, so signing, posting and reading a refusal live here once.
/// `aliexpress.ts` and `aliexpress_ds.ts` supply only what differs: which key
/// pair signs, and whether an access token travels with the call. The
/// behaviour follows `TopExecutor` and `IopUtils` in the official Java SDK
/// (`aliexpress_open_platform_reference/sdk/`).

const gatewayHosts = new Set([
  "api-sg.aliexpress.com",
  "api.aliexpress.com",
]);

/// Parses a configured gateway address, refusing any host but AliExpress's.
///
/// The address comes from a deployment secret and every request to it is
/// signed with an application secret, so a typo must fail here rather than
/// send signed traffic somewhere else.
export function approvedGateway(value: string): URL {
  const url = new URL(value);
  if (
    url.protocol !== "https:" ||
    url.username ||
    url.password ||
    url.port ||
    !gatewayHosts.has(url.hostname.toLowerCase())
  ) {
    throw new HttpError(
      500,
      "provider_misconfigured",
      "The configured AliExpress API endpoint is not approved.",
    );
  }
  return url;
}

async function hmacSha256Hex(secret: string, message: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "HMAC",
    key,
    new TextEncoder().encode(message),
  );
  return Array.from(new Uint8Array(signature))
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("")
    .toUpperCase();
}

/// Builds the string the gateway signs.
///
/// The signature-algorithm guide states the one difference between the two
/// interface families, and it is easy to miss because both otherwise look
/// identical:
///
/// - a **business** interface (`aliexpress.*`) passes `method` as an ordinary
///   sorted parameter and prefixes nothing;
/// - a **system** interface (`/auth/token/create`, `/auth/token/refresh`)
///   passes no `method` at all and **prepends its API path** to the
///   concatenation.
///
/// Signing a token call the business way fails as an opaque signature
/// rejection rather than as anything that names the cause, which is why this
/// takes the path explicitly instead of inferring it.
///
/// Names sort by code unit and blank values are skipped, whitespace-only ones
/// included, because that is what the SDK signs. A language-aware sort agrees
/// for every parameter sent today and would stop agreeing at the first
/// upper-case one.
export function signatureBase(
  parameters: Record<string, string>,
  apiPath?: string,
): string {
  const sorted = Object.keys(parameters)
    .filter((key) => key !== "sign" && parameters[key].trim() !== "")
    .sort((left, right) => (left < right ? -1 : left > right ? 1 : 0))
    .map((key) => `${key}${parameters[key]}`)
    .join("");
  return `${apiPath ?? ""}${sorted}`;
}

/// Returns [parameters] with their `sign` added.
export async function signed(
  parameters: Record<string, string>,
  appSecret: string,
  apiPath?: string,
): Promise<Record<string, string>> {
  const signature = await hmacSha256Hex(
    appSecret,
    signatureBase(parameters, apiPath),
  );
  return { ...parameters, sign: signature };
}

/// Keeps an integer too large for a JavaScript number as its original digits.
///
/// Order and option identifiers are sixteen digits and more, and `JSON.parse`
/// silently rounds past 2^53, which turns one order's identifier into
/// another's. `context.source` is the digits as they were sent. A runtime
/// without it keeps the rounded number, as before.
function keepLargeIntegers(
  _key: string,
  value: unknown,
  context?: { source?: string },
): unknown {
  return typeof value === "number" && Number.isInteger(value) &&
      !Number.isSafeInteger(value) && /^-?\d+$/.test(context?.source ?? "")
    ? context?.source
    : value;
}

/// Parses a provider reply without losing the digits of a long identifier.
export function parseReply(text: string): unknown {
  return JSON.parse(text, keepLargeIntegers);
}

/// Posts a signed form and returns the JSON object it answers with.
export async function postForm(
  endpoint: string | URL,
  parameters: Record<string, string>,
): Promise<Record<string, unknown>> {
  const response = await fetch(endpoint, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams(parameters),
    signal: AbortSignal.timeout(15_000),
  });
  if (!response.ok) {
    throw new HttpError(
      502,
      "provider_error",
      "AliExpress rejected the request.",
    );
  }
  let value: unknown;
  try {
    value = parseReply(await response.text());
  } catch {
    value = null;
  }
  const reply = objectFrom(value);
  if (reply === null) {
    throw new HttpError(
      502,
      "provider_error",
      "AliExpress returned invalid data.",
    );
  }
  return reply;
}

function objectFrom(value: unknown): Record<string, unknown> | null {
  return value && typeof value === "object" && !Array.isArray(value)
    ? value as Record<string, unknown>
    : null;
}

/// Unwraps the single `<method>_response` envelope, where there is one.
///
/// `simplify=true` removes it, so every live reply now arrives bare. Stored
/// evidence and the documentation's own samples still carry it.
export function providerPayload(
  result: Record<string, unknown>,
): Record<string, unknown> {
  const keys = Object.keys(result);
  if (keys.length === 1 && keys[0].endsWith("_response")) {
    return objectFrom(result[keys[0]]) ?? result;
  }
  return result;
}

/// Reads a provider list in either of its two shapes.
///
/// `simplify=true` answers the documented plain array. Without it the gateway
/// wraps every array in an object named after the element type,
/// `{ ae_item_sku_info_d_t_o: [...] }`, whose spelling varies by method, so
/// whichever value is an array is taken rather than a name.
export function listFrom(value: unknown): unknown[] {
  if (Array.isArray(value)) return value;
  const wrapped = objectFrom(value);
  return wrapped === null
    ? []
    : Object.values(wrapped).find(Array.isArray) ?? [];
}

/// Returns the first value found under any of `keys`, at any depth.
///
/// The unsimplified `productdetail.get` payload nests the record seven levels
/// down (`<method>_response.resp_result.result.products.product[0]`), so the
/// scan must reach that far and not assume a shape.
export function findProviderValue(
  value: unknown,
  keys: readonly string[],
  depth = 0,
): unknown {
  if (depth > 8 || !value || typeof value !== "object") return undefined;
  if (Array.isArray(value)) {
    for (const item of value.slice(0, 20)) {
      const found = findProviderValue(item, keys, depth + 1);
      if (found !== undefined) return found;
    }
    return undefined;
  }

  const record = value as Record<string, unknown>;
  for (const key of keys) {
    if (record[key] !== undefined) return record[key];
  }
  for (const child of Object.values(record).slice(0, 40)) {
    const found = findProviderValue(child, keys, depth + 1);
    if (found !== undefined) return found;
  }
  return undefined;
}

/// Why AliExpress refused a call, in the terms a caller can act on.
///
/// `not_sold_here` and `not_found` are answers about a product. Everything
/// else is a fault, and must never be shown as an answer: reporting an outage
/// as "not sold here" would quietly withdraw a catalogue.
export type RefusalKind =
  | "throttled"
  | "permission"
  | "token"
  | "not_sold_here"
  | "not_found"
  | "other";

/// A call AliExpress answered with a refusal, whatever form it took.
export class ProviderRefusal extends HttpError {
  constructor(
    readonly kind: RefusalKind,
    readonly providerCode: string,
    readonly providerMessage: string,
    readonly requestId: string | null,
  ) {
    super(
      502,
      "provider_error",
      providerMessage === ""
        ? "AliExpress rejected the request."
        : `AliExpress rejected the request: ${providerMessage}`,
    );
  }
}

/// Matched on code and message together, because the four refusal forms put
/// the telling word in different places and only the text is documented for
/// some of them.
function refusalKind(code: string, message: string): RefusalKind {
  const text = `${code} ${message}`.toLowerCase();
  // Freight also limits a single product, apart from the published calls per
  // second. Our first quote in over an hour has met it.
  if (/apicalllimit|frequency exceeds|rate_limit/.test(text)) {
    return "throttled";
  }
  if (
    /not allowed to this country|delivery_not_available_to_your_address/
      .test(text)
  ) return "not_sold_here";
  if (/item_id_not_found/.test(text)) return "not_found";
  if (/access_?token|session/.test(text)) return "token";
  if (/permission/.test(text)) return "permission";
  return "other";
}

function textFrom(value: unknown): string {
  return typeof value === "string"
    ? value.trim()
    : typeof value === "number"
    ? String(value)
    : "";
}

/// Reads the refusal out of a reply, or null when the call was answered.
///
/// The gateway answers HTTP 200 whether or not it did what was asked, and
/// says so in a different place depending on the method:
///
/// - `error_response`, when the gateway itself refused;
/// - `resp_result.resp_code`, on the affiliate methods, where 200 is success
///   and 405 "The result is empty" is success with nothing in it. A malformed
///   request answers `resp_result: {}` with no code at all;
/// - `rsp_code`, on `ds.product.get`;
/// - `result.success: false`, on `ds.freight.query`.
///
/// Reading only the first, as both clients once did, turns the others into
/// an empty payload, which every caller takes to mean the product is gone.
export function refusalFrom(
  result: Record<string, unknown>,
): ProviderRefusal | null {
  const payload = providerPayload(result);
  const refusal = (code: unknown, message: unknown, requestId: unknown) => {
    const providerCode = textFrom(code);
    const providerMessage = textFrom(message);
    return new ProviderRefusal(
      refusalKind(providerCode, providerMessage),
      providerCode,
      providerMessage,
      textFrom(requestId) || null,
    );
  };

  const failure = objectFrom(result["error_response"]);
  if (failure !== null) {
    const subCode = textFrom(failure["sub_code"]);
    const subMessage = textFrom(failure["sub_msg"]);
    return refusal(
      [textFrom(failure["code"]), subCode].filter(Boolean).join("/"),
      [textFrom(failure["msg"]), subMessage].filter(Boolean).join(" "),
      failure["request_id"],
    );
  }

  const requestId = payload["request_id"];
  const affiliate = objectFrom(payload["resp_result"]);
  if (affiliate !== null) {
    const code = textFrom(affiliate["resp_code"]);
    const message = textFrom(affiliate["resp_msg"]);
    const isEmptyResult = code === "405" && /result is empty/i.test(message);
    const isAnswered = code === "200" || isEmptyResult ||
      (code === "" && affiliate["result"] !== undefined);
    return isAnswered ? null : refusal(
      code || "no_resp_code",
      message || "The reply carried no result.",
      requestId,
    );
  }

  const envelopeCode = textFrom(payload["rsp_code"]);
  if (envelopeCode !== "" && envelopeCode !== "200") {
    return refusal(envelopeCode, payload["rsp_msg"], requestId);
  }

  const inner = objectFrom(payload["result"]);
  if (inner?.["success"] === false || inner?.["success"] === "false") {
    return refusal(inner["code"], inner["msg"], requestId);
  }

  // The SDK also accepts a refusal with no `error_response` around it.
  const bareCode = textFrom(payload["code"]);
  return bareCode !== "" && bareCode !== "0" && payload["result"] === undefined
    ? refusal(bareCode, payload["message"] ?? payload["msg"], requestId)
    : null;
}

/// One call to a business method on the `/sync` gateway.
export interface BusinessCall {
  endpoint: string | URL;
  appKey: string;
  appSecret: string;
  method: string;
  parameters: Record<string, string>;
  /// The Dropshipping grant. Affiliate methods take none.
  accessToken?: string;
}

function pause(milliseconds: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, milliseconds));
}

/// Calls a business method and returns its reply, or throws why it was refused.
///
/// A throttled call is retried once. The provider's ban lasts one second and
/// its own guidance is to sleep one to two and ask again, so the wait is
/// spread across that range to keep callers refused together from returning
/// together. Nothing else is retried: a missing permission or an unknown
/// product answers the same however often it is asked.
export async function callBusiness(
  call: BusinessCall,
  wait: (milliseconds: number) => Promise<void> = pause,
): Promise<Record<string, unknown>> {
  for (let attempt = 1;; attempt += 1) {
    const reply = await postForm(
      call.endpoint,
      await signed({
        ...call.parameters,
        ...(call.accessToken === undefined
          ? {}
          : { access_token: call.accessToken }),
        app_key: call.appKey,
        format: "json",
        method: call.method,
        sign_method: "sha256",
        // Asks for the documented reply shape. Without it every list arrives
        // wrapped in an object, which is what the SDK avoids by sending this
        // on every call.
        simplify: "true",
        // Epoch milliseconds, as the SDK sends. Part of the signature, so a
        // retry signs again.
        timestamp: Date.now().toString(),
        v: "2.0",
      }, call.appSecret),
    );
    const refusal = refusalFrom(reply);
    if (refusal === null) return reply;

    // `request_id` is what AliExpress support asks for first.
    console.error(
      "AliExpress refused the call",
      call.method,
      refusal.kind,
      refusal.providerCode,
      refusal.providerMessage,
      refusal.requestId,
    );
    if (refusal.kind !== "throttled" || attempt > 1) throw refusal;
    await wait(1_000 + Math.random() * 1_000);
  }
}
