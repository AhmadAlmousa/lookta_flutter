import live from "./fixtures/ds_product.json" with { type: "json" };
import { normalizeDsCatalog } from "./ds_catalog.ts";

function assertEqual(actual: unknown, expected: unknown, label: string): void {
  const left = JSON.stringify(actual);
  const right = JSON.stringify(expected);
  if (left !== right) {
    throw new Error(`${label}: expected ${right}, got ${left}`);
  }
}

/// The documented `aliexpress.ds.product.get` shape, wrappers included.
const reply = {
  result: {
    ae_item_base_info_dto: {
      product_id: 1005006,
      subject: "Brass reading lamp",
      evaluate_rate: "96.4%",
      sales_count: "312",
      avg_evaluation_rating: "4.7",
      evaluation_count: "1286",
      detail: "<div>seller html</div>",
      mobile_detail: '{"version":"2.0.0"}',
    },
    ae_item_sku_info_dtos: {
      ae_item_sku_info_d_t_o: [
        {
          sku_id: "12000036",
          offer_sale_price: "18.42",
          currency_code: "USD",
          sku_available_stock: 41,
          sku_attr: "14:200000827#Warm",
          ae_sku_property_dtos: {
            ae_sku_property_d_t_o: [
              {
                sku_property_name: "Colour",
                sku_property_value: "Warm brass",
                sku_image: "//ae01.example.com/warm.jpg",
              },
              { sku_property_name: "Plug", sku_property_value: "EU" },
            ],
          },
        },
        {
          sku_id: "12000037",
          offer_sale_price: "19.10",
          currency_code: "USD",
          sku_available_stock: 0,
          ae_sku_property_dtos: {
            ae_sku_property_d_t_o: [
              { sku_property_name: "Colour", sku_property_value: "Cool brass" },
            ],
          },
        },
      ],
    },
    ae_item_properties: {
      ae_item_property: [
        { attr_name: "Material", attr_value: "Brass" },
        { attr_name: "Wattage", attr_value: "9 W" },
        { attr_name: "Nothing", attr_value: null },
      ],
    },
    ae_multimedia_info_dto: {
      image_urls:
        "https://ae01.example.com/a.jpg;https://ae01.example.com/b.jpg",
      media_url: "//video.example.com/clip.mp4",
    },
    ae_store_info: {
      store_name: "Example Lighting",
      store_country_code: "cn",
    },
  },
};

Deno.test("each sku becomes one variant the draft RPC accepts", () => {
  const { variants } = normalizeDsCatalog(reply);
  assertEqual(variants.length, 2, "count");
  assertEqual(variants[0].source_variant_id, "12000036", "identifier");
  // Assembled from the property values, because the provider names them
  // separately and `sku_attr` reads as machine output.
  assertEqual(variants[0].default_label, "Warm brass / EU", "label");
  assertEqual(variants[0].price_amount, 18.42, "price");
  assertEqual(variants[0].price_currency, "USD", "currency");
  assertEqual(variants[0].is_available, true, "in stock");
  assertEqual(variants[0].sort_order, 0, "order");
  // Protocol-relative URLs are what the multimedia fields actually return.
  assertEqual(
    variants[0].image_url,
    "https://ae01.example.com/warm.jpg",
    "image",
  );
  assertEqual(variants[1].is_available, false, "out of stock");
  assertEqual(variants[1].image_url, null, "no image is null, not empty");
});

Deno.test("a sku without an identifier cannot take the import down", () => {
  const { variants } = normalizeDsCatalog({
    ae_item_sku_info_dtos: [
      { offer_sale_price: "1.00" },
      { sku_id: "a", offer_sale_price: "1.00" },
      { sku_id: "a", offer_sale_price: "2.00" },
    ],
  });
  // The RPC keys on source_variant_id: a null or a duplicate would fail the
  // whole transaction, so both are dropped and the rest still imports.
  assertEqual(variants.length, 1, "count");
  assertEqual(variants[0].price_amount, 1, "the first of the duplicates wins");
});

Deno.test("an option is called what the seller calls it", () => {
  // AliExpress files these under its stock colours "Blue", "green" and "Red".
  for (const reply of [live.simplified, live.wrapped]) {
    assertEqual(
      normalizeDsCatalog(reply).variants.map((each) => each.default_label),
      ["Navy", "Smoky Pink", "Dark Gray"],
      "labels",
    );
  }
});

Deno.test("the warehouse is named only when it tells options apart", () => {
  const option = (id: string, warehouse: string) => ({
    sku_id: id,
    ae_sku_property_dtos: [
      { sku_property_id: 14, sku_property_value: "Navy" },
      { sku_property_id: 200007763, sku_property_value: warehouse },
    ],
  });
  const labels = (skus: unknown[]) =>
    normalizeDsCatalog({ ae_item_sku_info_dtos: skus }).variants
      .map((each) => each.default_label);
  assertEqual(
    labels([option("1", "China Mainland"), option("2", "China Mainland")]),
    ["Navy", "Navy"],
    "one warehouse",
  );
  assertEqual(
    labels([option("1", "China Mainland"), option("2", "Spain")]),
    ["Navy / China Mainland", "Navy / Spain"],
    "two warehouses",
  );
});

Deno.test("a label always exists, because the column cannot be null", () => {
  const bare = normalizeDsCatalog({
    ae_item_sku_info_dtos: [{ sku_id: "77" }],
  });
  assertEqual(bare.variants[0].default_label, "77", "falls back to the id");

  const attributed = normalizeDsCatalog({
    ae_item_sku_info_dtos: [{ sku_id: "77", sku_attr: "14:29#Red" }],
  });
  assertEqual(attributed.variants[0].default_label, "14:29#Red", "sku_attr");
});

Deno.test("properties, media and the store come back readable", () => {
  const catalog = normalizeDsCatalog(reply);
  assertEqual(catalog.properties.length, 2, "a valueless property is dropped");
  assertEqual(catalog.properties[0], { name: "Material", value: "Brass" }, "0");
  assertEqual(catalog.media.length, 2, "semicolon-joined images");
  assertEqual(catalog.video, "https://video.example.com/clip.mp4", "video");
  assertEqual(catalog.storeName, "Example Lighting", "store");
  assertEqual(catalog.storeCountry, "CN", "dispatch country is upper case");
  assertEqual(catalog.orders30d, 312, "orders");
});

Deno.test("a feedback rate and a feedback percentage read the same", () => {
  // The provider reports both spellings; 0.964 must not become 0.964%.
  assertEqual(normalizeDsCatalog(reply).positiveFeedbackPercent, 96.4, "%");
  assertEqual(
    normalizeDsCatalog({ evaluate_rate: 0.964 }).positiveFeedbackPercent,
    96.4,
    "rate",
  );
  assertEqual(
    normalizeDsCatalog({ evaluate_rate: 100 }).positiveFeedbackPercent,
    100,
    "a perfect store stays 100",
  );
});

Deno.test("the provider rating and its count arrive as strings", () => {
  const catalog = normalizeDsCatalog(reply);
  assertEqual(catalog.avgEvaluationRating, 4.7, "rating");
  assertEqual(catalog.evaluationCount, 1286, "count");
});

Deno.test("a reply carrying neither figure reports null, not zero", () => {
  // The affiliate reply never carries them and a lapsed Dropshipping grant
  // returns nothing at all; both must read as "unknown", not "unrated".
  const catalog = normalizeDsCatalog({ evaluate_rate: "96.4%" });
  assertEqual(catalog.avgEvaluationRating, null, "rating");
  assertEqual(catalog.evaluationCount, null, "count");
});

Deno.test("a rating off the scale is dropped rather than clamped", () => {
  // 9 out of 5 means the field was misread; clamping it to 5 would publish
  // "perfect" on a product nobody has vouched for.
  assertEqual(
    normalizeDsCatalog({ avg_evaluation_rating: "9" }).avgEvaluationRating,
    null,
    "above the scale",
  );
  assertEqual(
    normalizeDsCatalog({ avg_evaluation_rating: "1" }).avgEvaluationRating,
    1,
    "the lowest rating there is survives",
  );
});

Deno.test("an unrated product is not the worst-rated one", () => {
  // What the provider answers for a product nobody has reviewed.
  const catalog = normalizeDsCatalog(live.simplified);
  assertEqual(catalog.avgEvaluationRating, null, "rating");
  assertEqual(catalog.evaluationCount, 0, "count");
});

Deno.test("a negative evaluation count floors at none", () => {
  assertEqual(
    normalizeDsCatalog({ evaluation_count: "-1" }).evaluationCount,
    0,
    "floored rather than dropped",
  );
});

Deno.test("the stored evidence carries no seller HTML", () => {
  const { payload } = normalizeDsCatalog(reply);
  const text = JSON.stringify(payload);
  // Parked by the product owner: nothing may parse, sanitize or display these,
  // so keeping them would preserve the question forever for no reader.
  assertEqual(text.includes("seller html"), false, "detail");
  assertEqual(text.includes("version"), false, "mobile_detail");
  assertEqual(text.includes("Brass reading lamp"), true, "the rest survives");
  // The reply itself must not be mutated: `ds_logistics` reads it afterwards.
  assertEqual(
    typeof reply.result.ae_item_base_info_dto.detail,
    "string",
    "the source reply is untouched",
  );
});
