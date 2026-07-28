import { normalizeDsFreight, normalizeDsProduct } from "./ds_logistics.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

const productReply = {
  aliexpress_ds_product_get_response: {
    result: {
      logistics_info_dto: { ship_to_country: "SA", delivery_time: 12 },
      ae_item_sku_info_dtos: [
        { sku_id: "12000027158136202", offer_sale_price: "3.94" },
      ],
      ae_store_info: { store_name: "Example", store_country_code: "cn" },
    },
  },
};

Deno.test("product detail supplies a lead time and dispatch country", () => {
  const { skuId, logistics } = normalizeDsProduct(productReply);
  assertEqual(skuId, "12000027158136202", "sku");
  assertEqual(logistics.ship_from_country, "CN", "dispatch country");
  // One lead time reported as both bounds is what makes the product page say
  // "arrives in 12 days" instead of inventing a range.
  assertEqual(logistics.delivery_min_days, 12, "minimum");
  assertEqual(logistics.delivery_max_days, 12, "maximum");
  assertEqual(logistics.shipping_amount, null, "fee this method cannot give");
});

Deno.test("an absent lead time stays null rather than becoming zero", () => {
  const { logistics } = normalizeDsProduct({
    aliexpress_ds_product_get_response: {
      result: { logistics_info_dto: { delivery_time: 0 } },
    },
  });
  assertEqual(logistics.delivery_min_days, null, "minimum");
});

Deno.test("the cheapest delivery option wins, and free beats fast", () => {
  const chosen = normalizeDsFreight({
    aliexpress_ds_freight_query_response: {
      result: {
        delivery_options: [
          {
            code: "EXPRESS",
            shipping_fee_cent: "1299",
            shipping_fee_currency: "USD",
            free_shipping: "false",
            min_delivery_days: "5",
            max_delivery_days: "8",
            ship_from_country: "cn",
          },
          {
            code: "STANDARD",
            shipping_fee_cent: "0",
            shipping_fee_currency: "USD",
            free_shipping: "true",
            min_delivery_days: "15",
            max_delivery_days: "30",
            ship_from_country: "cn",
          },
        ],
      },
    },
  });
  assertEqual(chosen?.shipping_amount, 0, "fee");
  assertEqual(chosen?.delivery_min_days, 15, "minimum");
  assertEqual(chosen?.delivery_max_days, 30, "maximum");
  assertEqual(chosen?.ship_from_country, "CN", "dispatch country");
});

Deno.test("equal fees are broken by the faster option", () => {
  const chosen = normalizeDsFreight({
    result: {
      delivery_options: [
        { shipping_fee_cent: "199", max_delivery_days: "40" },
        { shipping_fee_cent: "199", max_delivery_days: "10" },
      ],
    },
  });
  assertEqual(chosen?.delivery_max_days, 10, "maximum");
  assertEqual(chosen?.shipping_amount, 1.99, "fee");
});

Deno.test("an option with no readable fee is skipped, not treated as free", () => {
  const chosen = normalizeDsFreight({
    result: {
      delivery_options: [
        { shipping_fee_currency: "USD", max_delivery_days: "3" },
        { shipping_fee_cent: "500", shipping_fee_currency: "USD" },
      ],
    },
  });
  assertEqual(chosen?.shipping_amount, 5, "fee");
});

Deno.test("no options at all returns null so the lead time survives", () => {
  assertEqual(normalizeDsFreight({ result: {} }), null, "no options");
});
