import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database } from "../_shared/database.types.ts";
import {
  findProviderValue,
  productIdFromUrl,
  resolveAliExpressUrl,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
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
          source_title: findProviderValue(providerResult, [
            "product_title",
            "subject",
            "title",
          ]),
          source_description: findProviderValue(providerResult, [
            "product_description",
            "description",
          ]),
        },
        trust: {
          positive_feedback_percent: findProviderValue(providerResult, [
            "evaluate_rate",
            "positive_feedback_rate",
          ]),
          orders_30d: findProviderValue(providerResult, [
            "lastest_volume",
            "orders_30d",
          ]),
        },
        media: boundedStrings(imageValue, 24),
        variants: [],
        completeness: {
          has_title: Boolean(
            findProviderValue(providerResult, ["product_title", "subject"]),
          ),
          has_media: boundedStrings(imageValue, 24).length > 0,
          requires_editor_review: true,
        },
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
