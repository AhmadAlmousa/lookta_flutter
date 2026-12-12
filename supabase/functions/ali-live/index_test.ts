import { normalizeMarket } from "./market.ts";

// The `aliexpress.affiliate.productdetail.get` envelope, trimmed to the fields
// `ali-live` reads. The record nests under `products.product[0]` on the live
// gateway even though the published example shows `products[0]`.
const providerReply = {
  aliexpress_affiliate_productdetail_get_response: {
    resp_result: {
      result: {
        current_record_count: 1,
        products: {
          product: [
            {
              product_id: 1005010011746112,
              sale_price: "15.90",
              sale_price_currency: "USD",
              target_sale_price: "59.63",
              target_sale_price_currency: "SAR",
              tax_rate: "0.15",
            },
          ],
        },
      },
      resp_code: 200,
    },
  },
};

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

Deno.test("the target-currency quote is preferred over the default", () => {
  const market = normalizeMarket(providerReply, "USD");
  assertEqual(market.price_amount, 59.63, "price");
  assertEqual(market.currency_code, "SAR", "currency");
  assertEqual(market.tax_rate, 0.15, "tax rate");
  assertEqual(market.is_available, true, "availability");
});

Deno.test("logistics fields this method cannot answer stay null", () => {
  const market = normalizeMarket(providerReply, "USD");
  assertEqual(market.shipping_amount, null, "shipping");
  assertEqual(market.delivery_min_days, null, "delivery minimum");
  assertEqual(market.delivery_max_days, null, "delivery maximum");
  assertEqual(market.ship_from_country, null, "dispatch country");
});

Deno.test("the default quote is used when no target price is returned", () => {
  const market = normalizeMarket({
    aliexpress_affiliate_productdetail_get_response: {
      resp_result: {
        result: {
          products: {
            product: [
              {
                product_id: 1,
                sale_price: "15.90",
                sale_price_currency: "USD",
              },
            ],
          },
        },
      },
    },
  }, "SAR");
  assertEqual(market.price_amount, 15.9, "price");
  assertEqual(market.currency_code, "USD", "currency");
});

Deno.test("a product filtered out for the country reads as unavailable", () => {
  const market = normalizeMarket({
    aliexpress_affiliate_productdetail_get_response: {
      resp_result: { result: { current_record_count: 0, products: [] } },
    },
  }, "SAR");
  assertEqual(market.is_available, false, "availability");
  assertEqual(market.price_amount, null, "price");
  assertEqual(market.currency_code, "SAR", "currency");
});
