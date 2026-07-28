import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database } from "../_shared/database.types.ts";
import {
  findProviderValue,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
import { readLogistics } from "../_shared/ds_logistics.ts";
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

/// Currencies `aliexpress.affiliate.productdetail.get` can quote in.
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
  "RUB",
  "BRL",
  "AUD",
  "INR",
  "JPY",
  "IDR",
  "SEK",
  "KRW",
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

/// The method this function reads.
///
/// Not configurable: `normalizeMarket` parses this exact payload, so pointing
/// the function at another method through a secret would produce silently
/// wrong quotes rather than a rename that needs no deploy.
const liveMethod = "aliexpress.affiliate.productdetail.get";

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

function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads the product record out of a `productdetail.get` reply.
///
/// This method is the price, tax and eligibility source and stays exactly
/// that. It carries no shipping cost, delivery estimate or dispatch country,
/// so those still come back null here — the Dropshipping application fills
/// them afterwards (decision 25). Deliberately *not* repointed at
/// `ds.product.get`: decision 26 keeps money and eligibility on the affiliate
/// side, and this parser is proven against the live gateway.
export function normalizeMarket(
  result: Record<string, unknown>,
  quoteCurrency: string,
): LiveMarket {
  // A product filtered out by `country` is absent rather than flagged, so the
  // presence of the record is what "still sold to this destination" means.
  const found = findProviderValue(result, ["product_id"]) !== undefined;
  if (!found) {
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

  // `target_sale_price` is the requested currency; `sale_price` is whatever
  // the gateway defaulted to, so its currency field is read alongside it.
  const targetPrice = numberFrom(
    findProviderValue(result, ["target_sale_price"]),
  );
  const price = targetPrice ?? numberFrom(findProviderValue(result, [
    "sale_price",
  ]));
  const currency = stringFrom(
    findProviderValue(
      result,
      targetPrice === null
        ? ["sale_price_currency"]
        : ["target_sale_price_currency"],
    ),
  );
  return {
    price_amount: price,
    currency_code: currency?.toUpperCase() ?? quoteCurrency,
    shipping_amount: null,
    tax_rate: numberFrom(findProviderValue(result, ["tax_rate"])),
    delivery_min_days: null,
    delivery_max_days: null,
    ship_from_country: null,
    is_available: true,
  };
}

function convert(value: number | null, rate: number): number | null {
  return value === null ? null : Math.round(value * rate * 100) / 100;
}

/// Converts one amount, reporting null when no live rate exists.
///
/// Shipping arrives in the carrier's own currency, which is not necessarily the
/// currency the price came back in, so it cannot ride the price conversion.
/// A missing rate drops the figure rather than showing a number in a currency
/// the page does not label.
async function convertAmount(
  client: SupabaseClient<Database>,
  amount: number | null,
  from: string | null,
  to: string,
): Promise<number | null> {
  if (amount === null || from === null) return null;
  if (from === to) return amount;
  const { data } = await client
    .from("fx_rates")
    .select("rate")
    .eq("base_currency", from)
    .eq("quote_currency", to)
    .gt("expires_at", new Date().toISOString())
    .maybeSingle();
  return data?.rate ? convert(amount, data.rate) : null;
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

        const quoteCurrency = providerCurrencies.has(currency)
          ? currency
          : "USD";
        // `productdetail.get` takes the plural `product_ids` and names the
        // destination `country`, which is also what makes it quote the price
        // under that country's tax policy.
        const providerResult = await signedAliExpressRequest(liveMethod, {
          product_ids: product.ali_product_id,
          country,
          target_currency: quoteCurrency,
          target_language: providerLanguages.has(language) ? language : "EN",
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

        // Shipping, delivery and dispatch country come from the Dropshipping
        // application, which is the only one entitled to them. It augments
        // rather than replaces: if it is not connected, refuses, or fails, all
        // four fields stay null and this function behaves exactly as it did
        // before. Both calls sit behind the same 24-hour cache as the price,
        // so a product/country/currency costs them once a day, not once a view.
        if (displayed.is_available) {
          const { logistics, isSoldHere } = await readLogistics(
            context.supabaseAdmin,
            {
              productId: product.ali_product_id,
              country,
              currency,
              language: providerLanguages.has(language) ? language : "EN",
            },
          );
          displayed = {
            ...displayed,
            shipping_amount: await convertAmount(
              context.supabaseAdmin,
              logistics.shipping_amount,
              logistics.shipping_currency,
              displayed.currency_code,
            ),
            delivery_min_days: logistics.delivery_min_days,
            delivery_max_days: logistics.delivery_max_days,
            ship_from_country: logistics.ship_from_country,
            // The affiliate feed answers "is this promotable"; only this one
            // answers "will they ship it here". A product the provider refuses
            // to sell to this destination is unavailable even though the
            // affiliate record still exists.
            is_available: isSoldHere,
          };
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
