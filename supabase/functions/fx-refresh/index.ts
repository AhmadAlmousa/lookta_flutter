/// Superseded and unscheduled. `public.process_fx_refresh()` now publishes
/// these rates on a pg_cron schedule, because scheduling an Edge Function
/// needs the service key in Vault and this project's Vault is empty. Kept as a
/// manual fallback until the retirement is confirmed; see plan.md decision 18.

import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  requirePost,
} from "../_shared/http.ts";

import { quotesFromUsd, usdPegs } from "./quotes.ts";

/// Currencies quoted by frankfurter.dev (ECB reference rates, no API key).
const floatingCurrencies = ["EUR", "GBP"];

const frankfurterEndpoint = "https://api.frankfurter.dev/v1/latest";

/// Reads `{ rates: { EUR: 0.92, ... } }` as units per 1 USD.
async function usdReferenceRates(): Promise<Record<string, number>> {
  const url = new URL(frankfurterEndpoint);
  url.searchParams.set("base", "USD");
  url.searchParams.set("symbols", floatingCurrencies.join(","));

  const response = await fetch(url, {
    headers: { accept: "application/json" },
    signal: AbortSignal.timeout(10_000),
  });
  if (!response.ok) {
    throw new HttpError(502, "provider_error", "The FX provider failed.");
  }

  const payload: unknown = await response.json();
  if (!payload || typeof payload !== "object" || Array.isArray(payload)) {
    throw new HttpError(
      502,
      "provider_error",
      "The FX provider returned invalid rates.",
    );
  }
  const rates = (payload as Record<string, unknown>)["rates"];
  if (!rates || typeof rates !== "object" || Array.isArray(rates)) {
    throw new HttpError(
      502,
      "provider_error",
      "The FX provider returned invalid rates.",
    );
  }

  const usable: Record<string, number> = {};
  for (const [currency, rate] of Object.entries(rates)) {
    if (
      floatingCurrencies.includes(currency) && typeof rate === "number" &&
      Number.isFinite(rate) && rate > 0
    ) {
      usable[currency] = rate;
    }
  }
  return usable;
}

export default {
  fetch: withSupabase<Database>(
    { auth: "secret" },
    async (request, context) => {
      try {
        requirePost(request);

        // Reference rates are optional: a frankfurter outage must never leave
        // the GCC markets — the app's primary audience — without conversions.
        let referenceRates: Record<string, number> = {};
        let referenceError: string | undefined;
        try {
          referenceRates = await usdReferenceRates();
        } catch (error) {
          referenceError = error instanceof HttpError
            ? error.code
            : "provider_error";
          console.error("FX reference rates unavailable", referenceError);
        }
        const observedAt = new Date().toISOString();
        const expiresAt = new Date(Date.now() + 26 * 60 * 60 * 1_000)
          .toISOString();
        const bases = ["USD", ...Object.keys(usdPegs), ...floatingCurrencies];
        const rows = bases.flatMap((base) =>
          quotesFromUsd(referenceRates, base).map((quote) => ({
            base_currency: base,
            quote_currency: quote.currency,
            rate: quote.rate,
            source_name: quote.source,
            observed_at: observedAt,
            expires_at: expiresAt,
          }))
        );

        const { error } = await context.supabaseAdmin
          .from("fx_rates")
          .upsert(rows, { onConflict: "base_currency,quote_currency" });
        if (error) throw error;

        return noStore({
          updated: rows.length,
          observed_at: observedAt,
          reference_rates_error: referenceError ?? null,
        });
      } catch (error) {
        return errorResponse(error);
      }
    },
  ),
};
