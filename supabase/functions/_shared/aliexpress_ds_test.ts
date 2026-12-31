import type { SupabaseClient } from "@supabase/supabase-js";

import {
  authorizationCodeFrom,
  grantFromTokenReply,
  readDsProduct,
} from "./aliexpress_ds.ts";
import type { Database } from "./database.types.ts";
import { stubEnvironment } from "./env.ts";
import product from "./fixtures/ds_product.json" with { type: "json" };

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

Deno.test("a token reply prefers absolute expiry over relative", () => {
  const grant = grantFromTokenReply({
    access_token: "A",
    refresh_token: "R",
    expires_in: 86400,
    expire_time: 1_800_000_000_000,
    refresh_expires_in: 172800,
    account: "ops@example.com",
  }, 1_000_000_000_000);
  assertEqual(grant.accessExpiresAt, "2027-01-15T08:00:00.000Z", "access");
  assertEqual(grant.account, "ops@example.com", "account");
});

Deno.test("relative lifetimes are used when no absolute time is given", () => {
  const grant = grantFromTokenReply({
    access_token: "A",
    refresh_token: "R",
    expires_in: 60,
    refresh_expires_in: 120,
  }, 1_000_000_000_000);
  assertEqual(grant.accessExpiresAt, "2001-09-09T01:47:40.000Z", "access");
  assertEqual(grant.refreshExpiresAt, "2001-09-09T01:48:40.000Z", "refresh");
});

// Whether the provider rotates the refresh token is unknown until the first
// live grant, so both outcomes must store without a code change.
Deno.test("whatever refresh token comes back is the one stored", () => {
  const rotated = grantFromTokenReply({
    access_token: "A2",
    refresh_token: "R2",
    expires_in: 60,
  });
  assertEqual(rotated.tokens.refresh_token, "R2", "rotated");

  const unchanged = grantFromTokenReply({
    access_token: "A2",
    refresh_token: "R1",
    expires_in: 60,
  });
  assertEqual(unchanged.tokens.refresh_token, "R1", "unchanged");
});

Deno.test("a reply without both tokens is refused", () => {
  let raised = false;
  try {
    grantFromTokenReply({ access_token: "A", expires_in: 60 });
  } catch {
    raised = true;
  }
  assertEqual(raised, true, "refusal");
});

Deno.test("a pasted redirect URL yields its code, not the whole address", () => {
  // What an operator actually has in the clipboard is the address bar of the
  // page AliExpress redirected them to.
  assertEqual(
    authorizationCodeFrom(
      "https://lookta.almou.sa/callback?code=3_5000_abcdef&state=x",
    ),
    "3_5000_abcdef",
    "extracted",
  );
});

Deno.test("a bare code is passed through untouched", () => {
  assertEqual(
    authorizationCodeFrom("  3_5000_abcdef "),
    "3_5000_abcdef",
    "bare",
  );
});

Deno.test("an unparseable paste is handed on rather than swallowed", () => {
  // Better for AliExpress to refuse a wrong code with its own message than for
  // this to guess and report nothing.
  assertEqual(authorizationCodeFrom("https://"), "https://", "unparseable");
});

/// Reads one product against a stored grant that is about to lapse, with the
/// refresh refused, and returns the token each business call was signed with.
///
/// `stored` is what `read_provider_grant` answers, first and then afterwards.
async function tokensUsed(stored: [string, string]): Promise<string[]> {
  const soon = new Date(Date.now() + 60_000).toISOString();
  let reads = 0;
  const client = {
    rpc: () => {
      const token = stored[Math.min(reads, 1)];
      reads += 1;
      return Promise.resolve({
        data: {
          tokens: { access_token: token, refresh_token: `refresh-${token}` },
          access_expires_at: soon,
          refresh_expires_at: soon,
        },
        error: null,
      });
    },
  } as unknown as SupabaseClient<Database>;

  const restore = stubEnvironment({
    ALIEXPRESS_DS_APP_KEY: "123",
    ALIEXPRESS_DS_APP_SECRET: "secret",
  });
  const originalFetch = globalThis.fetch;
  const used: string[] = [];
  globalThis.fetch = (input, init) => {
    if (String(input).includes("/auth/token/refresh")) {
      return Promise.resolve(
        Response.json({ code: "IllegalRefreshToken", message: "spent" }),
      );
    }
    const sent = init?.body as URLSearchParams;
    used.push(sent.get("access_token") ?? "none");
    if (sent.get("remove_personal_benefit") !== "true") {
      throw new Error("a published price must not include personal offers");
    }
    return Promise.resolve(Response.json(product.simplified));
  };
  try {
    await readDsProduct(client, {
      productId: "1",
      country: "SA",
      currency: "USD",
      language: "EN",
    });
    return used;
  } finally {
    globalThis.fetch = originalFetch;
    restore();
  }
}

Deno.test("losing a refresh race uses the grant the winner stored", async () => {
  assertEqual(await tokensUsed(["old", "new"]), ["new"], "token");
});

Deno.test("a failed refresh still serves the token that has time left", async () => {
  assertEqual(await tokensUsed(["old", "old"]), ["old"], "token");
});
