import { withSupabase } from "@supabase/server";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import {
  base64ToBytes,
  bytesToBase64,
  downloadImage,
} from "../_shared/media.ts";
import { callProviderGateway } from "../_shared/provider.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import { requiredString, requiredUuid } from "../_shared/validation.ts";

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
      const productId = requiredUuid(body, "product_id");
      const sourceUrl = requiredString(body, "source_url", 2_048);
      const instruction = requiredString(body, "instruction", 2_000);

      // The status filter mirrors `private.can_edit_product`, which has always
      // let an administrator correct a product at any status. Hard-coding
      // `draft|rejected` for everyone made this route the one place stricter
      // than the authority, so an administrator fixing a live product's image
      // was refused by a rule written for curators. Row-level security still
      // decides the rest: `context.supabase` runs as the caller.
      const editableStatuses: readonly Database["public"]["Enums"][
        "product_status"
      ][] = role === "administrator"
        ? ["draft", "rejected", "pending", "approved", "unpublished"]
        : ["draft", "rejected"];
      const { data: product } = await context.supabase
        .from("products")
        .select("id,status")
        .eq("id", productId)
        .in("status", editableStatuses)
        .maybeSingle();
      if (!product) {
        throw new HttpError(
          403,
          "product_not_editable",
          "The product is not editable by this user.",
        );
      }

      const inputImage = await downloadImage(sourceUrl);
      const providerResult = await callProviderGateway(
        context.supabaseAdmin,
        "ai_image",
        "LOOKTA_IMAGE_PROVIDER_KEY",
        {
          instruction,
          image: {
            mime_type: inputImage.mimeType,
            base64: bytesToBase64(inputImage.bytes),
          },
          constraints: {
            allowed_output_types: ["image/jpeg", "image/png", "image/webp"],
            human_fidelity_review_required: true,
          },
        },
      );
      const imageBase64 = providerResult.image_base64;
      const mimeType = providerResult.mime_type;
      if (
        typeof imageBase64 !== "string" ||
        typeof mimeType !== "string" ||
        !["image/jpeg", "image/png", "image/webp"].includes(mimeType)
      ) {
        throw new HttpError(
          502,
          "provider_error",
          "The image provider returned invalid output.",
        );
      }

      const extension = {
        "image/jpeg": "jpg",
        "image/png": "png",
        "image/webp": "webp",
      }[mimeType];
      const storagePath =
        `${productId}/generated/${crypto.randomUUID()}.${extension}`;
      const output = base64ToBytes(imageBase64);
      const { error: uploadError } = await context.supabaseAdmin.storage
        .from("product-media")
        .upload(storagePath, output, {
          contentType: mimeType,
          upsert: false,
        });
      if (uploadError) {
        console.error("Generated media upload failed", uploadError.message);
        throw new HttpError(
          503,
          "storage_unavailable",
          "The generated image could not be staged.",
        );
      }

      return noStore({
        storage_path: storagePath,
        mime_type: mimeType,
        provenance: {
          generated: true,
          provider: providerResult.provider ?? "configured_gateway",
          model: providerResult.model ?? null,
          human_fidelity_review_required: true,
        },
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
