import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  findProviderValue,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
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

/// Countries where `relevant_market_commission_rate` supersedes
/// `commission_rate`, per the provider's own field documentation.
const relevantMarkets = new Set([
  "RU",
  "AM",
  "AZ",
  "BY",
  "GE",
  "KG",
  "KZ",
  "MD",
  "TJ",
  "TM",
  "UZ",
]);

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

/// The provider caps a page at 50 records, and the surface pages rather than
/// scrolling a long feed.
const pageSize = 50;
const maximumPage = 20;

export interface Candidate {
  product_id: string;
  title: string | null;
  product_url: string;
  image_url: string | null;
  shop_name: string | null;
  category_name: string | null;
  price_amount: number | null;
  price_currency: string | null;
  original_price_amount: number | null;
  discount_percent: number | null;
  commission_percent: number | null;
  hot_product_commission_percent: number | null;
  orders_30d: number | null;
  positive_feedback_percent: number | null;
}

function stringFrom(value: unknown): string | null {
  if (typeof value === "number") return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads a provider rate or price, which arrives as a string and sometimes
/// carries a trailing percent sign.
function numberFrom(value: unknown): number | null {
  const text = stringFrom(value);
  if (text === null) return null;
  const parsed = Number.parseFloat(text.replace("%", ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function httpsFrom(value: unknown): string | null {
  const text = stringFrom(value);
  if (text === null) return null;
  const normalized = text.startsWith("//") ? `https:${text}` : text;
  return normalized.startsWith("https://") ? normalized : null;
}

/// The commission a curator would actually earn in [country].
///
/// `commission_rate` is documented as applying to non-relevant-market
/// countries, so a relevant market reads its own rate instead. The hot-product
/// rate is reported separately rather than folded in: the payload never says
/// whether a given record is a hot product, so treating the higher number as
/// the effective one would overstate the earnings.
function effectiveCommission(
  record: Record<string, unknown>,
  country: string,
): number | null {
  return relevantMarkets.has(country)
    ? numberFrom(record["relevant_market_commission_rate"])
    : numberFrom(record["commission_rate"]);
}

export function normalizeCandidates(
  result: Record<string, unknown>,
  country: string,
): Candidate[] {
  const products = findProviderValue(result, ["products"]);
  const list = Array.isArray(products)
    ? products
    : products && typeof products === "object"
    ? (products as Record<string, unknown>)["product"]
    : undefined;
  if (!Array.isArray(list)) return [];

  const candidates: Candidate[] = [];
  for (const entry of list.slice(0, pageSize)) {
    if (!entry || typeof entry !== "object") continue;
    const record = entry as Record<string, unknown>;
    const productId = stringFrom(record["product_id"]);
    if (!productId || !/^\d{1,20}$/.test(productId)) continue;

    const price = numberFrom(record["target_sale_price"]) ??
      numberFrom(record["sale_price"]);
    const original = numberFrom(record["target_original_price"]) ??
      numberFrom(record["original_price"]);
    const statedDiscount = numberFrom(record["discount"]);

    candidates.push({
      product_id: productId,
      title: stringFrom(record["product_title"]),
      // Built from the identifier rather than echoed from the payload, so a
      // destination this function hands back is always an approved host.
      product_url: `https://www.aliexpress.com/item/${productId}.html`,
      image_url: httpsFrom(record["product_main_image_url"]),
      shop_name: stringFrom(record["shop_name"]),
      category_name: stringFrom(record["second_level_category_name"]) ??
        stringFrom(record["first_level_category_name"]),
      price_amount: price,
      price_currency: stringFrom(record["target_sale_price_currency"]) ??
        stringFrom(record["sale_price_currency"]),
      original_price_amount: original,
      discount_percent: statedDiscount ??
        (price !== null && original !== null && original > 0
          ? Math.round(((original - price) / original) * 100)
          : null),
      commission_percent: effectiveCommission(record, country),
      hot_product_commission_percent: numberFrom(
        record["hot_product_commission_rate"],
      ),
      orders_30d: numberFrom(record["lastest_volume"]),
      positive_feedback_percent: numberFrom(record["evaluate_rate"]),
    });
  }
  return candidates;
}

/// Thresholds a curator sets on the discovery surface.
export interface CandidateFilters {
  includeZeroCommission: boolean;
  minimumCommission: number | null;
  minimumOrders: number | null;
  minimumDiscount: number | null;
}

/// Applies the curator's thresholds and orders what survives.
///
/// The provider sorts only by price or by sales volume, so commission ranking
/// happens here — over the page the provider returned, not over the whole
/// catalogue. A candidate on page three with a better rate is found by paging,
/// which is why the surface offers pages rather than an endless list.
export function rankCandidates(
  candidates: readonly Candidate[],
  filters: CandidateFilters,
): Candidate[] {
  return candidates
    .filter((item) => {
      const commission = item.commission_percent ?? 0;
      if (!filters.includeZeroCommission && commission <= 0) return false;
      if (
        filters.minimumCommission !== null &&
        commission < filters.minimumCommission
      ) {
        return false;
      }
      if (
        filters.minimumOrders !== null &&
        (item.orders_30d ?? 0) < filters.minimumOrders
      ) {
        return false;
      }
      if (
        filters.minimumDiscount !== null &&
        (item.discount_percent ?? 0) < filters.minimumDiscount
      ) {
        return false;
      }
      return true;
    })
    // Highest commission first, then strongest demand, which is the order a
    // curator evaluates candidates in.
    .sort((left, right) =>
      (right.commission_percent ?? 0) - (left.commission_percent ?? 0) ||
      (right.orders_30d ?? 0) - (left.orders_30d ?? 0)
    );
}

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
