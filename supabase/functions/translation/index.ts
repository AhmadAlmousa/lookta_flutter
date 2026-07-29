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
import { objectValue, requiredString } from "../_shared/validation.ts";

const actions = new Set([
  "translate_fields",
  "translate_product",
  "translate_template",
  "generate_ui_strings",
  "backfill_catalog",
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
          "The translation action is not supported.",
        );
      }
      if (
        ["generate_ui_strings", "backfill_catalog"].includes(action) &&
        role !== "administrator"
      ) {
        throw new HttpError(
          403,
          "forbidden",
          "This action is administrator-only.",
        );
      }

      const targetLanguage = requiredString(body, "target_language", 8);
      if (!/^[a-z]{2}(?:-[A-Z]{2})?$/.test(targetLanguage)) {
        throw new HttpError(
          400,
          "invalid_language",
          "target_language is invalid.",
        );
      }
      const content = objectValue(body, "content");
      const result = await callProviderGateway(
        context.supabaseAdmin,
        "ai_translation",
        "LOOKTA_TRANSLATION_PROVIDER_URL",
        "LOOKTA_TRANSLATION_PROVIDER_KEY",
        {
          action,
          source_language: body.source_language ?? "auto",
          target_language: targetLanguage,
          content,
          constraints: {
            preserve_empty_existing_values: false,
            preserve_canonical_values: true,
            output: "json_object",
          },
        },
      );
      return noStore({ action, target_language: targetLanguage, result });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
