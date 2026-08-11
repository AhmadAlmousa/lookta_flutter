import { approvedMediaUrl, sniffImageType } from "./media.ts";

/// The provider allowlist must not depend on reading the environment.
///
/// `SUPABASE_URL` names this deployment's own storage host, which is one
/// extra approved host — not a precondition for the provider list. When the
/// read fails, as it does under a test with no `--allow-env`, a provider
/// address still has to resolve: `media-health` reports every throw from here
/// as `host_not_approved`, so letting the failure escape marked the whole
/// catalogue as unapproved.
Deno.test("a provider host is approved without reading the environment", () => {
  const url = approvedMediaUrl("https://ae01.alicdn.com/kf/a.jpg");
  if (url.hostname !== "ae01.alicdn.com") {
    throw new Error(`Expected the CDN host, got ${url.hostname}`);
  }
});

Deno.test("an unapproved host is still refused", () => {
  const refused = [
    "http://ae01.alicdn.com/kf/a.jpg",
    "https://evil.example/a.jpg",
    "https://ae01.alicdn.com.evil.example/a.jpg",
    "https://user:pass@ae01.alicdn.com/a.jpg",
    "https://ae01.alicdn.com:8443/a.jpg",
  ];
  for (const candidate of refused) {
    let threw = false;
    try {
      approvedMediaUrl(candidate);
    } catch {
      threw = true;
    }
    if (!threw) {
      throw new Error(`Expected a refusal for ${candidate}`);
    }
  }
});

Deno.test("the fragment is dropped so a probe cannot be redirected", () => {
  const url = approvedMediaUrl("https://ae01.alicdn.com/kf/a.jpg#anything");
  if (url.hash !== "") {
    throw new Error(`Expected no fragment, got ${url.hash}`);
  }
});

/// A CDN that mislabels the transfer must not cost a curator the edit.
///
/// `ae01.alicdn.com` answers `image/jpg` and `application/octet-stream` for
/// perfectly ordinary photographs, and the header used to be the only thing
/// consulted — which is how "Unsupported image type" came to refuse a JPEG.
Deno.test("the file's own signature names the type", () => {
  const cases: [string, number[]][] = [
    ["image/jpeg", [0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10]],
    ["image/png", [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00]],
    [
      "image/webp",
      [
        0x52,
        0x49,
        0x46,
        0x46,
        0x24,
        0x00,
        0x00,
        0x00,
        0x57,
        0x45,
        0x42,
        0x50,
      ],
    ],
  ];
  for (const [expected, bytes] of cases) {
    const sniffed = sniffImageType(new Uint8Array(bytes));
    if (sniffed !== expected) {
      throw new Error(`Expected ${expected}, got ${sniffed}`);
    }
  }
});

Deno.test("a file that is not one of the three is still refused", () => {
  // The AVIF signature: a real image, and one nothing downstream accepts.
  const avif = new Uint8Array([
    0x00,
    0x00,
    0x00,
    0x20,
    0x66,
    0x74,
    0x79,
    0x70,
    0x61,
    0x76,
    0x69,
    0x66,
  ]);
  if (sniffImageType(avif) !== null) {
    throw new Error("Expected an unrecognised signature to be refused");
  }
});
