import { HttpError } from "./http.ts";

const mediaSuffixes = [
  ".alicdn.com",
  ".aliexpress-media.com",
];

/// This deployment's own storage hostname, or an empty string.
///
/// Reading the environment can fail — a test runs without `--allow-env`, and
/// a misconfigured value may not parse. Neither says anything about whether a
/// provider host is approved, so the failure resolves to "no storage host of
/// our own" rather than escaping. That is the safe direction: provider images
/// keep working, and a storage address is refused rather than waved through.
///
/// Letting it escape was a real misreport: `probeUrl` catches every throw from
/// here as `host_not_approved`, so a denied environment read would have marked
/// every image in the catalogue as living on an unapproved host.
function storageHostname(): string {
  try {
    const configured = Deno.env.get("SUPABASE_URL");
    return configured ? new URL(configured).hostname : "";
  } catch {
    return "";
  }
}

export function approvedMediaUrl(value: string): URL {
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    throw new HttpError(400, "invalid_media_url", "The media URL is invalid.");
  }

  const supabaseHost = storageHostname();
  const host = url.hostname.toLowerCase();
  const isAllowed = host === supabaseHost ||
    mediaSuffixes.some((suffix) => host.endsWith(suffix));
  if (
    url.protocol !== "https:" ||
    url.username ||
    url.password ||
    url.port ||
    !isAllowed
  ) {
    throw new HttpError(
      400,
      "unsafe_media_url",
      "The media host is not approved.",
    );
  }
  url.hash = "";
  return url;
}

/// Image types this deployment can hand to a provider and store.
///
/// The same three everywhere: what `downloadImage` will accept back, what
/// `ai_image.ts` refuses at the vendor boundary, and what `image-edit` uploads.
const supportedImageTypes = ["image/jpeg", "image/png", "image/webp"];

/// What to ask a media host for.
///
/// Deliberately *only* the types above. AliExpress content-negotiates on this
/// header: asking for `image/avif` — which this once did — makes `ae01.alicdn`
/// answer `content-type: image/avif` for a `.jpg` address, and every AI image
/// edit then failed as "Unsupported image type" on an image that was never
/// unsupported. Never list a type here that is not in [supportedImageTypes].
const acceptImageTypes = supportedImageTypes.join(",");

/// Names the image type from the first bytes of the file.
///
/// A host that answers `application/octet-stream`, or labels a JPEG `image/jpg`
/// — neither is rare on a CDN — is describing the transfer, not the pixels. The
/// signature is the fact, so it decides when the header is not one of the three
/// supported types, and an unrecognised signature is still a refusal.
export function sniffImageType(bytes: Uint8Array): string | null {
  const starts = (...signature: number[]) =>
    signature.every((byte, index) => bytes[index] === byte);
  if (starts(0xff, 0xd8, 0xff)) return "image/jpeg";
  if (starts(0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a)) {
    return "image/png";
  }
  if (
    starts(0x52, 0x49, 0x46, 0x46) && bytes[8] === 0x57 && bytes[9] === 0x45 &&
    bytes[10] === 0x42 && bytes[11] === 0x50
  ) {
    return "image/webp";
  }
  return null;
}

export async function downloadImage(value: string): Promise<{
  bytes: Uint8Array;
  mimeType: string;
}> {
  let url = approvedMediaUrl(value);
  for (let redirect = 0; redirect < 3; redirect += 1) {
    const response = await fetch(url, {
      redirect: "manual",
      headers: { accept: acceptImageTypes },
      signal: AbortSignal.timeout(12_000),
    });
    if (response.status >= 300 && response.status < 400) {
      const location = response.headers.get("location");
      if (!location) {
        throw new HttpError(
          502,
          "media_download_failed",
          "Media redirect failed.",
        );
      }
      url = approvedMediaUrl(new URL(location, url).toString());
      continue;
    }
    if (!response.ok) {
      throw new HttpError(
        502,
        "media_download_failed",
        "Media download failed.",
      );
    }

    const declared = (response.headers.get("content-type") ?? "")
      .split(";")[0]
      .trim()
      .toLowerCase();
    const contentLength = Number(response.headers.get("content-length") ?? "0");
    if (contentLength > 12 * 1024 * 1024) {
      throw new HttpError(413, "media_too_large", "The image is too large.");
    }

    const bytes = new Uint8Array(await response.arrayBuffer());
    if (bytes.length > 12 * 1024 * 1024) {
      throw new HttpError(413, "media_too_large", "The image is too large.");
    }
    // The header leads only when it names one of the three; otherwise the file
    // itself answers. Refusing on the header alone made a correct JPEG served
    // as `image/jpg` or `application/octet-stream` unusable.
    const mimeType = supportedImageTypes.includes(declared)
      ? declared
      : sniffImageType(bytes);
    if (mimeType === null) {
      throw new HttpError(
        415,
        "unsupported_media",
        `Unsupported image type${declared === "" ? "" : ` (${declared})`}.`,
      );
    }
    return { bytes, mimeType };
  }
  throw new HttpError(
    422,
    "redirect_limit",
    "Media redirected too many times.",
  );
}

export function bytesToBase64(bytes: Uint8Array): string {
  let binary = "";
  for (let offset = 0; offset < bytes.length; offset += 32_768) {
    binary += String.fromCharCode(...bytes.subarray(offset, offset + 32_768));
  }
  return btoa(binary);
}

export function base64ToBytes(value: string): Uint8Array {
  let binary: string;
  try {
    binary = atob(value);
  } catch {
    throw new HttpError(
      502,
      "provider_error",
      "The generated image is invalid.",
    );
  }
  if (binary.length > 12 * 1024 * 1024) {
    throw new HttpError(
      502,
      "provider_response_too_large",
      "Image is too large.",
    );
  }
  return Uint8Array.from(binary, (character) => character.charCodeAt(0));
}
