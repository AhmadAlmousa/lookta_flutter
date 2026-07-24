import { withSupabase } from "@supabase/server";

import type { Database, Json } from "../_shared/database.types.ts";
import {
  errorResponse,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import {
  arrayValue,
  optionalString,
  optionalUuid,
  requiredString,
  requiredUuid,
} from "../_shared/validation.ts";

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

      const sourceUrl = requiredString(body, "source_url", 2_048);
      const templateId = optionalUuid(body, "template_id");
      const { data, error } = await context.supabase.rpc(
        "create_product_draft",
        {
          p_slug: requiredString(body, "slug", 180),
          p_category_id: requiredUuid(body, "category_id"),
          // PostgREST accepts null here although generated RPC types omit it.
          p_template_id: templateId ?? (null as unknown as string),
          p_title_ar: requiredString(body, "title_ar", 240),
          p_ali_product_id: requiredString(body, "ali_product_id", 100),
          p_source_url: sourceUrl,
          p_description_ar: optionalString(body, "description_ar", 20_000) ??
            "",
          p_media: arrayValue(body, "media", 24) as unknown as Json,
          p_variants: arrayValue(body, "variants", 100) as unknown as Json,
        },
      );
      if (error) {
        console.error("Draft RPC failed", error.code);
        return noStore(
          {
            error: {
              code: "draft_creation_failed",
              message: error.message,
            },
          },
          { status: error.code === "42501" ? 403 : 422 },
        );
      }
      return noStore({ product: data }, { status: 201 });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
