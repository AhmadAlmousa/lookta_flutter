import { findProviderValue } from "../_shared/aliexpress_gateway.ts";

interface LiveMarket {
  price_amount: number | null;
  currency_code: string;
  shipping_amount: number | null;
  tax_rate: number | null;
  delivery_min_days: number | null;
  delivery_max_days: number | null;
  ship_from_country: string | null;
  is_available: boolean;
}

/// Parses a provider numeric field, which arrives as a string.
function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads the product record out of a `productdetail.get` reply.
///
/// This method is the price, tax and eligibility source and stays exactly
/// that. It carries no shipping cost, delivery estimate or dispatch country,
/// so those still come back null here — the Dropshipping application fills
/// them afterwards (decision 25). Deliberately *not* repointed at
/// `ds.product.get`: decision 26 keeps money and eligibility on the affiliate
/// side, and this parser is proven against the live gateway.
export function normalizeMarket(
  result: Record<string, unknown>,
  quoteCurrency: string,
): LiveMarket {
  // A product filtered out by `country` is absent rather than flagged, so the
  // presence of the record is what "still sold to this destination" means.
  const found = findProviderValue(result, ["product_id"]) !== undefined;
  if (!found) {
    return {
      price_amount: null,
      currency_code: quoteCurrency,
      shipping_amount: null,
      tax_rate: null,
      delivery_min_days: null,
      delivery_max_days: null,
      ship_from_country: null,
      is_available: false,
    };
  }

  // `target_sale_price` is the requested currency; `sale_price` is whatever
  // the gateway defaulted to, so its currency field is read alongside it.
  const targetPrice = numberFrom(
    findProviderValue(result, ["target_sale_price"]),
  );
  const price = targetPrice ?? numberFrom(findProviderValue(result, [
    "sale_price",
  ]));
  const currency = stringFrom(
    findProviderValue(
      result,
      targetPrice === null
        ? ["sale_price_currency"]
        : ["target_sale_price_currency"],
    ),
  );
  return {
    price_amount: price,
    currency_code: currency?.toUpperCase() ?? quoteCurrency,
    shipping_amount: null,
    tax_rate: numberFrom(findProviderValue(result, ["tax_rate"])),
    delivery_min_days: null,
    delivery_max_days: null,
    ship_from_country: null,
    is_available: true,
  };
}

const hourMs = 60 * 60 * 1_000;

/// How long a quote may be served again before AliExpress is asked anew.
///
/// A full day for a complete answer. An available product with no shipping fee
/// is an incomplete one, because the Dropshipping half was refused, failed or
/// is not connected, so it is asked again within the hour instead of leaving
/// the page without delivery details until tomorrow.
export function cacheLifetimeMs(
  market: Pick<LiveMarket, "is_available" | "shipping_amount">,
): number {
  const isComplete = !market.is_available || market.shipping_amount !== null;
  return isComplete ? 24 * hourMs : hourMs;
}

/// Converts an amount at [rate], to the cent.
export function convert(value: number | null, rate: number): number | null {
  return value === null ? null : Math.round(value * rate * 100) / 100;
}

/// Converts a shipping fee, or answers null when it cannot be stated honestly.
///
/// Shipping arrives in the carrier's own currency, which is not necessarily the
/// currency the price came back in, so it cannot ride the price conversion. A
/// missing rate drops the figure rather than showing a number in a currency the
/// page does not label.
///
/// Nothing is nothing in every currency, so a free option needs neither a
/// currency nor a rate. Asking for one turned free shipping into "unknown".
export async function convertAmount(
  amount: number | null,
  from: string | null,
  to: string,
  rateFor: (from: string, to: string) => Promise<number | null>,
): Promise<number | null> {
  if (amount === null || amount === 0 || from === to) return amount;
  const rate = from === null ? null : await rateFor(from, to);
  if (rate === null) {
    console.warn("A shipping fee could not be converted", amount, from, to);
    return null;
  }
  return convert(amount, rate);
}
