import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  providerPayload,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import {
  countryCode,
  currencyCode,
  optionalString,
  requiredUuid,
} from "../_shared/validation.ts";

/// Currencies `aliexpress.affiliate.product.sku.detail.get` can quote in.
///
/// No GCC currency is on this list, so a Saudi shopper's quote is requested in
/// USD and converted through `fx_rates` on the way out.
const providerCurrencies = new Set([
  "USD",
  "GBP",
  "CAD",
  "EUR",
  "UAH",
  "MXN",
  "TRY",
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

const cacheLifetimeMs = 24 * 60 * 60 * 1_000;

interface LiveMarket {
  price_amount: number | null;
  currency_code: string;
  shipping_amount: number | null;
  tax_rate: number | null;
  delivery_min_days: number | null;
  delivery_max_days: number | null;
  ship_from_country: string | null;
  is_available: boolean;
}

/// Parses a provider numeric field, which arrives as a string.
function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function integerFrom(value: unknown): number | null {
  const parsed = numberFrom(value);
  if (parsed === null) return null;
  const rounded = Math.round(parsed);
  return rounded >= 0 && rounded <= 32_767 ? rounded : null;
}

function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads `result.result.ae_item_sku_info[0]` from the sku-detail envelope.
///
/// This API replies with `{result, code, msg, success}` rather than the
/// `resp_result` envelope the classic affiliate methods use.
function normalizeMarket(
  result: Record<string, unknown>,
  quoteCurrency: string,
): LiveMarket {
  const outer = providerPayload(result)["result"];
  const inner = outer && typeof outer === "object"
    ? (outer as Record<string, unknown>)["result"]
    : undefined;
  if (!inner || typeof inner !== "object") {
    throw new HttpError(
      502,
      "provider_error",
      "AliExpress returned no market data.",
    );
  }

  const skus = (inner as Record<string, unknown>)["ae_item_sku_info"];
  // The first entry is the default SKU. Price, shipping and delivery are all
  // read from that same SKU so the quote stays internally consistent — mixing
  // a cheaper SKU's price with another's delivery estimate would misreport.
  const sku = Array.isArray(skus) && skus.length > 0 && skus[0] &&
      typeof skus[0] === "object"
    ? skus[0] as Record<string, unknown>
    : undefined;
  if (!sku) {
    return {
      price_amount: null,
      currency_code: quoteCurrency,
      shipping_amount: null,
      tax_rate: null,
      delivery_min_days: null,
      delivery_max_days: null,
      ship_from_country: null,
      is_available: false,
    };
  }

  const minimum = integerFrom(sku["min_delivery_days"]) ??
    integerFrom(sku["delivery_days"]);
  return {
    price_amount: numberFrom(sku["sale_price_with_tax"]) ??
      numberFrom(sku["price_with_tax"]),
    currency_code: stringFrom(sku["currency"])?.toUpperCase() ?? quoteCurrency,
    shipping_amount: numberFrom(sku["shipping_fees"]),
    tax_rate: numberFrom(sku["tax_rate"]),
    delivery_min_days: minimum,
    delivery_max_days: integerFrom(sku["max_delivery_days"]) ?? minimum,
    ship_from_country: stringFrom(sku["ship_from_country"])?.toUpperCase() ??
      null,
    is_available: true,
  };
}

function convert(value: number | null, rate: number): number | null {
  return value === null ? null : Math.round(value * rate * 100) / 100;
}

export default {
  fetch: withSupabase<Database>(
    { auth: ["user", "publishable"] },
    async (request, context) => {
      try {
        requirePost(request);
        const body = await readJsonObject(request);
        const productId = requiredUuid(body, "product_id");
        const country = countryCode(body);
        const currency = currencyCode(body);
        const language = (optionalString(body, "language_code", 5) ?? "en")
          .slice(0, 2)
          .toUpperCase();

        const { data: product, error: productError } = await context
          .supabaseAdmin
          .from("products")
          .select("id,ali_product_id,status")
          .eq("id", productId)
          .eq("status", "approved")
          .single();
        if (productError || !product?.ali_product_id) {
          throw new HttpError(404, "product_not_found", "Product not found.");
        }

        const { data: cached } = await context.supabaseAdmin
          .from("product_live_cache")
          .select("payload,observed_at")
          .eq("product_id", productId)
          .eq("country_code", country)
          .eq("currency_code", currency)
          .gt("expires_at", new Date().toISOString())
          .maybeSingle();
        if (cached?.payload) {
          return noStore({
            ...cached.payload as Record<string, unknown>,
            observed_at: cached.observed_at,
            is_cached: true,
          });
        }

        const method = Deno.env.get("ALIEXPRESS_LIVE_METHOD");
        if (!method) {
          throw new HttpError(
            503,
            "provider_not_configured",
            "Live market data is not configured.",
          );
        }

        const quoteCurrency = providerCurrencies.has(currency)
          ? currency
          : "USD";
        const providerResult = await signedAliExpressRequest(method, {
          product_id: product.ali_product_id,
          ship_to_country: country,
          target_currency: quoteCurrency,
          target_language: providerLanguages.has(language) ? language : "EN",
          need_deliver_info: "Yes",
        });
        const market = normalizeMarket(providerResult, quoteCurrency);

        // Convert into the shopper's display currency when the provider could
        // not quote it directly. Without a live rate the provider's own
        // currency is reported rather than a silently wrong number.
        let displayed = market;
        if (market.currency_code !== currency) {
          const { data: fx } = await context.supabaseAdmin
            .from("fx_rates")
            .select("rate")
            .eq("base_currency", market.currency_code)
            .eq("quote_currency", currency)
            .gt("expires_at", new Date().toISOString())
            .maybeSingle();
          if (fx?.rate) {
            displayed = {
              ...market,
              price_amount: convert(market.price_amount, fx.rate),
              shipping_amount: convert(market.shipping_amount, fx.rate),
              currency_code: currency,
            };
          }
        }

        // The frozen curator snapshot is admin-only, so the price-drop
        // comparison is resolved here where service-role access is available
        // rather than in the public `product_detail_locale` read model.
        const { data: snapshot } = await context.supabaseAdmin
          .from("ali_product_snapshots")
          .select("price_amount,price_currency")
          .eq("product_id", productId)
          .maybeSingle();
        let snapshotPrice: number | null = null;
        if (snapshot?.price_amount && snapshot.price_currency) {
          if (snapshot.price_currency === displayed.currency_code) {
            snapshotPrice = Number(snapshot.price_amount);
          } else {
            const { data: snapshotFx } = await context.supabaseAdmin
              .from("fx_rates")
              .select("rate")
              .eq("base_currency", snapshot.price_currency)
              .eq("quote_currency", displayed.currency_code)
              .gt("expires_at", new Date().toISOString())
              .maybeSingle();
            if (snapshotFx?.rate) {
              snapshotPrice = convert(
                Number(snapshot.price_amount),
                snapshotFx.rate,
              );
            }
          }
        }

        const observedAt = new Date();
        const payload = {
          product_id: productId,
          country_code: country,
          currency_code: displayed.currency_code,
          price_amount: displayed.price_amount,
          shipping_amount: displayed.shipping_amount,
          tax_rate: displayed.tax_rate,
          delivery_min_days: displayed.delivery_min_days,
          delivery_max_days: displayed.delivery_max_days,
          ship_from_country: displayed.ship_from_country,
          is_available: displayed.is_available,
          snapshot_price_amount: snapshotPrice,
        };

        await context.supabaseAdmin.from("product_live_cache").upsert({
          product_id: productId,
          country_code: country,
          currency_code: currency,
          payload,
          observed_at: observedAt.toISOString(),
          expires_at: new Date(observedAt.getTime() + cacheLifetimeMs)
            .toISOString(),
        }, { onConflict: "product_id,country_code,currency_code" });

        await context.supabaseAdmin.from("ali_market_snapshots").insert({
          product_id: productId,
          country_code: country,
          currency_code: displayed.currency_code,
          price_amount: displayed.price_amount,
          shipping_amount: displayed.shipping_amount,
          delivery_min_days: displayed.delivery_min_days,
          delivery_max_days: displayed.delivery_max_days,
          is_available: displayed.is_available,
          observed_at: observedAt.toISOString(),
        });

        return noStore({
          ...payload,
          observed_at: observedAt.toISOString(),
          is_cached: false,
        });
      } catch (error) {
        return errorResponse(error);
      }
    },
  ),
};
