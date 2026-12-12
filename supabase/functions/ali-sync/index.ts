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

import {
  type Availability,
  availabilityFor,
  diffFor,
  materialAlerts,
  normalizeLiveSnapshot,
  stringFrom,
} from "./snapshot.ts";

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

function numberOr(value: unknown, fallback: number): number {
  return typeof value === "number" && Number.isFinite(value) ? value : fallback;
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
