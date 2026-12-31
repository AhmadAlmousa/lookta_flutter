import type { SupabaseClient } from "@supabase/supabase-js";

import { callDs, readDsProduct } from "./aliexpress_ds.ts";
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
  if (typeof value === "number" && Number.isFinite(value)) return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

/// Reads what `aliexpress.ds.product.get` alone can say about delivery.
///
/// It carries a lead time and the store's country but no shipping fee, so this
/// is the floor rather than the answer: `ds.freight.query` improves on it when
/// it succeeds. The SKU identifier comes back because freight cannot be quoted
/// without one, and it is the first option in stock: a quote for an option
/// nobody can buy may be refused for that reason alone.
export function normalizeDsProduct(
  result: Record<string, unknown>,
): { skuId: string | null; logistics: Logistics } {
  const deliveryTime = positiveIntegerFrom(
    findProviderValue(result, ["delivery_time"]),
  );
  const shipFrom = stringFrom(
    findProviderValue(result, ["store_country_code"]),
  );
  const skus = listFrom(findProviderValue(result, ["ae_item_sku_info_dtos"]));
  const isInStock = (sku: unknown): boolean =>
    (numberFrom(findProviderValue(sku, ["sku_available_stock"])) ?? 0) > 0;
  return {
    skuId: stringFrom(
      findProviderValue(skus.find(isInStock) ?? skus[0], ["sku_id"]),
    ),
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

/// Whether AliExpress charges nothing to ship one item this way.
///
/// The freight guide's own rule. A threshold above zero depends on the total
/// of an order Lookta never sees, so it is not promised as free.
function isFree(option: Record<string, unknown>): boolean {
  const isTrue = (key: string) =>
    option[key] === true || option[key] === "true";
  return isTrue("free_shipping") ||
    (isTrue("mayHavePFS") &&
      numberFrom(option["free_shipping_threshold"]) === 0);
}

/// Reads one delivery option's fee in whole currency units.
///
/// `shipping_fee_cent` cannot be trusted alone. The field list says it is in
/// cents, while both published samples carry `"172.71"` beside a
/// `shipping_fee_format` of `"US $172.71"`; dividing by a hundred is what once
/// quoted 0.19 for shipping. The formatted fee is the figure AliExpress shows
/// a buyer, so it is the one read, and the raw amount has to agree with it
/// under one unit or the other. Anything else is no answer: a missing fee is
/// honest and a wrong one is not.
function feeFrom(option: Record<string, unknown>): number | null {
  if (isFree(option)) return 0;
  const raw = numberFrom(option["shipping_fee_cent"]);
  const formatted = stringFrom(option["shipping_fee_format"]);
  const shown = numberFrom(formatted?.match(/\d[\d.,]*/)?.[0]);
  if (raw === null || shown === null) return null;

  const agrees = [raw, raw / 100].some((fee) => Math.abs(fee - shown) < 0.005);
  if (agrees) return shown;
  console.warn("Freight fee and its label disagree", raw, formatted);
  return null;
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

    const fee = feeFrom(option);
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
    const reply = await readDsProduct(client, options);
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
