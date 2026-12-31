# AliExpress Open Platform API assessment

- **Assessment date:** 28 July 2026
- **Scope:** local `aliexpress_open_platform_reference`, `plan.md`, and the
  current repository.
- **Change scope:** discovery only. No application, database, or Edge Function
  code was changed.

## What real calls showed, 1 January 2027

This section wins over the rest of the file where they disagree. The affiliate
answers are from real calls with Lookta's own key. The Dropshipping ones are from
the documentation and one stored reply, except the last three, which were seen in
production once the connection was restored that day.

| Question | Answer |
|---|---|
| Why do lists arrive as `{product: [...]}`? | Only when `simplify=true` is missing. The SDK always sends it. It also removes the `<method>_response` envelope, which the docs do not mention |
| What does an unknown product answer? | Code 200, `current_record_count: 0` and an empty list |
| What does an empty order feed answer? | Code 405, "The result is empty". That is an answer, not a refusal |
| What does a malformed request answer? | `resp_result: {}`, with no code at all |
| May the current key read `order.listbyindex`? | Yes |
| How fast may affiliate calls go? | No limit is published. Four quick calls in a row can be refused with `ApiCallLimit`, for one second |
| Does the price depend on `country`? | Yes. One product was 46.17 USD for `SA` and 51.24 with no country in the same minute |
| Is `shipping_fee_cent` in cents? | The field list says so and both published samples say not. Trust `shipping_fee_format` |
| What unit are order amounts in? | Unknown. Whole numbers, no unit stated. Settle it with the first real order |
| Which way is the order feed sorted? | Unknown. Do not resume from `max_query_index_id` between runs |
| What is an option called? | `property_value_definition_name`, then `sku_property_value` |
| Does a free delivery option name a usable currency? | Not in the reply seen. Zero needs none |
| How often may one product be quoted for freight? | Unpublished, and separate from the 350 calls a second each application gets. Code 508, `DELIVERY_RATE_LIMIT_FOR_SINGLE_PRODUCT`, came on a fifth quote in two minutes and also on the first in over an hour. Wait 1 to 2 seconds and ask once more |
| How does freight say "not to this country"? | Code 505, `DELIVERY_NOT_AVAILABLE_TO_YOUR_ADDRESS`, seen for Qatar and Kuwait |

## Executive conclusion

Lookta needs two different permission tracks to obtain most of the requested
data:

1. **Expand the existing AE-Affiliate permissions.** The highest-value methods
   are:
   - `aliexpress.affiliate.product.sku.detail.get`
   - `aliexpress.affiliate.product.shipping.get`
   - `aliexpress.affiliate.hotproduct.query`
   - `aliexpress.affiliate.featuredpromo.get`
   - `aliexpress.affiliate.featuredpromo.products.get`
   - `aliexpress.affiliate.order.listbyindex`
   - `aliexpress.affiliate.order.get`

   These close variants, one image per SKU, review count, product score,
   shipping, hot-product discovery, promotion discovery, and affiliate-order
   reporting. They do **not** provide the seller's full specification table,
   seller description, review bodies, rating breakdown, or review photos.

2. **Ask AliExpress whether Lookta may use a separate Dropshipping application
   and `aliexpress.ds.product.get`.** This is the best documented product
   payload in the reference. It includes:
   - product variants and SKU images;
   - product attributes suitable for a source specification table;
   - seller-authored `detail` and `mobile_detail` strings;
   - main images and video;
   - explicit average rating from 1 to 5 and evaluation count;
   - store ratings, inventory, package information, and product status.

   This method requires an OAuth access token from a Dropshipping application.
   AliExpress documents Dropshipping as a buyer/reseller business, while
   Lookta's own guardrail says it is an affiliate discovery layer with no cart,
   checkout, or order fulfilment. Lookta should therefore get **written
   approval for this data use** rather than describing itself inaccurately in
   an application. If AliExpress does not approve that use, the local reference
   contains no affiliate-compatible method for arbitrary products' full seller
   description or product-property table.

There is **no documented API in this reference for an arbitrary product's
public review list, per-star count breakdown, or review photos**. The
AE-Evaluate API is seller/order scoped, requires parent order identifiers, and
does not expose review images. It is not a public product-review feed.

## Evidence and important distinctions

The current app-key probe recorded in [plan.md](../plan.md) found these
AE-Affiliate methods permitted:

- `aliexpress.affiliate.category.get`
- `aliexpress.affiliate.product.query`
- `aliexpress.affiliate.productdetail.get`
- `aliexpress.affiliate.link.generate`

It recorded these methods as refused with `InsufficientPermission`:

- `aliexpress.affiliate.product.sku.detail.get`
- `aliexpress.affiliate.promotion.info.get`
- `aliexpress.affiliate.hotproduct.query`

The repository does not contain probe results for `product.shipping.get`, the
featured-promotion methods, the hot-product download method, or the affiliate
order methods. Those should be tested in the AliExpress API test tool before
assuming that a new application is required.

AliExpress grants APIs through **permission groups**. The developer guide says
to open the application's **API Permission Group** section, inspect Active
versus Inactive groups, and apply with a truthful business reason. See
[Request API Permission](../aliexpress_open_platform_reference/aliexpress_developer_guide_markdown/docs/079_731_request-api-permission.md).

An application belongs to only one application category. Affiliate and
Dropshipping are separate categories, so the Dropshipping route means a
separate application and credential/token lifecycle. See
[Register an application](../aliexpress_open_platform_reference/aliexpress_developer_guide_markdown/docs/081_733_register-an-application.md)
and
[Create DropShipping APP](../aliexpress_open_platform_reference/aliexpress_developer_guide_markdown/docs/044_1589_create-dropshipping-app.md).

## Requested data: method-by-method answer

| Required data | Best documented method | Exact useful fields | Assessment |
|---|---|---|---|
| Product variants/SKUs | `aliexpress.affiliate.product.sku.detail.get` | `ae_item_sku_info[]`, `sku_id`, `color`, `size`, `sku_properties`, prices, tax, availability-related delivery fields | Best addition to the existing Affiliate app. Omitting `sku_ids` returns all SKUs but is capped at 20. |
| Richer variants/SKUs | `aliexpress.ds.product.get` | `ae_item_sku_info_dtos[]`, `sku_id`, `sku_attr`, `ae_sku_property_dtos[]`, stock, original/sale/channel prices, barcode | Richer than the Affiliate SKU method, but requires a Dropshipping app and access token. |
| Image for a specific SKU | Affiliate SKU detail | `sku_image_link` | One documented SKU image link. |
| Image for a specific SKU | DS product get | `ae_sku_property_dtos[].sku_image` | Associates an image with the SKU property. |
| Multiple images for one SKU | Seller Product Management `aliexpress.solution.product.info.get` | `sku_image_list`, documented limit of eight images | Seller-authorized and intended for that seller's own products. It is not a solution for arbitrary AliExpress products. |
| Main/additional product images | Affiliate SKU detail or DS product get | `image_link`, `image_white`, `additional_image_links[]`; or `ae_multimedia_info_dto.image_urls` | Both are suitable. DS also exposes video metadata. |
| Product specification table | `aliexpress.ds.product.get` | `ae_item_properties[]` with `attr_name`, `attr_value`, IDs, interval values, and unit | This is the closest match to the product-page specification table. Affiliate SKU `sku_properties` describes variant attributes, not the complete product property table. |
| Seller-authored description | `aliexpress.ds.product.get` | `ae_item_base_info_dto.detail`, `mobile_detail` | The fields are strings. The API page calls them detailed descriptions but does not guarantee that every response is raw HTML; examples and related guides show that some detail payloads are structured JSON containing HTML modules. Parse by detected format and sanitize before rendering. |
| Localized seller description, seller-owned products | `aliexpress.solution.product.info.get` | `multi_language_description_list[].web_detail` and `mobile_detail` | Only relevant if Lookta later onboards and OAuth-authorizes each seller. |
| Average product stars | `aliexpress.ds.product.get` | `avg_evaluation_rating`, explicitly documented as 1–5 stars | Best unambiguous star value. It must remain distinct from AliExpress positive-feedback percentage and Lookta's Curator rating. |
| Product score | Affiliate SKU detail | `product_score` | The field is documented only as “Score of the product,” without a stated scale. Do not label it as a 1–5 star rating until a live response and AliExpress support confirm the scale. |
| Number of ratings/reviews | Affiliate SKU detail or DS product get | `review_number`; or `evaluation_count` | Both provide an aggregate count. |
| Positive-feedback percentage | Existing `productdetail.get` / `product.query` | `evaluate_rate` | Already used. It is not the same as average stars or review count. |
| Count for each star level | None found | — | No 1-star through 5-star distribution is documented. |
| Public review bodies for any product | None found | — | AE-Evaluate is seller/order scoped and cannot enumerate arbitrary product reviews. |
| Review photos | None found | — | No review-photo field is documented in AE-Affiliate, AE-Dropshipper, AE-Evaluate, or the DSA item method. |
| Shipping fee and delivery range | `aliexpress.affiliate.product.shipping.get` | `shipping_fee`, `delivery_days`, `min_delivery_days`, `max_delivery_days`, `ship_from_country` | Important correction to the plan: shipping is not blocked only on SKU detail. This separate method should be probed and requested independently. |
| SKU-level shipping in the SKU response | Affiliate SKU detail with `need_deliver_info=Yes` | `shipping_fees`, delivery fields, `ship_from_country` | Avoids a second request but is the permission already known to be refused. |
| Full delivery options | `aliexpress.ds.freight.query` | carrier, service code, fee, free-shipping flag, tracking, stock, minimum/maximum/guaranteed delivery, ship-from country | Best logistics payload if the Dropshipping application is approved. |

Primary documents:

- [Affiliate SKU detail](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/003_get-sku-product-detail-info_aliexpress.affiliate.product.sku.detail.get.md)
- [Affiliate shipping](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/001_get-product-shipping-info_aliexpress.affiliate.product.shipping.get.md)
- [DS product get](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/15_21038_ae-dropshipper/012_product-info-query-for-ds_aliexpress.ds.product.get.md)
- [DS freight query](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/15_21038_ae-dropshipper/003_delivery-freight-api_aliexpress.ds.freight.query.md)
- [Seller Product Management detail](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/30_20904_ae-product-management/009_get-single-product-info_aliexpress.solution.product.info.get.md)

## Reviews and ratings: what is and is not available

### Available aggregate signals

The methods expose four different concepts that must not be merged:

| Provider field | Meaning | Safe Lookta label |
|---|---|---|
| `evaluate_rate` | Product evaluation/positive-feedback rate | “Positive feedback” |
| `product_score` | Undocumented-scale product score | “AliExpress product score” only after scale validation |
| `avg_evaluation_rating` | Average evaluation, explicitly 1–5 | “AliExpress rating” |
| `review_number` / `evaluation_count` | Number of reviews/evaluations | “Ratings/reviews count,” after live semantic validation |

The existing schema has explicit fields for positive feedback and Curator
rating, but it has no first-class AliExpress average-star or review-count
fields. If these aggregates are added later, they need separate columns/types
and UI semantics. Reusing `positive_feedback_percent` or `curator_rating` would
violate the product's existing trust rules.

### Why AE-Evaluate is not a public review API

`aliexpress.evaluation.listorderevaluation.get`:

- requires an access token;
- requires `parent_order_ids` (maximum 50);
- filters reviews within those orders and can optionally filter by product and
  star;
- returns buyer/seller feedback text, rating, dates, logins, and replies;
- has no review-image field.

This is useful to an authorized seller reviewing feedback on its own orders,
not to Lookta reading all reviews of an arbitrary product. See
[AE-Evaluate order evaluations](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/22_20896_ae-evaluate/004_查询订单已生效的评价信息_aliexpress.evaluation.listorderevaluation.get.md).

`global.dsa.item.query` has opaque `item_rating` and `item_review` strings, but
the documentation does not define their formats or say that they contain
individual reviews. It has no star distribution or image fields and should not
be treated as a review feed. See
[DSA Item Data Query](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/33_21460_ae_dsa/002_dsa-item-data-query_global.dsa.item.query.md).

Page scraping is not a reliable replacement: it is operationally brittle and
may conflict with platform terms and privacy expectations. The supported
fallback is to show the documented aggregates, retain Lookta's editorial
assessment, and link users to AliExpress for the full review experience.

## Recommended permissions to acquire

### Priority 1: existing Affiliate app

#### `aliexpress.affiliate.product.sku.detail.get`

This provides the largest immediate improvement:

- variants and their IDs;
- color, size, and `sku_properties`;
- one image per SKU;
- variant price, discount, tax, currency, and promotional link;
- optional shipping fee and delivery range;
- product images, brand, store, category hierarchy, sales count, product
  score, and review count.

Limitations:

- maximum 20 returned SKUs when `sku_ids` is omitted;
- no seller long description;
- no complete product property table;
- no review bodies, rating distribution, or review pictures.

#### `aliexpress.affiliate.product.shipping.get`

Request or probe this separately. It can close the current live shipping gap
without the SKU-detail entitlement. It requires:

- product ID and SKU ID;
- ship-to country;
- target price, currency, language, and tax rate.

The existing `productdetail.get` payload already documents `sku_id`,
`target_sale_price`, and `tax_rate`, so Lookta can obtain the input tuple before
calling shipping. Until Lookta has a selected variant, this would describe the
provider/default SKU rather than every possible variant.

#### Affiliate discovery permissions

Request:

- `aliexpress.affiliate.hotproduct.query`
- `aliexpress.affiliate.featuredpromo.get`
- `aliexpress.affiliate.featuredpromo.products.get`

`hotproduct.query` supplies an explicitly eligible hot-product feed. That
solves a weakness in the current `product.query` integration: `product.query`
returns a hot-product commission rate but does not say whether the row is
actually a hot product.

The featured-promotion pair supplies promotion names/descriptions and the
products in a promotion. It can support:

- the missing Curator Studio hot-product and promotion tabs;
- a provider-backed promotion calendar;
- campaign candidate sourcing;
- sorting by commission, price, volume, discount, rating, or promotion time.

Also probe `aliexpress.affiliate.hotproduct.download`. It is a
category-oriented hot-product feed and could be useful for scheduled catalogue
candidate refreshes, while `hotproduct.query` is better suited to interactive
keyword search.

The newer `aliexpress.affiliate.promotion.info.get` is different: it returns
real-time coupon information for specified products, but it explicitly
supports only AT, BE, CH, CZ, HU, SE, PT, DE, FR, NL, ES, IT, PL, UK, JP, US,
and CL. It does not serve Lookta's primary GCC audience. Acquire it only if
those secondary markets justify the integration.

Documents:

- [Hot-product query](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/010_get-hotproducts_aliexpress.affiliate.hotproduct.query.md)
- [Hot-product download](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/009_get-hotproduct-download_aliexpress.affiliate.hotproduct.download.md)
- [Featured promotions](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/007_get-featuredpromo-info_aliexpress.affiliate.featuredpromo.get.md)
- [Featured-promotion products](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/008_get-featuredpromo-products_aliexpress.affiliate.featuredpromo.products.get.md)
- [Real-time promotion info](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/002_get-promotion-info_aliexpress.affiliate.promotion.info.get.md)

#### Affiliate order reporting

Request:

- `aliexpress.affiliate.order.listbyindex` for incremental synchronization;
- `aliexpress.affiliate.order.get` for reconciliation by known order ID;
- optionally `aliexpress.affiliate.order.list` for time-window backfills.

These methods expose payment/receipt/settlement/invalid status, product and
quantity, country, tracking ID, paid and finished amounts, estimated
commission, commission rate, settlement currency, hot-product status, and
new-buyer bonus.

They directly support the missing `ali-orders` job and the already-created:

- `affiliate_orders`;
- `affiliate_order_status_history`;
- `affiliate_order_sync_state`;
- earnings and affiliate-funnel admin reports.

Use `listbyindex` for normal scheduled ingestion because its cursor is safer
than repeatedly paging a moving time window. Use `order.get` to refresh or
investigate specific records.

Documents:

- [Affiliate order cursor feed](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/013_get-order-list-by-index_aliexpress.affiliate.order.listbyindex.md)
- [Affiliate order list](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/012_get-order-list_aliexpress.affiliate.order.list.md)
- [Affiliate order get](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/011_get-order-info_aliexpress.affiliate.order.get.md)

### Priority 2: separate Dropshipping app, only with approval

Apply for a Dropshipping application only if AliExpress confirms that Lookta's
affiliate/editorial use of the returned product content is allowed.

The documented setup is:

1. Register/activate an AliExpress buyer account in the DS Center and accept
   the Dropshipping agreement.
2. Create an application in the Dropshipping category.
3. Configure its OAuth callback.
4. Authorize the buyer account and exchange the callback code through
   `/auth/token/create`.
5. Refresh and securely retain the access token server-side.

See
[Authorize your APP](../aliexpress_open_platform_reference/aliexpress_developer_guide_markdown/docs/046_1590_authorize-your-app.md).
`aliexpress.ds.product.get` documents a 500 QPS limit, but Lookta should still
cache product content and avoid calling it from Flutter or public web clients.

Useful DS methods beyond product detail:

- `aliexpress.ds.freight.query`: full SKU-level delivery methods and costs;
- `aliexpress.ds.product.specialinfo.get`: certifications and qualification
  links for curator evidence/compliance;
- `aliexpress.ds.text.search`: alternative candidate discovery with score,
  orders, comments sorting, video, prices, category, and evaluation rate;
- `aliexpress.ds.image.searchV2`: same/similar image discovery with similarity
  score.

The DS search methods do not expose Affiliate commission eligibility. A result
would still need to pass through the Affiliate product/detail and link
boundaries before Lookta promotes it.

### Suggested wording for an Affiliate permission request

The request should be truthful and concrete:

> Lookta is a server-backed editorial affiliate discovery application. Curators
> import AliExpress product links and publish moderated product pages. We need
> SKU detail and shipping permissions to show selectable variants, SKU images,
> current destination-specific price/shipping, and accurate delivery ranges.
> We need hot-product/featured-promotion feeds to source commission-eligible
> campaign candidates, and affiliate-order reporting to reconcile aggregate
> attribution and commissions. Credentials stay in server-side Supabase Edge
> Functions; responses are bounded, cached, and never exposed with provider
> secrets.

For a Dropshipping-category request, first ask support whether an
affiliate/editorial application is eligible. Do not claim that Lookta places or
fulfils customer orders when it does not.

## Current AE-Affiliate API usage audit

The complete local AE-Affiliate family contains 16 methods. Current use and
opportunities are:

| Affiliate method | Current state in repository | Recommended use |
|---|---|---|
| `product.shipping.get` | No call or parser. Entitlement not recorded as tested. | Probe now. Add to live market context for the default/selected SKU if granted. |
| `promotion.info.get` | `ali-promotion` is implemented, but the current key was refused. GCC requests short-circuit because the method does not support GCC destinations. | Keep only for supported secondary markets. |
| `product.sku.detail.get` | No active call/parser; known permission refusal. `ali-live` now uses `productdetail.get`. | Highest-priority permission for variants, SKU image, score/count, and optional delivery. |
| `/aliexpress/xinghe/merchant/license/get` | Unused. | Consider only after legal/privacy review for administrator-only merchant verification. It returns a base64 business-license file and should not become ordinary public product content. |
| `link.generate` | Actively used by `affiliate-link`; inputs match the documented `promotion_link_type`, `source_values`, `tracking_id`, and `ship_to_country`. | Continue as the only outbound-link boundary. Add hot link type `2` only when hot-product eligibility is known. |
| `category.get` | Permission is available but there is no provider call. | Synchronize the Affiliate taxonomy into `ali_source_categories` and use IDs, not names, for stable source-category mapping. |
| `featuredpromo.get` | Unused; entitlement not recorded as tested. | Populate provider promotion names and calendar metadata. |
| `featuredpromo.products.get` | Unused; entitlement not recorded as tested. | Build the missing promotion discovery tab and campaign candidate feed. |
| `hotproduct.download` | Unused; entitlement not recorded as tested. | Scheduled category-by-category hot-product candidate ingestion. |
| `hotproduct.query` | Unused and known permission refusal. | Interactive hot-product discovery and confirmed eligibility for hot commission links. |
| `order.get` | Unused. Database destination tables already exist. | Reconcile a known affiliate order and update status history. |
| `order.list` | Unused. | Time-window backfill/recovery. |
| `order.listbyindex` | Used by `ali-orders`, run by hand. The key is permitted. | Each run re-reads a whole time window, because the sort order is undocumented. |
| `productdetail.get` | Actively used by `ali-ingest` and `ali-live`. | Retain for Affiliate eligibility, live price/tax/availability, and basic ingest evidence. |
| `product.query` | Actively used by `ali-discover`. | Retain as general discovery; consume more documented category/shop/media fields. |
| `product.smartmatch` | Unused. The plan explicitly retired comparison/smart-match scope. | Do not integrate unless the product owner reverses that decision. |

The source family index is
[AE-Affiliate README](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/03_21407_ae-affiliate/README.md).

## Existing integrations that leave documented data unused

### `ali-ingest`

[ali-ingest](../supabase/functions/ali-ingest/index.ts) calls the permitted
`productdetail.get`, but:

- `source_description` searches for `product_description` or `description`;
  neither field is documented by `productdetail.get`, so this path cannot
  supply the requested seller description;
- `variants` is always an empty array;
- it does not publish documented shop ID/URL, source category IDs, SKU ID,
  tax/price, video, coupon, or promotion fields;
- it takes the first matching image field rather than deliberately combining
  main and additional images.

The typed transport does parse description, trust, and variants, but
[AliIngestPreview](../lib/features/operations/application/ali_ingest_provider.dart)
keeps only product ID, URL, title, media, and two completeness flags.
[CuratorRepository.createDraft](../lib/features/curator/data/curator_repository.dart)
then hardcodes `p_variants` to an empty list. Consequently, merely changing the
provider response would not make variants reach the database; the preview and
draft boundaries would also have to carry them.

### `ali-discover`

[ali-discover](../supabase/functions/ali-discover/index.ts) correctly consumes:

- title and main image;
- shop and category names;
- current/original price and discount;
- normal/relevant-market/hot commission rates;
- 30-day order volume and evaluation rate.

It leaves these documented `product.query` fields unused:

- SKU ID and tax rate;
- first/second category IDs;
- shop ID and shop URL;
- small images and product video;
- promo-code metadata and `ship_to_days`.

The most valuable improvement is returning source category IDs. The
administrator mapping table already requires `source_category_id`, but no code
populates `ali_source_categories`; its current admin screen therefore has no
provider-backed inventory to govern.

### `ali-live`

[ali-live](../supabase/functions/ali-live/index.ts) correctly reads live price,
currency, tax, and country-filtered availability from `productdetail.get`. It
intentionally leaves shipping, delivery, and ship-from country null.

The new documentation finding is that it could call
`product.shipping.get` after `productdetail.get` if that separate entitlement
is available. SKU detail remains the better single-call source once granted,
especially after Lookta supports a shopper-selected SKU.

### Affiliate link and exact attribution

[affiliate-link](../supabase/functions/affiliate-link/index.ts) sends one
configured AliExpress `tracking_id`. It generates `safe_tracking_id` only
after resolving the destination and stores that value locally in
`affiliate_clicks`; the value is never sent to AliExpress.

Therefore the future Affiliate order feed can provide aggregate tracking,
product, campaign-period, and commission reporting, but it cannot
deterministically map an AliExpress order back to the locally generated
`safe_tracking_id` with the current documented flow. Before promising
click-level order attribution, confirm with AliExpress whether:

- a per-click tracking ID may be created/passed to `link.generate`; or
- a supported custom parameter can be embedded and returned as
  `custom_parameters`/`customer_parameters`.

Do not infer exact attribution merely because `affiliate_orders` has an
`attributed_click_id` column.

The current function also always requests `promotion_link_type: 0`, which earns
standard commission. Once `hotproduct.query` identifies an eligible item, the
server can intentionally request type `2` for a hot link; the presence of a
hot-product rate in the general product response is not enough.

## Existing schema that is ready for new API data

The repository already has much of the destination model:

- `product_variants` for provider SKU ID, label, image, price, metadata,
  ordering, and availability;
- `ali_source_categories` for stable source taxonomy mapping;
- `ali_product_snapshots` and `ali_product_observations` for source drift;
- `ali_market_snapshots` and `product_live_cache` for market observations;
- `affiliate_orders`, `affiliate_order_status_history`, and
  `affiliate_order_sync_state` for order synchronization;
- `job_runs` for durable job status.

Important modelling cautions:

- Do not write AliExpress properties directly into `product_specs` by name.
  `product_specs.field_id` points to a Lookta template field. Preserve the raw
  provider properties in the source snapshot and map them explicitly to
  governed template fields.
- Keep the seller description as source evidence. Do not silently replace the
  curator-authored Arabic description with seller HTML.
- Store raw provider payloads in an administrator/private boundary. Publish
  only normalized, bounded, sanitized fields.
- Add explicit AliExpress average-rating and review-count concepts if used.
  Do not overload positive feedback or Curator rating.
- `smart_match_cache` exists, but smart match is retired product scope and
  should remain unused.

## Suggested integration sequence after permissions are granted

1. **Permission matrix:** probe every requested method with the same real
   products, `SA` and at least one supported secondary country, Arabic and
   English, and a supported quote currency. Record entitlement, nullability,
   envelope shape, latency, and limits.
2. **Rich source adapter:** add a provider-specific normalizer for Affiliate
   SKU detail or DS product detail. Do not repoint the generic environment
   method to a different payload without a matching parser.
3. **Curator ingest:** carry normalized variants through the typed response,
   preview model, and atomic draft RPC. Preserve properties and seller detail
   as read-only source evidence.
4. **Safe seller content:** detect HTML versus structured JSON, sanitize HTML
   server-side, allow only necessary tags/attributes, and restrict image hosts
   to approved AliExpress media domains.
5. **Market context:** query shipping for the selected/default SKU and cache by
   product, SKU, country, currency, and quantity. The present cache key has no
   SKU or quantity dimension.
6. **Discovery:** synchronize Affiliate categories, then add hot-product and
   featured-promotion feeds. Generate type-2 outbound links only for confirmed
   hot products.
7. **Affiliate orders:** implement cursor-based `listbyindex` ingestion,
   idempotent upsert by external order ID, append-only status history,
   reconciliation through `order.get`, durable `job_runs`, and replay.
8. **Reviews:** keep this explicitly unsupported until AliExpress supplies a
   documented public review permission. Do not build against a private web
   endpoint observed in browser traffic.

## APIs not worth acquiring for the current goal

- **AE-Evaluate:** seller/order-specific; not an arbitrary product review feed.
- **AE-Product Management:** rich seller product information, but only for
  products owned by an OAuth-authorized seller. Useful only if Lookta later
  becomes a seller integration.
- **AE-Data:** its six analytics methods are labelled “paused maintenance, not
  recommended” in the local reference. They should not be the basis of the
  missing administrator analytics. See
  [AE-Data README](../aliexpress_open_platform_reference/aliexpress_api_docs_markdown/apis/19_20893_ae-data/README.md).
- **Affiliate smart match:** technically available in the API family but
  explicitly retired from Lookta scope.

For administrator analytics, combine Lookta's own view/save/share/click events
with the Affiliate order feed. That produces a supportable funnel without
depending on the deprecated AE-Data family.

## Final acquisition recommendation

Submit an AE-Affiliate permission request first, in this order:

1. `aliexpress.affiliate.product.shipping.get`
2. `aliexpress.affiliate.product.sku.detail.get`
3. `aliexpress.affiliate.order.listbyindex`
4. `aliexpress.affiliate.order.get`
5. `aliexpress.affiliate.hotproduct.query`
6. `aliexpress.affiliate.featuredpromo.get`
7. `aliexpress.affiliate.featuredpromo.products.get`
8. `aliexpress.affiliate.hotproduct.download`

`product.shipping.get` is ranked first because it may close the current
shipping gap through a smaller, independent permission. SKU detail remains the
highest-value product-content permission.

In parallel, ask AliExpress support this precise eligibility question:

> May an approved Affiliate discovery application create a separate
> Dropshipping-category app and use `aliexpress.ds.product.get` solely to show
> moderated source attributes, SKU images, and seller descriptions while all
> outbound purchases continue through official Affiliate links?

If the answer is yes, acquire the Dropshipping app and
`aliexpress.ds.product.get`, with `aliexpress.ds.freight.query` as the next
method. If the answer is no, accept that full seller descriptions,
specification tables, review bodies, star breakdowns, and review photos are not
available through the documented Affiliate APIs in this reference.
