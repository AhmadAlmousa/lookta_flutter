import { findProviderValue } from "../_shared/aliexpress.ts";
import { boundedStrings } from "./index.ts";

// A trimmed but structurally exact `aliexpress.affiliate.productdetail.get`
// reply, captured live on 26 July 2026 for product 1005010011746112. The
// nesting depth and the `{ "string": [...] }` image wrapper are the two parts
// that previously made ingestion return an empty preview.
const providerReply = {
  aliexpress_affiliate_productdetail_get_response: {
    resp_result: {
      result: {
        current_record_count: 1,
        products: {
          product: [
            {
              product_id: 1005010011746112,
              product_title: "New wireless Bluetooth headset TWS headset",
              evaluate_rate: "87.9%",
              lastest_volume: 677,
              product_main_image_url: "https://example.test/main.jpg",
              product_small_image_urls: {
                string: [
                  "https://example.test/1.jpg",
                  "https://example.test/2.jpg",
                  "http://example.test/insecure.jpg",
                ],
              },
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

Deno.test("the product record is reachable through the response envelope", () => {
  assertEqual(
    findProviderValue(providerReply, ["product_title", "subject"]),
    "New wireless Bluetooth headset TWS headset",
    "title",
  );
  assertEqual(
    findProviderValue(providerReply, ["lastest_volume", "orders_30d"]),
    677,
    "orders",
  );
});

Deno.test("wrapped image lists are unwrapped and kept https-only", () => {
  const media = boundedStrings(
    findProviderValue(providerReply, [
      "product_small_image_urls",
      "product_main_image_url",
    ]),
    24,
  );
  assertEqual(
    media,
    ["https://example.test/1.jpg", "https://example.test/2.jpg"],
    "media",
  );
});

Deno.test("a bare image string still parses", () => {
  assertEqual(
    boundedStrings("https://example.test/a.jpg,https://example.test/b.jpg", 24),
    ["https://example.test/a.jpg", "https://example.test/b.jpg"],
    "split media",
  );
});
