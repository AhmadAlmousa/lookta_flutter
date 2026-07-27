import { withSupabase } from "@supabase/server";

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
