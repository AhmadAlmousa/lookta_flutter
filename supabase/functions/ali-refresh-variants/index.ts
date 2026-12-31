import { withSupabase } from "@supabase/server";

import { callDs } from "../_shared/aliexpress_ds.ts";
import { ProviderRefusal } from "../_shared/aliexpress_gateway.ts";
import { normalizeDsCatalog } from "../_shared/ds_catalog.ts";
import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import { requiredUuid } from "../_shared/validation.ts";

/// Re-reads a product's purchasable options from the Dropshipping catalogue.
///
/// `create_product_draft` writes `product_variants` once, at import, and
/// `dsCatalog` turns every Dropshipping failure into the empty catalogue so an
/// outage cannot fail an import. Those two together mean a product imported
/// while the grant was lapsed has no options at all — no labels, no prices,
/// and none of the per-option photographs the product page shows — and nothing
/// ever went back for them. This is the way back.
///
/// It is the *only* way: `update_product_draft` refuses to carry a label, a
/// price or an image from a client, because that would be a way to rewrite
/// source evidence, and `replace_product_variants` is granted to the service
/// role alone. So the options a curator ends up with are always the ones the
/// provider just stated, never ones anybody typed.
///
/// The reply says what changed rather than just succeeding, because "refreshed"
/// and "the seller still publishes no photographs for these options" look
/// identical from the outside and only one of them is worth trying again.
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
      const productId = requiredUuid(body, "product_id");

      // Read through the caller's own client: row-level security decides
      // whether this person may see the product at all, before the provider is
      // troubled and before the service-role write is considered. The RPC
      // checks the authority again for the write itself.
      const { data: product } = await context.supabase
        .from("products")
        .select("id,ali_product_id")
        .eq("id", productId)
        .maybeSingle();
      if (!product?.ali_product_id) {
        throw new HttpError(
          404,
          "product_not_found",
          "The product does not exist, or has no source identifier.",
        );
      }

      let reply: Record<string, unknown> | null;
      try {
        reply = await callDs(
          context.supabaseAdmin,
          "aliexpress.ds.product.get",
          {
            product_id: product.ali_product_id,
            // The import market, matching `ali-ingest`: a curator refreshes one
            // catalogue entry, and which country a shopper reads it from is
            // decided per view by `ali-live`.
            ship_to_country: "SA",
            target_currency: "USD",
            target_language: "en",
          },
        );
      } catch (error) {
        if (!(error instanceof ProviderRefusal)) throw error;
        // Each refusal needs a different next step, and only a dead token is
        // mended by reconnecting.
        switch (error.kind) {
          case "token":
            throw new HttpError(
              503,
              "provider_unavailable",
              "AliExpress did not accept the Dropshipping connection. " +
                "Reconnect it on /admin/settings and try again.",
            );
          case "not_found":
            throw new HttpError(
              422,
              "source_product_missing",
              "AliExpress no longer lists this product.",
            );
          case "not_sold_here":
            throw new HttpError(
              422,
              "source_product_not_sold_here",
              "AliExpress does not sell this product to Saudi Arabia.",
            );
          default:
            throw error;
        }
      }
      if (reply === null) {
        throw new HttpError(
          503,
          "provider_unavailable",
          "The Dropshipping grant is not connected. Reconnect it on " +
            "/admin/settings and try again.",
        );
      }

      const catalog = normalizeDsCatalog(reply);
      if (catalog.variants.length === 0) {
        // Not an error the caller can act on by retrying, and emphatically not
        // a reason to delete what is stored: this product may simply be sold
        // without options.
        return noStore({
          added: 0,
          updated: 0,
          removed: 0,
          with_image: 0,
          detail: "The provider lists no purchasable options for this product.",
        });
      }

      const { data, error } = await context.supabaseAdmin.rpc(
        "replace_product_variants",
        {
          p_product_id: productId,
          p_variants: catalog.variants as unknown as never,
          p_actor_id: userId,
        },
      );
      if (error) {
        console.error("Variant refresh RPC failed", error.code);
        throw new HttpError(
          error.code === "42501" ? 403 : 422,
          "variant_refresh_failed",
          error.message,
        );
      }

      return noStore(data);
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
