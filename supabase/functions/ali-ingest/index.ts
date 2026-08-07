import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database } from "../_shared/database.types.ts";
import {
  findProviderValue,
  productIdFromUrl,
  resolveAliExpressUrl,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
import { callDs, DsUnavailable } from "../_shared/aliexpress_ds.ts";
import {
  type DsCatalog,
  noDsCatalog,
  normalizeDsCatalog,
} from "../_shared/ds_catalog.ts";
import {
  errorResponse,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import { requiredString } from "../_shared/validation.ts";

export function boundedStrings(value: unknown, maximum: number): string[] {
  // Image lists arrive as `{ "string": [...] }` on the affiliate endpoints.
  const unwrapped = value && typeof value === "object" && !Array.isArray(value)
    ? (value as Record<string, unknown>)["string"]
    : value;
  const values = Array.isArray(unwrapped)
    ? unwrapped
    : typeof unwrapped === "string"
    ? unwrapped.split(/[;,]/)
    : [];
  return values
    .filter((item): item is string => typeof item === "string")
    .map((item) => item.trim())
    .filter((item) => item.startsWith("https://"))
    .slice(0, maximum);
}

/// A non-empty trimmed string, or nothing.
///
/// `findProviderValue` answers whatever the provider put there, and an empty
/// string is one of the things it puts there. Without this an affiliate reply
/// carrying `""` would satisfy a `??` and shadow the Dropshipping title that
/// was actually available.
export function stringOrNull(value: unknown): string | null {
  if (typeof value === "number" && Number.isFinite(value)) return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// A finite number, or nothing. Provider prices arrive as strings.
export function numberOrNull(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(parsed) && parsed >= 0 ? parsed : null;
}

/// An ISO 4217 code, or nothing.
///
/// The snapshot column refuses anything else, and a bad code must not fail an
/// otherwise good import.
export function currencyOrNull(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const code = value.trim().toUpperCase();
  return /^[A-Z]{3}$/.test(code) ? code : null;
}

/// The provider's own category for this product, most specific first.
///
/// The affiliate reply names the category twice, at two levels. The second
/// level is what a curator would recognise as the category, so it wins; the
/// first level is the fallback for a product the provider only classified
/// coarsely.
export function sourceCategoryFrom(
  result: unknown,
): { id: string; name: string } | null {
  for (const level of ["second_level", "first_level"]) {
    const id = findProviderValue(result, [`${level}_category_id`]);
    const name = findProviderValue(result, [`${level}_category_name`]);
    if (
      (typeof id === "string" && id.trim() !== "") || typeof id === "number"
    ) {
      return {
        id: String(id).trim(),
        name: typeof name === "string" && name.trim() !== ""
          ? name.trim()
          : String(id).trim(),
      };
    }
  }
  return null;
}

/// Records the source category and answers the Lookta category mapped to it.
///
/// The upsert is what makes `/admin/source-categories` useful at all: nothing
/// else writes this table, so a category an administrator has never seen
/// cannot be mapped. Preserving `category_id` on conflict is the point — the
/// insert only ever refreshes the name and the last-seen time, so a mapping an
/// administrator made survives every later ingest of the same category.
///
/// A failure here is not a failed ingest: the preview is still correct without
/// a suggestion, so the mapping resolves to null and the curator's own choice
/// stands.
async function mappedCategory(
  client: SupabaseClient<Database>,
  category: { id: string; name: string } | null,
): Promise<string | null> {
  if (category === null) return null;
  const { data } = await client
    .from("ali_source_categories")
    .upsert({
      source_category_id: category.id,
      source_name: category.name,
      last_seen_at: new Date().toISOString(),
    }, { onConflict: "source_category_id" })
    .select("category_id")
    .maybeSingle();
  return data?.category_id ?? null;
}

/// Reads the Dropshipping catalogue entry, or returns nothing knowable.
///
/// Every failure is the empty catalogue: no grant, a refusal, an outage, or a
/// product the provider does not sell to the import market all leave the
/// preview exactly as it was before the Dropshipping application existed. An
/// import must not fail because the richer of two sources was unavailable —
/// the affiliate reply is still a complete, importable product.
async function dsCatalog(
  client: SupabaseClient<Database>,
  productId: string,
): Promise<DsCatalog> {
  try {
    const reply = await callDs(client, "aliexpress.ds.product.get", {
      product_id: productId,
      // The import market, not a shopper's. A curator imports one catalogue
      // entry; which country a shopper later reads it from is decided per
      // view by `ali-live`, and nothing here is stored per country.
      ship_to_country: "SA",
      target_currency: "USD",
      target_language: "en",
    });
    if (reply === null) return noDsCatalog;
    const catalog = normalizeDsCatalog(reply);
    // The field mapping is written against the documented shape and cannot be
    // exercised without a curator's session, so it reports itself instead: a
    // reply that yielded nothing at all means the provider renamed something,
    // and the key names are what a fix needs. Names only — the reply itself is
    // a whole product payload and does not belong in a log.
    if (
      catalog.title === null && catalog.variants.length === 0 &&
      catalog.properties.length === 0 && catalog.media.length === 0
    ) {
      console.warn(
        "Dropshipping answered but nothing mapped; top-level keys:",
        Object.keys(reply).join(","),
      );
    }
    return catalog;
  } catch (error) {
    if (!(error instanceof DsUnavailable)) {
      console.error("Dropshipping catalogue read failed", error);
    }
    return noDsCatalog;
  }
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

      const sharedUrl = requiredString(body, "url", 2_048);
      const resolvedUrl = await resolveAliExpressUrl(sharedUrl);
      const productId = productIdFromUrl(resolvedUrl);
      const method = Deno.env.get("ALIEXPRESS_PRODUCT_METHOD");
      if (!method) {
        return noStore(
          {
            error: {
              code: "provider_not_configured",
              message: "The AliExpress product method is not configured.",
            },
          },
          { status: 503 },
        );
      }

      // `productdetail.get` takes the plural `product_ids`; the singular form
      // is accepted but answers with an empty result.
      const providerResult = await signedAliExpressRequest(method, {
        product_ids: productId,
      });
      const imageValue = findProviderValue(providerResult, [
        "product_small_image_urls",
        "product_main_image_url",
        "image_urls",
      ]);
      const catalog = await dsCatalog(context.supabaseAdmin, productId);
      // The affiliate images lead because they are the ones this function has
      // always returned and a curator has already been choosing a hero from;
      // the Dropshipping set extends that rather than reordering it.
      const media = [
        ...new Set([...boundedStrings(imageValue, 24), ...catalog.media]),
      ].slice(0, 24);

      // The affiliate reply leads, Dropshipping answers when it is silent.
      // A product outside the affiliate feed returns an empty result for a
      // link that resolved perfectly well, and the import used to arrive with
      // no title — reported to the curator as "the provider did not return a
      // source title", which named the symptom and not the cause.
      const sourceTitle = stringOrNull(
        findProviderValue(providerResult, [
          "product_title",
          "subject",
          "title",
        ]),
      ) ?? catalog.title;

      return noStore({
        source: {
          product_id: productId,
          canonical_url: resolvedUrl.toString(),
          mapped_category_id: await mappedCategory(
            context.supabaseAdmin,
            sourceCategoryFrom(providerResult),
          ),
        },
        content: {
          source_title: sourceTitle,
          // No Dropshipping counterpart: that reply carries the description
          // only as `detail`/`mobile_detail`, seller-authored HTML which
          // `evidenceFrom` strips and nothing may render.
          source_description: stringOrNull(
            findProviderValue(providerResult, [
              "product_description",
              "description",
            ]),
          ),
        },
        trust: {
          // The affiliate reply leads because it is what this field has always
          // meant; Dropshipping fills it only where the affiliate one is
          // silent, so an existing value never changes shape under a curator.
          positive_feedback_percent: findProviderValue(providerResult, [
            "evaluate_rate",
            "positive_feedback_rate",
          ]) ?? catalog.positiveFeedbackPercent,
          orders_30d: findProviderValue(providerResult, [
            "lastest_volume",
            "orders_30d",
          ]) ?? catalog.orders30d,
          // No affiliate fallback, unlike the two fields above: the affiliate
          // `productdetail.get` reply carries neither figure, so Dropshipping
          // is not a supplement here but the only source. Null therefore
          // means the grant is lapsed, not that nobody has rated the product.
          avg_evaluation_rating: catalog.avgEvaluationRating,
          evaluation_count: catalog.evaluationCount,
        },
        // What the curator is accepting as the baseline. Frozen into
        // `ali_product_snapshots` by the draft writer, and the only thing
        // `ali-live` can later call a price drop against.
        price: {
          amount: numberOrNull(
            findProviderValue(providerResult, [
              "target_sale_price",
              "sale_price",
              "target_app_sale_price",
            ]),
          ) ?? catalog.variants[0]?.price_amount ?? null,
          currency: currencyOrNull(
            findProviderValue(providerResult, [
              "target_sale_price_currency",
              "sale_price_currency",
            ]),
          ) ?? catalog.variants[0]?.price_currency ?? null,
        },
        media,
        variants: catalog.variants,
        // Read-only source evidence shown beside the template inputs. It is
        // deliberately not `product_specs`: `field_id` there points at a
        // governed template field, and a provider attribute name is not one.
        properties: catalog.properties,
        store: {
          name: catalog.storeName,
          country_code: catalog.storeCountry,
        },
        video: catalog.video,
        // The frozen record of what the provider said at import. Nothing has
        // ever written `ali_product_snapshots`, which is why `ali-live` has
        // had no price to compare against and the price-drop pill could never
        // fire. The draft writer stores this verbatim.
        source_payload: catalog.payload,
        completeness: {
          has_title: sourceTitle !== null,
          has_media: media.length > 0,
          requires_editor_review: true,
        },
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
