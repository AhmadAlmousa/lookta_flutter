import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import { signedAliExpressRequest } from "../_shared/aliexpress.ts";
import { findProviderValue } from "../_shared/aliexpress_gateway.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import {
  countryCode,
  currencyCode,
  optionalString,
} from "../_shared/validation.ts";

import {
  normalizeCandidates,
  numberFrom,
  pageSize,
  rankCandidates,
} from "./candidates.ts";

/// Currencies `aliexpress.affiliate.product.query` will quote in.
///
/// No GCC currency is on the list, the same limitation `ali-live` documents,
/// so an unsupported request is answered in USD and the response says which
/// currency the prices are actually in rather than mislabelling them.
const providerCurrencies = new Set([
  "USD",
  "GBP",
  "CAD",
  "EUR",
  "UAH",
  "MXN",
  "TRY",
  "RUB",
  "BRL",
  "AUD",
  "INR",
  "JPY",
  "IDR",
  "SEK",
  "KRW",
  "ILS",
  "THB",
  "CLP",
  "VND",
]);

const providerLanguages = new Set([
  "EN",
  "RU",
  "PT",
  "ES",
  "FR",
  "ID",
  "IT",
  "TH",
  "JA",
  "AR",
  "VI",
  "TR",
  "DE",
  "HE",
  "KO",
  "NL",
  "PL",
]);

const maximumPage = 20;

function optionalNumber(
  input: Record<string, unknown>,
  key: string,
  maximum: number,
): number | null {
  const value = input[key];
  if (value === undefined || value === null || value === "") return null;
  if (typeof value !== "number" || !Number.isFinite(value) || value < 0) {
    throw new HttpError(400, "invalid_input", `${key} must be a number.`);
  }
  if (value > maximum) {
    throw new HttpError(400, "invalid_input", `${key} is out of range.`);
  }
  return value;
}

export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const body = await readJsonObject(request);
      const userId = userIdFromClaims(context.userClaims);
      await requireRole(
        context.supabaseAdmin,
        userId,
        ["curator", "administrator"],
      );

      const country = countryCode(body);
      const requestedCurrency = currencyCode(body);
      const currency = providerCurrencies.has(requestedCurrency)
        ? requestedCurrency
        : "USD";
      const language = (optionalString(body, "language_code", 5) ?? "en")
        .slice(0, 2)
        .toUpperCase();
      const keywords = optionalString(body, "keywords", 120);
      const page = optionalNumber(body, "page", maximumPage) ?? 1;
      const minimumOrders = optionalNumber(body, "min_orders_30d", 1_000_000);
      const minimumCommission = optionalNumber(
        body,
        "min_commission_percent",
        100,
      );
      const minimumDiscount = optionalNumber(body, "min_discount_percent", 100);
      const includeZeroCommission = body["include_zero_commission"] === true;

      // One method is entitled for this app key. It stays overridable so a
      // future entitlement can be pointed at without a code change, the way
      // `ALIEXPRESS_LIVE_METHOD` was re-pointed.
      const method = Deno.env.get("ALIEXPRESS_DISCOVER_METHOD") ??
        "aliexpress.affiliate.product.query";

      const parameters: Record<string, string> = {
        page_no: String(Math.max(1, Math.trunc(page))),
        page_size: String(pageSize),
        target_currency: currency,
        target_language: providerLanguages.has(language) ? language : "EN",
        ship_to_country: country,
        // The provider sorts by price or by volume only; commission ordering
        // is applied below over the returned page.
        sort: "LAST_VOLUME_DESC",
      };
      if (keywords) parameters.keywords = keywords;

      const providerResult = await signedAliExpressRequest(method, parameters);
      const totalRecords = numberFrom(
        findProviderValue(providerResult, ["total_record_count"]),
      );
      const totalPages = numberFrom(
        findProviderValue(providerResult, ["total_page_no"]),
      );

      const items = rankCandidates(
        normalizeCandidates(providerResult, country),
        {
          includeZeroCommission,
          minimumCommission,
          minimumOrders,
          minimumDiscount,
        },
      );

      return noStore({
        market: {
          country_code: country,
          currency_code: currency,
          requested_currency_code: requestedCurrency,
        },
        page: {
          number: Math.max(1, Math.trunc(page)),
          // Counted before filtering, because that is what the provider paged.
          total_records: totalRecords,
          has_more: totalPages !== null ? Math.trunc(page) < totalPages : false,
        },
        items,
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
