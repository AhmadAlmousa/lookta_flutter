import { quotesFromUsd } from "./quotes.ts";

// Plain assertions keep this test inside the frozen dependency lock: adding an
// assertion library would mean a new lockfile entry for six comparisons.
function assertClose(actual: number, expected: number, label: string): void {
  if (Math.abs(actual - expected) > 1e-12) {
    throw new Error(`${label}: expected ${expected}, got ${actual}`);
  }
}

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

function rateFor(currency: string, reference: Record<string, number> = {}) {
  const quote = quotesFromUsd(reference).find((q) => q.currency === currency);
  if (!quote) throw new Error(`No quote for ${currency}`);
  return quote;
}

Deno.test("SAR converts to USD at the published peg", () => {
  // One riyal buys 1/3.75 dollars, because the peg is 3.75 riyal per dollar.
  assertClose(rateFor("USD").rate, 1 / 3.75, "SAR to USD");
});

Deno.test("GCC cross-rates follow from their dollar pegs", () => {
  assertClose(rateFor("AED").rate, 3.6725 / 3.75, "SAR to AED");
  assertClose(rateFor("QAR").rate, 3.64 / 3.75, "SAR to QAR");
  assertClose(rateFor("OMR").rate, 0.384497 / 3.75, "SAR to OMR");
  assertClose(rateFor("BHD").rate, 0.376 / 3.75, "SAR to BHD");
});

Deno.test("the base currency is never quoted against itself", () => {
  const selfQuotes = quotesFromUsd({}).filter((q) => q.currency === "SAR");
  assertEqual(selfQuotes.length, 0, "SAR self-quote count");
});

Deno.test("KWD is never quoted, because its basket peg is not a constant", () => {
  const currencies = quotesFromUsd({ EUR: 0.92 }).map((q) => q.currency);
  assertEqual(currencies.includes("KWD"), false, "KWD present");
});

Deno.test("reference rates convert through the same base", () => {
  const quote = rateFor("EUR", { EUR: 0.92 });
  assertClose(quote.rate, 0.92 / 3.75, "SAR to EUR");
  assertEqual(quote.source, "frankfurter.dev", "EUR source");
});

Deno.test("USD-priced products convert into the display currency", () => {
  // AliExpress cannot quote SAR, so products are stored in USD and the
  // USD-based row is what the read models actually join against.
  const quote = quotesFromUsd({}, "USD").find((q) => q.currency === "SAR");
  if (!quote) throw new Error("No USD to SAR quote");
  assertClose(quote.rate, 3.75, "USD to SAR");
});

Deno.test("a provider outage still yields every pegged currency", () => {
  // With no reference rates the GCC markets and USD must still convert.
  const currencies = quotesFromUsd({}).map((quote) => quote.currency).sort();
  assertEqual(currencies, ["AED", "BHD", "OMR", "QAR", "USD"], "pegged set");
});
