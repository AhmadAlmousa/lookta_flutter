import affiliate from "../_shared/fixtures/affiliate_product.json" with {
  type: "json",
};
import { cacheLifetimeMs, convertAmount, normalizeMarket } from "./market.ts";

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

Deno.test("a live reply reads the same in both shapes", () => {
  for (const reply of [affiliate.simplified, affiliate.wrapped]) {
    const market = normalizeMarket(reply, "SAR");
    assertEqual(market.price_amount, 46.17, "price");
    assertEqual(market.currency_code, "USD", "currency");
    assertEqual(market.is_available, true, "availability");
  }
  for (const reply of [affiliate.emptySimplified, affiliate.emptyWrapped]) {
    assertEqual(normalizeMarket(reply, "SAR").is_available, false, "unknown");
  }
});

Deno.test("only a complete quote is kept for the day", () => {
  const hours = (market: Parameters<typeof cacheLifetimeMs>[0]) =>
    cacheLifetimeMs(market) / 3_600_000;
  assertEqual(
    hours({ is_available: true, shipping_amount: 0 }),
    24,
    "free shipping is an answer",
  );
  assertEqual(
    hours({ is_available: true, shipping_amount: null }),
    1,
    "no shipping answer",
  );
  assertEqual(
    hours({ is_available: false, shipping_amount: null }),
    24,
    "not sold here is an answer",
  );
});

Deno.test("free shipping stays free without a currency or a rate", async () => {
  const noRate = () => Promise.resolve(null);
  assertEqual(await convertAmount(0, null, "SAR", noRate), 0, "no currency");
  assertEqual(await convertAmount(0, "USD", "SAR", noRate), 0, "no rate");
});

Deno.test("a fee is converted, or dropped when it cannot be", async () => {
  const rate = () => Promise.resolve(3.75);
  const noRate = () => Promise.resolve(null);
  assertEqual(await convertAmount(2.5, "USD", "SAR", rate), 9.38, "converted");
  assertEqual(await convertAmount(2.5, "SAR", "SAR", noRate), 2.5, "same");
  assertEqual(await convertAmount(2.5, "CNY", "SAR", noRate), null, "no rate");
  assertEqual(await convertAmount(2.5, null, "SAR", rate), null, "unlabelled");
  assertEqual(await convertAmount(null, "USD", "SAR", rate), null, "unknown");
});
