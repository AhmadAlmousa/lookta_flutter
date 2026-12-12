/// A price move below this is noise; the behaviour doc's own threshold.
const priceChangeThreshold = 0.05;

/// Reads a provider numeric field, which arrives as a string and sometimes
/// carries a trailing percent sign.
function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number.parseFloat(value.replace("%", ""));
  return Number.isFinite(parsed) ? parsed : null;
}

/// Reads a nonempty provider string.
export function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// A product's live affiliate fields.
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

/// Editor-approved fields compared against the live snapshot.
export interface FrozenSnapshot {
  price_amount: number | null;
  positive_feedback_percent: number | null;
  orders_30d: number | null;
}

/// Changed field values keyed by column name.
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

/// Combined affiliate and shipping availability.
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

/// A price or availability alert for a product.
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
