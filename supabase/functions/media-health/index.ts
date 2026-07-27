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
import { approvedMediaUrl } from "../_shared/media.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";
import { arrayValue, optionalString } from "../_shared/validation.ts";

/// Health of one stored gallery reference.
///
/// `needs_review` is deliberately separate from `missing`: a timeout, a refused
/// host, or a server error says nothing about whether the image still exists,
/// and the cleanup flow must never treat "we could not tell" as "it is gone".
type Health = "healthy" | "missing" | "needs_review";

interface Probe {
  health: Health;
  httpStatus: number | null;
  reason: string;
}

/// Rows probed in one scan page.
const maximumPageSize = 40;

/// References one cleanup may remove.
const maximumCleanupSize = 50;

/// Concurrent probes.
///
/// ponytail: fixed width, not a rate limiter. Raise it if a scan of a large
/// catalogue becomes the bottleneck; a shared host budget would be the upgrade.
const probeWidth = 6;

const requestTimeoutMs = 8_000;

/// Probes one provider URL without downloading the image.
///
/// A HEAD is tried first because it costs a single round trip. Some CDNs refuse
/// it, so a refusal falls back to a one-byte ranged GET rather than being
/// reported as a missing image.
async function probeUrl(value: string): Promise<Probe> {
  let url: URL;
  try {
    url = approvedMediaUrl(value);
  } catch {
    return {
      health: "needs_review",
      httpStatus: null,
      reason: "host_not_approved",
    };
  }

  const head = await sendProbe(url, "HEAD");
  if (head.reason !== "method_not_allowed") {
    return head;
  }
  return sendProbe(url, "GET");
}

async function sendProbe(url: URL, method: "HEAD" | "GET"): Promise<Probe> {
  let target = url;
  for (let redirect = 0; redirect < 3; redirect += 1) {
    let response: Response;
    try {
      response = await fetch(target, {
        method,
        redirect: "manual",
        headers: method === "GET"
          ? { accept: "image/*", range: "bytes=0-0" }
          : { accept: "image/*" },
        signal: AbortSignal.timeout(requestTimeoutMs),
      });
    } catch {
      return {
        health: "needs_review",
        httpStatus: null,
        reason: "unreachable",
      };
    }
    // A ranged GET keeps a body open even when it is one byte; releasing it
    // here stops the connection from being held for the whole scan.
    await response.body?.cancel();

    if (response.status >= 300 && response.status < 400) {
      const location = response.headers.get("location");
      if (!location) {
        return {
          health: "needs_review",
          httpStatus: response.status,
          reason: "redirect_without_location",
        };
      }
      try {
        target = approvedMediaUrl(new URL(location, target).toString());
      } catch {
        return {
          health: "needs_review",
          httpStatus: response.status,
          reason: "redirected_off_approved_host",
        };
      }
      continue;
    }

    if (response.status === 405 || response.status === 501) {
      return {
        health: "needs_review",
        httpStatus: response.status,
        reason: "method_not_allowed",
      };
    }
    if (response.status === 404 || response.status === 410) {
      return { health: "missing", httpStatus: response.status, reason: "gone" };
    }
    if (response.ok || response.status === 206) {
      return { health: "healthy", httpStatus: response.status, reason: "ok" };
    }
    return {
      health: "needs_review",
      httpStatus: response.status,
      reason: "unexpected_status",
    };
  }
  return {
    health: "needs_review",
    httpStatus: null,
    reason: "too_many_redirects",
  };
}

/// Runs [work] over [items] a fixed number at a time, preserving order.
async function mapBounded<T, R>(
  items: readonly T[],
  work: (item: T) => Promise<R>,
): Promise<R[]> {
  const results: R[] = [];
  for (let start = 0; start < items.length; start += probeWidth) {
    const slice = items.slice(start, start + probeWidth);
    results.push(...await Promise.all(slice.map(work)));
  }
  return results;
}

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

function hostOf(value: string | null): string | null {
  if (!value) return null;
  try {
    return new URL(value).hostname;
  } catch {
    return null;
  }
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

export const testables = { probeUrl, sendProbe, mapBounded, hostOf };
