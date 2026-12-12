import { normalizeCandidates, rankCandidates } from "./candidates.ts";

// A trimmed `aliexpress.affiliate.product.query` reply. The envelope depth and
// the `{ "product": [...] }` wrapper match `productdetail.get`, and the rates
// arrive as strings, one of them with the trailing percent sign the gateway
// sometimes includes.
const providerReply = {
  aliexpress_affiliate_product_query_response: {
    resp_result: {
      resp_code: 200,
      result: {
        current_page_no: 1,
        total_page_no: 4,
        total_record_count: 187,
        products: {
          product: [
            {
              product_id: 1005010011746112,
              product_title: "Warm brass desk lamp",
              commission_rate: "3.0",
              relevant_market_commission_rate: "9.5",
              hot_product_commission_rate: "12.0",
              lastest_volume: 240,
              evaluate_rate: "96.4%",
              discount: "40%",
              target_sale_price: "18.20",
              target_sale_price_currency: "USD",
              target_original_price: "30.00",
              product_main_image_url: "//example.test/lamp.jpg",
              second_level_category_name: "Lighting",
              shop_name: "Lamp Store",
              product_detail_url: "http://untrusted.test/anything",
            },
            {
              product_id: 1005010011746113,
              product_title: "Cheap cable",
              commission_rate: "0.0",
              lastest_volume: 9000,
              target_sale_price: "1.10",
              target_sale_price_currency: "USD",
            },
            {
              product_id: 1005010011746114,
              product_title: "Travel pouch",
              commission_rate: "7.5",
              lastest_volume: 55,
              target_sale_price: "9.00",
              target_original_price: "10.00",
              target_sale_price_currency: "USD",
            },
          ],
        },
      },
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

const noFilters = {
  includeZeroCommission: true,
  minimumCommission: null,
  minimumOrders: null,
  minimumDiscount: null,
};

Deno.test("candidates are read through the response envelope", () => {
  const items = normalizeCandidates(providerReply, "SA");
  assertEqual(items.length, 3, "count");
  assertEqual(items[0].title, "Warm brass desk lamp", "title");
  assertEqual(items[0].positive_feedback_percent, 96.4, "feedback percent");
  assertEqual(items[0].image_url, "https://example.test/lamp.jpg", "image");
});

Deno.test("the destination is built from the identifier, never echoed", () => {
  // The payload carries an unrelated cleartext host; handing it back would
  // make this function a source of unapproved destinations.
  const items = normalizeCandidates(providerReply, "SA");
  assertEqual(
    items[0].product_url,
    "https://www.aliexpress.com/item/1005010011746112.html",
    "product url",
  );
});

Deno.test("a relevant market reads its own commission rate", () => {
  assertEqual(
    normalizeCandidates(providerReply, "SA")[0].commission_percent,
    3,
    "SA commission",
  );
  assertEqual(
    normalizeCandidates(providerReply, "KZ")[0].commission_percent,
    9.5,
    "KZ commission",
  );
  // The hot-product rate is reported but never used as the effective one: the
  // payload does not say whether this record is a hot product.
  assertEqual(
    normalizeCandidates(providerReply, "SA")[0]
      .hot_product_commission_percent,
    12,
    "hot product rate",
  );
});

Deno.test("a discount is derived when the provider states none", () => {
  const items = normalizeCandidates(providerReply, "SA");
  assertEqual(items[0].discount_percent, 40, "stated discount");
  assertEqual(items[2].discount_percent, 10, "derived discount");
});

Deno.test("zero-commission candidates are excluded by default", () => {
  const items = rankCandidates(normalizeCandidates(providerReply, "SA"), {
    ...noFilters,
    includeZeroCommission: false,
  });
  assertEqual(
    items.map((item) => item.product_id),
    ["1005010011746114", "1005010011746112"],
    "ranked ids",
  );
});

Deno.test("commission ranks above demand, and thresholds apply", () => {
  const all = normalizeCandidates(providerReply, "SA");
  assertEqual(
    rankCandidates(all, noFilters).map((item) => item.commission_percent),
    [7.5, 3, 0],
    "commission order",
  );
  assertEqual(
    rankCandidates(all, { ...noFilters, minimumOrders: 100 })
      .map((item) => item.product_id),
    ["1005010011746112", "1005010011746113"],
    "minimum orders",
  );
  assertEqual(
    rankCandidates(all, { ...noFilters, minimumDiscount: 20 })
      .map((item) => item.product_id),
    ["1005010011746112"],
    "minimum discount",
  );
});
