import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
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

function findProviderValue(
  value: unknown,
  keys: readonly string[],
  depth = 0,
): unknown {
  if (depth > 5 || !value || typeof value !== "object") return undefined;
  if (Array.isArray(value)) {
    for (const item of value.slice(0, 20)) {
      const found = findProviderValue(item, keys, depth + 1);
      if (found !== undefined) return found;
    }
    return undefined;
  }

  const record = value as Record<string, unknown>;
  for (const key of keys) {
    if (record[key] !== undefined) return record[key];
  }
  for (const child of Object.values(record).slice(0, 40)) {
    const found = findProviderValue(child, keys, depth + 1);
    if (found !== undefined) return found;
  }
  return undefined;
}

function boundedStrings(value: unknown, maximum: number): string[] {
  const values = Array.isArray(value)
    ? value
    : typeof value === "string"
    ? value.split(/[;,]/)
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

      const providerResult = await signedAliExpressRequest(method, {
        product_id: productId,
      });
      const imageValue = findProviderValue(providerResult, [
        "product_main_image_url",
        "product_small_image_urls",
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
