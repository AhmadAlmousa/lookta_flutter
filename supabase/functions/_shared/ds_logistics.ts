import type { SupabaseClient } from "@supabase/supabase-js";

import { callDs } from "./aliexpress_ds.ts";
import {
  findProviderValue,
  listFrom,
  ProviderRefusal,
} from "./aliexpress_gateway.ts";
import type { Database } from "./database.types.ts";

/// What the Dropshipping application can answer that the affiliate one cannot.
///
/// Decision 10 accepted these four as permanently null because
/// `productdetail.get` does not carry them and `sku.detail.get` was refused.
/// Decision 25 replaces that acceptance: this is the same four fields, read
/// from the application that does carry them.
export interface Logistics {
  shipping_amount: number | null;
  shipping_currency: string | null;
  delivery_min_days: number | null;
  delivery_max_days: number | null;
  ship_from_country: string | null;
}

export const noLogistics: Logistics = {
  shipping_amount: null,
  shipping_currency: null,
  delivery_min_days: null,
  delivery_max_days: null,
  ship_from_country: null,
};

function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function positiveIntegerFrom(value: unknown): number | null {
  const parsed = numberFrom(value);
  if (parsed === null || parsed <= 0) return null;
  return Math.round(parsed);
}

function stringFrom(value: unknown): string | null {
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads what `aliexpress.ds.product.get` alone can say about delivery.
///
/// It carries a lead time and the store's country but no shipping fee, so this
/// is the floor rather than the answer: `ds.freight.query` improves on it when
/// it succeeds. The SKU identifier comes back because freight cannot be quoted
/// without one.
export function normalizeDsProduct(
  result: Record<string, unknown>,
): { skuId: string | null; logistics: Logistics } {
  const deliveryTime = positiveIntegerFrom(
    findProviderValue(result, ["delivery_time"]),
  );
  const shipFrom = stringFrom(
    findProviderValue(result, ["store_country_code"]),
  );
  return {
    skuId: stringFrom(findProviderValue(result, ["sku_id"])),
    logistics: {
      shipping_amount: null,
      shipping_currency: null,
      // One lead time is not a range. Reporting it as both bounds is what makes
      // the product page say "arrives in N days" rather than invent a spread it
      // was never given — the existing widget already collapses equal bounds.
      delivery_min_days: deliveryTime,
      delivery_max_days: deliveryTime,
      ship_from_country: shipFrom?.toUpperCase() ?? null,
    },
  };
}

/// Picks the option a shopper would actually get, from `ds.freight.query`.
///
/// Cheapest first, then fastest, because the product page quotes one figure and
/// an unexplained expensive express rate reads as the product being costly.
/// A free option therefore always wins, which is also what makes a later "free
/// shipping" badge (decision 19) true rather than optimistic.
export function normalizeDsFreight(
  result: Record<string, unknown>,
): Logistics | null {
  const list = listFrom(findProviderValue(result, ["delivery_options"]));

  let best: Logistics | null = null;
  let bestFee = Number.POSITIVE_INFINITY;
  let bestDays = Number.POSITIVE_INFINITY;

  for (const item of list.slice(0, 20)) {
    if (!item || typeof item !== "object") continue;
    const option = item as Record<string, unknown>;

    const free = option["free_shipping"] === true ||
      option["free_shipping"] === "true";
    const cents = numberFrom(option["shipping_fee_cent"]);
    const fee = free ? 0 : cents === null ? null : cents / 100;
    if (fee === null) continue;

    const minimum = positiveIntegerFrom(option["min_delivery_days"]);
    const maximum = positiveIntegerFrom(option["max_delivery_days"]);
    const days = maximum ?? minimum ?? Number.POSITIVE_INFINITY;
    if (fee > bestFee || (fee === bestFee && days >= bestDays)) continue;

    bestFee = fee;
    bestDays = days;
    best = {
      shipping_amount: fee,
      shipping_currency: stringFrom(option["shipping_fee_currency"])
        ?.toUpperCase() ?? null,
      delivery_min_days: minimum,
      delivery_max_days: maximum ?? minimum,
      ship_from_country: stringFrom(option["ship_from_country"])
        ?.toUpperCase() ?? null,
    };
  }
  return best;
}

/// Whether [error] is AliExpress saying it does not sell to this destination.
function isNotSoldHere(error: unknown): boolean {
  return error instanceof ProviderRefusal && error.kind === "not_sold_here";
}

/// Reads shipping and delivery for one product and destination.
///
/// Every failure degrades instead of raising: no grant, a refused call, or a
/// provider outage all return what is known so far, and the product page keeps
/// rendering exactly as it did before the Dropshipping application existed.
/// The one answer that is *not* a failure — the provider saying it does not
/// sell this product to this country — is reported so the caller can mark the
/// product unavailable rather than quote a price nobody can buy at.
export async function readLogistics(
  client: SupabaseClient<Database>,
  options: {
    productId: string;
    country: string;
    currency: string;
    language: string;
  },
): Promise<{ logistics: Logistics; isSoldHere: boolean }> {
  let product: { skuId: string | null; logistics: Logistics };
  try {
    const reply = await callDs(client, "aliexpress.ds.product.get", {
      product_id: options.productId,
      ship_to_country: options.country,
      target_currency: options.currency,
      target_language: options.language.toLowerCase(),
    });
    if (reply === null) return { logistics: noLogistics, isSoldHere: true };
    product = normalizeDsProduct(reply);
  } catch (error) {
    if (isNotSoldHere(error)) {
      return { logistics: noLogistics, isSoldHere: false };
    }
    console.error("Dropshipping product detail failed", error);
    return { logistics: noLogistics, isSoldHere: true };
  }

  if (product.skuId === null) {
    return { logistics: product.logistics, isSoldHere: true };
  }

  try {
    const reply = await callDs(client, "aliexpress.ds.freight.query", {
      queryDeliveryReq: JSON.stringify({
        productId: options.productId,
        selectedSkuId: product.skuId,
        quantity: 1,
        shipToCountry: options.country,
        currency: options.currency,
        language: options.language.toUpperCase(),
        locale: options.language.toLowerCase(),
      }),
    });
    const freight = reply === null ? null : normalizeDsFreight(reply);
    return {
      logistics: freight ?? product.logistics,
      isSoldHere: true,
    };
  } catch (error) {
    if (isNotSoldHere(error)) {
      return { logistics: noLogistics, isSoldHere: false };
    }
    // A product that cannot be quoted for freight still has a lead time, and
    // an undeliverable-address refusal is about this destination, not a fault.
    console.error("Dropshipping freight query failed", error);
    return { logistics: product.logistics, isSoldHere: true };
  }
}
