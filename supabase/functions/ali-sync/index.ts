import { withSupabase } from "@supabase/server";
import type { SupabaseClient } from "@supabase/supabase-js";

import type { Database, Json } from "../_shared/database.types.ts";
import {
  findProviderValue,
  signedAliExpressRequest,
} from "../_shared/aliexpress.ts";
import { readLogistics } from "../_shared/ds_logistics.ts";
import {
  errorResponse,
  HttpError,
  noStore,
  readJsonObject,
  requirePost,
} from "../_shared/http.ts";
import { requireRole, userIdFromClaims } from "../_shared/roles.ts";

/// A2: re-fetches live AliExpress values for the catalogue and records drift
/// for administrator review, never overwriting the frozen editorial snapshot.
///
/// D5 is folded in rather than shipped as a second function, per the plan:
/// the same run also asks the Dropshipping application whether each still-sold
/// product still ships to Lookta's primary market, because that answer is
/// exactly the kind of drift this job already exists to surface.

/// The method this app key is entitled to for live price, feedback and order
/// figures — the same one `ali-live` and `ali-ingest` already call.
const liveMethod = "aliexpress.affiliate.productdetail.get";

/// Bounded per invocation, for the same reason `media-health`'s page is
/// bounded and the sibling `ali-orders` job cursors instead of scanning the
/// whole catalogue in one call: an Edge Function has an execution-time
/// ceiling, and a manually-triggered job (decision 22) has no retry loop of
/// its own if it times out mid-batch.
const maximumPageSize = 25;

/// `product_ids` accepts a comma-separated list (the documented example is
/// `"11111,22222"`), so a page is fetched in a handful of calls rather than
/// one call per product.
const providerBatchSize = 10;

/// The import market `ali-ingest` already hardcodes and the default a
/// `profiles` row ships with. Nothing here is per-shopper: one catalogue-wide
/// sync needs one reference market, not one per viewer.
const shopperPrimaryMarket = "SA";

/// A price move below this is noise; the behaviour doc's own threshold.
const priceChangeThreshold = 0.05;

function numberOr(value: unknown, fallback: number): number {
  return typeof value === "number" && Number.isFinite(value) ? value : fallback;
}

/// Reads a provider numeric field, which arrives as a string and sometimes
/// carries a trailing percent sign.
function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number.parseFloat(value.replace("%", ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

function chunk<T>(items: readonly T[], size: number): T[][] {
  const chunks: T[][] = [];
  for (let start = 0; start < items.length; start += size) {
    chunks.push(items.slice(start, start + size));
  }
  return chunks;
}

/// Pulls the product list out of a `productdetail.get` reply.
///
/// The gateway has shipped both `products: [...]` and
/// `products: { product: [...] }` for this method (`ali-discover` documents
/// the same inconsistency for its own call), so both shapes are read.
function productRecordsFrom(
  result: Record<string, unknown>,
): Record<string, unknown>[] {
  const products = findProviderValue(result, ["products"]);
  const list = Array.isArray(products)
    ? products
    : products && typeof products === "object"
    ? (products as Record<string, unknown>)["product"]
    : undefined;
  if (!Array.isArray(list)) return [];
  return list.filter(
    (item): item is Record<string, unknown> =>
      Boolean(item) && typeof item === "object",
  );
}

export interface LiveSnapshot {
  price_amount: number | null;
  price_currency: string | null;
  positive_feedback_percent: number | null;
  orders_30d: number | null;
  is_available: boolean;
}

/// Reads one product's record out of a batched `productdetail.get` reply.
///
/// `record` is `undefined` when the id was requested but did not come back —
/// the provider filters a product out of the reply rather than flagging it
/// when it will not sell to the requested `country`, the same behaviour
/// `ali-live` documents for a single-product call. Absence is therefore read
/// as "no longer available", not as a fetch failure.
export function normalizeLiveSnapshot(
  record: Record<string, unknown> | undefined,
): LiveSnapshot {
  if (!record) {
    return {
      price_amount: null,
      price_currency: null,
      positive_feedback_percent: null,
      orders_30d: null,
      is_available: false,
    };
  }

  const targetPrice = numberFrom(record["target_sale_price"]);
  const price = targetPrice ?? numberFrom(record["sale_price"]);
  const currency = stringFrom(
    targetPrice === null
      ? record["sale_price_currency"]
      : record["target_sale_price_currency"],
  );
  return {
    price_amount: price,
    price_currency: currency?.toUpperCase() ?? null,
    positive_feedback_percent: numberFrom(record["evaluate_rate"]),
    orders_30d: numberFrom(record["lastest_volume"]),
    is_available: true,
  };
}

export interface FrozenSnapshot {
  price_amount: number | null;
  positive_feedback_percent: number | null;
  orders_30d: number | null;
}

export type FieldDiff = Record<string, { from: unknown; to: unknown }>;

const comparedFields = [
  "price_amount",
  "positive_feedback_percent",
  "orders_30d",
] as const;

/// Compares the frozen editorial columns to a live reading.
///
/// Only these three fields are frozen columns on `products`. Commission is
/// not one of them — `productdetail.get` can answer it, but nothing on
/// `products` records a baseline commission to compare against, so a
/// commission-drop alert is not reachable from this data source alone. That
/// is a documented gap, not an oversight.
export function diffFor(
  frozen: FrozenSnapshot,
  live: FrozenSnapshot,
): FieldDiff | null {
  const diff: FieldDiff = {};
  for (const field of comparedFields) {
    if (frozen[field] !== live[field]) {
      diff[field] = { from: frozen[field], to: live[field] };
    }
  }
  return Object.keys(diff).length > 0 ? diff : null;
}

export type Availability =
  | "available"
  | "unavailable"
  | "no_longer_ships_to_market";

/// Folds the affiliate availability signal and the Dropshipping one into a
/// single value the rest of this function reasons about.
///
/// `isAvailable` comes from `productdetail.get` (the eligibility source of
/// truth, per decision 26); `isSoldHere` comes from Dropshipping's country
/// refusal and only ever narrows an already-available product, never widens
/// one the affiliate side has already dropped.
export function availabilityFor(
  isAvailable: boolean,
  isSoldHere: boolean,
): Availability {
  if (!isAvailable) return "unavailable";
  return isSoldHere ? "available" : "no_longer_ships_to_market";
}

export interface MaterialAlert {
  alert_type: "price" | "availability";
  before_value: Record<string, unknown>;
  after_value: Record<string, unknown>;
}

/// Decides which alerts a drifted product actually warrants.
///
/// Price only alerts past the stated 5% materiality threshold. Availability
/// alerts on the *transition* into a non-available state, not on the state
/// itself — a product that stayed delisted (or stayed unreachable in this
/// market) since the last run would otherwise re-alert on every sync, which
/// is exactly the notification storm the once-per-run fan-out is trying to
/// avoid one level up.
export function materialAlerts(options: {
  diff: FieldDiff | null;
  previousAvailability: Availability | null;
  currentAvailability: Availability;
}): MaterialAlert[] {
  const alerts: MaterialAlert[] = [];

  const priceDiff = options.diff?.["price_amount"];
  if (
    priceDiff &&
    typeof priceDiff.from === "number" &&
    typeof priceDiff.to === "number" &&
    priceDiff.from > 0
  ) {
    const change = Math.abs(priceDiff.to - priceDiff.from) / priceDiff.from;
    if (change >= priceChangeThreshold) {
      alerts.push({
        alert_type: "price",
        before_value: { price_amount: priceDiff.from },
        after_value: {
          price_amount: priceDiff.to,
          change_percent: Math.round(change * 1000) / 10,
        },
      });
    }
  }

  if (
    options.currentAvailability !== "available" &&
    options.currentAvailability !== options.previousAvailability
  ) {
    alerts.push({
      alert_type: "availability",
      before_value: {
        availability: options.previousAvailability ?? "available",
      },
      after_value: {
        availability: options.currentAvailability,
        // D5's whole point: distinguish *why* a product is gone rather than
        // reporting one flat "unavailable" a shopper cannot act on.
        reason: options.currentAvailability === "unavailable"
          ? "delisted_or_out_of_stock"
          : "no_longer_ships_to_market",
      },
    });
  }

  return alerts;
}

interface ProductRow {
  id: string;
  ali_product_id: string;
  price_amount: number | null;
  price_currency: string | null;
  positive_feedback_percent: number | null;
  orders_30d: number | null;
}

/// Notifies every active administrator once per run, not once per alert.
///
/// A catalogue-wide sync can raise dozens of alerts in one invocation; paging
/// every administrator that many times would be a notification storm, not a
/// useful signal. This mirrors decision 27's expiry alert — one row per
/// administrator, deduplicated — except the key is derived from the job run
/// id rather than an expiry timestamp, so a retried or duplicated invocation
/// of the same run can never double-notify.
async function notifyAdministrators(
  client: SupabaseClient<Database>,
  jobRunId: string,
): Promise<void> {
  const { data: administrators, error } = await client
    .from("profiles")
    .select("id")
    .eq("role", "administrator")
    .eq("is_active", true);
  if (error || !administrators || administrators.length === 0) return;

  const rows = administrators.map((administrator) => ({
    user_id: administrator.id,
    deduplication_key: `ali_sync:${jobRunId}`,
    kind: "ali_sync_drift",
    title: "AliExpress drift detected",
    body: "A catalogue sync found products with material price, feedback, " +
      "order, or availability changes. Review them on the products screen.",
    // A5/A6's own drift and alert screens do not exist yet; the products
    // list is where an administrator can already see `snapshot_has_drift`.
    internal_path: "/admin/products",
  }));

  const { error: notifyError } = await client
    .from("notifications")
    .upsert(rows, {
      onConflict: "user_id,deduplication_key",
      ignoreDuplicates: true,
    });
  if (notifyError) {
    console.error("ali-sync notification fan-out failed", notifyError);
  }
}

export default {
  fetch: withSupabase<Database>({ auth: "user" }, async (request, context) => {
    try {
      requirePost(request);
      const body = await readJsonObject(request);
      const actorId = userIdFromClaims(context.userClaims);
      await requireRole(context.supabaseAdmin, actorId, ["administrator"]);

      const client = context.supabaseAdmin;
      const limit = Math.min(
        maximumPageSize,
        Math.max(1, Math.trunc(numberOr(body.limit, maximumPageSize))),
      );
      const offset = Math.max(0, Math.trunc(numberOr(body.offset, 0)));

      const { data: jobRun, error: jobRunError } = await client
        .from("job_runs")
        .insert({
          job_name: "ali-sync",
          status: "running",
          started_at: new Date().toISOString(),
        })
        .select("id")
        .single();
      if (jobRunError || !jobRun) {
        throw new HttpError(
          500,
          "job_run_not_created",
          "The sync job could not be started.",
        );
      }
      const jobRunId = jobRun.id;

      let status: "succeeded" | "failed" = "succeeded";
      let scannedCount = 0;
      let changedCount = 0;
      let skippedCount = 0;
      let failedCount = 0;
      let alertsRaised = 0;
      const errorSamples: string[] = [];
      let nextOffset: number | null = null;

      try {
        const { data: page, error: pageError } = await client
          .from("products")
          .select(
            "id, ali_product_id, price_amount, price_currency, positive_feedback_percent, orders_30d",
          )
          .eq("status", "approved")
          .order("id")
          .range(offset, offset + limit - 1);
        if (pageError) throw pageError;

        const products = (page ?? []) as ProductRow[];
        scannedCount = products.length;
        nextOffset = products.length === limit
          ? offset + products.length
          : null;

        if (products.length > 0) {
          const productIds = products.map((product) => product.id);

          // Only the most recent observation per product decides whether an
          // availability alert is a new transition or a repeat of yesterday's.
          const { data: priorRows } = await client
            .from("ali_product_observations")
            .select("product_id, availability, observed_at")
            .in("product_id", productIds)
            .order("observed_at", { ascending: false });
          const previousAvailability = new Map<string, Availability | null>();
          for (const row of priorRows ?? []) {
            if (!previousAvailability.has(row.product_id)) {
              previousAvailability.set(
                row.product_id,
                (row.availability as Availability | null) ?? null,
              );
            }
          }

          const providerRecords = new Map<string, Record<string, unknown>>();
          const failedProductIds = new Set<string>();
          for (const group of chunk(products, providerBatchSize)) {
            try {
              const result = await signedAliExpressRequest(liveMethod, {
                product_ids: group.map((item) => item.ali_product_id).join(
                  ",",
                ),
                country: shopperPrimaryMarket,
                target_currency: "USD",
                target_language: "EN",
              });
              for (const record of productRecordsFrom(result)) {
                const id = stringFrom(record["product_id"]);
                if (id) providerRecords.set(id, record);
              }
            } catch (error) {
              // A provider fault for one batch must not fail the whole run —
              // the rest of the page still has a comparison to make.
              console.error("ali-sync batch fetch failed", error);
              for (const item of group) {
                failedProductIds.add(item.ali_product_id);
              }
            }
          }

          const nowIso = new Date().toISOString();
          for (const product of products) {
            if (failedProductIds.has(product.ali_product_id)) {
              failedCount += 1;
              continue;
            }

            const record = providerRecords.get(product.ali_product_id);
            const live = normalizeLiveSnapshot(record);

            // The Dropshipping read only ever narrows an already-available
            // product, and only when there is anything left to narrow. A
            // missing or expired grant, or any other DS fault, is swallowed
            // inside `readLogistics` itself and answers `isSoldHere: true` —
            // this call can never abort or fail the base comparison below.
            let isSoldHere = true;
            if (live.is_available) {
              const logistics = await readLogistics(client, {
                productId: product.ali_product_id,
                country: shopperPrimaryMarket,
                currency: "USD",
                language: "EN",
              });
              isSoldHere = logistics.isSoldHere;
            }
            const currentAvailability = availabilityFor(
              live.is_available,
              isSoldHere,
            );

            const diff = diffFor(
              {
                price_amount: product.price_amount,
                positive_feedback_percent: product.positive_feedback_percent,
                orders_30d: product.orders_30d,
              },
              {
                price_amount: live.price_amount,
                positive_feedback_percent: live.positive_feedback_percent,
                orders_30d: live.orders_30d,
              },
            );
            const alerts = materialAlerts({
              diff,
              previousAvailability: previousAvailability.get(product.id) ??
                null,
              currentAvailability,
            });

            let rowFailed = false;

            if (diff) {
              const { error: updateError } = await client
                .from("products")
                .update({
                  snapshot_has_drift: true,
                  ali_change_diff: { ...diff, syncedAt: nowIso } as Json,
                })
                .eq("id", product.id);
              if (updateError) rowFailed = true;
            }

            const { error: observationError } = await client
              .from("ali_product_observations")
              .insert({
                product_id: product.id,
                price_amount: live.price_amount,
                price_currency: live.price_currency,
                positive_feedback_percent: live.positive_feedback_percent,
                orders_30d: live.orders_30d,
                availability: currentAvailability,
                source_payload: (record ?? {}) as Json,
              });
            if (observationError) rowFailed = true;

            if (alerts.length > 0) {
              const { error: alertError } = await client
                .from("affiliate_data_alerts")
                .insert(alerts.map((alert) => ({
                  product_id: product.id,
                  alert_type: alert.alert_type,
                  before_value: alert.before_value as Json,
                  after_value: alert.after_value as Json,
                })));
              if (alertError) {
                rowFailed = true;
              } else {
                alertsRaised += alerts.length;
              }
            }

            if (rowFailed) {
              failedCount += 1;
            } else if (diff || alerts.length > 0) {
              changedCount += 1;
            } else {
              skippedCount += 1;
            }
          }
        }

        if (alertsRaised > 0) {
          await notifyAdministrators(client, jobRunId);
        }
      } catch (error) {
        status = "failed";
        console.error("ali-sync run failed", error);
        errorSamples.push(
          error instanceof Error ? error.message : String(error),
        );
      } finally {
        await client
          .from("job_runs")
          .update({
            status,
            scanned_count: scannedCount,
            changed_count: changedCount,
            skipped_count: skippedCount,
            failed_count: failedCount,
            error_samples: errorSamples as Json,
            cursor_state: { next_offset: nextOffset } as Json,
            finished_at: new Date().toISOString(),
          })
          .eq("id", jobRunId);
      }

      return noStore({
        job_run_id: jobRunId,
        status,
        scanned_count: scannedCount,
        changed_count: changedCount,
        skipped_count: skippedCount,
        failed_count: failedCount,
      });
    } catch (error) {
      return errorResponse(error);
    }
  }),
};
