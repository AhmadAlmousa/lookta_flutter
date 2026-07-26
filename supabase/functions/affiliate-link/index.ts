import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  approvedDestination,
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
import { userIdFromClaims } from "../_shared/roles.ts";
import {
  countryCode,
  currencyCode,
  optionalUuid,
  requiredString,
  requiredUuid,
} from "../_shared/validation.ts";

/// Reads the documented `resp_result.result.promotion_links[].promotion_link`
/// path of `aliexpress.affiliate.link.generate`.
///
/// `promotion_links` is documented as an object array but some responses nest
/// it one level deeper under a `promotion_link` key, so both shapes are read
/// before falling back to the generic scan.
function promotionLink(result: Record<string, unknown>): string | undefined {
  const respResult = providerPayload(result)["resp_result"];
  if (!respResult || typeof respResult !== "object") return undefined;
  const inner = (respResult as Record<string, unknown>)["result"];
  if (!inner || typeof inner !== "object") return undefined;

  const links = (inner as Record<string, unknown>)["promotion_links"];
  const entries = Array.isArray(links)
    ? links
    : links && typeof links === "object"
    ? (links as Record<string, unknown>)["promotion_link"]
    : undefined;
  const list = Array.isArray(entries) ? entries : [];
  for (const entry of list.slice(0, 50)) {
    if (entry && typeof entry === "object") {
      const link = (entry as Record<string, unknown>)["promotion_link"];
      if (typeof link === "string" && link) return link;
    }
  }
  return undefined;
}

function findDestination(value: unknown, depth = 0): string | undefined {
  if (depth > 5 || !value || typeof value !== "object") return undefined;
  if (Array.isArray(value)) {
    for (const child of value.slice(0, 20)) {
      const found = findDestination(child, depth + 1);
      if (found) return found;
    }
    return undefined;
  }

  const record = value as Record<string, unknown>;
  for (
    const key of [
      "promotion_link",
      "promotion_url",
      "affiliate_url",
      "short_link",
    ]
  ) {
    if (typeof record[key] === "string") return record[key];
  }
  for (const child of Object.values(record).slice(0, 40)) {
    const found = findDestination(child, depth + 1);
    if (found) return found;
  }
  return undefined;
}

export default {
  fetch: withSupabase<Database>(
    { auth: ["user", "publishable"] },
    async (request, context) => {
      try {
        requirePost(request);
        const body = await readJsonObject(request);
        const productId = requiredUuid(body, "product_id");
        const idempotencyKey = requiredUuid(body, "idempotency_key");
        const campaignId = optionalUuid(body, "campaign_id");
        const anonymousSessionId = optionalUuid(body, "anonymous_session_id");
        const country = countryCode(body);
        const currency = currencyCode(body);
        const placement = requiredString(body, "placement", 80);
        const userId = context.authMode === "user"
          ? userIdFromClaims(context.userClaims)
          : undefined;

        if (!userId && !anonymousSessionId) {
          throw new HttpError(
            400,
            "anonymous_session_required",
            "An anonymous session identifier is required.",
          );
        }

        const { data: product, error: productError } = await context
          .supabaseAdmin
          .from("products")
          .select("id,source_url,status")
          .eq("id", productId)
          .eq("status", "approved")
          .single();
        if (productError || !product) {
          throw new HttpError(404, "product_not_found", "Product not found.");
        }

        if (campaignId) {
          const now = new Date().toISOString();
          const { data: membership } = await context.supabaseAdmin
            .from("product_campaign_items")
            .select(
              "campaign_id,product_campaigns!inner(status,starts_at,ends_at)",
            )
            .eq("campaign_id", campaignId)
            .eq("product_id", productId)
            .eq("product_campaigns.status", "published")
            .lte("product_campaigns.starts_at", now)
            .gt("product_campaigns.ends_at", now)
            .maybeSingle();
          if (!membership) {
            throw new HttpError(
              400,
              "invalid_campaign",
              "The campaign is not public for this product.",
            );
          }
        }

        let cacheQuery = context.supabaseAdmin
          .from("affiliate_link_cache")
          .select("destination_url,expires_at")
          .eq("product_id", productId)
          .eq("country_code", country)
          .eq("currency_code", currency)
          .gt("expires_at", new Date().toISOString());
        cacheQuery = campaignId
          ? cacheQuery.eq("campaign_id", campaignId)
          : cacheQuery.is("campaign_id", null);
        const { data: cached } = await cacheQuery.maybeSingle();

        let destination: URL;
        if (cached?.destination_url) {
          destination = approvedDestination(cached.destination_url);
        } else {
          const method = Deno.env.get("ALIEXPRESS_AFFILIATE_LINK_METHOD");
          if (!method) {
            throw new HttpError(
              503,
              "provider_not_configured",
              "Affiliate link generation is not configured.",
            );
          }
          const trackingId = Deno.env.get("ALIEXPRESS_TRACKING_ID");
          if (!trackingId) {
            throw new HttpError(
              503,
              "provider_not_configured",
              "Affiliate link generation is not configured.",
            );
          }
          // `aliexpress.affiliate.link.generate` takes `source_values` (the
          // original product URL), `promotion_link_type` (0 = standard
          // commission) and `ship_to_country`. It has no currency parameter —
          // currency stays part of our cache key and click context only.
          const providerResult = await signedAliExpressRequest(method, {
            promotion_link_type: "0",
            source_values: product.source_url,
            tracking_id: trackingId,
            ship_to_country: country,
          });
          const destinationValue = promotionLink(providerResult) ??
            findDestination(providerResult);
          if (!destinationValue) {
            throw new HttpError(
              502,
              "provider_error",
              "No affiliate destination was returned.",
            );
          }
          destination = approvedDestination(destinationValue);
          await context.supabaseAdmin.from("affiliate_link_cache").upsert(
            {
              product_id: productId,
              country_code: country,
              currency_code: currency,
              campaign_id: campaignId ?? null,
              destination_url: destination.toString(),
              expires_at: new Date(Date.now() + 23 * 60 * 60 * 1_000)
                .toISOString(),
            },
            {
              onConflict: "product_id,country_code,currency_code,campaign_id",
            },
          );
        }

        const safeTrackingId = crypto.randomUUID().replaceAll("-", "");
        const { error: clickError } = await context.supabaseAdmin
          .from("affiliate_clicks")
          .upsert(
            {
              idempotency_key: idempotencyKey,
              user_id: userId ?? null,
              anonymous_session_id: anonymousSessionId ?? null,
              product_id: productId,
              placement,
              campaign_id: campaignId ?? null,
              country_code: country,
              currency_code: currency,
              safe_tracking_id: safeTrackingId,
            },
            { onConflict: "idempotency_key", ignoreDuplicates: true },
          );
        if (clickError) {
          console.error("Affiliate click write failed", clickError.code);
          throw new HttpError(
            503,
            "click_registry_unavailable",
            "The outbound link could not be registered.",
          );
        }

        return noStore({
          destination_url: destination.toString(),
          click_id: idempotencyKey,
          generated_at: new Date().toISOString(),
        });
      } catch (error) {
        return errorResponse(error);
      }
    },
  ),
};
