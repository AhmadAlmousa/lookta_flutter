import {
  approvedDestination,
  productIdFromUrl,
  resolveAliExpressUrl,
} from "./aliexpress.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  if (actual !== expected) {
    throw new Error(`${label}: expected ${expected}, got ${actual}`);
  }
}

Deno.test("a curator can import from a regional site", async () => {
  const url = await resolveAliExpressUrl(
    "https://ar.aliexpress.com/item/1005009870146739.html?spm=x#reviews",
  );
  assertEqual(productIdFromUrl(url), "1005009870146739", "identifier");
});

Deno.test("a lookalike host is still refused", async () => {
  for (
    const link of [
      "https://aliexpress.com.example.com/item/1.html",
      "https://notaliexpress.com/item/1.html",
      "http://www.aliexpress.com/item/1.html",
    ]
  ) {
    let raised = false;
    try {
      await resolveAliExpressUrl(link);
    } catch {
      raised = true;
    }
    assertEqual(raised, true, link);
  }
});

Deno.test("a shopper is only ever sent to the listed hosts", () => {
  assertEqual(
    approvedDestination("http://s.click.aliexpress.com/e/_x").protocol,
    "https:",
    "upgraded",
  );
  let raised = false;
  try {
    approvedDestination("https://ar.aliexpress.com/item/1.html");
  } catch {
    raised = true;
  }
  assertEqual(raised, true, "regional site as a destination");
});
