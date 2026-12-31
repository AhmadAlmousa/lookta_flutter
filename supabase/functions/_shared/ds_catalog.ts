import { findProviderValue, listFrom } from "./aliexpress_gateway.ts";

/// One purchasable option, shaped for `create_product_draft`'s `p_variants`.
///
/// The field names are the RPC's, not the provider's, because this is the only
/// place that knows both and the RPC refuses anything else.
export interface DsVariant {
  source_variant_id: string;
  default_label: string;
  image_url: string | null;
  price_amount: number | null;
  price_currency: string | null;
  source_metadata: Record<string, unknown>;
  sort_order: number;
  is_available: boolean | null;
}

/// What `aliexpress.ds.product.get` can say about a product's catalogue entry.
///
/// Deliberately not logistics: `ds_logistics.ts` reads the same reply for
/// delivery, and a shopper's shipping quote and a curator's import have
/// nothing to say to each other.
export interface DsCatalog {
  /// The provider's own name for the product, from `subject`.
  ///
  /// Read here because the affiliate `productdetail.get` reply is empty for
  /// any product outside the affiliate feed — a share link resolves, the
  /// identifier extracts, and the import still arrives with no title at all.
  /// Dropshipping answers for those products, and `subject` is what it calls
  /// the title. There is deliberately no description counterpart: the DS
  /// reply's `detail` and `mobile_detail` are seller-authored HTML that
  /// `evidenceFrom` strips and nothing may render.
  title: string | null;
  variants: DsVariant[];
  properties: { name: string; value: string }[];
  media: string[];
  video: string | null;
  storeName: string | null;
  storeCountry: string | null;
  positiveFeedbackPercent: number | null;
  orders30d: number | null;
  avgEvaluationRating: number | null;
  evaluationCount: number | null;
  payload: Record<string, unknown>;
}

export const noDsCatalog: DsCatalog = {
  title: null,
  variants: [],
  properties: [],
  media: [],
  video: null,
  storeName: null,
  storeCountry: null,
  positiveFeedbackPercent: null,
  orders30d: null,
  avgEvaluationRating: null,
  evaluationCount: null,
  payload: {},
};

function stringFrom(value: unknown): string | null {
  if (typeof value === "number" && Number.isFinite(value)) return String(value);
  return typeof value === "string" && value.trim() !== "" ? value.trim() : null;
}

function numberFrom(value: unknown): number | null {
  if (typeof value === "number") return Number.isFinite(value) ? value : null;
  if (typeof value !== "string" || value.trim() === "") return null;
  const parsed = Number(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function httpsFrom(value: unknown): string | null {
  const text = stringFrom(value);
  if (text === null) return null;
  // The provider returns protocol-relative URLs in some multimedia fields.
  const normalized = text.startsWith("//") ? `https:${text}` : text;
  return normalized.startsWith("https://") ? normalized : null;
}

/// AliExpress's own "Ships From" property, which describes the warehouse and
/// not the thing for sale.
const shipsFromPropertyId = "200007763";

function propertiesOf(sku: unknown): unknown[] {
  return listFrom(findProviderValue(sku, ["ae_sku_property_dtos"])).slice(0, 6);
}

/// Reads what one property of an option is called.
///
/// The seller's own wording comes first, as the documentation asks: sellers
/// reuse AliExpress's stock colours as slots, so the plain value says "Red"
/// for an option sold, photographed and delivered as "Dark Gray".
function propertyValue(property: unknown): string | null {
  return stringFrom(
    findProviderValue(property, ["property_value_definition_name"]),
  ) ?? stringFrom(
    findProviderValue(property, ["sku_property_value", "property_value"]),
  );
}

/// Whether the options differ in where they ship from.
///
/// Only then does the warehouse help choose between them. Otherwise every
/// label ends in the same "China Mainland".
function variesByWarehouse(skus: readonly unknown[]): boolean {
  const warehouses = new Set(
    skus.flatMap(propertiesOf).filter(isShipsFrom).map(propertyValue),
  );
  return warehouses.size > 1;
}

function isShipsFrom(property: unknown): boolean {
  return stringFrom(findProviderValue(property, ["sku_property_id"])) ===
    shipsFromPropertyId;
}

/// Builds the label for one option.
///
/// The provider names each property separately ("Color", "Dark Gray"), so the
/// label is assembled rather than read. `sku_attr` is the fallback because it
/// is machine-shaped (`14:200000827#Red`) and reads badly, and the identifier
/// is the last resort only because the column cannot be null.
function variantLabel(
  sku: Record<string, unknown>,
  skuId: string,
  includeWarehouse: boolean,
): string {
  const parts = propertiesOf(sku)
    .filter((property) => includeWarehouse || !isShipsFrom(property))
    .map(propertyValue)
    .filter((value): value is string => value !== null);
  const label = parts.length > 0
    ? parts.join(" / ")
    : stringFrom(findProviderValue(sku, ["sku_attr"])) ?? skuId;
  return label.slice(0, 200);
}

function variantImage(sku: Record<string, unknown>): string | null {
  for (const property of propertiesOf(sku)) {
    const image = httpsFrom(
      findProviderValue(property, ["sku_image", "property_value_image"]),
    );
    if (image !== null) return image;
  }
  return httpsFrom(findProviderValue(sku, ["sku_image"]));
}

function variantsFrom(result: Record<string, unknown>): DsVariant[] {
  const skus = listFrom(findProviderValue(result, ["ae_item_sku_info_dtos"]));
  const includeWarehouse = variesByWarehouse(skus);
  const variants: DsVariant[] = [];
  const seen = new Set<string>();
  for (const entry of skus) {
    if (!entry || typeof entry !== "object") continue;
    const sku = entry as Record<string, unknown>;
    const skuId = stringFrom(findProviderValue(sku, ["sku_id"]));
    // `create_product_draft` keys variants on `source_variant_id`; a duplicate
    // or missing identifier would fail the whole transaction, so it is dropped
    // here rather than taking the import down with it.
    if (skuId === null || seen.has(skuId)) continue;
    seen.add(skuId);
    const stock = numberFrom(
      findProviderValue(sku, ["sku_available_stock", "s_k_u_available_stock"]),
    );
    variants.push({
      source_variant_id: skuId,
      default_label: variantLabel(sku, skuId, includeWarehouse),
      image_url: variantImage(sku),
      price_amount: numberFrom(
        findProviderValue(sku, ["offer_sale_price", "sku_price"]),
      ),
      price_currency: stringFrom(
        findProviderValue(sku, ["currency_code", "offer_sale_price_currency"]),
      )?.toUpperCase() ?? null,
      source_metadata: sku,
      sort_order: variants.length,
      is_available: stock === null ? null : stock > 0,
    });
    // The RPC refuses more than a hundred, and a hundred options is already
    // more than a curator will reorder by hand.
    if (variants.length >= 100) break;
  }
  return variants;
}

function propertiesFrom(
  result: Record<string, unknown>,
): { name: string; value: string }[] {
  const entries = listFrom(findProviderValue(result, ["ae_item_properties"]));
  const properties: { name: string; value: string }[] = [];
  for (const entry of entries.slice(0, 60)) {
    const name = stringFrom(
      findProviderValue(entry, ["attr_name", "attr_name_id"]),
    );
    const value = stringFrom(findProviderValue(entry, ["attr_value"]));
    if (name !== null && value !== null) {
      properties.push({ name: name.slice(0, 120), value: value.slice(0, 400) });
    }
  }
  return properties;
}

function mediaFrom(result: Record<string, unknown>): string[] {
  const raw = findProviderValue(result, ["image_urls", "product_image_urls"]);
  const candidates = typeof raw === "string"
    ? raw.split(/[;,]/)
    : listFrom(raw);
  const media: string[] = [];
  for (const candidate of candidates) {
    const url = httpsFrom(candidate);
    if (url !== null && !media.includes(url)) media.push(url);
    if (media.length >= 24) break;
  }
  return media;
}

/// Strips the two fields nothing is allowed to render.
///
/// `detail` and `mobile_detail` are seller-authored HTML. The product owner
/// parked them on 28 July: nothing may parse, sanitize, display or publish
/// them. Keeping them would preserve a sanitization question forever and carry
/// most of the payload's bytes for a field no code may read, so the evidence
/// is stored without them.
function evidenceFrom(
  result: Record<string, unknown>,
): Record<string, unknown> {
  const payload = structuredClone(result);
  const strip = (node: unknown, depth: number): void => {
    if (depth > 6 || !node || typeof node !== "object") return;
    if (Array.isArray(node)) {
      for (const item of node.slice(0, 40)) strip(item, depth + 1);
      return;
    }
    const record = node as Record<string, unknown>;
    delete record["detail"];
    delete record["mobile_detail"];
    for (const child of Object.values(record).slice(0, 40)) {
      strip(child, depth + 1);
    }
  };
  strip(payload, 0);
  return payload;
}

/// Reads everything an import needs from one `ds.product.get` reply.
export function normalizeDsCatalog(result: Record<string, unknown>): DsCatalog {
  const feedback = numberFrom(
    findProviderValue(result, ["evaluate_rate", "positive_feedback_rate"]),
  );
  // Both arrive as Strings in `ae_item_base_info_dto`, documented as
  // "Average rating stars, 1-5" and "Evaluation number".
  const rating = numberFrom(
    findProviderValue(result, ["avg_evaluation_rating"]),
  );
  const evaluations = numberFrom(
    findProviderValue(result, ["evaluation_count"]),
  );
  return {
    title: stringFrom(
      findProviderValue(result, ["subject", "product_title", "title"]),
    )?.slice(0, 300) ?? null,
    variants: variantsFrom(result),
    properties: propertiesFrom(result),
    media: mediaFrom(result),
    video: httpsFrom(findProviderValue(result, ["media_url", "video_url"])),
    storeName: stringFrom(findProviderValue(result, ["store_name"])),
    storeCountry: stringFrom(findProviderValue(result, ["store_country_code"]))
      ?.toUpperCase() ?? null,
    // The provider reports this as a percentage in some replies and a rate in
    // others; anything at or below one is read as a rate so a 98% store is
    // never recorded as 0.98%.
    positiveFeedbackPercent: feedback === null
      ? null
      : feedback > 0 && feedback <= 1
      ? Math.round(feedback * 1000) / 10
      : Math.round(feedback * 10) / 10,
    orders30d: numberFrom(
      findProviderValue(result, ["sales_count", "lastest_volume"]),
    ),
    // Dropped, not clamped. The documented scale is 1 to 5, so a 9 says the
    // field was misread, and clamping it to 5 would publish "perfect" on a
    // product nobody has vouched for. Below the scale is the provider's way of
    // saying nobody has rated it: an unrated product answers "0.0" beside a
    // count of "0", which must not read as the worst score there is.
    avgEvaluationRating: rating === null || rating < 1 || rating > 5
      ? null
      : rating,
    // Floored rather than dropped, because the count is only ever a tally:
    // below zero is impossible and reads as none, and a fractional review
    // does not exist.
    evaluationCount: evaluations === null
      ? null
      : Math.max(0, Math.trunc(evaluations)),
    payload: evidenceFrom(result),
  };
}
