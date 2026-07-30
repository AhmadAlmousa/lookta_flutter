import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database, Json } from "../_shared/database.types.ts";
import {
  findProviderValue,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
import {
  errorResponse,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";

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

/// The provider's four independent status streams, each with its own cursor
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

/// Maps the provider's status string to Lookta's own short, lowercase names,
/// used consistently in `affiliate_orders.normalized_status` and
/// `affiliate_order_status_history.normalized_status`. An unrecognized value
/// is stored under `source_status` and falls back to "unknown" rather than
/// throwing, the same tolerance this project gives other provider enums.
const statusMap: Record<string, string> = {
  "Payment Completed": "paid",
  "Buyer Confirmed Receipt": "confirmed",
  "Completed Settlement": "settled",
  "Invalid": "invalid",
};

function normalizeStatus(sourceStatus: string): string {
  return statusMap[sourceStatus] ?? "unknown";
}

function stringFrom(value: unknown): string | null {
  if (typeof value === "number") return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads a provider amount, which arrives as a string and occasionally with
/// stray formatting (currency symbols, thousands separators).
function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string") return null;
  const cleaned = value.replace(/[^0-9.-]/g, "");
  if (cleaned === "" || cleaned === "-") return null;
  const parsed = Number.parseFloat(cleaned);
  return Number.isFinite(parsed) ? parsed : null;
}

/// Reads one of the provider's `yyyy-MM-dd HH:mm:ss` timestamps as an ISO
/// string Postgres can store in a `timestamptz`.
///
/// ponytail: assumes a fixed -08:00 offset because the doc literally labels
/// these times "PST", not "America/Los_Angeles" — the ~1 hour skew during
/// daylight time is an acceptable ceiling for sync bookkeeping. Revisit if
/// settlement-time precision to the minute ever matters.
function pstToIso(value: string | null): string | null {
  if (!value) return null;
  const match = value.match(/^(\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}:\d{2})$/);
  return match ? `${match[1]}T${match[2]}-08:00` : null;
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

export interface NormalizedOrder {
  externalOrderId: string;
  aliProductId: string | null;
  countryCode: string | null;
  normalizedStatus: string;
  sourceStatus: string;
  units: number;
  grossAmount: number | null;
  currencyCode: string | null;
  estimatedCommission: number | null;
  settledCommission: number | null;
  orderedAt: string | null;
  settledAt: string | null;
  sourcePayload: Record<string, unknown>;
}

/// Normalizes one order record from `order.listbyindex` (or `order.get`,
/// which shares the same field names). Pure — no network, no database.
///
/// Keyed on `sub_order_id`: it is the line-item-level identifier `order.get`
/// documents as queryable too, and it is what the behavioural spec names as
/// the upsert key. `order_id` (the parent order) is the fallback for the rare
/// record missing it, so a malformed entry is skipped rather than dropped
/// silently to nothing.
export function normalizeOrder(
  record: Record<string, unknown>,
): NormalizedOrder | null {
  const externalOrderId = stringFrom(record["sub_order_id"]) ??
    stringFrom(record["order_id"]);
  if (!externalOrderId) return null;

  const sourceStatus = stringFrom(record["order_status"]) ?? "";
  const normalizedStatus = normalizeStatus(sourceStatus);
  const units = Math.max(
    1,
    Math.trunc(numberFrom(record["product_count"]) ?? 1),
  );
  const paidAmount = numberFrom(record["paid_amount"]);
  const finishedAmount = numberFrom(record["finished_amount"]);
  const estimatedPaidCommission = numberFrom(
    record["estimated_paid_commission"],
  );
  const estimatedFinishedCommission = numberFrom(
    record["estimated_finished_commission"],
  );

  return {
    externalOrderId,
    aliProductId: stringFrom(record["product_id"]),
    countryCode: stringFrom(record["ship_to_country"]),
    normalizedStatus,
    sourceStatus,
    units,
    // The finished amount (post buyer-confirmation) is the more settled
    // figure once it exists; the paid amount is what is known at payment
    // time, before it does.
    grossAmount: finishedAmount ?? paidAmount,
    currencyCode: stringFrom(record["settled_currency"]),
    estimatedCommission: estimatedPaidCommission,
    // Only recorded once the order has actually reached settlement — before
    // that, "finished" commission is still an estimate the paid figure
    // already covers.
    settledCommission: normalizedStatus === "settled"
      ? estimatedFinishedCommission
      : null,
    orderedAt: pstToIso(stringFrom(record["paid_time"])),
    settledAt: pstToIso(stringFrom(record["completed_settlement_time"])),
    sourcePayload: record,
  };
}

/// Retries a provider call with linear backoff (4 attempts, 1.2s × attempt),
/// per the behavioural spec. `signedAliExpressRequest` reports every provider
/// refusal — rate limits included — as the same `provider_error`, so any
/// failure is retried rather than only a rate-limit-specific one.
async function callWithBackoff(
  method: string,
  parameters: Record<string, string>,
): Promise<Record<string, unknown>> {
  const attempts = 4;
  let lastError: unknown;
  for (let attempt = 1; attempt <= attempts; attempt += 1) {
    try {
      return await signedAliExpressRequest(method, parameters);
    } catch (error) {
      lastError = error;
      if (attempt === attempts) break;
      await new Promise((resolve) => setTimeout(resolve, 1_200 * attempt));
    }
  }
  throw lastError;
}

/// Rolling backfill window used when a stream has no cursor yet, and always
/// sent as `start_time`/`end_time` even once a cursor exists — the doc
/// requires both regardless.
const backfillWindowMs = 30 * 24 * 60 * 60 * 1000;

/// Provider page size cap, and how many pages one stream pages through per
/// invocation. Four streams × two pages bounds one invocation to at most
/// eight provider calls, matching the "batched calls...with backoff" shape
/// the behavioural spec asks for — Edge Functions have execution limits.
const pageSize = 50;
const maximumPagesPerStream = 2;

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
        gross_amount: normalized.grossAmount,
        currency_code: normalized.currencyCode,
        estimated_commission: normalized.estimatedCommission,
        settled_commission: normalized.settledCommission,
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

async function syncStream(
  client: SupabaseClient<Database>,
  status: string,
  counts: SyncCounts,
): Promise<void> {
  const streamKey = `affiliate_orders:${status}`;
  const { data: state } = await client
    .from("affiliate_order_sync_state")
    .select("cursor_value")
    .eq("stream_key", streamKey)
    .maybeSingle();

  const now = new Date();
  await client.from("affiliate_order_sync_state").upsert({
    stream_key: streamKey,
    last_started_at: now.toISOString(),
  });

  let cursor = state?.cursor_value ?? null;
  const startTime = new Date(now.getTime() - backfillWindowMs);

  for (let page = 0; page < maximumPagesPerStream; page += 1) {
    const parameters: Record<string, string> = {
      status,
      time_type: timeTypeFor(status),
      start_time: laTimeString(startTime),
      end_time: laTimeString(now),
      page_size: String(pageSize),
    };
    if (cursor) parameters.start_query_index_id = cursor;

    const providerResult = await callWithBackoff(
      "aliexpress.affiliate.order.listbyindex",
      parameters,
    );
    const ordersRaw = findProviderValue(providerResult, ["orders"]);
    const list = Array.isArray(ordersRaw) ? ordersRaw : [];

    for (const raw of list) {
      counts.scanned += 1;
      if (!raw || typeof raw !== "object") {
        counts.skipped += 1;
        continue;
      }
      const normalized = normalizeOrder(raw as Record<string, unknown>);
      if (!normalized) {
        counts.skipped += 1;
        continue;
      }
      try {
        if (await upsertOrder(client, normalized)) counts.changed += 1;
      } catch (error) {
        counts.failed += 1;
        if (counts.errorSamples.length < 10) {
          counts.errorSamples.push({
            external_order_id: normalized.externalOrderId,
            message: error instanceof Error ? error.message : String(error),
          });
        }
      }
    }

    const maxIndex = stringFrom(
      findProviderValue(providerResult, ["max_query_index_id"]),
    );
    if (!maxIndex || list.length < pageSize) {
      cursor = maxIndex ?? cursor;
      break;
    }
    cursor = maxIndex;
  }

  await client.from("affiliate_order_sync_state").upsert({
    stream_key: streamKey,
    cursor_value: cursor,
    last_succeeded_at: new Date().toISOString(),
  });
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
      counts.failed += 1;
      if (counts.errorSamples.length < 10) {
        counts.errorSamples.push({
          stream: status,
          message: error instanceof Error ? error.message : String(error),
        });
      }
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
      // Per-order failures still count as a succeeded run (they land in
      // `failed_count`); only every stream failing before anything was even
      // scanned makes the run itself a failure.
      const jobStatus = counts.failed > 0 && counts.changed === 0 &&
          counts.scanned === 0
        ? "failed"
        : "succeeded";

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
