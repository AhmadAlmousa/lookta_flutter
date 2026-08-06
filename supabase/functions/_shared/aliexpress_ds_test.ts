import {
  authorizationCodeFrom,
  grantFromTokenReply,
  isCountryRefusal,
  signatureBase,
} from "./aliexpress_ds.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

// The difference between the two interface families is the whole reason this
// signer exists separately from the affiliate one, so it is what gets tested.
Deno.test("a business call sorts its parameters and prefixes nothing", () => {
  const base = signatureBase({
    method: "aliexpress.ds.product.get",
    app_key: "123",
    product_id: "999",
    sign: "ignored",
  });
  assertEqual(
    base,
    "app_key123methodaliexpress.ds.product.getproduct_id999",
    "business base",
  );
});

Deno.test("a system call prepends its API path", () => {
  const base = signatureBase(
    { app_key: "123", refresh_token: "abc" },
    "/auth/token/refresh",
  );
  assertEqual(base, "/auth/token/refreshapp_key123refresh_tokenabc", "base");
});

Deno.test("empty values are left out of the signature", () => {
  assertEqual(
    signatureBase({ app_key: "1", target_language: "" }),
    "app_key1",
    "base",
  );
});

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

Deno.test("only a country refusal reads as an answer about the product", () => {
  assertEqual(
    isCountryRefusal("Item is not allowed to this country"),
    true,
    "documented refusal",
  );
  assertEqual(isCountryRefusal("ITEM_ID_NOT_FOUND"), true, "missing item");
  assertEqual(isCountryRefusal("System Error"), false, "outage");
  assertEqual(isCountryRefusal("InsufficientPermission"), false, "permission");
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
