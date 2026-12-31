import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database, Json } from "../_shared/database.types.ts";
import { signedAliExpressRequest } from "../_shared/aliexpress.ts";
import {
  errorResponse,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";

import { type NormalizedOrder, normalizeOrder } from "./order.ts";
import { pageSize, readWindow, windowStart } from "./window.ts";

/// Manually-triggered ingestion of the AliExpress affiliate order feed.
///
/// This cannot be a scheduled SQL processor (decision 17's usual route): it
/// needs the AliExpress app secret, which SQL cannot hold, and it cannot be a
/// scheduled Edge Function either, because that needs the service key in
/// Vault and this project's Vault is empty (decision 22). So it ships behind
/// A15's manual "Jobs" trigger on the administrator dashboard, the same as
/// `ali-sync`, and both append to `job_runs` as their only record of having
/// run at all.
///
/// **`attributed_click_id` is never written here.** `affiliate-link` sends one
/// static, configured `tracking_id` for every click — not a per-click id — so
/// a returned order's `tracking_id`/`custom_parameters` cannot be matched back
/// to a row in `affiliate_clicks` with the documented flow. Guessing a match
/// would misattribute revenue; leaving the column null is the honest gap.

/// The provider's four independent status streams, each with its own state
/// (`affiliate_order_sync_state.stream_key = "affiliate_orders:<status>"`).
const statuses = [
  "Payment Completed",
  "Buyer Confirmed Receipt",
  "Completed Settlement",
  "Invalid",
] as const;

/// `time_type` picks which order timestamp the window filters on. The doc
/// only defines a matching type for three of the four statuses; "Invalid"
/// orders still carry a payment time, so that is the closest available
/// window rather than an invented fourth type.
function timeTypeFor(status: string): string {
  switch (status) {
    case "Buyer Confirmed Receipt":
      return "Buyer Confirmed Receipt Time";
    case "Completed Settlement":
      return "Completed Settlement Time";
    default:
      return "Payment Completed Time";
  }
}

/// Formats a moment as the provider's request-time string in
/// America/Los_Angeles, which does observe daylight time — unlike the fixed
/// offset [pstToIso] assumes for the response, this is a real zoned lookup.
function laTimeString(date: Date): string {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone: "America/Los_Angeles",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date);
  const get = (type: string) =>
    parts.find((part) => part.type === type)?.value ?? "00";
  return `${get("year")}-${get("month")}-${get("day")} ${get("hour")}:${
    get("minute")
  }:${get("second")}`;
}

interface SyncCounts {
  scanned: number;
  changed: number;
  skipped: number;
  failed: number;
  errorSamples: Record<string, unknown>[];
}

async function resolveProductId(
  client: SupabaseClient<Database>,
  aliProductId: string | null,
): Promise<string | null> {
  if (!aliProductId) return null;
  const { data } = await client
    .from("products")
    .select("id")
    .eq("ali_product_id", aliProductId)
    .maybeSingle();
  return data?.id ?? null;
}

/// Upserts one order and, only when its status is new or has moved, appends
/// one row to `affiliate_order_status_history` — never on a pass where the
/// status hasn't changed, which would defeat the table's auditable-transition
/// purpose.
async function upsertOrder(
  client: SupabaseClient<Database>,
  normalized: NormalizedOrder,
): Promise<boolean> {
  const { data: existing, error: selectError } = await client
    .from("affiliate_orders")
    .select("id, normalized_status")
    .eq("external_order_id", normalized.externalOrderId)
    .maybeSingle();
  if (selectError) throw selectError;

  const productId = await resolveProductId(client, normalized.aliProductId);
  const { data: upserted, error: upsertError } = await client
    .from("affiliate_orders")
    .upsert(
      {
        external_order_id: normalized.externalOrderId,
        ali_product_id: normalized.aliProductId,
        product_id: productId,
        country_code: normalized.countryCode,
        normalized_status: normalized.normalizedStatus,
        units: normalized.units,
        currency_code: normalized.currencyCode,
        ordered_at: normalized.orderedAt,
        settled_at: normalized.settledAt,
        source_payload: normalized.sourcePayload as unknown as Json,
      },
      { onConflict: "external_order_id" },
    )
    .select("id")
    .single();
  if (upsertError) throw upsertError;

  const statusChanged = !existing ||
    existing.normalized_status !== normalized.normalizedStatus;
  if (statusChanged) {
    const { error: historyError } = await client
      .from("affiliate_order_status_history")
      .insert({
        order_id: upserted.id,
        normalized_status: normalized.normalizedStatus,
        source_status: normalized.sourceStatus,
        source_payload: normalized.sourcePayload as unknown as Json,
      });
    if (historyError) throw historyError;
  }
  return statusChanged;
}

/// Records a failure, keeping the first ten as samples for `job_runs`.
function recordFailure(
  counts: SyncCounts,
  subject: Record<string, string>,
  error: unknown,
): void {
  counts.failed += 1;
  if (counts.errorSamples.length >= 10) return;
  // A PostgREST error is a plain object, so `String` would lose its message.
  const message = (error as { message?: unknown } | null)?.message;
  counts.errorSamples.push({
    ...subject,
    message: typeof message === "string" ? message : String(error),
  });
}

/// Reads and stores one status stream.
///
/// `last_succeeded_at` moves only when every order in the window was stored,
/// and it is what the next window starts from, so an order that failed is read
/// again until it is saved.
async function syncStream(
  client: SupabaseClient<Database>,
  status: string,
  counts: SyncCounts,
): Promise<void> {
  const streamKey = `affiliate_orders:${status}`;
  const { data: state, error: stateError } = await client
    .from("affiliate_order_sync_state")
    .select("last_succeeded_at")
    .eq("stream_key", streamKey)
    .maybeSingle();
  if (stateError) throw stateError;

  const now = new Date();
  const { error: startError } = await client
    .from("affiliate_order_sync_state")
    .upsert({ stream_key: streamKey, last_started_at: now.toISOString() });
  if (startError) throw startError;

  const start = windowStart(
    now,
    state?.last_succeeded_at ? new Date(state.last_succeeded_at) : null,
  );
  const orders = await readWindow((startIndex) =>
    signedAliExpressRequest("aliexpress.affiliate.order.listbyindex", {
      status,
      time_type: timeTypeFor(status),
      start_time: laTimeString(start),
      end_time: laTimeString(now),
      page_size: String(pageSize),
      ...(startIndex === undefined ? {} : { start_query_index_id: startIndex }),
    })
  );

  const failedBefore = counts.failed;
  for (const raw of orders) {
    counts.scanned += 1;
    const normalized = raw && typeof raw === "object"
      ? normalizeOrder(raw as Record<string, unknown>)
      : null;
    if (normalized === null) {
      recordFailure(counts, { stream: status }, "An order has no identifier.");
      continue;
    }
    try {
      if (await upsertOrder(client, normalized)) counts.changed += 1;
      else counts.skipped += 1;
    } catch (error) {
      recordFailure(
        counts,
        { external_order_id: normalized.externalOrderId },
        error,
      );
    }
  }
  if (counts.failed > failedBefore) return;

  const { error: finishError } = await client
    .from("affiliate_order_sync_state")
    .upsert({ stream_key: streamKey, last_succeeded_at: now.toISOString() });
  if (finishError) throw finishError;
}

async function syncAffiliateOrders(
  client: SupabaseClient<Database>,
): Promise<SyncCounts> {
  const counts: SyncCounts = {
    scanned: 0,
    changed: 0,
    skipped: 0,
    failed: 0,
    errorSamples: [],
  };
  for (const status of statuses) {
    try {
      await syncStream(client, status, counts);
    } catch (error) {
      recordFailure(counts, { stream: status }, error);
    }
  }
  return counts;
}

export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    const client = context.supabaseAdmin;
    let jobRunId: string | null = null;
    try {
      requirePost(request);
      await readJsonObject(request);
      const actorId = userIdFromClaims(context.userClaims);
      await requireRole(client, actorId, ["administrator"]);

      const { data: jobRun, error: jobRunError } = await client
        .from("job_runs")
        .insert({
          job_name: "ali-orders",
          status: "running",
          started_at: new Date().toISOString(),
        })
        .select("id")
        .single();
      if (jobRunError) throw jobRunError;
      jobRunId = jobRun.id;

      const counts = await syncAffiliateOrders(client);
      // An order that could not be stored is an unfinished run. Calling it a
      // success is how a lost order would go unnoticed.
      const jobStatus = counts.failed > 0 ? "failed" : "succeeded";

      await client.from("job_runs").update({
        status: jobStatus,
        finished_at: new Date().toISOString(),
        scanned_count: counts.scanned,
        changed_count: counts.changed,
        skipped_count: counts.skipped,
        failed_count: counts.failed,
        error_samples: counts.errorSamples as unknown as Json,
      }).eq("id", jobRunId);

      return noStore({
        job_run_id: jobRunId,
        status: jobStatus,
        scanned_count: counts.scanned,
        changed_count: counts.changed,
        skipped_count: counts.skipped,
        failed_count: counts.failed,
      });
    } catch (error) {
      if (jobRunId) {
        const message = error instanceof Error ? error.message : String(error);
        await client.from("job_runs").update({
          status: "failed",
          finished_at: new Date().toISOString(),
          error_samples: [{ message }],
        }).eq("id", jobRunId);
        return noStore({
          job_run_id: jobRunId,
          status: "failed",
          scanned_count: 0,
          changed_count: 0,
          skipped_count: 0,
          failed_count: 0,
        });
      }
      return errorResponse(error);
    }
  }),
};
