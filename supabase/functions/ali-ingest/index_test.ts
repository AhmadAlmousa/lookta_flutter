import { findProviderValue } from "../_shared/aliexpress_gateway.ts";
import { noDsCatalog, normalizeDsCatalog } from "../_shared/ds_catalog.ts";
import {
  boundedStrings,
  sourceCategoryFrom,
  stringOrNull,
} from "./product_fields.ts";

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

Deno.test("the most specific provider category wins", () => {
  assertEqual(
    sourceCategoryFrom({
      first_level_category_id: 7,
      first_level_category_name: "Consumer Electronics",
      second_level_category_id: 200002496,
      second_level_category_name: "Earphones & Headphones",
    }),
    { id: "200002496", name: "Earphones & Headphones" },
    "second level",
  );
});

Deno.test("a coarsely classified product falls back to its first level", () => {
  assertEqual(
    sourceCategoryFrom({
      first_level_category_id: 7,
      first_level_category_name: "Consumer Electronics",
    }),
    { id: "7", name: "Consumer Electronics" },
    "first level",
  );
});

Deno.test("an unclassified product maps to nothing rather than to a name", () => {
  // The name alone cannot key the mapping table, so a reply carrying one
  // without an identifier is the same as no category at all.
  assertEqual(
    sourceCategoryFrom({ second_level_category_name: "Earphones" }),
    null,
    "no identifier",
  );
  assertEqual(sourceCategoryFrom(providerReply), null, "captured reply");
});

Deno.test("a bare image string still parses", () => {
  assertEqual(
    boundedStrings("https://example.test/a.jpg,https://example.test/b.jpg", 24),
    ["https://example.test/a.jpg", "https://example.test/b.jpg"],
    "split media",
  );
});

Deno.test("an empty affiliate title does not shadow the catalogue's", () => {
  // The failure this pins: `findProviderValue` answers whatever the provider
  // put there, and for a product outside the affiliate feed that is an empty
  // reply — or worse, an empty string, which satisfies `??` and would leave
  // the Dropshipping title unread. Both must resolve to nothing here so the
  // catalogue fallback in the handler is the value that survives.
  assertEqual(stringOrNull(""), null, "empty string");
  assertEqual(stringOrNull("   "), null, "blank string");
  assertEqual(stringOrNull(undefined), null, "absent key");
  assertEqual(stringOrNull("  Mini PC  "), "Mini PC", "trimmed");
  assertEqual(stringOrNull(1005011713629031), "1005011713629031", "numeric");
});

Deno.test("the catalogue names the product the affiliate feed does not", () => {
  // `subject` is what `aliexpress.ds.product.get` calls the title, and it sits
  // inside `ae_item_base_info_dto` rather than at the top level.
  assertEqual(
    normalizeDsCatalog({
      ae_item_base_info_dto: {
        subject: "New Intel i9-10980HK N150 Portable Mini PC",
        detail: "<div>seller HTML</div>",
      },
    }).title,
    "New Intel i9-10980HK N150 Portable Mini PC",
    "title from subject",
  );
  assertEqual(normalizeDsCatalog({}).title, null, "nothing to name");
  assertEqual(noDsCatalog.title, null, "the empty catalogue names nothing");
});
