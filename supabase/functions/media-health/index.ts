import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database } from "../_shared/database.types.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import { arrayValue, optionalString } from "../_shared/validation.ts";

import { hostOf, mapBounded, type Probe, probeUrl } from "./probe.ts";

/// Rows probed in one scan page.
const maximumPageSize = 40;

/// References one cleanup may remove.
const maximumCleanupSize = 50;

interface MediaRow {
  id: string;
  product_id: string;
  source_url: string | null;
  storage_path: string | null;
  is_hero: boolean;
  products: {
    slug: string;
    title_ar: string;
    status: string;
  } | null;
}

/// Checks one reference, whether it points at a provider URL or stored object.
async function checkRow(
  client: SupabaseClient<Database>,
  row: MediaRow,
): Promise<Probe> {
  if (row.storage_path) {
    // Lookta does not create stored images any more, but older rows may exist.
    // Signing is the cheapest authoritative existence check for a private
    // bucket, and it never leaves the project.
    const { error } = await client.storage
      .from("product-media")
      .createSignedUrl(row.storage_path, 60);
    return error
      ? { health: "missing", httpStatus: null, reason: "stored_object_gone" }
      : { health: "healthy", httpStatus: null, reason: "ok" };
  }
  if (!row.source_url) {
    return {
      health: "needs_review",
      httpStatus: null,
      reason: "no_reference",
    };
  }
  return probeUrl(row.source_url);
}

export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const body = await readJsonObject(request);
      const actorId = userIdFromClaims(context.userClaims);
      // `verify_jwt` already stops an anonymous call; this is the same second
      // check `ali-ingest` and `ali-discover` make in the function body.
      await requireRole(context.supabaseAdmin, actorId, ["administrator"]);

      const client = context.supabaseAdmin;
      const action = optionalString(body, "action", 20) ?? "scan";

      if (action === "scan") {
        const offset = Math.max(0, Math.trunc(numberOr(body.offset, 0)));
        const limit = Math.min(
          maximumPageSize,
          Math.max(1, Math.trunc(numberOr(body.limit, 20))),
        );

        // Approved products only: an unpublished draft's broken image is the
        // curator's to fix in the editor, not a catalogue health incident.
        const { data, error } = await client
          .from("product_media")
          .select(
            "id, product_id, source_url, storage_path, is_hero, " +
              "products!inner(slug, title_ar, status)",
          )
          .eq("products.status", "approved")
          .order("product_id")
          .order("sort_order")
          .range(offset, offset + limit);
        if (error) throw error;

        const rows = (data ?? []) as unknown as MediaRow[];
        const page = rows.slice(0, limit);
        const probes = await mapBounded(
          page,
          (row) => checkRow(client, row),
        );

        const items = page.map((row, index) => ({
          media_id: row.id,
          product_id: row.product_id,
          product_slug: row.products?.slug ?? "",
          product_title: row.products?.title_ar ?? "",
          source_url: row.source_url,
          storage_path: row.storage_path,
          host: hostOf(row.source_url),
          is_hero: row.is_hero,
          health: probes[index].health,
          http_status: probes[index].httpStatus,
          reason: probes[index].reason,
        }));

        return noStore({
          page: {
            offset,
            limit,
            has_more: rows.length > limit,
          },
          summary: {
            checked: items.length,
            healthy: items.filter((item) => item.health === "healthy").length,
            missing: items.filter((item) => item.health === "missing").length,
            needs_review: items.filter((item) => item.health === "needs_review")
              .length,
          },
          items,
        });
      }

      if (action !== "cleanup") {
        throw new HttpError(
          400,
          "invalid_action",
          "The action is not supported.",
        );
      }

      const requested = arrayValue(body, "media_ids", maximumCleanupSize)
        .map((value) => {
          if (typeof value !== "string") {
            throw new HttpError(
              400,
              "invalid_input",
              "media_ids must be identifiers.",
            );
          }
          return value;
        });
      if (requested.length === 0) {
        throw new HttpError(
          400,
          "invalid_input",
          "media_ids must not be empty.",
        );
      }

      const { data, error } = await client
        .from("product_media")
        .select("id, product_id, source_url, storage_path, is_hero")
        .in("id", requested);
      if (error) throw error;

      const rows = (data ?? []) as unknown as MediaRow[];
      // The critical safety rule: every reference is re-probed at cleanup time,
      // and anything that answers healthy now is skipped. A reference that has
      // recovered, or that was replaced since the scan, is never removed.
      const probes = await mapBounded(
        rows,
        (row) => checkRow(client, row),
      );
      const removable = rows
        .filter((_, index) => probes[index].health === "missing")
        .map((row) => row.id);
      const recovered = rows.length - removable.length;

      if (removable.length === 0) {
        return noStore({
          requested: requested.length,
          recovered,
          removed: 0,
          product_ids: [],
          unpublished_product_ids: [],
        });
      }

      const { data: outcome, error: cleanupError } = await client.rpc(
        "resolve_media_health",
        { p_media_ids: removable, p_actor_id: actorId },
      );
      if (cleanupError) throw cleanupError;

      const result = (outcome ?? {}) as {
        removed_count?: number;
        product_ids?: string[];
        unpublished_product_ids?: string[];
      };
      return noStore({
        requested: requested.length,
        recovered,
        removed: result.removed_count ?? 0,
        product_ids: result.product_ids ?? [],
        unpublished_product_ids: result.unpublished_product_ids ?? [],
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};

function numberOr(value: unknown, fallback: number): number {
  return typeof value === "number" && Number.isFinite(value) ? value : fallback;
}
