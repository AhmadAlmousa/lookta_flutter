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

/// Units of each currency per 1 USD, fixed by the issuing central bank.
///
/// These are hard pegs, not estimates: SAR has been 3.75/USD since 1986 (SAMA),
/// AED 3.6725 since 1997 (CBUAE), QAR 3.64 (QCB), OMR 0.384497 (CBO) and BHD
/// 0.376 (CBB). Deriving them from a USD base is therefore exact.
///
/// KWD is deliberately absent. Kuwait pegs the dinar to an undisclosed
/// currency basket rather than to the dollar, so its rate drifts daily and
/// cannot be represented as a constant here.
/// ponytail: add KWD only alongside a basket-rate feed, never as a constant.
const usdPegs: Record<string, number> = {
  SAR: 3.75,
  AED: 3.6725,
  QAR: 3.64,
  OMR: 0.384497,
  BHD: 0.376,
};

/// Currencies quoted by frankfurter.dev (ECB reference rates, no API key).
const floatingCurrencies = ["EUR", "GBP"];

const baseCurrency = "SAR";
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

export interface Quote {
  currency: string;
  rate: number;
  source: string;
}

/// Converts USD-denominated rates into quotes against [base].
///
/// Every rate answers "how many of this currency is one base unit worth", so
/// `usdPerQuote / usdPerBase` is the whole conversion. Pegged currencies are
/// always included; reference rates are merged in only when they were fetched.
///
/// The base is a parameter because products carry the price currency the
/// provider quoted — usually USD, since AliExpress cannot quote SAR — while
/// shoppers read prices in their own display currency. Publishing only
/// SAR-based rows would leave every USD-priced product unconverted.
export function quotesFromUsd(
  referenceRates: Record<string, number>,
  base: string = baseCurrency,
): Quote[] {
  const usdPer: Record<string, number> = {
    USD: 1,
    ...usdPegs,
    ...referenceRates,
  };
  const usdPerBase = usdPer[base];
  if (!usdPerBase) return [];

  const floating = (currency: string) => currency in referenceRates;
  return Object.entries(usdPer)
    .filter(([currency]) => currency !== base)
    .map(([currency, usdPerQuote]) => ({
      currency,
      rate: usdPerQuote / usdPerBase,
      source: floating(currency) || floating(base)
        ? "frankfurter.dev"
        : "central_bank_peg",
    }));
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
