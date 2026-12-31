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

/// Reads a nonempty provider string or numeric identifier.
export function stringFrom(value: unknown): string | null {
  if (typeof value === "number") return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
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

/// An order line normalized for storage.
///
/// It carries no money. The feed's amounts are whole numbers with no stated
/// unit: the documentation says only "payment amount of the order", the SDK
/// types them as `Long`, and the sample is `1000`. That may be ten dollars or
/// a thousand, and revenue wrong by a hundred is worse than revenue left
/// blank. The whole record is kept in `sourcePayload`, so once one real order
/// has settled the unit the columns can be filled for every order stored.
export interface NormalizedOrder {
  externalOrderId: string;
  aliProductId: string | null;
  countryCode: string | null;
  normalizedStatus: string;
  sourceStatus: string;
  units: number;
  currencyCode: string | null;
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
  const count = Number(stringFrom(record["product_count"]) ?? 1);
  const units = Number.isFinite(count) ? Math.max(1, Math.trunc(count)) : 1;

  return {
    externalOrderId,
    aliProductId: stringFrom(record["product_id"]),
    countryCode: stringFrom(record["ship_to_country"]),
    normalizedStatus,
    sourceStatus,
    units,
    currencyCode: stringFrom(record["settled_currency"]),
    orderedAt: pstToIso(stringFrom(record["paid_time"])),
    settledAt: pstToIso(stringFrom(record["completed_settlement_time"])),
    sourcePayload: record,
  };
}
