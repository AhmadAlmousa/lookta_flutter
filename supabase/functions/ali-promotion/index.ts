import { withSupabase } from "@supabase/server";

import type { Database, Json } from "../_shared/database.types.ts";
import { signedAliExpressRequest } from "../_shared/aliexpress.ts";
import { listFrom, providerPayload } from "../_shared/aliexpress_gateway.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import {
  arrayValue,
  optionalString,
  shopperCountry,
  shopperCurrency,
} from "../_shared/validation.ts";

/// Destinations `aliexpress.affiliate.promotion.info.get` will quote for.
///
/// No GCC market is supported today. Rather than surfacing a provider error,
/// an unsupported destination returns an empty offer list so the product page
/// can say "no current offers for this country" honestly.
const supportedCountries = new Set([
  "AT",
  "BE",
  "CH",
  "CZ",
  "HU",
  "SE",
  "PT",
  "DE",
  "FR",
  "NL",
  "ES",
  "IT",
  "PL",
  "UK",
  "JP",
  "US",
  "CL",
]);

const providerLanguages = new Set([
  "EN",
  "FR",
  "TH",
  "HE",
  "JA",
  "PT",
  "RU",
  "KO",
  "AR",
  "UK",
  "NL",
  "ES",
  "DE",
  "IT",
  "TR",
  "PL",
]);

const maximumProducts = 10;
const maximumOffersPerProduct = 3;

interface Offer {
  product_id: string;
  code: string | null;
  benefit: string | null;
  title: string | null;
  minimum_purchase: string | null;
  starts_at: string | null;
  ends_at: string | null;
}

function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Splits the ISO 8601 interval `promotion_effective_dates` carries.
function effectiveDates(
  value: unknown,
): { startsAt: string | null; endsAt: string | null } {
  const raw = stringFrom(value);
  if (!raw || !raw.includes("/")) return { startsAt: null, endsAt: null };
  const [start, end] = raw.split("/", 2);
  const startsAt = Number.isNaN(Date.parse(start))
    ? null
    : new Date(start).toISOString();
  const endsAt = Number.isNaN(Date.parse(end))
    ? null
    : new Date(end).toISOString();
  return { startsAt, endsAt };
}

function normalizeOffers(result: Record<string, unknown>): Offer[] {
  const outer = providerPayload(result)["result"];
  if (!outer || typeof outer !== "object") return [];
  const groups = listFrom(
    (outer as Record<string, unknown>)["promotion_results"],
  );

  const offers: Offer[] = [];
  for (const group of groups.slice(0, maximumProducts)) {
    if (!group || typeof group !== "object") continue;
    const record = group as Record<string, unknown>;
    const sourceProductId = stringFrom(record["product_id"]);
    if (!sourceProductId) continue;
    const promotions = listFrom(record["promotions"]);

    for (const promotion of promotions.slice(0, maximumOffersPerProduct * 2)) {
      if (!promotion || typeof promotion !== "object") continue;
      const item = promotion as Record<string, unknown>;
      const { startsAt, endsAt } = effectiveDates(
        item["promotion_effective_dates"],
      );
      offers.push({
        product_id: sourceProductId,
        code: stringFrom(item["generic_redemption_code"]),
        benefit: stringFrom(item["money_off_amount"]),
        title: stringFrom(item["long_title"]),
        minimum_purchase: stringFrom(item["minimum_purchase_amount"]),
        starts_at: startsAt,
        ends_at: endsAt,
      });
    }
  }
  return offers;
}

export default {
  fetch: withSupabase<Database>(
    { auth: ["user", "publishable"] },
    async (request, context) => {
      try {
        requirePost(request);
        const body = await readJsonObject(request);
        const country = shopperCountry(body);
        const currency = shopperCurrency(body);
        const language = (optionalString(body, "language_code", 5) ?? "en")
          .slice(0, 2)
          .toUpperCase();
        const requested = arrayValue(body, "product_ids", maximumProducts);
        const productIds = requested.filter(
          (value): value is string => typeof value === "string",
        );
        if (productIds.length === 0) {
          throw new HttpError(
            400,
            "invalid_input",
            "product_ids must contain at least one identifier.",
          );
        }

        const { data: products, error: productError } = await context
          .supabaseAdmin
          .from("products")
          .select("id,ali_product_id")
          .in("id", productIds)
          .eq("status", "approved");
        if (productError) {
          throw new HttpError(
            503,
            "catalog_unavailable",
            "Products could not be read.",
          );
        }

        const bySourceId = new Map<string, string>();
        for (const product of products ?? []) {
          if (product.ali_product_id) {
            bySourceId.set(product.ali_product_id, product.id);
          }
        }
        if (bySourceId.size === 0 || !supportedCountries.has(country)) {
          return noStore({ offers: [], is_supported_country: false });
        }

        const method = Deno.env.get("ALIEXPRESS_PROMOTION_METHOD");
        if (!method) {
          throw new HttpError(
            503,
            "provider_not_configured",
            "Promotion data is not configured.",
          );
        }

        const providerResult = await signedAliExpressRequest(method, {
          product_id: [...bySourceId.keys()].join(","),
          currency,
          target_language: providerLanguages.has(language) ? language : "EN",
          ship_to_country: country,
        });

        const now = Date.now();
        const rows: Database["public"]["Tables"]["affiliate_promotions"][
          "Insert"
        ][] = [];
        const offers: Record<string, unknown>[] = [];
        const perProduct = new Map<string, number>();

        for (const offer of normalizeOffers(providerResult)) {
          const productId = bySourceId.get(offer.product_id);
          if (!productId) continue;
          // An offer with no stated benefit and no description says nothing
          // useful to a shopper, and `affiliate_promotions.benefit` is not
          // nullable, so it is dropped rather than stored as an empty string.
          const benefit = offer.benefit ?? offer.title;
          if (!benefit) continue;
          // Expired offers stay out of current action messaging even though
          // they remain in `affiliate_promotions` as history.
          const isActive = offer.ends_at === null ||
            Date.parse(offer.ends_at) > now;

          rows.push({
            product_id: productId,
            country_code: country,
            code: offer.code,
            benefit,
            starts_at: offer.starts_at,
            ends_at: offer.ends_at,
            is_active: isActive,
            source_payload: { ...offer } as Json,
          });

          const shown = perProduct.get(productId) ?? 0;
          if (isActive && shown < maximumOffersPerProduct) {
            perProduct.set(productId, shown + 1);
            offers.push({
              product_id: productId,
              code: offer.code,
              benefit,
              title: offer.title,
              minimum_purchase: offer.minimum_purchase,
              ends_at: offer.ends_at,
            });
          }
        }

        if (rows.length > 0) {
          await context.supabaseAdmin.from("affiliate_promotions").insert(rows);
        }

        return noStore({ offers, is_supported_country: true });
      } catch (error) {
        return errorResponse(error);
      }
    },
  ),
};
