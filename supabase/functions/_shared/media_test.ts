import { approvedMediaUrl } from "./media.ts";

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
