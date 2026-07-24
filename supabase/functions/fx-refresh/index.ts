import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  requirePost,
} from "../_shared/http.ts";
import { callProviderGateway } from "../_shared/provider.ts";

const supportedCurrencies = ["SAR", "USD", "AED", "EUR", "GBP"];

export default {
  fetch: withSupabase<Database>(
    { auth: "secret" },
    async (request, context) => {
      try {
        requirePost(request);
        const providerResult = await callProviderGateway(
          "LOOKTA_FX_PROVIDER_URL",
          "LOOKTA_FX_PROVIDER_KEY",
          {
            base_currency: "SAR",
            quote_currencies: supportedCurrencies.filter(
              (currency) => currency !== "SAR",
            ),
          },
        );
        const rates = providerResult.rates;
        if (!rates || typeof rates !== "object" || Array.isArray(rates)) {
          throw new HttpError(
            502,
            "provider_error",
            "The FX provider returned invalid rates.",
          );
        }

        const observedAt = new Date().toISOString();
        const expiresAt = new Date(Date.now() + 26 * 60 * 60 * 1_000)
          .toISOString();
        const rows = Object.entries(rates)
          .filter(([currency, rate]) => {
            return supportedCurrencies.includes(currency) &&
              currency !== "SAR" &&
              typeof rate === "number" &&
              Number.isFinite(rate) &&
              rate > 0;
          })
          .map(([currency, rate]) => ({
            base_currency: "SAR",
            quote_currency: currency,
            rate,
            source_name: String(
              providerResult.provider ?? "configured_gateway",
            ),
            observed_at: observedAt,
            expires_at: expiresAt,
          }));
        if (rows.length === 0) {
          throw new HttpError(
            502,
            "provider_error",
            "The FX provider returned no usable rates.",
          );
        }

        const { error } = await context.supabaseAdmin
          .from("fx_rates")
          .upsert(rows, { onConflict: "base_currency,quote_currency" });
        if (error) throw error;
        return noStore({ updated: rows.length, observed_at: observedAt });
      } catch (error) {
        return errorResponse(error);
      }
    },
  ),
};
