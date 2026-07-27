import { testables } from "./index.ts";

const { probeUrl, mapBounded, hostOf } = testables;

const originalFetch = globalThis.fetch;

/// Replies to every probe from [replies], keyed by request method, and records
/// which methods were actually attempted.
function stubFetch(
  replies: Partial<Record<"HEAD" | "GET", Response | "network_error">>,
): { attempts: string[] } {
  const attempts: string[] = [];
  globalThis.fetch = ((input: URL | RequestInfo, init?: RequestInit) => {
    const method = (init?.method ?? "GET") as "HEAD" | "GET";
    attempts.push(`${method} ${input.toString()}`);
    const reply = replies[method];
    if (reply === undefined) {
      throw new Error(`Unexpected ${method}`);
    }
    if (reply === "network_error") throw new TypeError("network");
    return Promise.resolve(reply.clone());
  }) as typeof fetch;
  return { attempts };
}

function restoreFetch() {
  globalThis.fetch = originalFetch;
}

Deno.test("a 200 on an approved host is healthy", async () => {
  stubFetch({ HEAD: new Response(null, { status: 200 }) });
  try {
    const probe = await probeUrl("https://ae01.alicdn.com/kf/a.jpg");
    if (probe.health !== "healthy" || probe.httpStatus !== 200) {
      throw new Error(`Expected healthy, got ${JSON.stringify(probe)}`);
    }
  } finally {
    restoreFetch();
  }
});

Deno.test("a 404 is missing and a 500 is only needs_review", async () => {
  stubFetch({ HEAD: new Response(null, { status: 404 }) });
  try {
    const gone = await probeUrl("https://ae01.alicdn.com/kf/a.jpg");
    if (gone.health !== "missing") {
      throw new Error(`Expected missing, got ${gone.health}`);
    }
  } finally {
    restoreFetch();
  }

  stubFetch({ HEAD: new Response(null, { status: 500 }) });
  try {
    const unclear = await probeUrl("https://ae01.alicdn.com/kf/a.jpg");
    // The safety rule: only a definite 404/410 may ever be removed.
    if (unclear.health !== "needs_review") {
      throw new Error(`Expected needs_review, got ${unclear.health}`);
    }
  } finally {
    restoreFetch();
  }
});

Deno.test("a refused HEAD falls back to a ranged GET", async () => {
  const stub = stubFetch({
    HEAD: new Response(null, { status: 405 }),
    GET: new Response(null, { status: 206 }),
  });
  try {
    const probe = await probeUrl("https://ae01.alicdn.com/kf/a.jpg");
    if (probe.health !== "healthy") {
      throw new Error(`Expected healthy, got ${JSON.stringify(probe)}`);
    }
    if (stub.attempts.length !== 2 || !stub.attempts[1].startsWith("GET ")) {
      throw new Error(`Expected a GET fallback, got ${stub.attempts}`);
    }
  } finally {
    restoreFetch();
  }
});

Deno.test("an unreachable host is never reported as missing", async () => {
  stubFetch({ HEAD: "network_error" });
  try {
    const probe = await probeUrl("https://ae01.alicdn.com/kf/a.jpg");
    if (probe.health !== "needs_review" || probe.reason !== "unreachable") {
      throw new Error(`Expected unreachable, got ${JSON.stringify(probe)}`);
    }
  } finally {
    restoreFetch();
  }
});

Deno.test("an unapproved host is reviewed, never probed", async () => {
  const stub = stubFetch({});
  try {
    const probe = await probeUrl("https://untrusted.test/kf/a.jpg");
    if (probe.health !== "needs_review") {
      throw new Error(`Expected needs_review, got ${probe.health}`);
    }
    if (stub.attempts.length !== 0) {
      throw new Error(`Expected no request, got ${stub.attempts}`);
    }
  } finally {
    restoreFetch();
  }
});

Deno.test("bounded mapping preserves input order", async () => {
  const input = Array.from({ length: 15 }, (_, index) => index);
  const output = await mapBounded(input, (value) => Promise.resolve(value * 2));
  if (output.join(",") !== input.map((value) => value * 2).join(",")) {
    throw new Error(`Order was not preserved: ${output}`);
  }
});

Deno.test("host is read for display and tolerates a broken reference", () => {
  if (hostOf("https://ae01.alicdn.com/kf/a.jpg") !== "ae01.alicdn.com") {
    throw new Error("Expected the CDN host.");
  }
  if (hostOf("not a url") !== null || hostOf(null) !== null) {
    throw new Error("Expected null for an unreadable reference.");
  }
});
