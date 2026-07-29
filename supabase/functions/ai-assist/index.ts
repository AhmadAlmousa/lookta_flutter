import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { callProviderGateway } from "../_shared/provider.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import {
  objectValue,
  optionalUuid,
  requiredString,
} from "../_shared/validation.ts";

const actions = new Set([
  "draft_product",
  "improve_field",
  "generate_pros_cons",
  "generate_use_cases",
  "suggest_template",
  "compare_products",
  "assist_review",
  "explain_opportunity",
]);

export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const body = await readJsonObject(request);
      const userId = userIdFromClaims(context.userClaims);
      const role = await requireRole(
        context.supabaseAdmin,
        userId,
        ["curator", "administrator"],
      );
      const action = requiredString(body, "action", 60);
      if (!actions.has(action)) {
        throw new HttpError(
          400,
          "invalid_action",
          "The AI action is not supported.",
        );
      }
      if (
        ["assist_review", "explain_opportunity"].includes(action) &&
        role !== "administrator"
      ) {
        throw new HttpError(
          403,
          "forbidden",
          "This AI action is administrator-only.",
        );
      }

      const productId = optionalUuid(body, "product_id");
      if (productId) {
        const { data: product } = await context.supabase
          .from("products")
          .select("id")
          .eq("id", productId)
          .maybeSingle();
        if (!product) {
          throw new HttpError(404, "product_not_found", "Product not found.");
        }
      }

      const input = objectValue(body, "input");
      const result = await callProviderGateway(
        context.supabaseAdmin,
        "ai_text",
        "LOOKTA_TEXT_PROVIDER_URL",
        "LOOKTA_TEXT_PROVIDER_KEY",
        {
          action,
          product_id: productId,
          input,
          constraints: {
            output: "json_object",
            catalog_language: "ar",
            preserve_source_facts: true,
            human_review_required: true,
          },
        },
      );
      return noStore({
        action,
        result,
        human_review_required: true,
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
