# AliExpress Open Platform API Reference - All APIs

Source: https://openservice.aliexpress.com/doc/api.htm


## System Tool

Category ID: `3`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| generateSecurityToken | `GET/POST` | `/auth/token/security/create` | [System Tool/001_generatesecuritytoken_auth-token-security-create.md](apis/01_3_system-tool/001_generatesecuritytoken_auth-token-security-create.md) |
| generateToken | `GET/POST` | `/auth/token/create` | [System Tool/002_generatetoken_auth-token-create.md](apis/01_3_system-tool/002_generatetoken_auth-token-create.md) |
| refreshSecurityToken | `GET/POST` | `/auth/token/security/refresh` | [System Tool/003_refreshsecuritytoken_auth-token-security-refresh.md](apis/01_3_system-tool/003_refreshsecuritytoken_auth-token-security-refresh.md) |
| refreshToken | `GET/POST` | `/auth/token/refresh` | [System Tool/004_refreshtoken_auth-token-refresh.md](apis/01_3_system-tool/004_refreshtoken_auth-token-refresh.md) |

## AE-ServiceMarket

Category ID: `21393`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 查询appstore应用订购关系 | `GET/POST` | `taobao.appstore.subscribe.get` | [AE-ServiceMarket/001_查询appstore应用订购关系_taobao.appstore.subscribe.get.md](apis/02_21393_ae-servicemarket/001_查询appstore应用订购关系_taobao.appstore.subscribe.get.md) |
| 订单记录导出 | `GET/POST` | `taobao.vas.order.search` | [AE-ServiceMarket/002_订单记录导出_taobao.vas.order.search.md](apis/02_21393_ae-servicemarket/002_订单记录导出_taobao.vas.order.search.md) |
| 订购关系查询 | `GET/POST` | `taobao.vas.subscribe.get` | [AE-ServiceMarket/003_订购关系查询_taobao.vas.subscribe.get.md](apis/02_21393_ae-servicemarket/003_订购关系查询_taobao.vas.subscribe.get.md) |
| 订购记录导出 | `GET/POST` | `taobao.vas.subsc.search` | [AE-ServiceMarket/004_订购记录导出_taobao.vas.subsc.search.md](apis/02_21393_ae-servicemarket/004_订购记录导出_taobao.vas.subsc.search.md) |

## AE-Affiliate

Category ID: `21407`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Get Product Shipping Info | `GET/POST` | `aliexpress.affiliate.product.shipping.get` | [AE-Affiliate/001_get-product-shipping-info_aliexpress.affiliate.product.shipping.get.md](apis/03_21407_ae-affiliate/001_get-product-shipping-info_aliexpress.affiliate.product.shipping.get.md) |
| Get Promotion Info | `GET/POST` | `aliexpress.affiliate.promotion.info.get` | [AE-Affiliate/002_get-promotion-info_aliexpress.affiliate.promotion.info.get.md](apis/03_21407_ae-affiliate/002_get-promotion-info_aliexpress.affiliate.promotion.info.get.md) |
| Get SKU Product Detail Info | `GET/POST` | `aliexpress.affiliate.product.sku.detail.get` | [AE-Affiliate/003_get-sku-product-detail-info_aliexpress.affiliate.product.sku.detail.get.md](apis/03_21407_ae-affiliate/003_get-sku-product-detail-info_aliexpress.affiliate.product.sku.detail.get.md) |
| Inquire Business License | `GET/POST` | `/aliexpress/xinghe/merchant/license/get` | [AE-Affiliate/004_inquire-business-license_aliexpress-xinghe-merchant-license-get.md](apis/03_21407_ae-affiliate/004_inquire-business-license_aliexpress-xinghe-merchant-license-get.md) |
| generate affiliate links | `GET/POST` | `aliexpress.affiliate.link.generate` | [AE-Affiliate/005_generate-affiliate-links_aliexpress.affiliate.link.generate.md](apis/03_21407_ae-affiliate/005_generate-affiliate-links_aliexpress.affiliate.link.generate.md) |
| get category | `GET/POST` | `aliexpress.affiliate.category.get` | [AE-Affiliate/006_get-category_aliexpress.affiliate.category.get.md](apis/03_21407_ae-affiliate/006_get-category_aliexpress.affiliate.category.get.md) |
| get featuredpromo info | `GET/POST` | `aliexpress.affiliate.featuredpromo.get` | [AE-Affiliate/007_get-featuredpromo-info_aliexpress.affiliate.featuredpromo.get.md](apis/03_21407_ae-affiliate/007_get-featuredpromo-info_aliexpress.affiliate.featuredpromo.get.md) |
| get featuredpromo products | `GET/POST` | `aliexpress.affiliate.featuredpromo.products.get` | [AE-Affiliate/008_get-featuredpromo-products_aliexpress.affiliate.featuredpromo.products.get.md](apis/03_21407_ae-affiliate/008_get-featuredpromo-products_aliexpress.affiliate.featuredpromo.products.get.md) |
| get hotproduct download | `GET/POST` | `aliexpress.affiliate.hotproduct.download` | [AE-Affiliate/009_get-hotproduct-download_aliexpress.affiliate.hotproduct.download.md](apis/03_21407_ae-affiliate/009_get-hotproduct-download_aliexpress.affiliate.hotproduct.download.md) |
| get hotproducts | `GET/POST` | `aliexpress.affiliate.hotproduct.query` | [AE-Affiliate/010_get-hotproducts_aliexpress.affiliate.hotproduct.query.md](apis/03_21407_ae-affiliate/010_get-hotproducts_aliexpress.affiliate.hotproduct.query.md) |
| get order info | `GET/POST` | `aliexpress.affiliate.order.get` | [AE-Affiliate/011_get-order-info_aliexpress.affiliate.order.get.md](apis/03_21407_ae-affiliate/011_get-order-info_aliexpress.affiliate.order.get.md) |
| get order list | `GET/POST` | `aliexpress.affiliate.order.list` | [AE-Affiliate/012_get-order-list_aliexpress.affiliate.order.list.md](apis/03_21407_ae-affiliate/012_get-order-list_aliexpress.affiliate.order.list.md) |
| get order list by index | `GET/POST` | `aliexpress.affiliate.order.listbyindex` | [AE-Affiliate/013_get-order-list-by-index_aliexpress.affiliate.order.listbyindex.md](apis/03_21407_ae-affiliate/013_get-order-list-by-index_aliexpress.affiliate.order.listbyindex.md) |
| get productdetail info | `GET/POST` | `aliexpress.affiliate.productdetail.get` | [AE-Affiliate/014_get-productdetail-info_aliexpress.affiliate.productdetail.get.md](apis/03_21407_ae-affiliate/014_get-productdetail-info_aliexpress.affiliate.productdetail.get.md) |
| get products | `GET/POST` | `aliexpress.affiliate.product.query` | [AE-Affiliate/015_get-products_aliexpress.affiliate.product.query.md](apis/03_21407_ae-affiliate/015_get-products_aliexpress.affiliate.product.query.md) |
| smart match products | `GET/POST` | `aliexpress.affiliate.product.smartmatch` | [AE-Affiliate/016_smart-match-products_aliexpress.affiliate.product.smartmatch.md](apis/03_21407_ae-affiliate/016_smart-match-products_aliexpress.affiliate.product.smartmatch.md) |

## AE-Financial-Risk-Control

Category ID: `21412`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| orderResult | `GET/POST` | `/risk/orderResult` | [AE-Financial-Risk-Control/001_orderresult_risk-orderresult.md](apis/04_21412_ae-financial-risk-control/001_orderresult_risk-orderresult.md) |
| syncAdmittance | `GET/POST` | `/risk/syncAdmittance` | [AE-Financial-Risk-Control/002_syncadmittance_risk-syncadmittance.md](apis/04_21412_ae-financial-risk-control/002_syncadmittance_risk-syncadmittance.md) |
| syncDeposit | `GET/POST` | `/risk/syncDeposit` | [AE-Financial-Risk-Control/003_syncdeposit_risk-syncdeposit.md](apis/04_21412_ae-financial-risk-control/003_syncdeposit_risk-syncdeposit.md) |

## AE-payment

Category ID: `21414`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| AE-支付分组计算 | `GET/POST` | `com.aliexpress.pay.group` | [AE-payment/001_ae-支付分组计算_com.aliexpress.pay.group.md](apis/05_21414_ae-payment/001_ae-支付分组计算_com.aliexpress.pay.group.md) |
| AE-支付授权 | `GET/POST` | `com.aliexpress.pay.auth` | [AE-payment/002_ae-支付授权_com.aliexpress.pay.auth.md](apis/05_21414_ae-payment/002_ae-支付授权_com.aliexpress.pay.auth.md) |

## AE-Logistics

Category ID: `21415`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| DBS packaging and ship （supports split sub-order） | `GET/POST` | `aliexpress.asf.local2local.sub.declareship` | [AE-Logistics/001_dbs-packaging-and-ship-supports-split-sub-order_aliexpress.asf.local2local.sub.declareship.md](apis/06_21415_ae-logistics/001_dbs-packaging-and-ship-supports-split-sub-order_aliexpress.asf.local2local.sub.declareship.md) |
| Dbs declare Ship | `GET/POST` | `aliexpress.asf.dbs.declareship` | [AE-Logistics/002_dbs-declare-ship_aliexpress.asf.dbs.declareship.md](apis/06_21415_ae-logistics/002_dbs-declare-ship_aliexpress.asf.dbs.declareship.md) |
| Local self pick up declare ship | `GET/POST` | `aliexpress.asf.local2local.self.pickup.declareship` | [AE-Logistics/003_local-self-pick-up-declare-ship_aliexpress.asf.local2local.self.pickup.declareship.md](apis/06_21415_ae-logistics/003_local-self-pick-up-declare-ship_aliexpress.asf.local2local.self.pickup.declareship.md) |
| Modify dbs declare Ship | `GET/POST` | `aliexpress.asf.dbs.declare.ship.modify` | [AE-Logistics/004_modify-dbs-declare-ship_aliexpress.asf.dbs.declare.ship.modify.md](apis/06_21415_ae-logistics/004_modify-dbs-declare-ship_aliexpress.asf.dbs.declare.ship.modify.md) |
| Online packaging and shipment. | `GET/POST` | `aliexpress.asf.shipment.pack` | [AE-Logistics/005_online-packaging-and-shipment_aliexpress.asf.shipment.pack.md](apis/06_21415_ae-logistics/005_online-packaging-and-shipment_aliexpress.asf.shipment.pack.md) |
| Order Shipping Service Query | `GET/POST` | `aliexpress.asf.order.shipping.service.get` | [AE-Logistics/006_order-shipping-service-query_aliexpress.asf.order.shipping.service.get.md](apis/06_21415_ae-logistics/006_order-shipping-service-query_aliexpress.asf.order.shipping.service.get.md) |
| Package available shipping service query | `GET/POST` | `aliexpress.asf.package.shipping.service.get` | [AE-Logistics/007_package-available-shipping-service-query_aliexpress.asf.package.shipping.service.get.md](apis/06_21415_ae-logistics/007_package-available-shipping-service-query_aliexpress.asf.package.shipping.service.get.md) |
| Package for orders(supports split quantity) | `GET/POST` | `aliexpress.asf.local2local.split.quantity.rts.pack` | [AE-Logistics/008_package-for-orders-supports-split-quantity_aliexpress.asf.local2local.split.quantity.rts.pack.md](apis/06_21415_ae-logistics/008_package-for-orders-supports-split-quantity_aliexpress.asf.local2local.split.quantity.rts.pack.md) |
| Platform logistics order document query | `GET/POST` | `aliexpress.asf.platform.logistics.document.query` | [AE-Logistics/009_platform-logistics-order-document-query_aliexpress.asf.platform.logistics.document.query.md](apis/06_21415_ae-logistics/009_platform-logistics-order-document-query_aliexpress.asf.platform.logistics.document.query.md) |
| Platform logistics ready to ship | `GET/POST` | `aliexpress.asf.platform.logistics.rts` | [AE-Logistics/010_platform-logistics-ready-to-ship_aliexpress.asf.platform.logistics.rts.md](apis/06_21415_ae-logistics/010_platform-logistics-ready-to-ship_aliexpress.asf.platform.logistics.rts.md) |
| Platform logistics repack | `GET/POST` | `aliexpress.asf.platform.logistics.repack` | [AE-Logistics/011_platform-logistics-repack_aliexpress.asf.platform.logistics.repack.md](apis/06_21415_ae-logistics/011_platform-logistics-repack_aliexpress.asf.platform.logistics.repack.md) |
| Query Unreachable Preference | `GET/POST` | `aliexpress.asf.local.unreachable.preference.query` | [AE-Logistics/012_query-unreachable-preference_aliexpress.asf.local.unreachable.preference.query.md](apis/06_21415_ae-logistics/012_query-unreachable-preference_aliexpress.asf.local.unreachable.preference.query.md) |
| Seller address query | `GET/POST` | `aliexpress.asf.seller.address.get` | [AE-Logistics/013_seller-address-query_aliexpress.asf.seller.address.get.md](apis/06_21415_ae-logistics/013_seller-address-query_aliexpress.asf.seller.address.get.md) |
| Unreachable Preference Update | `GET/POST` | `aliexpress.asf.local.unreachable.preference.update` | [AE-Logistics/014_unreachable-preference-update_aliexpress.asf.local.unreachable.preference.update.md](apis/06_21415_ae-logistics/014_unreachable-preference-update_aliexpress.asf.local.unreachable.preference.update.md) |
| platform logistics transfer offline ship | `GET/POST` | `aliexpress.asf.local2local.transfer.to.offline` | [AE-Logistics/015_platform-logistics-transfer-offline-ship_aliexpress.asf.local2local.transfer.to.offline.md](apis/06_21415_ae-logistics/015_platform-logistics-transfer-offline-ship_aliexpress.asf.local2local.transfer.to.offline.md) |
| 查询履约包裹详情 | `GET/POST` | `aliexpress.asf.fulfillment.package.query` | [AE-Logistics/016_查询履约包裹详情_aliexpress.asf.fulfillment.package.query.md](apis/06_21415_ae-logistics/016_查询履约包裹详情_aliexpress.asf.fulfillment.package.query.md) |

## AI Suite

Category ID: `21444`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 虚拟模特替换 | `GET/POST` | `/ai/virtual/model/generation/batch` | [AI Suite/001_虚拟模特替换_ai-virtual-model-generation-batch.md](apis/07_21444_ai-suite/001_虚拟模特替换_ai-virtual-model-generation-batch.md) |
| 虚拟模特替换结果查询 | `GET/POST` | `/ai/virtual/model/generation/query` | [AI Suite/002_虚拟模特替换结果查询_ai-virtual-model-generation-query.md](apis/07_21444_ai-suite/002_虚拟模特替换结果查询_ai-virtual-model-generation-query.md) |
| AI场景推荐&查询 | `POST` | `/ai/image/background/generation/scene/query` | [AI Suite/003_ai场景推荐-查询_ai-image-background-generation-scene-query.md](apis/07_21444_ai-suite/003_ai场景推荐-查询_ai-image-background-generation-scene-query.md) |
| Marco 大模型翻译 | `GET/POST` | `/ai/text/marco/translator` | [AI Suite/004_marco-大模型翻译_ai-text-marco-translator.md](apis/07_21444_ai-suite/004_marco-大模型翻译_ai-text-marco-translator.md) |
| iframe专用收费抠图 | `GET/POST` | `/ai/image/cut/iframe` | [AI Suite/005_iframe专用收费抠图_ai-image-cut-iframe.md](apis/07_21444_ai-suite/005_iframe专用收费抠图_ai-image-cut-iframe.md) |
| iframe营销图生图 | `GET/POST` | `/ai/marketing/generate` | [AI Suite/006_iframe营销图生图_ai-marketing-generate.md](apis/07_21444_ai-suite/006_iframe营销图生图_ai-marketing-generate.md) |
| iframe虚拟试衣 | `GET/POST` | `/ai/virtual/try/online` | [AI Suite/007_iframe虚拟试衣_ai-virtual-try-online.md](apis/07_21444_ai-suite/007_iframe虚拟试衣_ai-virtual-try-online.md) |
| 人脸人体检测API | `GET/POST` | `/ai/image/Human/Detection` | [AI Suite/008_人脸人体检测api_ai-image-human-detection.md](apis/07_21444_ai-suite/008_人脸人体检测api_ai-image-human-detection.md) |
| 人脸人体识别结果查询 | `GET` | `/ai/image/Human/Detection/query` | [AI Suite/009_人脸人体识别结果查询_ai-image-human-detection-query.md](apis/07_21444_ai-suite/009_人脸人体识别结果查询_ai-image-human-detection-query.md) |
| 商品文本翻译 | `GET/POST` | `/ai/text/translation/and/polishment` | [AI Suite/010_商品文本翻译_ai-text-translation-and-polishment.md](apis/07_21444_ai-suite/010_商品文本翻译_ai-text-translation-and-polishment.md) |
| 商品标题生成 | `GET/POST` | `/ai/product/title/generation` | [AI Suite/011_商品标题生成_ai-product-title-generation.md](apis/07_21444_ai-suite/011_商品标题生成_ai-product-title-generation.md) |
| 商品详描生成 | `GET/POST` | `/ai/product/description/generation` | [AI Suite/012_商品详描生成_ai-product-description-generation.md](apis/07_21444_ai-suite/012_商品详描生成_ai-product-description-generation.md) |
| 图片内容识别 | `GET/POST` | `/ai/image/specify/detection` | [AI Suite/013_图片内容识别_ai-image-specify-detection.md](apis/07_21444_ai-suite/013_图片内容识别_ai-image-specify-detection.md) |
| 图片智能识别批量提交 | `GET/POST` | `/ai/image/detection/batch` | [AI Suite/014_图片智能识别批量提交_ai-image-detection-batch.md](apis/07_21444_ai-suite/014_图片智能识别批量提交_ai-image-detection-batch.md) |
| 图片智能识别批量轮询 | `GET/POST` | `/ai/image/detection/query` | [AI Suite/015_图片智能识别批量轮询_ai-image-detection-query.md](apis/07_21444_ai-suite/015_图片智能识别批量轮询_ai-image-detection-query.md) |
| 图片翻译 | `GET/POST` | `/ai/image/translation` | [AI Suite/016_图片翻译_ai-image-translation.md](apis/07_21444_ai-suite/016_图片翻译_ai-image-translation.md) |
| 图片翻译iframe | `GET/POST` | `/ai/image/translation/imageData` | [AI Suite/017_图片翻译iframe_ai-image-translation-imagedata.md](apis/07_21444_ai-suite/017_图片翻译iframe_ai-image-translation-imagedata.md) |
| 场景图生成Iframe | `GET/POST` | `/ai/image/background/generation/iframe` | [AI Suite/018_场景图生成iframe_ai-image-background-generation-iframe.md](apis/07_21444_ai-suite/018_场景图生成iframe_ai-image-background-generation-iframe.md) |
| 场景图生成：AI场景 | `POST` | `/ai/image/background/generation/scenario` | [AI Suite/019_场景图生成-ai场景_ai-image-background-generation-scenario.md](apis/07_21444_ai-suite/019_场景图生成-ai场景_ai-image-background-generation-scenario.md) |
| 场景图结果查询 | `GET/POST` | `/ai/image/background/generation/query` | [AI Suite/020_场景图结果查询_ai-image-background-generation-query.md](apis/07_21444_ai-suite/020_场景图结果查询_ai-image-background-generation-query.md) |
| 多模态商品特征提取 | `GET/POST` | `/ai/multimodal/product/feature/extraction` | [AI Suite/021_多模态商品特征提取_ai-multimodal-product-feature-extraction.md](apis/07_21444_ai-suite/021_多模态商品特征提取_ai-multimodal-product-feature-extraction.md) |
| 对话翻译与润色 | `GET/POST` | `/ai/livechat/translation/and/polishment` | [AI Suite/022_对话翻译与润色_ai-livechat-translation-and-polishment.md](apis/07_21444_ai-suite/022_对话翻译与润色_ai-livechat-translation-and-polishment.md) |
| 批量场景图生成 | `GET/POST` | `/ai/image/background/generation/batch` | [AI Suite/023_批量场景图生成_ai-image-background-generation-batch.md](apis/07_21444_ai-suite/023_批量场景图生成_ai-image-background-generation-batch.md) |
| 智能剪裁 | `GET/POST` | `/ai/image/cropping` | [AI Suite/024_智能剪裁_ai-image-cropping.md](apis/07_21444_ai-suite/024_智能剪裁_ai-image-cropping.md) |
| 智能抠图 | `GET/POST` | `/ai/image/cut/out` | [AI Suite/025_智能抠图_ai-image-cut-out.md](apis/07_21444_ai-suite/025_智能抠图_ai-image-cut-out.md) |
| 智能消除 | `GET/POST` | `/ai/image/removal` | [AI Suite/026_智能消除_ai-image-removal.md](apis/07_21444_ai-suite/026_智能消除_ai-image-removal.md) |
| 模特换肤编辑器 | `POST` | `/api/clothes/generate` | [AI Suite/027_模特换肤编辑器_api-clothes-generate.md](apis/07_21444_ai-suite/027_模特换肤编辑器_api-clothes-generate.md) |
| 评价自动回复 | `GET/POST` | `/ai/review/auto/reply` | [AI Suite/028_评价自动回复_ai-review-auto-reply.md](apis/07_21444_ai-suite/028_评价自动回复_ai-review-auto-reply.md) |
| 高清放大 Super-resolution | `GET/POST` | `/ai/super/resolution` | [AI Suite/029_高清放大-super-resolution_ai-super-resolution.md](apis/07_21444_ai-suite/029_高清放大-super-resolution_ai-super-resolution.md) |

## ae-finance-merchant

Category ID: `21446`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 查询AE金融商家隐私文件 | `GET/POST` | `aepay.merchant.private.file.get` | [ae-finance-merchant/001_查询ae金融商家隐私文件_aepay.merchant.private.file.get.md](apis/08_21446_ae-finance-merchant/001_查询ae金融商家隐私文件_aepay.merchant.private.file.get.md) |

## AE-Aliexpress-Direct-Product

Category ID: `21449`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| List of reasons for rejecting overseas managed in | `POST` | `aliexpress.local.service.product.inventory.invitation.reject.reason.list` | [AE-Aliexpress-Direct-Product/001_list-of-reasons-for-rejecting-overseas-managed-in_aliexpress.local.service.product.inventory.invitat.md](apis/09_21449_ae-aliexpress-direct-product/001_list-of-reasons-for-rejecting-overseas-managed-in_aliexpress.local.service.product.inventory.invitat.md) |
| Overseas Custody Inventory Invitation Rejection In | `POST` | `aliexpress.local.service.product.inventory.invitation.ticket.refuse` | [AE-Aliexpress-Direct-Product/002_overseas-custody-inventory-invitation-rejection-in_aliexpress.local.service.product.inventory.invitat.md](apis/09_21449_ae-aliexpress-direct-product/002_overseas-custody-inventory-invitation-rejection-in_aliexpress.local.service.product.inventory.invitat.md) |
| Overseas Managed Stores - Sellers can independentl | `GET/POST` | `aliexpress.local.service.seller.self.hscode.query` | [AE-Aliexpress-Direct-Product/003_overseas-managed-stores-sellers-can-independentl_aliexpress.local.service.seller.self.hscode.query.md](apis/09_21449_ae-aliexpress-direct-product/003_overseas-managed-stores-sellers-can-independentl_aliexpress.local.service.seller.self.hscode.query.md) |
| Overseas Store Hosting - Platform Recommendations | `GET/POST` | `aliexpress.local.service.plat.hscode.query` | [AE-Aliexpress-Direct-Product/004_overseas-store-hosting-platform-recommendations_aliexpress.local.service.plat.hscode.query.md](apis/09_21449_ae-aliexpress-direct-product/004_overseas-store-hosting-platform-recommendations_aliexpress.local.service.plat.hscode.query.md) |
| Overseas managed inventory offer accept | `POST` | `aliexpress.local.service.product.inventory.invitation.ticket.accept` | [AE-Aliexpress-Direct-Product/005_overseas-managed-inventory-offer-accept_aliexpress.local.service.product.inventory.invitat.md](apis/09_21449_ae-aliexpress-direct-product/005_overseas-managed-inventory-offer-accept_aliexpress.local.service.product.inventory.invitat.md) |
| Overseas managed product inventory editor | `GET/POST` | `aliexpress.local.service.product.stocks.update` | [AE-Aliexpress-Direct-Product/006_overseas-managed-product-inventory-editor_aliexpress.local.service.product.stocks.update.md](apis/09_21449_ae-aliexpress-direct-product/006_overseas-managed-product-inventory-editor_aliexpress.local.service.product.stocks.update.md) |
| Overseas managed product inventory query | `GET/POST` | `aliexpress.local.service.product.stocks.query` | [AE-Aliexpress-Direct-Product/007_overseas-managed-product-inventory-query_aliexpress.local.service.product.stocks.query.md](apis/09_21449_ae-aliexpress-direct-product/007_overseas-managed-product-inventory-query_aliexpress.local.service.product.stocks.query.md) |
| Overseas managed product list query | `GET/POST` | `aliexpress.local.service.products.list` | [AE-Aliexpress-Direct-Product/008_overseas-managed-product-list-query_aliexpress.local.service.products.list.md](apis/09_21449_ae-aliexpress-direct-product/008_overseas-managed-product-list-query_aliexpress.local.service.products.list.md) |
| Overseas managed store-Edit product SKU supply pri | `GET/POST` | `aliexpress.local.service.product.prices.edit` | [AE-Aliexpress-Direct-Product/009_overseas-managed-store-edit-product-sku-supply-pri_aliexpress.local.service.product.prices.edit.md](apis/09_21449_ae-aliexpress-direct-product/009_overseas-managed-store-edit-product-sku-supply-pri_aliexpress.local.service.product.prices.edit.md) |
| Overseas managed store-product release | `GET/POST` | `aliexpress.local.service.product.post` | [AE-Aliexpress-Direct-Product/010_overseas-managed-store-product-release_aliexpress.local.service.product.post.md](apis/09_21449_ae-aliexpress-direct-product/010_overseas-managed-store-product-release_aliexpress.local.service.product.post.md) |
| Overseas managed stores-product editing | `GET/POST` | `aliexpress.local.service.product.edit` | [AE-Aliexpress-Direct-Product/011_overseas-managed-stores-product-editing_aliexpress.local.service.product.edit.md](apis/09_21449_ae-aliexpress-direct-product/011_overseas-managed-stores-product-editing_aliexpress.local.service.product.edit.md) |
| Overseas managed stores-query individual product | `GET/POST` | `aliexpress.local.service.product.query` | [AE-Aliexpress-Direct-Product/012_overseas-managed-stores-query-individual-product_aliexpress.local.service.product.query.md](apis/09_21449_ae-aliexpress-direct-product/012_overseas-managed-stores-query-individual-product_aliexpress.local.service.product.query.md) |
| Query overseas custody inventory invitation list | `POST` | `aliexpress.local.service.product.inventory.invitation.tickets.list` | [AE-Aliexpress-Direct-Product/013_query-overseas-custody-inventory-invitation-list_aliexpress.local.service.product.inventory.invitat.md](apis/09_21449_ae-aliexpress-direct-product/013_query-overseas-custody-inventory-invitation-list_aliexpress.local.service.product.inventory.invitat.md) |
| request to change product online/offline status | `GET/POST` | `aliexpress.local.service.product.status.update` | [AE-Aliexpress-Direct-Product/014_request-to-change-product-online-offline-status_aliexpress.local.service.product.status.update.md](apis/09_21449_ae-aliexpress-direct-product/014_request-to-change-product-online-offline-status_aliexpress.local.service.product.status.update.md) |

## AE-Settlement

Category ID: `21451`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| AE Tax: Invoice Request Query (Seller to Buyer) | `GET/POST` | `aliexpress.trade.invoice.sellerInvoicingApplyInfo.get` | [AE-Settlement/001_ae-tax-invoice-request-query-seller-to-buyer_aliexpress.trade.invoice.sellerinvoicingapplyinfo..md](apis/10_21451_ae-settlement/001_ae-tax-invoice-request-query-seller-to-buyer_aliexpress.trade.invoice.sellerinvoicingapplyinfo..md) |
| AEFundOrderDetail | `GET/POST` | `aliexpress.fund.merchant.orderdetail` | [AE-Settlement/002_aefundorderdetail_aliexpress.fund.merchant.orderdetail.md](apis/10_21451_ae-settlement/002_aefundorderdetail_aliexpress.fund.merchant.orderdetail.md) |
| Brazil Seller Invoice Query | `GET/POST` | `aliexpress.trade.tax.invoice.queryBrazilInvoiceInfo` | [AE-Settlement/003_brazil-seller-invoice-query_aliexpress.trade.tax.invoice.querybrazilinvoiceinf.md](apis/10_21451_ae-settlement/003_brazil-seller-invoice-query_aliexpress.trade.tax.invoice.querybrazilinvoiceinf.md) |
| Brazil seller invoice upload | `GET/POST` | `aliexpress.trade.tax.invoice.UploadBrazilInvoice` | [AE-Settlement/004_brazil-seller-invoice-upload_aliexpress.trade.tax.invoice.uploadbrazilinvoice.md](apis/10_21451_ae-settlement/004_brazil-seller-invoice-upload_aliexpress.trade.tax.invoice.uploadbrazilinvoice.md) |
| Settlement Tax: Merchant Returns Invoicing Results | `GET/POST` | `aliexpress.trade.invoice.sellerInvoicingResult.push` | [AE-Settlement/005_settlement-tax-merchant-returns-invoicing-results_aliexpress.trade.invoice.sellerinvoicingresult.pus.md](apis/10_21451_ae-settlement/005_settlement-tax-merchant-returns-invoicing-results_aliexpress.trade.invoice.sellerinvoicingresult.pus.md) |
| TBD | `GET/POST` | `aliexpress.trade.tax.hscode.queryRegulatoryAttributesInfoWithHsCode` | [AE-Settlement/006_tbd_aliexpress.trade.tax.hscode.queryregulatoryattribu.md](apis/10_21451_ae-settlement/006_tbd_aliexpress.trade.tax.hscode.queryregulatoryattribu.md) |
| TBD | `GET/POST` | `aliexpress.trade.tax.hscode.queryRegulatoryAttributesInfo` | [AE-Settlement/007_tbd_aliexpress.trade.tax.hscode.queryregulatoryattribu.md](apis/10_21451_ae-settlement/007_tbd_aliexpress.trade.tax.hscode.queryregulatoryattribu.md) |
| TBD | `GET/POST` | `aliexpress.trade.tax.hscode.searchProductHscodeInfo` | [AE-Settlement/008_tbd_aliexpress.trade.tax.hscode.searchproducthscodeinf.md](apis/10_21451_ae-settlement/008_tbd_aliexpress.trade.tax.hscode.searchproducthscodeinf.md) |
| tbd | `GET/POST` | `aliexpress.trade.tax.hscode.selectRegulatoryAttributesOptions` | [AE-Settlement/009_tbd_aliexpress.trade.tax.hscode.selectregulatoryattrib.md](apis/10_21451_ae-settlement/009_tbd_aliexpress.trade.tax.hscode.selectregulatoryattrib.md) |
| 资金账房收支流水详情查询 | `GET/POST` | `aliexpress.fund.merchant.recipet.flowdetail.query` | [AE-Settlement/010_资金账房收支流水详情查询_aliexpress.fund.merchant.recipet.flowdetail.query.md](apis/10_21451_ae-settlement/010_资金账房收支流水详情查询_aliexpress.fund.merchant.recipet.flowdetail.query.md) |
| 资金账房收支配置查询 | `GET/POST` | `aliexpress.fund.merchant.recipet.config.query` | [AE-Settlement/011_资金账房收支配置查询_aliexpress.fund.merchant.recipet.config.query.md](apis/10_21451_ae-settlement/011_资金账房收支配置查询_aliexpress.fund.merchant.recipet.config.query.md) |
| 资金账房欠款查询 | `GET/POST` | `aliexpress.fund.merchant.recipet.debt.query` | [AE-Settlement/012_资金账房欠款查询_aliexpress.fund.merchant.recipet.debt.query.md](apis/10_21451_ae-settlement/012_资金账房欠款查询_aliexpress.fund.merchant.recipet.debt.query.md) |

## AE-Custmize

Category ID: `21455`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| customize product info query | `GET` | `aliexpress.customize.product.info.query` | [AE-Custmize/001_customize-product-info-query_aliexpress.customize.product.info.query.md](apis/11_21455_ae-custmize/001_customize-product-info-query_aliexpress.customize.product.info.query.md) |
| customize product template query | `GET` | `aliexpress.customize.product.template.query` | [AE-Custmize/002_customize-product-template-query_aliexpress.customize.product.template.query.md](apis/11_21455_ae-custmize/002_customize-product-template-query_aliexpress.customize.product.template.query.md) |
| query customize info audit result | `GET` | `aliexpress.customize.product.info.audit.result.query` | [AE-Custmize/003_query-customize-info-audit-result_aliexpress.customize.product.info.audit.result.que.md](apis/11_21455_ae-custmize/003_query-customize-info-audit-result_aliexpress.customize.product.info.audit.result.que.md) |
| save product customize info | `POST` | `aliexpress.customize.product.info.create` | [AE-Custmize/004_save-product-customize-info_aliexpress.customize.product.info.create.md](apis/11_21455_ae-custmize/004_save-product-customize-info_aliexpress.customize.product.info.create.md) |

## AE-KoreanCrossborder-Product

Category ID: `21456`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| AE - Local CrossBorder - Product Price Edit | `GET/POST` | `aliexpress.offer.local.cb.product.prices.edit` | [AE-KoreanCrossborder-Product/001_ae-local-crossborder-product-price-edit_aliexpress.offer.local.cb.product.prices.edit.md](apis/12_21456_ae-koreancrossborder-product/001_ae-local-crossborder-product-price-edit_aliexpress.offer.local.cb.product.prices.edit.md) |
| AE - Local Crossborder - Product Status Update | `GET/POST` | `aliexpress.offer.local.cb.product.status.update` | [AE-KoreanCrossborder-Product/002_ae-local-crossborder-product-status-update_aliexpress.offer.local.cb.product.status.update.md](apis/12_21456_ae-koreancrossborder-product/002_ae-local-crossborder-product-status-update_aliexpress.offer.local.cb.product.status.update.md) |
| AE - Local Crossborder - product edit | `GET/POST` | `aliexpress.offer.local.cb.product.edit` | [AE-KoreanCrossborder-Product/003_ae-local-crossborder-product-edit_aliexpress.offer.local.cb.product.edit.md](apis/12_21456_ae-koreancrossborder-product/003_ae-local-crossborder-product-edit_aliexpress.offer.local.cb.product.edit.md) |
| AE - LocalCrossborder-Product list query | `GET/POST` | `aliexpress.offer.local.cb.products.list` | [AE-KoreanCrossborder-Product/004_ae-localcrossborder-product-list-query_aliexpress.offer.local.cb.products.list.md](apis/12_21456_ae-koreancrossborder-product/004_ae-localcrossborder-product-list-query_aliexpress.offer.local.cb.products.list.md) |
| AE- Local Cross Border - product post | `GET/POST` | `aliexpress.offer.local.cb.product.post` | [AE-KoreanCrossborder-Product/005_ae-local-cross-border-product-post_aliexpress.offer.local.cb.product.post.md](apis/12_21456_ae-koreancrossborder-product/005_ae-local-cross-border-product-post_aliexpress.offer.local.cb.product.post.md) |
| AE- Local CrossBorder - Edit Stock | `GET/POST` | `aliexpress.offer.local.cb.products.stock.edit` | [AE-KoreanCrossborder-Product/006_ae-local-crossborder-edit-stock_aliexpress.offer.local.cb.products.stock.edit.md](apis/12_21456_ae-koreancrossborder-product/006_ae-local-crossborder-edit-stock_aliexpress.offer.local.cb.products.stock.edit.md) |
| aliexpress local crossborder product detail query | `GET/POST` | `aliexpress.offer.local.cb.product.query` | [AE-KoreanCrossborder-Product/007_aliexpress-local-crossborder-product-detail-query_aliexpress.offer.local.cb.product.query.md](apis/12_21456_ae-koreancrossborder-product/007_aliexpress-local-crossborder-product-detail-query_aliexpress.offer.local.cb.product.query.md) |

## Cainiao International

Category ID: `21215`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Obtain logistics sheet cloud printing data | `GET/POST` | `cainiao.global.handover.cloudprint.get` | [Cainiao International/001_obtain-logistics-sheet-cloud-printing-data_cainiao.global.handover.cloudprint.get.md](apis/13_21215_cainiao-international/001_obtain-logistics-sheet-cloud-printing-data_cainiao.global.handover.cloudprint.get.md) |
| Obtaining Logistics sheet PDF File Data | `GET/POST` | `cainiao.global.handover.pdf.get` | [Cainiao International/002_obtaining-logistics-sheet-pdf-file-data_cainiao.global.handover.pdf.get.md](apis/13_21215_cainiao-international/002_obtaining-logistics-sheet-pdf-file-data_cainiao.global.handover.pdf.get.md) |
| cainiao.cnap.deliveryorder.confirm | `HSF` | `/cainiao/cnap/deliveryorder/confirm` | [Cainiao International/003_cainiao.cnap.deliveryorder.confirm_cainiao-cnap-deliveryorder-confirm.md](apis/13_21215_cainiao-international/003_cainiao.cnap.deliveryorder.confirm_cainiao-cnap-deliveryorder-confirm.md) |
| cainiao.cnap.entryorder.confirm | `HSF` | `/cainiao/cnap/entryorder/confirm` | [Cainiao International/004_cainiao.cnap.entryorder.confirm_cainiao-cnap-entryorder-confirm.md](apis/13_21215_cainiao-international/004_cainiao.cnap.entryorder.confirm_cainiao-cnap-entryorder-confirm.md) |
| cainiao.cnap.inventory.report | `HSF` | `/cainiao/cnap/inventory/report` | [Cainiao International/005_cainiao.cnap.inventory.report_cainiao-cnap-inventory-report.md](apis/13_21215_cainiao-international/005_cainiao.cnap.inventory.report_cainiao-cnap-inventory-report.md) |
| cainiao.cnap.returnorder.confirm | `HSF` | `/cainiao/cnap/returnorder/confirm` | [Cainiao International/006_cainiao.cnap.returnorder.confirm_cainiao-cnap-returnorder-confirm.md](apis/13_21215_cainiao-international/006_cainiao.cnap.returnorder.confirm_cainiao-cnap-returnorder-confirm.md) |
| cainiao.cnap.stockout.confirm | `HSF` | `/cainiao/cnap/stockout/confirm` | [Cainiao International/007_cainiao.cnap.stockout.confirm_cainiao-cnap-stockout-confirm.md](apis/13_21215_cainiao-international/007_cainiao.cnap.stockout.confirm_cainiao-cnap-stockout-confirm.md) |
| commit handover sheet | `GET/POST` | `cainiao.global.handover.commit` | [Cainiao International/008_commit-handover-sheet_cainiao.global.handover.commit.md](apis/13_21215_cainiao-international/008_commit-handover-sheet_cainiao.global.handover.commit.md) |
| 入库单创建接口 | `POST` | `cainiao.cnap.entryorder.create` | [Cainiao International/009_入库单创建接口_cainiao.cnap.entryorder.create.md](apis/13_21215_cainiao-international/009_入库单创建接口_cainiao.cnap.entryorder.create.md) |
| 出库单创建接口 | `POST` | `cainiao.cnap.stockout.create` | [Cainiao International/010_出库单创建接口_cainiao.cnap.stockout.create.md](apis/13_21215_cainiao-international/010_出库单创建接口_cainiao.cnap.stockout.create.md) |
| 创建物流订单 | `GET/POST` | `cainiao.global.logistic.order.create` | [Cainiao International/011_创建物流订单_cainiao.global.logistic.order.create.md](apis/13_21215_cainiao-international/011_创建物流订单_cainiao.global.logistic.order.create.md) |
| 单据取消接口 | `POST` | `cainiao.cnap.order.cancel` | [Cainiao International/012_单据取消接口_cainiao.cnap.order.cancel.md](apis/13_21215_cainiao-international/012_单据取消接口_cainiao.cnap.order.cancel.md) |
| 发货单创建接口 | `POST` | `cainiao.cnap.deliveryorder.create` | [Cainiao International/013_发货单创建接口_cainiao.cnap.deliveryorder.create.md](apis/13_21215_cainiao-international/013_发货单创建接口_cainiao.cnap.deliveryorder.create.md) |
| 库存查询接口 | `POST` | `cainiao.cnap.stock.query` | [Cainiao International/014_库存查询接口_cainiao.cnap.stock.query.md](apis/13_21215_cainiao-international/014_库存查询接口_cainiao.cnap.stock.query.md) |
| 异常物流订单查询 | `GET/POST` | `aliexpress.logistics.abnormalorder.query` | [Cainiao International/015_异常物流订单查询_aliexpress.logistics.abnormalorder.query.md](apis/13_21215_cainiao-international/015_异常物流订单查询_aliexpress.logistics.abnormalorder.query.md) |
| 异常订单重新发货 | `GET/POST` | `cainiao.global.redelivery.commit` | [Cainiao International/016_异常订单重新发货_cainiao.global.redelivery.commit.md](apis/13_21215_cainiao-international/016_异常订单重新发货_cainiao.global.redelivery.commit.md) |
| 批次追加大包 | `POST` | `cainiao.global.handover.content.subbag.add` | [Cainiao International/017_批次追加大包_cainiao.global.handover.content.subbag.add.md](apis/13_21215_cainiao-international/017_批次追加大包_cainiao.global.handover.content.subbag.add.md) |
| 批量查询商品禁限运标（跨境纯配场景使用） | `GET/POST` | `cainiao.global.logistics.listitemtag` | [Cainiao International/018_批量查询商品禁限运标-跨境纯配场景使用_cainiao.global.logistics.listitemtag.md](apis/13_21215_cainiao-international/018_批量查询商品禁限运标-跨境纯配场景使用_cainiao.global.logistics.listitemtag.md) |
| 提供给ISV通过该接口修改交接单 | `GET/POST` | `cainiao.global.handover.update` | [Cainiao International/019_提供给isv通过该接口修改交接单_cainiao.global.handover.update.md](apis/13_21215_cainiao-international/019_提供给isv通过该接口修改交接单_cainiao.global.handover.update.md) |
| 提供给ISV通过该接口创建交接单草稿 | `GET/POST` | `cainiao.global.handover.savedraft` | [Cainiao International/020_提供给isv通过该接口创建交接单草稿_cainiao.global.handover.savedraft.md](apis/13_21215_cainiao-international/020_提供给isv通过该接口创建交接单草稿_cainiao.global.handover.savedraft.md) |
| 提供给ISV通过该接口取消交接单 | `GET/POST` | `cainiao.global.handover.cancel` | [Cainiao International/021_提供给isv通过该接口取消交接单_cainiao.global.handover.cancel.md](apis/13_21215_cainiao-international/021_提供给isv通过该接口取消交接单_cainiao.global.handover.cancel.md) |
| 提供给ISV通过该接口查询小包信息 | `GET/POST` | `cainiao.global.handover.parcel.query` | [Cainiao International/022_提供给isv通过该接口查询小包信息_cainiao.global.handover.parcel.query.md](apis/13_21215_cainiao-international/022_提供给isv通过该接口查询小包信息_cainiao.global.handover.parcel.query.md) |
| 揽收资源推荐 | `GET/POST` | `cainiao.global.pickup.resource.recommend` | [Cainiao International/023_揽收资源推荐_cainiao.global.pickup.resource.recommend.md](apis/13_21215_cainiao-international/023_揽收资源推荐_cainiao.global.pickup.resource.recommend.md) |
| 查询出所有的实际承运商 | `GET/POST` | `cainiao.global.logistics.carrier.querylist` | [Cainiao International/024_查询出所有的实际承运商_cainiao.global.logistics.carrier.querylist.md](apis/13_21215_cainiao-international/024_查询出所有的实际承运商_cainiao.global.logistics.carrier.querylist.md) |
| 查询包裹可用物流方案 | `GET/POST` | `cainiao.global.logistics.service.query` | [Cainiao International/025_查询包裹可用物流方案_cainiao.global.logistics.service.query.md](apis/13_21215_cainiao-international/025_查询包裹可用物流方案_cainiao.global.logistics.service.query.md) |
| 查询商家物流订单支付状态（跨境纯配场景使用） | `GET/POST` | `cainiao.global.logistics.queryorderpaystatus` | [Cainiao International/026_查询商家物流订单支付状态-跨境纯配场景使用_cainiao.global.logistics.queryorderpaystatus.md](apis/13_21215_cainiao-international/026_查询商家物流订单支付状态-跨境纯配场景使用_cainiao.global.logistics.queryorderpaystatus.md) |
| 查询大包详情 | `GET/POST` | `cainiao.global.handover.content.query` | [Cainiao International/027_查询大包详情_cainiao.global.handover.content.query.md](apis/13_21215_cainiao-international/027_查询大包详情_cainiao.global.handover.content.query.md) |
| 根据交易单号查询可用的解决方案 | `GET/POST` | `cainiao.global.solution.inquiry` | [Cainiao International/028_根据交易单号查询可用的解决方案_cainiao.global.solution.inquiry.md](apis/13_21215_cainiao-international/028_根据交易单号查询可用的解决方案_cainiao.global.solution.inquiry.md) |
| 货品新增修改接口 | `GET/POST` | `cainiao.cnap.singleitem.synchronize` | [Cainiao International/029_货品新增修改接口_cainiao.cnap.singleitem.synchronize.md](apis/13_21215_cainiao-international/029_货品新增修改接口_cainiao.cnap.singleitem.synchronize.md) |
| 返回直接解决方案的指定物流服务的可用资源列表 | `GET/POST` | `cainiao.global.solution.service.resource.query` | [Cainiao International/030_返回直接解决方案的指定物流服务的可用资源列表_cainiao.global.solution.service.resource.query.md](apis/13_21215_cainiao-international/030_返回直接解决方案的指定物流服务的可用资源列表_cainiao.global.solution.service.resource.query.md) |
| 销退入库单创建接口 | `POST` | `cainiao.cnap.returnorder.create` | [Cainiao International/031_销退入库单创建接口_cainiao.cnap.returnorder.create.md](apis/13_21215_cainiao-international/031_销退入库单创建接口_cainiao.cnap.returnorder.create.md) |

## AE-SupplyChain

Category ID: `21022`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| "aliexpress.warehouse.address.get" | `HSF` | `/aliexpress/warehouse/address/get` | [AE-SupplyChain/001_aliexpress.warehouse.address.get_aliexpress-warehouse-address-get.md](apis/14_21022_ae-supplychain/001_aliexpress.warehouse.address.get_aliexpress-warehouse-address-get.md) |
| "aliexpress.warehouse.item.create.post" | `HSF` | `/aliexpress/warehouse/item/create/post` | [AE-SupplyChain/002_aliexpress.warehouse.item.create.post_aliexpress-warehouse-item-create-post.md](apis/14_21022_ae-supplychain/002_aliexpress.warehouse.item.create.post_aliexpress-warehouse-item-create-post.md) |
| "aliexpress.warehouse.owner.create.post" | `HSF` | `/aliexpress/warehouse/owner/create/post` | [AE-SupplyChain/003_aliexpress.warehouse.owner.create.post_aliexpress-warehouse-owner-create-post.md](apis/14_21022_ae-supplychain/003_aliexpress.warehouse.owner.create.post_aliexpress-warehouse-owner-create-post.md) |
| "aliexpress.warehouse.return.fo.cancel.post" | `HSF` | `/aliexpress/warehouse/return/fo/cancel/post` | [AE-SupplyChain/004_aliexpress.warehouse.return.fo.cancel.post_aliexpress-warehouse-return-fo-cancel-post.md](apis/14_21022_ae-supplychain/004_aliexpress.warehouse.return.fo.cancel.post_aliexpress-warehouse-return-fo-cancel-post.md) |
| "aliexpress.warehouse.return.fo.create.post" | `HSF` | `/aliexpress/warehouse/return/fo/create/post` | [AE-SupplyChain/005_aliexpress.warehouse.return.fo.create.post_aliexpress-warehouse-return-fo-create-post.md](apis/14_21022_ae-supplychain/005_aliexpress.warehouse.return.fo.create.post_aliexpress-warehouse-return-fo-create-post.md) |
| "aliexpress.warehouse.reverse.fo.create.post" | `HSF` | `/aliexpress/warehouse/reverse/fo/create/post` | [AE-SupplyChain/006_aliexpress.warehouse.reverse.fo.create.post_aliexpress-warehouse-reverse-fo-create-post.md](apis/14_21022_ae-supplychain/006_aliexpress.warehouse.reverse.fo.create.post_aliexpress-warehouse-reverse-fo-create-post.md) |
| "qimen.aliexpress.warehouse.baseinfo.get" | `HSF` | `/qimen/aliexpress/warehouse/baseinfo/get` | [AE-SupplyChain/007_qimen.aliexpress.warehouse.baseinfo.get_qimen-aliexpress-warehouse-baseinfo-get.md](apis/14_21022_ae-supplychain/007_qimen.aliexpress.warehouse.baseinfo.get_qimen-aliexpress-warehouse-baseinfo-get.md) |
| "qimen.aliexpress.warehouse.calculateFee.get" | `HSF` | `/qimen/aliexpress/warehouse/calculateFee/get` | [AE-SupplyChain/008_qimen.aliexpress.warehouse.calculatefee.get_qimen-aliexpress-warehouse-calculatefee-get.md](apis/14_21022_ae-supplychain/008_qimen.aliexpress.warehouse.calculatefee.get_qimen-aliexpress-warehouse-calculatefee-get.md) |
| "qimen.aliexpress.warehouse.fo.cancel.post" | `HSF` | `/qimen/aliexpress/warehouse/fo/cancel/post` | [AE-SupplyChain/009_qimen.aliexpress.warehouse.fo.cancel.post_qimen-aliexpress-warehouse-fo-cancel-post.md](apis/14_21022_ae-supplychain/009_qimen.aliexpress.warehouse.fo.cancel.post_qimen-aliexpress-warehouse-fo-cancel-post.md) |
| "qimen.aliexpress.warehouse.fo.create.async.post" | `HSF` | `/qimen/aliexpress/warehouse/fo/create/async/post` | [AE-SupplyChain/010_qimen.aliexpress.warehouse.fo.create.async.post_qimen-aliexpress-warehouse-fo-create-async-post.md](apis/14_21022_ae-supplychain/010_qimen.aliexpress.warehouse.fo.create.async.post_qimen-aliexpress-warehouse-fo-create-async-post.md) |
| "qimen.aliexpress.warehouse.fo.detail.get" | `HSF` | `/qimen/aliexpress/warehouse/fo/detail/get` | [AE-SupplyChain/011_qimen.aliexpress.warehouse.fo.detail.get_qimen-aliexpress-warehouse-fo-detail-get.md](apis/14_21022_ae-supplychain/011_qimen.aliexpress.warehouse.fo.detail.get_qimen-aliexpress-warehouse-fo-detail-get.md) |
| "qimen.aliexpress.warehouse.fo.intercept.post" | `HSF` | `/qimen/aliexpress/warehouse/fo/intercept/post` | [AE-SupplyChain/012_qimen.aliexpress.warehouse.fo.intercept.post_qimen-aliexpress-warehouse-fo-intercept-post.md](apis/14_21022_ae-supplychain/012_qimen.aliexpress.warehouse.fo.intercept.post_qimen-aliexpress-warehouse-fo-intercept-post.md) |
| "qimen.aliexpress.warehouse.fo.modify.post" | `HSF` | `/qimen/aliexpress/warehouse/fo/modify/post` | [AE-SupplyChain/013_qimen.aliexpress.warehouse.fo.modify.post_qimen-aliexpress-warehouse-fo-modify-post.md](apis/14_21022_ae-supplychain/013_qimen.aliexpress.warehouse.fo.modify.post_qimen-aliexpress-warehouse-fo-modify-post.md) |
| "qimen.aliexpress.warehouse.inventory.get" | `HSF` | `/qimen/aliexpress/warehouse/inventory/get` | [AE-SupplyChain/014_qimen.aliexpress.warehouse.inventory.get_qimen-aliexpress-warehouse-inventory-get.md](apis/14_21022_ae-supplychain/014_qimen.aliexpress.warehouse.inventory.get_qimen-aliexpress-warehouse-inventory-get.md) |
| "qimen.aliexpress.warehouse.logistics.get" | `HSF` | `/qimen/aliexpress/warehouse/logistics/get` | [AE-SupplyChain/015_qimen.aliexpress.warehouse.logistics.get_qimen-aliexpress-warehouse-logistics-get.md](apis/14_21022_ae-supplychain/015_qimen.aliexpress.warehouse.logistics.get_qimen-aliexpress-warehouse-logistics-get.md) |
| "qimen.aliexpress.warehouse.owner.id.check.get" | `HSF` | `/qimen/aliexpress/warehouse/owner/id/check/get` | [AE-SupplyChain/016_qimen.aliexpress.warehouse.owner.id.check.get_qimen-aliexpress-warehouse-owner-id-check-get.md](apis/14_21022_ae-supplychain/016_qimen.aliexpress.warehouse.owner.id.check.get_qimen-aliexpress-warehouse-owner-id-check-get.md) |
| "qimen.aliexpress.warehouse.sales.get" | `HSF` | `/qimen/aliexpress/warehouse/sales/get` | [AE-SupplyChain/017_qimen.aliexpress.warehouse.sales.get_qimen-aliexpress-warehouse-sales-get.md](apis/14_21022_ae-supplychain/017_qimen.aliexpress.warehouse.sales.get_qimen-aliexpress-warehouse-sales-get.md) |
| "qimen.aliexpress.warehouse.sku.bindlist.post" | `HSF` | `/qimen/aliexpress/warehouse/sku/bindlist/post` | [AE-SupplyChain/018_qimen.aliexpress.warehouse.sku.bindlist.post_qimen-aliexpress-warehouse-sku-bindlist-post.md](apis/14_21022_ae-supplychain/018_qimen.aliexpress.warehouse.sku.bindlist.post_qimen-aliexpress-warehouse-sku-bindlist-post.md) |
| "qimen.aliexpress.warehouse.skulist.info.get" | `HSF` | `/qimen/aliexpress/warehouse/skulist/info/get` | [AE-SupplyChain/019_qimen.aliexpress.warehouse.skulist.info.get_qimen-aliexpress-warehouse-skulist-info-get.md](apis/14_21022_ae-supplychain/019_qimen.aliexpress.warehouse.skulist.info.get_qimen-aliexpress-warehouse-skulist-info-get.md) |
| "qimen.aliexpress.warehouse.subscribe.get" | `HSF` | `/qimen/aliexpress/warehouse/subscribe/get` | [AE-SupplyChain/020_qimen.aliexpress.warehouse.subscribe.get_qimen-aliexpress-warehouse-subscribe-get.md](apis/14_21022_ae-supplychain/020_qimen.aliexpress.warehouse.subscribe.get_qimen-aliexpress-warehouse-subscribe-get.md) |
| AE-JIT单-采购单确认 | `GET/POST` | `aliexpress.ascp.po.confirmPurchaseOrder` | [AE-SupplyChain/021_ae-jit单-采购单确认_aliexpress.ascp.po.confirmpurchaseorder.md](apis/14_21022_ae-supplychain/021_ae-jit单-采购单确认_aliexpress.ascp.po.confirmpurchaseorder.md) |
| AE仓发发货单-分页查询单据 | `GET/POST` | `aliexpress.ascp.co.erp.pageQuery` | [AE-SupplyChain/022_ae仓发发货单-分页查询单据_aliexpress.ascp.co.erp.pagequery.md](apis/14_21022_ae-supplychain/022_ae仓发发货单-分页查询单据_aliexpress.ascp.co.erp.pagequery.md) |
| AE仓发发货单-分页查询货品 | `GET/POST` | `aliexpress.ascp.co.erp.pageQueryItem` | [AE-SupplyChain/023_ae仓发发货单-分页查询货品_aliexpress.ascp.co.erp.pagequeryitem.md](apis/14_21022_ae-supplychain/023_ae仓发发货单-分页查询货品_aliexpress.ascp.co.erp.pagequeryitem.md) |
| AE仓发发货单-创建发货单 | `POST` | `aliexpress.ascp.co.erp.create` | [AE-SupplyChain/024_ae仓发发货单-创建发货单_aliexpress.ascp.co.erp.create.md](apis/14_21022_ae-supplychain/024_ae仓发发货单-创建发货单_aliexpress.ascp.co.erp.create.md) |
| AE仓发发货单-取消发货单 | `POST` | `aliexpress.ascp.co.erp.cancel` | [AE-SupplyChain/025_ae仓发发货单-取消发货单_aliexpress.ascp.co.erp.cancel.md](apis/14_21022_ae-supplychain/025_ae仓发发货单-取消发货单_aliexpress.ascp.co.erp.cancel.md) |
| AE仓发备货单-分页查询单据 | `GET/POST` | `aliexpress.ascp.po.erp.pageQuery` | [AE-SupplyChain/026_ae仓发备货单-分页查询单据_aliexpress.ascp.po.erp.pagequery.md](apis/14_21022_ae-supplychain/026_ae仓发备货单-分页查询单据_aliexpress.ascp.po.erp.pagequery.md) |
| AE仓发备货单-分页查询货品 | `GET/POST` | `aliexpress.ascp.po.erp.pageQueryItem` | [AE-SupplyChain/027_ae仓发备货单-分页查询货品_aliexpress.ascp.po.erp.pagequeryitem.md](apis/14_21022_ae-supplychain/027_ae仓发备货单-分页查询货品_aliexpress.ascp.po.erp.pagequeryitem.md) |
| AE仓发备货单-确认接单 | `POST` | `aliexpress.ascp.po.erp.confirm` | [AE-SupplyChain/028_ae仓发备货单-确认接单_aliexpress.ascp.po.erp.confirm.md](apis/14_21022_ae-supplychain/028_ae仓发备货单-确认接单_aliexpress.ascp.po.erp.confirm.md) |
| AliExpressJIT入库单改仓API | `GET/POST` | `aliexpress.ascp.po.change.warehouse` | [AE-SupplyChain/029_aliexpressjit入库单改仓api_aliexpress.ascp.po.change.warehouse.md](apis/14_21022_ae-supplychain/029_aliexpressjit入库单改仓api_aliexpress.ascp.po.change.warehouse.md) |
| AliExpress入库单创建API | `POST` | `aliexpress.ascp.po.create` | [AE-SupplyChain/030_aliexpress入库单创建api_aliexpress.ascp.po.create.md](apis/14_21022_ae-supplychain/030_aliexpress入库单创建api_aliexpress.ascp.po.create.md) |
| AliExpress入库单取消API | `POST` | `aliexpress.ascp.po.cancel` | [AE-SupplyChain/031_aliexpress入库单取消api_aliexpress.ascp.po.cancel.md](apis/14_21022_ae-supplychain/031_aliexpress入库单取消api_aliexpress.ascp.po.cancel.md) |
| AliExpress发货单明细分页查询API | `GET/POST` | `aliexpress.ascp.ffo.item.query` | [AE-SupplyChain/032_aliexpress发货单明细分页查询api_aliexpress.ascp.ffo.item.query.md](apis/14_21022_ae-supplychain/032_aliexpress发货单明细分页查询api_aliexpress.ascp.ffo.item.query.md) |
| AliExpress发货单查询API | `GET/POST` | `aliexpress.ascp.ffo.query` | [AE-SupplyChain/033_aliexpress发货单查询api_aliexpress.ascp.ffo.query.md](apis/14_21022_ae-supplychain/033_aliexpress发货单查询api_aliexpress.ascp.ffo.query.md) |
| AliExpress商货绑定API | `POST` | `aliexpress.ascp.item.bind` | [AE-SupplyChain/034_aliexpress商货绑定api_aliexpress.ascp.item.bind.md](apis/14_21022_ae-supplychain/034_aliexpress商货绑定api_aliexpress.ascp.item.bind.md) |
| AliExpress商货解绑API | `POST` | `aliexpress.ascp.item.unBind` | [AE-SupplyChain/035_aliexpress商货解绑api_aliexpress.ascp.item.unbind.md](apis/14_21022_ae-supplychain/035_aliexpress商货解绑api_aliexpress.ascp.item.unbind.md) |
| AliExpress在仓库存查询API | `GET/POST` | `aliexpress.ascp.warehouse.inventory.query` | [AE-SupplyChain/036_aliexpress在仓库存查询api_aliexpress.ascp.warehouse.inventory.query.md](apis/14_21022_ae-supplychain/036_aliexpress在仓库存查询api_aliexpress.ascp.warehouse.inventory.query.md) |
| AliExpress在途库存查询API | `GET/POST` | `aliexpress.ascp.onway.inventory.query` | [AE-SupplyChain/037_aliexpress在途库存查询api_aliexpress.ascp.onway.inventory.query.md](apis/14_21022_ae-supplychain/037_aliexpress在途库存查询api_aliexpress.ascp.onway.inventory.query.md) |
| AliExpress库存流水查询API | `GET/POST` | `aliexpress.ascp.inventory.log.query` | [AE-SupplyChain/038_aliexpress库存流水查询api_aliexpress.ascp.inventory.log.query.md](apis/14_21022_ae-supplychain/038_aliexpress库存流水查询api_aliexpress.ascp.inventory.log.query.md) |
| AliExpress货品创建API | `POST` | `aliexpress.ascp.scitem.create` | [AE-SupplyChain/039_aliexpress货品创建api_aliexpress.ascp.scitem.create.md](apis/14_21022_ae-supplychain/039_aliexpress货品创建api_aliexpress.ascp.scitem.create.md) |
| AliExpress货品查询API | `GET/POST` | `aliexpress.ascp.item.query` | [AE-SupplyChain/040_aliexpress货品查询api_aliexpress.ascp.item.query.md](apis/14_21022_ae-supplychain/040_aliexpress货品查询api_aliexpress.ascp.item.query.md) |
| AliExpress货品编辑API | `POST` | `aliexpress.ascp.scitem.update` | [AE-SupplyChain/041_aliexpress货品编辑api_aliexpress.ascp.scitem.update.md](apis/14_21022_ae-supplychain/041_aliexpress货品编辑api_aliexpress.ascp.scitem.update.md) |
| AliExpress采购单明细查询API | `GET/POST` | `aliexpress.ascp.po.item.query` | [AE-SupplyChain/042_aliexpress采购单明细查询api_aliexpress.ascp.po.item.query.md](apis/14_21022_ae-supplychain/042_aliexpress采购单明细查询api_aliexpress.ascp.po.item.query.md) |
| AliExpress采购单查询API | `GET/POST` | `aliexpress.ascp.po.query` | [AE-SupplyChain/043_aliexpress采购单查询api_aliexpress.ascp.po.query.md](apis/14_21022_ae-supplychain/043_aliexpress采购单查询api_aliexpress.ascp.po.query.md) |
| ISV占用库存明细 | `GET/POST` | `global.merchant.aic.isv.inventory.lock.record` | [AE-SupplyChain/044_isv占用库存明细_global.merchant.aic.isv.inventory.lock.record.md](apis/14_21022_ae-supplychain/044_isv占用库存明细_global.merchant.aic.isv.inventory.lock.record.md) |
| ISV在途库存明细 | `GET/POST` | `global.merchant.aic.isv.inventory.onway.record` | [AE-SupplyChain/045_isv在途库存明细_global.merchant.aic.isv.inventory.onway.record.md](apis/14_21022_ae-supplychain/045_isv在途库存明细_global.merchant.aic.isv.inventory.onway.record.md) |
| ISV进销存查询 | `GET/POST` | `global.merchant.aic.isv.jxc` | [AE-SupplyChain/046_isv进销存查询_global.merchant.aic.isv.jxc.md](apis/14_21022_ae-supplychain/046_isv进销存查询_global.merchant.aic.isv.jxc.md) |
| aic实时库存明细ISV接口 | `GET/POST` | `global.merchant.aic.realTimeInv` | [AE-SupplyChain/047_aic实时库存明细isv接口_global.merchant.aic.realtimeinv.md](apis/14_21022_ae-supplychain/047_aic实时库存明细isv接口_global.merchant.aic.realtimeinv.md) |
| aic实时库存流水ISV接口 | `GET/POST` | `global.merchant.aic.invLog` | [AE-SupplyChain/048_aic实时库存流水isv接口_global.merchant.aic.invlog.md](apis/14_21022_ae-supplychain/048_aic实时库存流水isv接口_global.merchant.aic.invlog.md) |
| aliexpress.ascp.fro.item.query | `GET/POST` | `aliexpress.ascp.fro.item.query` | [AE-SupplyChain/049_aliexpress.ascp.fro.item.query_aliexpress.ascp.fro.item.query.md](apis/14_21022_ae-supplychain/049_aliexpress.ascp.fro.item.query_aliexpress.ascp.fro.item.query.md) |
| aliexpress.ascp.fro.query | `GET/POST` | `aliexpress.ascp.fro.query` | [AE-SupplyChain/050_aliexpress.ascp.fro.query_aliexpress.ascp.fro.query.md](apis/14_21022_ae-supplychain/050_aliexpress.ascp.fro.query_aliexpress.ascp.fro.query.md) |
| aliexpress.warehouse.reverse.fo.cancel.post | `HSF` | `/aliexpress/warehouse/reverse/fo/cancel/post` | [AE-SupplyChain/051_aliexpress.warehouse.reverse.fo.cancel.post_aliexpress-warehouse-reverse-fo-cancel-post.md](apis/14_21022_ae-supplychain/051_aliexpress.warehouse.reverse.fo.cancel.post_aliexpress-warehouse-reverse-fo-cancel-post.md) |
| qimen.aliexpress.warehouse.test.post | `HSF` | `/qimen/aliexpress/warehouse/test/post` | [AE-SupplyChain/052_qimen.aliexpress.warehouse.test.post_qimen-aliexpress-warehouse-test-post.md](apis/14_21022_ae-supplychain/052_qimen.aliexpress.warehouse.test.post_qimen-aliexpress-warehouse-test-post.md) |
| 修改自寄（送）单信息 | `GET/POST` | `aliexpress.ascp.po.updateSelfdelivery` | [AE-SupplyChain/053_修改自寄-送-单信息_aliexpress.ascp.po.updateselfdelivery.md](apis/14_21022_ae-supplychain/053_修改自寄-送-单信息_aliexpress.ascp.po.updateselfdelivery.md) |
| 修改装箱清单 | `GET/POST` | `aliexpress.ascp.logisitcsPackage.updateLogisticsPackage` | [AE-SupplyChain/054_修改装箱清单_aliexpress.ascp.logisitcspackage.updatelogisticspa.md](apis/14_21022_ae-supplychain/054_修改装箱清单_aliexpress.ascp.logisitcspackage.updatelogisticspa.md) |
| 写入商家库存数据 | `POST` | `aliexpress.ascp.cpfr.createSkuCodeInv` | [AE-SupplyChain/055_写入商家库存数据_aliexpress.ascp.cpfr.createskucodeinv.md](apis/14_21022_ae-supplychain/055_写入商家库存数据_aliexpress.ascp.cpfr.createskucodeinv.md) |
| 分页查询缺货单据 | `GET` | `aliexpress.ascp.stock.plan.query` | [AE-SupplyChain/056_分页查询缺货单据_aliexpress.ascp.stock.plan.query.md](apis/14_21022_ae-supplychain/056_分页查询缺货单据_aliexpress.ascp.stock.plan.query.md) |
| 分页查询退仓计划单 | `GET` | `aliexpress.ascp.rp.plan.query` | [AE-SupplyChain/057_分页查询退仓计划单_aliexpress.ascp.rp.plan.query.md](apis/14_21022_ae-supplychain/057_分页查询退仓计划单_aliexpress.ascp.rp.plan.query.md) |
| 创建揽收单 | `GET/POST` | `aliexpress.ascp.po.createPickupOrder` | [AE-SupplyChain/058_创建揽收单_aliexpress.ascp.po.createpickuporder.md](apis/14_21022_ae-supplychain/058_创建揽收单_aliexpress.ascp.po.createpickuporder.md) |
| 取消揽收单 | `GET/POST` | `aliexpress.ascp.po.cancelPickupOrder` | [AE-SupplyChain/059_取消揽收单_aliexpress.ascp.po.cancelpickuporder.md](apis/14_21022_ae-supplychain/059_取消揽收单_aliexpress.ascp.po.cancelpickuporder.md) |
| 取消自送单 | `GET/POST` | `aliexpress.ascp.po.cancelSelfDelivery` | [AE-SupplyChain/060_取消自送单_aliexpress.ascp.po.cancelselfdelivery.md](apis/14_21022_ae-supplychain/060_取消自送单_aliexpress.ascp.po.cancelselfdelivery.md) |
| 可揽收日期查询 | `GET/POST` | `aliexpress.ascp.pickup.queryPickupAvailableDate` | [AE-SupplyChain/061_可揽收日期查询_aliexpress.ascp.pickup.querypickupavailabledate.md](apis/14_21022_ae-supplychain/061_可揽收日期查询_aliexpress.ascp.pickup.querypickupavailabledate.md) |
| 可预约日期查询 | `GET/POST` | `aliexpress.ascp.appoint.queryAppointDate` | [AE-SupplyChain/062_可预约日期查询_aliexpress.ascp.appoint.queryappointdate.md](apis/14_21022_ae-supplychain/062_可预约日期查询_aliexpress.ascp.appoint.queryappointdate.md) |
| 商家ERP系统入仓邀约批量拒绝 | `POST` | `aliexpress.ascp.scitem.collaborate.inbound.invitation.refuse.batch` | [AE-SupplyChain/063_商家erp系统入仓邀约批量拒绝_aliexpress.ascp.scitem.collaborate.inbound.invitat.md](apis/14_21022_ae-supplychain/063_商家erp系统入仓邀约批量拒绝_aliexpress.ascp.scitem.collaborate.inbound.invitat.md) |
| 商家ERP系统入仓邀约批量确认 | `POST` | `aliexpress.ascp.scitem.collaborate.inbound.invitation.confirm.batch` | [AE-SupplyChain/064_商家erp系统入仓邀约批量确认_aliexpress.ascp.scitem.collaborate.inbound.invitat.md](apis/14_21022_ae-supplychain/064_商家erp系统入仓邀约批量确认_aliexpress.ascp.scitem.collaborate.inbound.invitat.md) |
| 商家ERP系统入仓邀约拒绝 | `POST` | `aliexpress.ascp.scitem.collaborate.inbound.invitation.refuse` | [AE-SupplyChain/065_商家erp系统入仓邀约拒绝_aliexpress.ascp.scitem.collaborate.inbound.invitat.md](apis/14_21022_ae-supplychain/065_商家erp系统入仓邀约拒绝_aliexpress.ascp.scitem.collaborate.inbound.invitat.md) |
| 商家ERP系统入仓邀约确认 | `POST` | `aliexpress.ascp.scitem.collaborate.inbound.invitation.confirm` | [AE-SupplyChain/066_商家erp系统入仓邀约确认_aliexpress.ascp.scitem.collaborate.inbound.invitat.md](apis/14_21022_ae-supplychain/066_商家erp系统入仓邀约确认_aliexpress.ascp.scitem.collaborate.inbound.invitat.md) |
| 商家ERP系统商品标签打印 | `GET/POST` | `aliexpress.ascp.item.tagPrint` | [AE-SupplyChain/067_商家erp系统商品标签打印_aliexpress.ascp.item.tagprint.md](apis/14_21022_ae-supplychain/067_商家erp系统商品标签打印_aliexpress.ascp.item.tagprint.md) |
| 商家ERP系统待确认入仓邀约单信息查询 | `GET` | `aliexpress.ascp.scitem.collaborate.inbound.invitation.query` | [AE-SupplyChain/068_商家erp系统待确认入仓邀约单信息查询_aliexpress.ascp.scitem.collaborate.inbound.invitat.md](apis/14_21022_ae-supplychain/068_商家erp系统待确认入仓邀约单信息查询_aliexpress.ascp.scitem.collaborate.inbound.invitat.md) |
| 商家ERP系统货品标签打印 | `GET/POST` | `aliexpress.ascp.scitem.tagPrint` | [AE-SupplyChain/069_商家erp系统货品标签打印_aliexpress.ascp.scitem.tagprint.md](apis/14_21022_ae-supplychain/069_商家erp系统货品标签打印_aliexpress.ascp.scitem.tagprint.md) |
| 库存变更获取 | `GET/POST` | `aliexpress.ecowarehouse.inventory.change.get` | [AE-SupplyChain/070_库存变更获取_aliexpress.ecowarehouse.inventory.change.get.md](apis/14_21022_ae-supplychain/070_库存变更获取_aliexpress.ecowarehouse.inventory.change.get.md) |
| 库存售罄 & 恢复 & 预警同步 | `POST` | `aliexpress.ecowarehouse.inventory.notify.get` | [AE-SupplyChain/071_库存售罄-恢复-预警同步_aliexpress.ecowarehouse.inventory.notify.get.md](apis/14_21022_ae-supplychain/071_库存售罄-恢复-预警同步_aliexpress.ecowarehouse.inventory.notify.get.md) |
| 打印揽收面单 | `GET/POST` | `aliexpress.ascp.po.createPickupShippingMarkPdf` | [AE-SupplyChain/072_打印揽收面单_aliexpress.ascp.po.createpickupshippingmarkpdf.md](apis/14_21022_ae-supplychain/072_打印揽收面单_aliexpress.ascp.po.createpickupshippingmarkpdf.md) |
| 打印箱唛 | `GET/POST` | `aliexpress.ascp.po.query.createShippingMarkPdf` | [AE-SupplyChain/073_打印箱唛_aliexpress.ascp.po.query.createshippingmarkpdf.md](apis/14_21022_ae-supplychain/073_打印箱唛_aliexpress.ascp.po.query.createshippingmarkpdf.md) |
| 打印自送面单 | `GET` | `aliexpress.ascp.po.printSelfDeliveryMarkPdf` | [AE-SupplyChain/074_打印自送面单_aliexpress.ascp.po.printselfdeliverymarkpdf.md](apis/14_21022_ae-supplychain/074_打印自送面单_aliexpress.ascp.po.printselfdeliverymarkpdf.md) |
| 打印货品标签 | `GET/POST` | `aliexpress.ascp.po.createScItemBarcodePdf` | [AE-SupplyChain/075_打印货品标签_aliexpress.ascp.po.createscitembarcodepdf.md](apis/14_21022_ae-supplychain/075_打印货品标签_aliexpress.ascp.po.createscitembarcodepdf.md) |
| 批量填写自行发货信息 | `POST` | `aliexpress.ascp.po.selfdelivery` | [AE-SupplyChain/076_批量填写自行发货信息_aliexpress.ascp.po.selfdelivery.md](apis/14_21022_ae-supplychain/076_批量填写自行发货信息_aliexpress.ascp.po.selfdelivery.md) |
| 揽收单大包追加(批次约揽) | `GET/POST` | `aliexpress.ascp.po.appendPickupOrderPackage` | [AE-SupplyChain/077_揽收单大包追加-批次约揽_aliexpress.ascp.po.appendpickuporderpackage.md](apis/14_21022_ae-supplychain/077_揽收单大包追加-批次约揽_aliexpress.ascp.po.appendpickuporderpackage.md) |
| 揽收单预估费用 | `GET/POST` | `aliexpress.aidc.pickup.costEstimate` | [AE-SupplyChain/078_揽收单预估费用_aliexpress.aidc.pickup.costestimate.md](apis/14_21022_ae-supplychain/078_揽收单预估费用_aliexpress.aidc.pickup.costestimate.md) |
| 查看自寄（送）单 | `GET/POST` | `aliexpress.ascp.po.querysSelfdelivery` | [AE-SupplyChain/079_查看自寄-送-单_aliexpress.ascp.po.querysselfdelivery.md](apis/14_21022_ae-supplychain/079_查看自寄-送-单_aliexpress.ascp.po.querysselfdelivery.md) |
| 查询CPFR商家信息 | `GET` | `com.aidc.supplier.facade.isv.cpfr.queryGroupMember` | [AE-SupplyChain/080_查询cpfr商家信息_com.aidc.supplier.facade.isv.cpfr.querygroupmember.md](apis/14_21022_ae-supplychain/080_查询cpfr商家信息_com.aidc.supplier.facade.isv.cpfr.querygroupmember.md) |
| 查询可跨仓组包发货仓列表 | `GET/POST` | `aliexpress.aidc.pick.queryCrossWarehouseCodes` | [AE-SupplyChain/081_查询可跨仓组包发货仓列表_aliexpress.aidc.pick.querycrosswarehousecodes.md](apis/14_21022_ae-supplychain/081_查询可跨仓组包发货仓列表_aliexpress.aidc.pick.querycrosswarehousecodes.md) |
| 查询履行仓 | `GET/POST` | `aliexpress.ascp.pickup.queryFulfillWarehouse` | [AE-SupplyChain/082_查询履行仓_aliexpress.ascp.pickup.queryfulfillwarehouse.md](apis/14_21022_ae-supplychain/082_查询履行仓_aliexpress.ascp.pickup.queryfulfillwarehouse.md) |
| 查询揽收单 | `GET/POST` | `aliexpress.ascp.po.queryPickupOrder` | [AE-SupplyChain/083_查询揽收单_aliexpress.ascp.po.querypickuporder.md](apis/14_21022_ae-supplychain/083_查询揽收单_aliexpress.ascp.po.querypickuporder.md) |
| 查询揽收合单信息 | `GET/POST` | `aliexpress.ascp.po.queryPickupMergeInfo` | [AE-SupplyChain/084_查询揽收合单信息_aliexpress.ascp.po.querypickupmergeinfo.md](apis/14_21022_ae-supplychain/084_查询揽收合单信息_aliexpress.ascp.po.querypickupmergeinfo.md) |
| 生态仓对账上传csv文件 | `GET/POST` | `aliexpress.ecowarehouse.reverse.order.upload` | [AE-SupplyChain/085_生态仓对账上传csv文件_aliexpress.ecowarehouse.reverse.order.upload.md](apis/14_21022_ae-supplychain/085_生态仓对账上传csv文件_aliexpress.ecowarehouse.reverse.order.upload.md) |
| 生态仓物流订单状态通知 | `GET/POST` | `aliexpress.ecowarehouse.order.status.post` | [AE-SupplyChain/086_生态仓物流订单状态通知_aliexpress.ecowarehouse.order.status.post.md](apis/14_21022_ae-supplychain/086_生态仓物流订单状态通知_aliexpress.ecowarehouse.order.status.post.md) |
| 生态仓逆向物流订单状态通知 | `GET/POST` | `aliexpress.ecowarehouse.reverse.order.status.post` | [AE-SupplyChain/087_生态仓逆向物流订单状态通知_aliexpress.ecowarehouse.reverse.order.status.post.md](apis/14_21022_ae-supplychain/087_生态仓逆向物流订单状态通知_aliexpress.ecowarehouse.reverse.order.status.post.md) |
| 货品详情 | `GET` | `aliexpress.ascp.item.detail` | [AE-SupplyChain/088_货品详情_aliexpress.ascp.item.detail.md](apis/14_21022_ae-supplychain/088_货品详情_aliexpress.ascp.item.detail.md) |
| 退仓单回告 | `GET/POST` | `aliexpress.ecowarehouse.return.order.status.post` | [AE-SupplyChain/089_退仓单回告_aliexpress.ecowarehouse.return.order.status.post.md](apis/14_21022_ae-supplychain/089_退仓单回告_aliexpress.ecowarehouse.return.order.status.post.md) |
| 退仓单明细查询 | `GET/POST` | `aliexpress.ascp.ro.erp.pageQueryItem` | [AE-SupplyChain/090_退仓单明细查询_aliexpress.ascp.ro.erp.pagequeryitem.md](apis/14_21022_ae-supplychain/090_退仓单明细查询_aliexpress.ascp.ro.erp.pagequeryitem.md) |
| 退仓单查询 | `GET/POST` | `aliexpress.ascp.ro.erp.pageQuery` | [AE-SupplyChain/091_退仓单查询_aliexpress.ascp.ro.erp.pagequery.md](apis/14_21022_ae-supplychain/091_退仓单查询_aliexpress.ascp.ro.erp.pagequery.md) |
| 退仓单费用回告 | `GET/POST` | `aliexpress.ecowarehouse.return.order.fee.post` | [AE-SupplyChain/092_退仓单费用回告_aliexpress.ecowarehouse.return.order.fee.post.md](apis/14_21022_ae-supplychain/092_退仓单费用回告_aliexpress.ecowarehouse.return.order.fee.post.md) |
| 逆向单据费用回传 | `GET/POST` | `aliexpress.ecowarehouse.reverse.order.fee.post` | [AE-SupplyChain/093_逆向单据费用回传_aliexpress.ecowarehouse.reverse.order.fee.post.md](apis/14_21022_ae-supplychain/093_逆向单据费用回传_aliexpress.ecowarehouse.reverse.order.fee.post.md) |
| 采购单分页查询 | `GET/POST` | `aliexpress.ascp.po.pageQuery` | [AE-SupplyChain/094_采购单分页查询_aliexpress.ascp.po.pagequery.md](apis/14_21022_ae-supplychain/094_采购单分页查询_aliexpress.ascp.po.pagequery.md) |
| 销售指标查询 | `GET/POST` | `aliexpress.ascp.salesplan.get` | [AE-SupplyChain/095_销售指标查询_aliexpress.ascp.salesplan.get.md](apis/14_21022_ae-supplychain/095_销售指标查询_aliexpress.ascp.salesplan.get.md) |

## AE-Dropshipper

Category ID: `21038`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| AE DS Order Create and Pay API | `GET/POST` | `aliexpress.ds.order.create` | [AE-Dropshipper/001_ae-ds-order-create-and-pay-api_aliexpress.ds.order.create.md](apis/15_21038_ae-dropshipper/001_ae-ds-order-create-and-pay-api_aliexpress.ds.order.create.md) |
| API for fetch AE Category's ID and Category Name | `GET/POST` | `aliexpress.ds.category.get` | [AE-Dropshipper/002_api-for-fetch-ae-category-s-id-and-category-name_aliexpress.ds.category.get.md](apis/15_21038_ae-dropshipper/002_api-for-fetch-ae-category-s-id-and-category-name_aliexpress.ds.category.get.md) |
| Delivery/Freight API | `GET/POST` | `aliexpress.ds.freight.query` | [AE-Dropshipper/003_delivery-freight-api_aliexpress.ds.freight.query.md](apis/15_21038_ae-dropshipper/003_delivery-freight-api_aliexpress.ds.freight.query.md) |
| Ds Order Tracking | `GET/POST` | `aliexpress.ds.order.tracking.get` | [AE-Dropshipper/004_ds-order-tracking_aliexpress.ds.order.tracking.get.md](apis/15_21038_ae-dropshipper/004_ds-order-tracking_aliexpress.ds.order.tracking.get.md) |
| Fetch items with feedname in simple model | `GET/POST` | `aliexpress.ds.feed.itemids.get` | [AE-Dropshipper/005_fetch-items-with-feedname-in-simple-model_aliexpress.ds.feed.itemids.get.md](apis/15_21038_ae-dropshipper/005_fetch-items-with-feedname-in-simple-model_aliexpress.ds.feed.itemids.get.md) |
| Freight calculation interface provided for buyers | `GET/POST` | `aliexpress.logistics.buyer.freight.calculate` | [AE-Dropshipper/006_freight-calculation-interface-provided-for-buyers_aliexpress.logistics.buyer.freight.calculate.md](apis/15_21038_ae-dropshipper/006_freight-calculation-interface-provided-for-buyers_aliexpress.logistics.buyer.freight.calculate.md) |
| ae dropshiper image search v2 | `GET/POST` | `aliexpress.ds.image.searchV2` | [AE-Dropshipper/007_ae-dropshiper-image-search-v2_aliexpress.ds.image.searchv2.md](apis/15_21038_ae-dropshipper/007_ae-dropshiper-image-search-v2_aliexpress.ds.image.searchv2.md) |
| buyer query order details | `GET/POST` | `aliexpress.trade.ds.order.get` | [AE-Dropshipper/008_buyer-query-order-details_aliexpress.trade.ds.order.get.md](apis/15_21038_ae-dropshipper/008_buyer-query-order-details_aliexpress.trade.ds.order.get.md) |
| ds member benefit get | `GET/POST` | `aliexpress.ds.member.benefit.get` | [AE-Dropshipper/009_ds-member-benefit-get_aliexpress.ds.member.benefit.get.md](apis/15_21038_ae-dropshipper/009_ds-member-benefit-get_aliexpress.ds.member.benefit.get.md) |
| get products' special info like certification | `GET/POST` | `aliexpress.ds.product.specialinfo.get` | [AE-Dropshipper/010_get-products-special-info-like-certification_aliexpress.ds.product.specialinfo.get.md](apis/15_21038_ae-dropshipper/010_get-products-special-info-like-certification_aliexpress.ds.product.specialinfo.get.md) |
| product info for whole sale business | `GET/POST` | `aliexpress.ds.product.wholesale.get` | [AE-Dropshipper/011_product-info-for-whole-sale-business_aliexpress.ds.product.wholesale.get.md](apis/15_21038_ae-dropshipper/011_product-info-for-whole-sale-business_aliexpress.ds.product.wholesale.get.md) |
| product info query for ds | `GET/POST` | `aliexpress.ds.product.get` | [AE-Dropshipper/012_product-info-query-for-ds_aliexpress.ds.product.get.md](apis/15_21038_ae-dropshipper/012_product-info-query-for-ds_aliexpress.ds.product.get.md) |
| search event report | `GET/POST` | `aliexpress.ds.search.event.report` | [AE-Dropshipper/013_search-event-report_aliexpress.ds.search.event.report.md](apis/15_21038_ae-dropshipper/013_search-event-report_aliexpress.ds.search.event.report.md) |
| text search for ds | `GET/POST` | `aliexpress.ds.text.search` | [AE-Dropshipper/014_text-search-for-ds_aliexpress.ds.text.search.md](apis/15_21038_ae-dropshipper/014_text-search-for-ds_aliexpress.ds.text.search.md) |

## AE-TAX

Category ID: `20889`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 关务所需的申报清关字段 | `GET/POST` | `aliexpress.taxation.calculate.open.query` | [AE-TAX/001_关务所需的申报清关字段_aliexpress.taxation.calculate.open.query.md](apis/16_20889_ae-tax/001_关务所需的申报清关字段_aliexpress.taxation.calculate.open.query.md) |

## AE-Marketing

Category ID: `20890`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| coupon活动查询 | `GET/POST` | `aliexpress.marketing.redefining.getactlist` | [AE-Marketing/001_coupon活动查询_aliexpress.marketing.redefining.getactlist.md](apis/17_20890_ae-marketing/001_coupon活动查询_aliexpress.marketing.redefining.getactlist.md) |
| 修改店铺限时限量活动 | `GET/POST` | `aliexpress.marketing.limitdiscountpromotion.edit` | [AE-Marketing/002_修改店铺限时限量活动_aliexpress.marketing.limitdiscountpromotion.edit.md](apis/17_20890_ae-marketing/002_修改店铺限时限量活动_aliexpress.marketing.limitdiscountpromotion.edit.md) |
| 修改店铺限时限量活动商品 | `GET/POST` | `aliexpress.marketing.limitdiscountpromotionproduct.edit` | [AE-Marketing/003_修改店铺限时限量活动商品_aliexpress.marketing.limitdiscountpromotionproduct.md](apis/17_20890_ae-marketing/003_修改店铺限时限量活动商品_aliexpress.marketing.limitdiscountpromotionproduct.md) |
| 创建店铺限时限量活动 | `GET/POST` | `aliexpress.marketing.limitdiscountpromotion.create` | [AE-Marketing/004_创建店铺限时限量活动_aliexpress.marketing.limitdiscountpromotion.create.md](apis/17_20890_ae-marketing/004_创建店铺限时限量活动_aliexpress.marketing.limitdiscountpromotion.create.md) |
| 店铺限时限量活动删除商品 | `GET/POST` | `aliexpress.marketing.limitdiscountpromotionproduct.del` | [AE-Marketing/005_店铺限时限量活动删除商品_aliexpress.marketing.limitdiscountpromotionproduct.md](apis/17_20890_ae-marketing/005_店铺限时限量活动删除商品_aliexpress.marketing.limitdiscountpromotionproduct.md) |
| 查询一个单品折扣活动中的所有商品 | `GET/POST` | `aliexpress.marketing.storepromotion.products.query` | [AE-Marketing/006_查询一个单品折扣活动中的所有商品_aliexpress.marketing.storepromotion.products.query.md](apis/17_20890_ae-marketing/006_查询一个单品折扣活动中的所有商品_aliexpress.marketing.storepromotion.products.query.md) |
| 查询一个商品参加的有效的店铺活动 | `GET/POST` | `aliexpress.marketing.storepromotions.querybyproduct` | [AE-Marketing/007_查询一个商品参加的有效的店铺活动_aliexpress.marketing.storepromotions.querybyproduc.md](apis/17_20890_ae-marketing/007_查询一个商品参加的有效的店铺活动_aliexpress.marketing.storepromotions.querybyproduc.md) |
| 查询商家营销活动列表 | `GET/POST` | `aliexpress.marketing.storepromotions.list` | [AE-Marketing/008_查询商家营销活动列表_aliexpress.marketing.storepromotions.list.md](apis/17_20890_ae-marketing/008_查询商家营销活动列表_aliexpress.marketing.storepromotions.list.md) |
| 获取指定活动详细信息 | `GET/POST` | `aliexpress.marketing.redefining.findsellercouponactivity` | [AE-Marketing/009_获取指定活动详细信息_aliexpress.marketing.redefining.findsellercouponac.md](apis/17_20890_ae-marketing/009_获取指定活动详细信息_aliexpress.marketing.redefining.findsellercouponac.md) |
| 限时限量活动商品添加 | `GET/POST` | `aliexpress.marketing.limiteddiscountpromotion.addpromotionproduct` | [AE-Marketing/010_限时限量活动商品添加_aliexpress.marketing.limiteddiscountpromotion.addp.md](apis/17_20890_ae-marketing/010_限时限量活动商品添加_aliexpress.marketing.limiteddiscountpromotion.addp.md) |

## AE-logistics-crossborder

Category ID: `20892`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Get cainiao logistics order info | `GET/POST` | `aliexpress.logistics.redefining.getonlinelogisticsinfo` | [AE-logistics-crossborder/001_get-cainiao-logistics-order-info_aliexpress.logistics.redefining.getonlinelogistics.md](apis/18_20892_ae-logistics-crossborder/001_get-cainiao-logistics-order-info_aliexpress.logistics.redefining.getonlinelogistics.md) |
| List all logistics service | `GET/POST` | `aliexpress.logistics.redefining.listlogisticsservice` | [AE-logistics-crossborder/002_list-all-logistics-service_aliexpress.logistics.redefining.listlogisticsservi.md](apis/18_20892_ae-logistics-crossborder/002_list-all-logistics-service_aliexpress.logistics.redefining.listlogisticsservi.md) |
| Query logistics tracking information | `GET/POST` | `aliexpress.logistics.redefining.querytrackingresult` | [AE-logistics-crossborder/003_query-logistics-tracking-information_aliexpress.logistics.redefining.querytrackingresul.md](apis/18_20892_ae-logistics-crossborder/003_query-logistics-tracking-information_aliexpress.logistics.redefining.querytrackingresul.md) |
| Query seller addresses | `GET/POST` | `aliexpress.logistics.redefining.getlogisticsselleraddresses` | [AE-logistics-crossborder/004_query-seller-addresses_aliexpress.logistics.redefining.getlogisticsseller.md](apis/18_20892_ae-logistics-crossborder/004_query-seller-addresses_aliexpress.logistics.redefining.getlogisticsseller.md) |
| Query the logistics track of the package | `GET/POST` | `aliexpress.asf.shipment.tracking.get` | [AE-logistics-crossborder/005_query-the-logistics-track-of-the-package_aliexpress.asf.shipment.tracking.get.md](apis/18_20892_ae-logistics-crossborder/005_query-the-logistics-track-of-the-package_aliexpress.asf.shipment.tracking.get.md) |
| aliexpress.logistics.local.getlogisticsselleraddresses | `GET/POST` | `aliexpress.logistics.local.getlogisticsselleraddresses` | [AE-logistics-crossborder/006_aliexpress.logistics.local.getlogisticsselleraddre_aliexpress.logistics.local.getlogisticsselleraddre.md](apis/18_20892_ae-logistics-crossborder/006_aliexpress.logistics.local.getlogisticsselleraddre_aliexpress.logistics.local.getlogisticsselleraddre.md) |
| aliexpress.logistics.local.listlogisticsservice | `GET/POST` | `aliexpress.logistics.local.listlogisticsservice` | [AE-logistics-crossborder/007_aliexpress.logistics.local.listlogisticsservice_aliexpress.logistics.local.listlogisticsservice.md](apis/18_20892_ae-logistics-crossborder/007_aliexpress.logistics.local.listlogisticsservice_aliexpress.logistics.local.listlogisticsservice.md) |
| aliexpress.logistics.redefining.getnextleveladdressdata | `GET/POST` | `aliexpress.logistics.redefining.getnextleveladdressdata` | [AE-logistics-crossborder/008_aliexpress.logistics.redefining.getnextleveladdres_aliexpress.logistics.redefining.getnextleveladdres.md](apis/18_20892_ae-logistics-crossborder/008_aliexpress.logistics.redefining.getnextleveladdres_aliexpress.logistics.redefining.getnextleveladdres.md) |
| cloud print | `GET/POST` | `aliexpress.logistics.getpdfsbycloudprint` | [AE-logistics-crossborder/009_cloud-print_aliexpress.logistics.getpdfsbycloudprint.md](apis/18_20892_ae-logistics-crossborder/009_cloud-print_aliexpress.logistics.getpdfsbycloudprint.md) |
| query shipment info | `GET/POST` | `aliexpress.logistics.querysellershipmentinfo` | [AE-logistics-crossborder/010_query-shipment-info_aliexpress.logistics.querysellershipmentinfo.md](apis/18_20892_ae-logistics-crossborder/010_query-shipment-info_aliexpress.logistics.querysellershipmentinfo.md) |
| 创建子交易单线上物流订单 | `GET/POST` | `aliexpress.logistics.order.createorder` | [AE-logistics-crossborder/011_创建子交易单线上物流订单_aliexpress.logistics.order.createorder.md](apis/18_20892_ae-logistics-crossborder/011_创建子交易单线上物流订单_aliexpress.logistics.order.createorder.md) |
| 子单修改声明发货 | `GET/POST` | `aliexpress.logistics.order.modifyshipment` | [AE-logistics-crossborder/012_子单修改声明发货_aliexpress.logistics.order.modifyshipment.md](apis/18_20892_ae-logistics-crossborder/012_子单修改声明发货_aliexpress.logistics.order.modifyshipment.md) |
| 子单声明发货 | `GET/POST` | `aliexpress.logistics.order.shipment` | [AE-logistics-crossborder/013_子单声明发货_aliexpress.logistics.order.shipment.md](apis/18_20892_ae-logistics-crossborder/013_子单声明发货_aliexpress.logistics.order.shipment.md) |
| 批量获取线上发货标签 | `GET/POST` | `aliexpress.logistics.redefining.getprintinfos` | [AE-logistics-crossborder/014_批量获取线上发货标签_aliexpress.logistics.redefining.getprintinfos.md](apis/18_20892_ae-logistics-crossborder/014_批量获取线上发货标签_aliexpress.logistics.redefining.getprintinfos.md) |
| 本对本创建线上物流订单 | `GET/POST` | `aliexpress.logistics.local.createwarehouseorder` | [AE-logistics-crossborder/015_本对本创建线上物流订单_aliexpress.logistics.local.createwarehouseorder.md](apis/18_20892_ae-logistics-crossborder/015_本对本创建线上物流订单_aliexpress.logistics.local.createwarehouseorder.md) |
| 查询仓发物流订单信息 | `GET/POST` | `aliexpress.logistics.warehouse.querydetail` | [AE-logistics-crossborder/016_查询仓发物流订单信息_aliexpress.logistics.warehouse.querydetail.md](apis/18_20892_ae-logistics-crossborder/016_查询仓发物流订单信息_aliexpress.logistics.warehouse.querydetail.md) |
| 查询头程信息需要的枚举信息（国家，仓code等） | `GET/POST` | `aliexpress.logistics.query.enum` | [AE-logistics-crossborder/017_查询头程信息需要的枚举信息-国家-仓code等_aliexpress.logistics.query.enum.md](apis/18_20892_ae-logistics-crossborder/017_查询头程信息需要的枚举信息-国家-仓code等_aliexpress.logistics.query.enum.md) |
| 查询物流订单信息（推荐） | `GET/POST` | `aliexpress.logistics.querylogisticsorderdetail` | [AE-logistics-crossborder/018_查询物流订单信息-推荐_aliexpress.logistics.querylogisticsorderdetail.md](apis/18_20892_ae-logistics-crossborder/018_查询物流订单信息-推荐_aliexpress.logistics.querylogisticsorderdetail.md) |
| 查询网规等物流信息 | `GET/POST` | `/aliexpress/logistics/query/rule/info` | [AE-logistics-crossborder/019_查询网规等物流信息_aliexpress-logistics-query-rule-info.md](apis/18_20892_ae-logistics-crossborder/019_查询网规等物流信息_aliexpress-logistics-query-rule-info.md) |
| 根据交易单查询可用物流方案 | `GET/POST` | `aliexpress.logistics.service.query` | [AE-logistics-crossborder/020_根据交易单查询可用物流方案_aliexpress.logistics.service.query.md](apis/18_20892_ae-logistics-crossborder/020_根据交易单查询可用物流方案_aliexpress.logistics.service.query.md) |
| 物流包裹货值保费估算接口 | `GET/POST` | `aliexpress.logistics.valueadded.insurance.estimate` | [AE-logistics-crossborder/021_物流包裹货值保费估算接口_aliexpress.logistics.valueadded.insurance.estimate.md](apis/18_20892_ae-logistics-crossborder/021_物流包裹货值保费估算接口_aliexpress.logistics.valueadded.insurance.estimate.md) |
| 获取中国省份信息列表 | `GET/POST` | `aliexpress.logistics.redefining.getallprovince` | [AE-logistics-crossborder/022_获取中国省份信息列表_aliexpress.logistics.redefining.getallprovince.md](apis/18_20892_ae-logistics-crossborder/022_获取中国省份信息列表_aliexpress.logistics.redefining.getallprovince.md) |
| 获取买家收货CPF信息 | `GET/POST` | `aliexpress.logistics.getwlmailingaddresssnapshotdto` | [AE-logistics-crossborder/023_获取买家收货cpf信息_aliexpress.logistics.getwlmailingaddresssnapshotdt.md](apis/18_20892_ae-logistics-crossborder/023_获取买家收货cpf信息_aliexpress.logistics.getwlmailingaddresssnapshotdt.md) |
| 获取开展国内物流业务的物流公司 | `GET/POST` | `aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany` | [AE-logistics-crossborder/024_获取开展国内物流业务的物流公司_aliexpress.logistics.redefining.qureywlbdomesticlo.md](apis/18_20892_ae-logistics-crossborder/024_获取开展国内物流业务的物流公司_aliexpress.logistics.redefining.qureywlbdomesticlo.md) |
| 获取打印面单的字段 | `GET/POST` | `aliexpress.logistics.redefining.getfieldinfoforprint` | [AE-logistics-crossborder/025_获取打印面单的字段_aliexpress.logistics.redefining.getfieldinfoforpri.md](apis/18_20892_ae-logistics-crossborder/025_获取打印面单的字段_aliexpress.logistics.redefining.getfieldinfoforpri.md) |
| 获取物流公告信息 | `GET/POST` | `aliexpress.logistics.getannouncement` | [AE-logistics-crossborder/026_获取物流公告信息_aliexpress.logistics.getannouncement.md](apis/18_20892_ae-logistics-crossborder/026_获取物流公告信息_aliexpress.logistics.getannouncement.md) |
| 获取线上发货标签 | `GET/POST` | `aliexpress.logistics.redefining.getprintinfo` | [AE-logistics-crossborder/027_获取线上发货标签_aliexpress.logistics.redefining.getprintinfo.md](apis/18_20892_ae-logistics-crossborder/027_获取线上发货标签_aliexpress.logistics.redefining.getprintinfo.md) |

## AE-Data

Category ID: `20893`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 查询商品交易表现（暂停维护，不推荐使用） | `GET/POST` | `aliexpress.data.redefining.queryproductbusinessinfobyid` | [AE-Data/001_查询商品交易表现-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductbusinessinf.md](apis/19_20893_ae-data/001_查询商品交易表现-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductbusinessinf.md) |
| 查询商品每日加入购物车数据（暂停维护，不推荐使用） | `GET/POST` | `aliexpress.data.redefining.queryproductaddcartinfoeverydaybyid` | [AE-Data/002_查询商品每日加入购物车数据-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductaddcartinfo.md](apis/19_20893_ae-data/002_查询商品每日加入购物车数据-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductaddcartinfo.md) |
| 查询商品每日加心愿单的数量（暂停维护，不推荐使用） | `GET/POST` | `aliexpress.data.redefining.queryproductfavoritedinfoeverydaybyid` | [AE-Data/003_查询商品每日加心愿单的数量-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductfavoritedin.md](apis/19_20893_ae-data/003_查询商品每日加心愿单的数量-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductfavoritedin.md) |
| 查询商品每日曝光数据（暂停维护，不推荐使用） | `GET/POST` | `aliexpress.data.redefining.queryproductexposedinfoeverydaybyid` | [AE-Data/004_查询商品每日曝光数据-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductexposedinfo.md](apis/19_20893_ae-data/004_查询商品每日曝光数据-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductexposedinfo.md) |
| 查询商品每日浏览量（暂停维护，不推荐使用） | `GET/POST` | `aliexpress.data.redefining.queryproductviewedinfoeverydaybyid` | [AE-Data/005_查询商品每日浏览量-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductviewedinfoe.md](apis/19_20893_ae-data/005_查询商品每日浏览量-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductviewedinfoe.md) |
| 查询商品每日销量数据(暂停维护，不推荐使用) | `GET/POST` | `aliexpress.data.redefining.queryproductsalesinfoeverydaybyid` | [AE-Data/006_查询商品每日销量数据-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductsalesinfoev.md](apis/19_20893_ae-data/006_查询商品每日销量数据-暂停维护-不推荐使用_aliexpress.data.redefining.queryproductsalesinfoev.md) |

## AE-Image

Category ID: `20894`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Paged query images in photobank | `GET/POST` | `aliexpress.photobank.redefining.listimagepagination` | [AE-Image/001_paged-query-images-in-photobank_aliexpress.photobank.redefining.listimagepaginatio.md](apis/20_20894_ae-image/001_paged-query-images-in-photobank_aliexpress.photobank.redefining.listimagepaginatio.md) |
| Upload images to photo bank | `GET/POST` | `aliexpress.photobank.redefining.uploadimageforsdk` | [AE-Image/002_upload-images-to-photo-bank_aliexpress.photobank.redefining.uploadimageforsdk.md](apis/20_20894_ae-image/002_upload-images-to-photo-bank_aliexpress.photobank.redefining.uploadimageforsdk.md) |
| delete unreferenced images | `GET/POST` | `aliexpress.photobank.redefining.delunusephoto` | [AE-Image/003_delete-unreferenced-images_aliexpress.photobank.redefining.delunusephoto.md](apis/20_20894_ae-image/003_delete-unreferenced-images_aliexpress.photobank.redefining.delunusephoto.md) |

## AE-Seller

Category ID: `20895`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Query merchant's profile | `GET/POST` | `aliexpress.merchant.profile.get` | [AE-Seller/001_query-merchant-s-profile_aliexpress.merchant.profile.get.md](apis/21_20895_ae-seller/001_query-merchant-s-profile_aliexpress.merchant.profile.get.md) |
| Query product posting limit (Only for CN seller) | `GET/POST` | `aliexpress.merchant.product.post.limit` | [AE-Seller/002_query-product-posting-limit-only-for-cn-seller_aliexpress.merchant.product.post.limit.md](apis/21_20895_ae-seller/002_query-product-posting-limit-only-for-cn-seller_aliexpress.merchant.product.post.limit.md) |
| Seller basic information and channel list query | `GET/POST` | `global.seller.channel.info.get` | [AE-Seller/003_seller-basic-information-and-channel-list-query_global.seller.channel.info.get.md](apis/21_20895_ae-seller/003_seller-basic-information-and-channel-list-query_global.seller.channel.info.get.md) |
| manufacture detail | `GET/POST` | `aliexpress.merchant.manufacture.detail` | [AE-Seller/004_manufacture-detail_aliexpress.merchant.manufacture.detail.md](apis/21_20895_ae-seller/004_manufacture-detail_aliexpress.merchant.manufacture.detail.md) |
| manufacture list | `GET/POST` | `aliexpress.merchant.manufacture.list` | [AE-Seller/005_manufacture-list_aliexpress.merchant.manufacture.list.md](apis/21_20895_ae-seller/005_manufacture-list_aliexpress.merchant.manufacture.list.md) |
| query address list | `GET/POST` | `aliexpress.merchant.Address.list` | [AE-Seller/006_query-address-list_aliexpress.merchant.address.list.md](apis/21_20895_ae-seller/006_query-address-list_aliexpress.merchant.address.list.md) |
| query merchant agreement sign list | `GET/POST` | `aliexpress.merchant.agreement.sign.list` | [AE-Seller/007_query-merchant-agreement-sign-list_aliexpress.merchant.agreement.sign.list.md](apis/21_20895_ae-seller/007_query-merchant-agreement-sign-list_aliexpress.merchant.agreement.sign.list.md) |
| query msr detail | `GET/POST` | `aliexpress.merchant.msr.detail` | [AE-Seller/008_query-msr-detail_aliexpress.merchant.msr.detail.md](apis/21_20895_ae-seller/008_query-msr-detail_aliexpress.merchant.msr.detail.md) |
| query msr list | `GET/POST` | `aliexpress.merchant.msr.list` | [AE-Seller/009_query-msr-list_aliexpress.merchant.msr.list.md](apis/21_20895_ae-seller/009_query-msr-list_aliexpress.merchant.msr.list.md) |
| 全部商机的下载 | `GET/POST` | `ae.merchant.assortment.seller.plan.chance.download.all` | [AE-Seller/010_全部商机的下载_ae.merchant.assortment.seller.plan.chance.download.md](apis/21_20895_ae-seller/010_全部商机的下载_ae.merchant.assortment.seller.plan.chance.download.md) |
| 分页查指定商机的所有机会信息 | `GET/POST` | `ae.merchant.assortment.seller.plan.chance.list` | [AE-Seller/011_分页查指定商机的所有机会信息_ae.merchant.assortment.seller.plan.chance.list.md](apis/21_20895_ae-seller/011_分页查指定商机的所有机会信息_ae.merchant.assortment.seller.plan.chance.list.md) |
| 商机信息列表 | `GET/POST` | `ae.merchant.assortment.seller.arrangement.plan.list` | [AE-Seller/012_商机信息列表_ae.merchant.assortment.seller.arrangement.plan.lis.md](apis/21_20895_ae-seller/012_商机信息列表_ae.merchant.assortment.seller.arrangement.plan.lis.md) |
| 批量供货 | `GET/POST` | `ae.merchant.assortment.seller.apply.all` | [AE-Seller/013_批量供货_ae.merchant.assortment.seller.apply.all.md](apis/21_20895_ae-seller/013_批量供货_ae.merchant.assortment.seller.apply.all.md) |
| 指定商机的下载 | `GET/POST` | `ae.merchant.assortment.seller.plan.chance.download` | [AE-Seller/014_指定商机的下载_ae.merchant.assortment.seller.plan.chance.download.md](apis/21_20895_ae-seller/014_指定商机的下载_ae.merchant.assortment.seller.plan.chance.download.md) |
| 指定商机的报名状态查询 | `GET/POST` | `ae.merchant.assortment.seller.plan.products.query` | [AE-Seller/015_指定商机的报名状态查询_ae.merchant.assortment.seller.plan.products.query.md](apis/21_20895_ae-seller/015_指定商机的报名状态查询_ae.merchant.assortment.seller.plan.products.query.md) |
| 查询AE商家隐私文件 | `GET/POST` | `aliexpress.merchant.private.file.get` | [AE-Seller/016_查询ae商家隐私文件_aliexpress.merchant.private.file.get.md](apis/21_20895_ae-seller/016_查询ae商家隐私文件_aliexpress.merchant.private.file.get.md) |
| 查询商家店铺诊断问题列表 | `GET/POST` | `aliexpress.merchant.diagnosis.query` | [AE-Seller/017_查询商家店铺诊断问题列表_aliexpress.merchant.diagnosis.query.md](apis/21_20895_ae-seller/017_查询商家店铺诊断问题列表_aliexpress.merchant.diagnosis.query.md) |
| 统计数据读取 | `GET/POST` | `ae.merchant.assortment.seller.plan.dashboard.query` | [AE-Seller/018_统计数据读取_ae.merchant.assortment.seller.plan.dashboard.query.md](apis/21_20895_ae-seller/018_统计数据读取_ae.merchant.assortment.seller.plan.dashboard.query.md) |

## AE-Evaluate

Category ID: `20896`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 卖家对未评价的订单进行评价 | `GET/POST` | `aliexpress.appraise.redefining.savesellerfeedback` | [AE-Evaluate/001_卖家对未评价的订单进行评价_aliexpress.appraise.redefining.savesellerfeedback.md](apis/22_20896_ae-evaluate/001_卖家对未评价的订单进行评价_aliexpress.appraise.redefining.savesellerfeedback.md) |
| 回复评价 | `GET/POST` | `aliexpress.evaluation.evaluation.reply` | [AE-Evaluate/002_回复评价_aliexpress.evaluation.evaluation.reply.md](apis/22_20896_ae-evaluate/002_回复评价_aliexpress.evaluation.evaluation.reply.md) |
| 查询待卖家评价的订单信息 | `GET/POST` | `aliexpress.appraise.redefining.querysellerevaluationorderlist` | [AE-Evaluate/003_查询待卖家评价的订单信息_aliexpress.appraise.redefining.querysellerevaluati.md](apis/22_20896_ae-evaluate/003_查询待卖家评价的订单信息_aliexpress.appraise.redefining.querysellerevaluati.md) |
| 查询订单已生效的评价信息 | `GET/POST` | `aliexpress.evaluation.listorderevaluation.get` | [AE-Evaluate/004_查询订单已生效的评价信息_aliexpress.evaluation.listorderevaluation.get.md](apis/22_20896_ae-evaluate/004_查询订单已生效的评价信息_aliexpress.evaluation.listorderevaluation.get.md) |

## AE-Category&Attributes

Category ID: `20897`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Get child attributes of a post category's id | `GET/POST` | `aliexpress.category.redefining.getchildattributesresultbypostcateidandpath` | [AE-Category&Attributes/001_get-child-attributes-of-a-post-category-s-id_aliexpress.category.redefining.getchildattributesr.md](apis/23_20897_ae-category-attributes/001_get-child-attributes-of-a-post-category-s-id_aliexpress.category.redefining.getchildattributesr.md) |
| Obtain sub category info under a specific category | `GET` | `aliexpress.category.tree.list` | [AE-Category&Attributes/002_obtain-sub-category-info-under-a-specific-category_aliexpress.category.tree.list.md](apis/23_20897_ae-category-attributes/002_obtain-sub-category-info-under-a-specific-category_aliexpress.category.tree.list.md) |
| Product qualification information | `GET` | `aliexpress.category.itemQualification.list` | [AE-Category&Attributes/003_product-qualification-information_aliexpress.category.itemqualification.list.md](apis/23_20897_ae-category-attributes/003_product-qualification-information_aliexpress.category.itemqualification.list.md) |
| Query cascade properties under certain category | `GET/POST` | `aliexpress.category.redefining.queryCascadeProperties` | [AE-Category&Attributes/004_query-cascade-properties-under-certain-category_aliexpress.category.redefining.querycascadepropert.md](apis/23_20897_ae-category-attributes/004_query-cascade-properties-under-certain-category_aliexpress.category.redefining.querycascadepropert.md) |
| Query the sku attribute information belonged to a specific category | `GET/POST` | `aliexpress.solution.sku.attribute.query` | [AE-Category&Attributes/005_query-the-sku-attribute-information-belonged-to-a-_aliexpress.solution.sku.attribute.query.md](apis/23_20897_ae-category-attributes/005_query-the-sku-attribute-information-belonged-to-a-_aliexpress.solution.sku.attribute.query.md) |
| aliexpress.solution.seller.category.tree.query | `GET/POST` | `aliexpress.solution.seller.category.tree.query` | [AE-Category&Attributes/006_aliexpress.solution.seller.category.tree.query_aliexpress.solution.seller.category.tree.query.md](apis/23_20897_ae-category-attributes/006_aliexpress.solution.seller.category.tree.query_aliexpress.solution.seller.category.tree.query.md) |
| query qualifications by category | `GET` | `aliexpress.category.qualifications.list` | [AE-Category&Attributes/007_query-qualifications-by-category_aliexpress.category.qualifications.list.md](apis/23_20897_ae-category-attributes/007_query-qualifications-by-category_aliexpress.category.qualifications.list.md) |

## AE-Refund&return

Category ID: `20898`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Retrieve Dispute Details | `GET/POST` | `aliexpress.issue.detail.get` | [AE-Refund&return/001_retrieve-dispute-details_aliexpress.issue.detail.get.md](apis/24_20898_ae-refund-return/001_retrieve-dispute-details_aliexpress.issue.detail.get.md) |
| Retrieve Dispute List | `GET/POST` | `aliexpress.issue.issuelist.get` | [AE-Refund&return/002_retrieve-dispute-list_aliexpress.issue.issuelist.get.md](apis/24_20898_ae-refund-return/002_retrieve-dispute-list_aliexpress.issue.issuelist.get.md) |
| 卖家上传纠纷证据图片 | `GET/POST` | `aliexpress.issue.image.upload` | [AE-Refund&return/003_卖家上传纠纷证据图片_aliexpress.issue.image.upload.md](apis/24_20898_ae-refund-return/003_卖家上传纠纷证据图片_aliexpress.issue.image.upload.md) |
| 卖家同意普通纠纷方案 | `GET/POST` | `aliexpress.issue.solution.agree` | [AE-Refund&return/004_卖家同意普通纠纷方案_aliexpress.issue.solution.agree.md](apis/24_20898_ae-refund-return/004_卖家同意普通纠纷方案_aliexpress.issue.solution.agree.md) |
| 卖家新增(拒绝某个买家方案)or修改方案 | `GET/POST` | `aliexpress.issue.solution.save` | [AE-Refund&return/005_卖家新增-拒绝某个买家方案-or修改方案_aliexpress.issue.solution.save.md](apis/24_20898_ae-refund-return/005_卖家新增-拒绝某个买家方案-or修改方案_aliexpress.issue.solution.save.md) |

## AE-Freight (Shipment)

Category ID: `20900`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| AI运费模版商家偏好信息查询 | `GET/POST` | `aliexpress.freight.redefining.querySellerIntention` | [AE-Freight (Shipment)/001_ai运费模版商家偏好信息查询_aliexpress.freight.redefining.querysellerintention.md](apis/25_20900_ae-freight-shipment/001_ai运费模版商家偏好信息查询_aliexpress.freight.redefining.querysellerintention.md) |
| AI运费模版商家灰度查询 | `GET/POST` | `aliexpress.freight.redefining.queryInIsvGray` | [AE-Freight (Shipment)/002_ai运费模版商家灰度查询_aliexpress.freight.redefining.queryinisvgray.md](apis/25_20900_ae-freight-shipment/002_ai运费模版商家灰度查询_aliexpress.freight.redefining.queryinisvgray.md) |
| AI运费模版推荐 | `GET/POST` | `aliexpress.freight.redefining.recommendFreightTemplate` | [AE-Freight (Shipment)/003_ai运费模版推荐_aliexpress.freight.redefining.recommendfreighttemp.md](apis/25_20900_ae-freight-shipment/003_ai运费模版推荐_aliexpress.freight.redefining.recommendfreighttemp.md) |
| AI运费模版采纳 | `POST` | `aliexpress.freight.redefining.createFreightTemplate` | [AE-Freight (Shipment)/004_ai运费模版采纳_aliexpress.freight.redefining.createfreighttemplat.md](apis/25_20900_ae-freight-shipment/004_ai运费模版采纳_aliexpress.freight.redefining.createfreighttemplat.md) |
| List all freight templates(Shipping Template) | `GET/POST` | `aliexpress.freight.redefining.listfreighttemplate` | [AE-Freight (Shipment)/005_list-all-freight-templates-shipping-template_aliexpress.freight.redefining.listfreighttemplate.md](apis/25_20900_ae-freight-shipment/005_list-all-freight-templates-shipping-template_aliexpress.freight.redefining.listfreighttemplate.md) |

## AE-Order & Transaction

Category ID: `20905`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Decryption of order details | `GET/POST` | `aliexpress.trade.seller.order.decrypt` | [AE-Order & Transaction/001_decryption-of-order-details_aliexpress.trade.seller.order.decrypt.md](apis/26_20905_ae-order-transaction/001_decryption-of-order-details_aliexpress.trade.seller.order.decrypt.md) |
| Get Order Receipt Info | `GET/POST` | `aliexpress.solution.order.receiptinfo.get` | [AE-Order & Transaction/002_get-order-receipt-info_aliexpress.solution.order.receiptinfo.get.md](apis/26_20905_ae-order-transaction/002_get-order-receipt-info_aliexpress.solution.order.receiptinfo.get.md) |
| Get order list | `GET/POST` | `aliexpress.solution.order.get` | [AE-Order & Transaction/003_get-order-list_aliexpress.solution.order.get.md](apis/26_20905_ae-order-transaction/003_get-order-list_aliexpress.solution.order.get.md) |
| Order list query | `GET/POST` | `aliexpress.trade.seller.orderlist.get` | [AE-Order & Transaction/004_order-list-query_aliexpress.trade.seller.orderlist.get.md](apis/26_20905_ae-order-transaction/004_order-list-query_aliexpress.trade.seller.orderlist.get.md) |
| Trade order details query | `GET/POST` | `aliexpress.trade.new.redefining.findorderbyid` | [AE-Order & Transaction/005_trade-order-details-query_aliexpress.trade.new.redefining.findorderbyid.md](apis/26_20905_ae-order-transaction/005_trade-order-details-query_aliexpress.trade.new.redefining.findorderbyid.md) |
| seller verify code | `GET/POST` | `aliexpress.trade.redefining.verifycode` | [AE-Order & Transaction/006_seller-verify-code_aliexpress.trade.redefining.verifycode.md](apis/26_20905_ae-order-transaction/006_seller-verify-code_aliexpress.trade.redefining.verifycode.md) |
| semiChoice switch shipping mode | `GET/POST` | `aliexpress.trade.redefining.confirmshippingmode` | [AE-Order & Transaction/007_semichoice-switch-shipping-mode_aliexpress.trade.redefining.confirmshippingmode.md](apis/26_20905_ae-order-transaction/007_semichoice-switch-shipping-mode_aliexpress.trade.redefining.confirmshippingmode.md) |
| send code | `GET/POST` | `aliexpress.trade.redefining.sendcode` | [AE-Order & Transaction/008_send-code_aliexpress.trade.redefining.sendcode.md](apis/26_20905_ae-order-transaction/008_send-code_aliexpress.trade.redefining.sendcode.md) |

## AE-Member

Category ID: `20915`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| aliexpress.member.query | `GET/POST` | `aliexpress.member.query` | [AE-Member/001_aliexpress.member.query_aliexpress.member.query.md](apis/27_20915_ae-member/001_aliexpress.member.query_aliexpress.member.query.md) |
| aliexpress.member.redefining.uicquerytbnick | `GET/POST` | `aliexpress.member.redefining.uicquerytbnick` | [AE-Member/002_aliexpress.member.redefining.uicquerytbnick_aliexpress.member.redefining.uicquerytbnick.md](apis/27_20915_ae-member/002_aliexpress.member.redefining.uicquerytbnick_aliexpress.member.redefining.uicquerytbnick.md) |
| dropshipper数据回流 | `GET/POST` | `aliexpress.member.ds.orderdata.save` | [AE-Member/003_dropshipper数据回流_aliexpress.member.ds.orderdata.save.md](apis/27_20915_ae-member/003_dropshipper数据回流_aliexpress.member.ds.orderdata.save.md) |
| oauth授权 | `GET/POST` | `aliexpress.member.oauth.authorize` | [AE-Member/004_oauth授权_aliexpress.member.oauth.authorize.md](apis/27_20915_ae-member/004_oauth授权_aliexpress.member.oauth.authorize.md) |
| 查询会员账户等级 | `GET/POST` | `aliexpress.member.redefining.queryaccountlevel` | [AE-Member/005_查询会员账户等级_aliexpress.member.redefining.queryaccountlevel.md](apis/27_20915_ae-member/005_查询会员账户等级_aliexpress.member.redefining.queryaccountlevel.md) |

## AliExpress Direct Logistic

Category ID: `21458`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Local supply available shipping service query | `GET/POST` | `aliexpress.asf.local.supply.shipping.service.get` | [AliExpress Direct Logistic/001_local-supply-available-shipping-service-query_aliexpress.asf.local.supply.shipping.service.get.md](apis/28_21458_aliexpress-direct-logistic/001_local-supply-available-shipping-service-query_aliexpress.asf.local.supply.shipping.service.get.md) |
| Local supply batch declareship | `GET/POST` | `aliexpress.asf.local.supply.batch.declareship` | [AliExpress Direct Logistic/002_local-supply-batch-declareship_aliexpress.asf.local.supply.batch.declareship.md](apis/28_21458_aliexpress-direct-logistic/002_local-supply-batch-declareship_aliexpress.asf.local.supply.batch.declareship.md) |
| Local supply modify declareship info | `GET/POST` | `aliexpress.asf.local.supply.declareship.modify` | [AliExpress Direct Logistic/003_local-supply-modify-declareship-info_aliexpress.asf.local.supply.declareship.modify.md](apis/28_21458_aliexpress-direct-logistic/003_local-supply-modify-declareship-info_aliexpress.asf.local.supply.declareship.modify.md) |
| Local supply subDeclareship | `GET/POST` | `aliexpress.asf.local.supply.sub.declareship` | [AliExpress Direct Logistic/004_local-supply-subdeclareship_aliexpress.asf.local.supply.sub.declareship.md](apis/28_21458_aliexpress-direct-logistic/004_local-supply-subdeclareship_aliexpress.asf.local.supply.sub.declareship.md) |
| Packaging-Support sub-order selection quantity | `GET/POST` | `aliexpress.asf.local.supply.split.quantity.rts.pack` | [AliExpress Direct Logistic/005_packaging-support-sub-order-selection-quantity_aliexpress.asf.local.supply.split.quantity.rts.pac.md](apis/28_21458_aliexpress-direct-logistic/005_packaging-support-sub-order-selection-quantity_aliexpress.asf.local.supply.split.quantity.rts.pac.md) |
| Platform logistics order document query. | `GET/POST` | `aliexpress.asf.local.supply.platform.logistics.document.query` | [AliExpress Direct Logistic/006_platform-logistics-order-document-query_aliexpress.asf.local.supply.platform.logistics.doc.md](apis/28_21458_aliexpress-direct-logistic/006_platform-logistics-order-document-query_aliexpress.asf.local.supply.platform.logistics.doc.md) |
| Platform logistics ready to ship | `GET/POST` | `aliexpress.asf.local.supply.platform.logistics.rts` | [AliExpress Direct Logistic/007_platform-logistics-ready-to-ship_aliexpress.asf.local.supply.platform.logistics.rts.md](apis/28_21458_aliexpress-direct-logistic/007_platform-logistics-ready-to-ship_aliexpress.asf.local.supply.platform.logistics.rts.md) |
| Platform logistics repack | `GET/POST` | `aliexpress.asf.local.supply.platform.logistics.repack` | [AliExpress Direct Logistic/008_platform-logistics-repack_aliexpress.asf.local.supply.platform.logistics.rep.md](apis/28_21458_aliexpress-direct-logistic/008_platform-logistics-repack_aliexpress.asf.local.supply.platform.logistics.rep.md) |
| Seller address query | `GET/POST` | `aliexpress.asf.local.supply.seller.address.get` | [AliExpress Direct Logistic/009_seller-address-query_aliexpress.asf.local.supply.seller.address.get.md](apis/28_21458_aliexpress-direct-logistic/009_seller-address-query_aliexpress.asf.local.supply.seller.address.get.md) |

## AE-全托管-商品

Category ID: `21403`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| JIT商品库存编辑 | `GET/POST` | `aliexpress.choice.product.stocks.update` | [AE-全托管-商品/001_jit商品库存编辑_aliexpress.choice.product.stocks.update.md](apis/29_21403_ae-全托管-商品/001_jit商品库存编辑_aliexpress.choice.product.stocks.update.md) |
| JIT类型商品库存查询 | `GET/POST` | `aliexpress.choice.product.stocks.query` | [AE-全托管-商品/002_jit类型商品库存查询_aliexpress.choice.product.stocks.query.md](apis/29_21403_ae-全托管-商品/002_jit类型商品库存查询_aliexpress.choice.product.stocks.query.md) |
| 全托管店铺-商品发布 | `GET/POST` | `aliexpress.choice.product.post` | [AE-全托管-商品/003_全托管店铺-商品发布_aliexpress.choice.product.post.md](apis/29_21403_ae-全托管-商品/003_全托管店铺-商品发布_aliexpress.choice.product.post.md) |
| 全托管店铺-商品编辑 | `GET/POST` | `aliexpress.choice.product.edit` | [AE-全托管-商品/004_全托管店铺-商品编辑_aliexpress.choice.product.edit.md](apis/29_21403_ae-全托管-商品/004_全托管店铺-商品编辑_aliexpress.choice.product.edit.md) |
| 全托管店铺-查询单个商品详情 | `GET/POST` | `aliexpress.choice.product.query` | [AE-全托管-商品/005_全托管店铺-查询单个商品详情_aliexpress.choice.product.query.md](apis/29_21403_ae-全托管-商品/005_全托管店铺-查询单个商品详情_aliexpress.choice.product.query.md) |
| 商品列表查询 | `GET/POST` | `aliexpress.choice.products.list` | [AE-全托管-商品/006_商品列表查询_aliexpress.choice.products.list.md](apis/29_21403_ae-全托管-商品/006_商品列表查询_aliexpress.choice.products.list.md) |
| 按照商家查询仓库编码 | `GET/POST` | `aliexpress.choice.product.warehouse.list` | [AE-全托管-商品/007_按照商家查询仓库编码_aliexpress.choice.product.warehouse.list.md](apis/29_21403_ae-全托管-商品/007_按照商家查询仓库编码_aliexpress.choice.product.warehouse.list.md) |
| 按照类目查询JIT库存规则 | `GET/POST` | `aliexpress.choice.product.jit.stock.rule.query` | [AE-全托管-商品/008_按照类目查询jit库存规则_aliexpress.choice.product.jit.stock.rule.query.md](apis/29_21403_ae-全托管-商品/008_按照类目查询jit库存规则_aliexpress.choice.product.jit.stock.rule.query.md) |

## AE-Product Management

Category ID: `20904`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| query eancode info | `GET/POST` | `aliexpress.product.eancode.info.query` | [AE-Product Management/001_query-eancode-info_aliexpress.product.eancode.info.query.md](apis/30_20904_ae-product-management/001_query-eancode-info_aliexpress.product.eancode.info.query.md) |
| Batch product price update | `GET/POST` | `aliexpress.solution.batch.product.price.update` | [AE-Product Management/002_batch-product-price-update_aliexpress.solution.batch.product.price.update.md](apis/30_20904_ae-product-management/002_batch-product-price-update_aliexpress.solution.batch.product.price.update.md) |
| Calculate wholesale discount SKU prices | `GET/POST` | `aliexpress.product.ladder.price.calculate` | [AE-Product Management/003_calculate-wholesale-discount-sku-prices_aliexpress.product.ladder.price.calculate.md](apis/30_20904_ae-product-management/003_calculate-wholesale-discount-sku-prices_aliexpress.product.ladder.price.calculate.md) |
| Create product group | `GET/POST` | `aliexpress.postproduct.redefining.createproductgroup` | [AE-Product Management/004_create-product-group_aliexpress.postproduct.redefining.createproductgro.md](apis/30_20904_ae-product-management/004_create-product-group_aliexpress.postproduct.redefining.createproductgro.md) |
| Custom product font/color query | `GET/POST` | `aliexpress.product.customize.font.query` | [AE-Product Management/005_custom-product-font-color-query_aliexpress.product.customize.font.query.md](apis/30_20904_ae-product-management/005_custom-product-font-color-query_aliexpress.product.customize.font.query.md) |
| DistributionPublishForAEChannel | `GET/POST` | `aliexpress.distribution.product.post` | [AE-Product Management/006_distributionpublishforaechannel_aliexpress.distribution.product.post.md](apis/30_20904_ae-product-management/006_distributionpublishforaechannel_aliexpress.distribution.product.post.md) |
| Does it support wig size upgrade | `GET/POST` | `aliexpress.offer.redefining.supportwigupgrade` | [AE-Product Management/007_does-it-support-wig-size-upgrade_aliexpress.offer.redefining.supportwigupgrade.md](apis/30_20904_ae-product-management/007_does-it-support-wig-size-upgrade_aliexpress.offer.redefining.supportwigupgrade.md) |
| Edit Product API | `GET/POST` | `aliexpress.solution.product.edit` | [AE-Product Management/008_edit-product-api_aliexpress.solution.product.edit.md](apis/30_20904_ae-product-management/008_edit-product-api_aliexpress.solution.product.edit.md) |
| Get Single Product Info | `GET/POST` | `aliexpress.solution.product.info.get` | [AE-Product Management/009_get-single-product-info_aliexpress.solution.product.info.get.md](apis/30_20904_ae-product-management/009_get-single-product-info_aliexpress.solution.product.info.get.md) |
| Get product list | `GET/POST` | `aliexpress.solution.product.list.get` | [AE-Product Management/010_get-product-list_aliexpress.solution.product.list.get.md](apis/30_20904_ae-product-management/010_get-product-list_aliexpress.solution.product.list.get.md) |
| Get the current member's product grouping | `GET/POST` | `aliexpress.product.productgroups.get` | [AE-Product Management/011_get-the-current-member-s-product-grouping_aliexpress.product.productgroups.get.md](apis/30_20904_ae-product-management/011_get-the-current-member-s-product-grouping_aliexpress.product.productgroups.get.md) |
| Goods off the shelf interface | `GET/POST` | `aliexpress.postproduct.redefining.offlineaeproduct` | [AE-Product Management/012_goods-off-the-shelf-interface_aliexpress.postproduct.redefining.offlineaeproduct.md](apis/30_20904_ae-product-management/012_goods-off-the-shelf-interface_aliexpress.postproduct.redefining.offlineaeproduct.md) |
| Graph interface | `GET/POST` | `aliexpress.product.customize.image.generate` | [AE-Product Management/013_graph-interface_aliexpress.product.customize.image.generate.md](apis/30_20904_ae-product-management/013_graph-interface_aliexpress.product.customize.image.generate.md) |
| Merchants sign contracts to supply wholesale goods | `GET/POST` | `aliexpress.product.wholesale.supplySigned` | [AE-Product Management/014_merchants-sign-contracts-to-supply-wholesale-goods_aliexpress.product.wholesale.supplysigned.md](apis/30_20904_ae-product-management/014_merchants-sign-contracts-to-supply-wholesale-goods_aliexpress.product.wholesale.supplysigned.md) |
| New and old size attributes support querying | `GET/POST` | `aliexpress.offer.redefining.supportsizeprop` | [AE-Product Management/015_new-and-old-size-attributes-support-querying_aliexpress.offer.redefining.supportsizeprop.md](apis/30_20904_ae-product-management/015_new-and-old-size-attributes-support-querying_aliexpress.offer.redefining.supportsizeprop.md) |
| Online AE produc | `GET/POST` | `aliexpress.postproduct.redefining.onlineaeproduct` | [AE-Product Management/016_online-ae-produc_aliexpress.postproduct.redefining.onlineaeproduct.md](apis/30_20904_ae-product-management/016_online-ae-produc_aliexpress.postproduct.redefining.onlineaeproduct.md) |
| Product posting API | `GET/POST` | `aliexpress.solution.product.post` | [AE-Product Management/017_product-posting-api_aliexpress.solution.product.post.md](apis/30_20904_ae-product-management/017_product-posting-api_aliexpress.solution.product.post.md) |
| Query custom design template list | `GET/POST` | `aliexpress.product.customize.design.template.list` | [AE-Product Management/018_query-custom-design-template-list_aliexpress.product.customize.design.template.list.md](apis/30_20904_ae-product-management/018_query-custom-design-template-list_aliexpress.product.customize.design.template.list.md) |
| Set ladder prices for wholesale goods | `GET/POST` | `aliexpress.product.ladder.price.update` | [AE-Product Management/019_set-ladder-prices-for-wholesale-goods_aliexpress.product.ladder.price.update.md](apis/30_20904_ae-product-management/019_set-ladder-prices-for-wholesale-goods_aliexpress.product.ladder.price.update.md) |
| Set product group | `GET/POST` | `aliexpress.postproduct.redefining.setgroups` | [AE-Product Management/020_set-product-group_aliexpress.postproduct.redefining.setgroups.md](apis/30_20904_ae-product-management/020_set-product-group_aliexpress.postproduct.redefining.setgroups.md) |
| Submit new product customization information | `GET/POST` | `aliexpress.customize.template.product.submit` | [AE-Product Management/021_submit-new-product-customization-information_aliexpress.customize.template.product.submit.md](apis/30_20904_ae-product-management/021_submit-new-product-customization-information_aliexpress.customize.template.product.submit.md) |
| Upload product based on json schema instance | `GET/POST` | `aliexpress.solution.schema.product.instance.post` | [AE-Product Management/022_upload-product-based-on-json-schema-instance_aliexpress.solution.schema.product.instance.post.md](apis/30_20904_ae-product-management/022_upload-product-based-on-json-schema-instance_aliexpress.solution.schema.product.instance.post.md) |
| aliexpress.customize.product.detail | `GET/POST` | `aliexpress.customize.product.detail` | [AE-Product Management/023_aliexpress.customize.product.detail_aliexpress.customize.product.detail.md](apis/30_20904_ae-product-management/023_aliexpress.customize.product.detail_aliexpress.customize.product.detail.md) |
| aliexpress.customize.product.query | `GET/POST` | `aliexpress.customize.product.query` | [AE-Product Management/024_aliexpress.customize.product.query_aliexpress.customize.product.query.md](apis/30_20904_ae-product-management/024_aliexpress.customize.product.query_aliexpress.customize.product.query.md) |
| aliexpress.customize.product.submit | `GET/POST` | `aliexpress.customize.product.submit` | [AE-Product Management/025_aliexpress.customize.product.submit_aliexpress.customize.product.submit.md](apis/30_20904_ae-product-management/025_aliexpress.customize.product.submit_aliexpress.customize.product.submit.md) |
| aliexpress.solution.batch.product.delete | `GET/POST` | `aliexpress.solution.batch.product.delete` | [AE-Product Management/026_aliexpress.solution.batch.product.delete_aliexpress.solution.batch.product.delete.md](apis/30_20904_ae-product-management/026_aliexpress.solution.batch.product.delete_aliexpress.solution.batch.product.delete.md) |
| aliexpress.solution.batch.product.inventory.update | `GET/POST` | `aliexpress.solution.batch.product.inventory.update` | [AE-Product Management/027_aliexpress.solution.batch.product.inventory.update_aliexpress.solution.batch.product.inventory.update.md](apis/30_20904_ae-product-management/027_aliexpress.solution.batch.product.inventory.update_aliexpress.solution.batch.product.inventory.update.md) |
| aliexpress.solution.feed.query | `GET/POST` | `aliexpress.solution.feed.query` | [AE-Product Management/028_aliexpress.solution.feed.query_aliexpress.solution.feed.query.md](apis/30_20904_ae-product-management/028_aliexpress.solution.feed.query_aliexpress.solution.feed.query.md) |
| aliexpress.solution.feed.submit | `GET/POST` | `aliexpress.solution.feed.submit` | [AE-Product Management/029_aliexpress.solution.feed.submit_aliexpress.solution.feed.submit.md](apis/30_20904_ae-product-management/029_aliexpress.solution.feed.submit_aliexpress.solution.feed.submit.md) |
| aliexpress.solution.hscode.query | `GET/POST` | `aliexpress.solution.hscode.query` | [AE-Product Management/030_aliexpress.solution.hscode.query_aliexpress.solution.hscode.query.md](apis/30_20904_ae-product-management/030_aliexpress.solution.hscode.query_aliexpress.solution.hscode.query.md) |
| aliexpress.solution.merchant.profile.get | `GET/POST` | `aliexpress.solution.merchant.profile.get` | [AE-Product Management/031_aliexpress.solution.merchant.profile.get_aliexpress.solution.merchant.profile.get.md](apis/30_20904_ae-product-management/031_aliexpress.solution.merchant.profile.get_aliexpress.solution.merchant.profile.get.md) |
| aliexpress.solution.schema.product.full.update | `GET/POST` | `aliexpress.solution.schema.product.full.update` | [AE-Product Management/032_aliexpress.solution.schema.product.full.update_aliexpress.solution.schema.product.full.update.md](apis/30_20904_ae-product-management/032_aliexpress.solution.schema.product.full.update_aliexpress.solution.schema.product.full.update.md) |
| delete customize template | `GET/POST` | `aliexpress.product.customize.template.delete` | [AE-Product Management/033_delete-customize-template_aliexpress.product.customize.template.delete.md](apis/30_20904_ae-product-management/033_delete-customize-template_aliexpress.product.customize.template.delete.md) |
| get product schema | `GET/POST` | `aliexpress.solution.product.schema.get` | [AE-Product Management/034_get-product-schema_aliexpress.solution.product.schema.get.md](apis/30_20904_ae-product-management/034_get-product-schema_aliexpress.solution.product.schema.get.md) |
| get sale prop sequence | `GET` | `aliexpress.sale.prop.sequence.list` | [AE-Product Management/035_get-sale-prop-sequence_aliexpress.sale.prop.sequence.list.md](apis/30_20904_ae-product-management/035_get-sale-prop-sequence_aliexpress.sale.prop.sequence.list.md) |
| get size chart template by type | `GET/POST` | `aliexpress.postproduct.redefining.getsizechartinfobytype` | [AE-Product Management/036_get-size-chart-template-by-type_aliexpress.postproduct.redefining.getsizechartinfo.md](apis/30_20904_ae-product-management/036_get-size-chart-template-by-type_aliexpress.postproduct.redefining.getsizechartinfo.md) |
| is support new size chart template list | `GET/POST` | `aliexpress.offer.redefining.supportnewsizechartlist` | [AE-Product Management/037_is-support-new-size-chart-template-list_aliexpress.offer.redefining.supportnewsizechartlis.md](apis/30_20904_ae-product-management/037_is-support-new-size-chart-template-list_aliexpress.offer.redefining.supportnewsizechartlis.md) |
| local seller edit multi warehouse stock | `GET/POST` | `aliexpress.solution.product.multi.stock.update` | [AE-Product Management/038_local-seller-edit-multi-warehouse-stock_aliexpress.solution.product.multi.stock.update.md](apis/30_20904_ae-product-management/038_local-seller-edit-multi-warehouse-stock_aliexpress.solution.product.multi.stock.update.md) |
| product bind brand manufacturer or msr eu id | `GET/POST` | `aliexpress.product.bind.brandmanufacturer` | [AE-Product Management/039_product-bind-brand-manufacturer-or-msr-eu-id_aliexpress.product.bind.brandmanufacturer.md](apis/30_20904_ae-product-management/039_product-bind-brand-manufacturer-or-msr-eu-id_aliexpress.product.bind.brandmanufacturer.md) |
| query customization data in orders | `GET` | `aliexpress.product.customize.data.query` | [AE-Product Management/040_query-customization-data-in-orders_aliexpress.product.customize.data.query.md](apis/30_20904_ae-product-management/040_query-customization-data-in-orders_aliexpress.product.customize.data.query.md) |
| query customize template config | `GET/POST` | `aliexpress.product.customize.template.config` | [AE-Product Management/041_query-customize-template-config_aliexpress.product.customize.template.config.md](apis/30_20904_ae-product-management/041_query-customize-template-config_aliexpress.product.customize.template.config.md) |
| query customize template detail | `GET/POST` | `aliexpress.product.customize.template.detail` | [AE-Product Management/042_query-customize-template-detail_aliexpress.product.customize.template.detail.md](apis/30_20904_ae-product-management/042_query-customize-template-detail_aliexpress.product.customize.template.detail.md) |
| query customize template list | `GET/POST` | `aliexpress.product.customize.template.list` | [AE-Product Management/043_query-customize-template-list_aliexpress.product.customize.template.list.md](apis/30_20904_ae-product-management/043_query-customize-template-list_aliexpress.product.customize.template.list.md) |
| query the content of the new design template | `GET/POST` | `aliexpress.product.customize.design.template.detail` | [AE-Product Management/044_query-the-content-of-the-new-design-template_aliexpress.product.customize.design.template.detai.md](apis/30_20904_ae-product-management/044_query-the-content-of-the-new-design-template_aliexpress.product.customize.design.template.detai.md) |
| query the product inventory in multiple warehouse | `GET/POST` | `aliexpress.solution.product.inventory.query` | [AE-Product Management/045_query-the-product-inventory-in-multiple-warehouse_aliexpress.solution.product.inventory.query.md](apis/30_20904_ae-product-management/045_query-the-product-inventory-in-multiple-warehouse_aliexpress.solution.product.inventory.query.md) |
| query wholesale products | `GET/POST` | `aliexpress.product.wholesale.query` | [AE-Product Management/046_query-wholesale-products_aliexpress.product.wholesale.query.md](apis/30_20904_ae-product-management/046_query-wholesale-products_aliexpress.product.wholesale.query.md) |
| save customize template | `GET/POST` | `aliexpress.product.customize.template.save` | [AE-Product Management/047_save-customize-template_aliexpress.product.customize.template.save.md](apis/30_20904_ae-product-management/047_save-customize-template_aliexpress.product.customize.template.save.md) |

## AE-PopChoice-Product

Category ID: `21439`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| pop choice product post api | `GET/POST` | `aliexpress.offer.pop.choice.draft.post` | [AE-PopChoice-Product/001_pop-choice-product-post-api_aliexpress.offer.pop.choice.draft.post.md](apis/31_21439_ae-popchoice-product/001_pop-choice-product-post-api_aliexpress.offer.pop.choice.draft.post.md) |
| 半托管商品新发第二段提交 | `GET/POST` | `aliexpress.pop.choice.product.post` | [AE-PopChoice-Product/002_半托管商品新发第二段提交_aliexpress.pop.choice.product.post.md](apis/31_21439_ae-popchoice-product/002_半托管商品新发第二段提交_aliexpress.pop.choice.product.post.md) |
| 半托管商品编辑 | `GET/POST` | `aliexpress.pop.choice.product.edit` | [AE-PopChoice-Product/003_半托管商品编辑_aliexpress.pop.choice.product.edit.md](apis/31_21439_ae-popchoice-product/003_半托管商品编辑_aliexpress.pop.choice.product.edit.md) |
| 半托管商品草稿编辑接口 | `POST` | `aliexpress.draft.product.edit` | [AE-PopChoice-Product/004_半托管商品草稿编辑接口_aliexpress.draft.product.edit.md](apis/31_21439_ae-popchoice-product/004_半托管商品草稿编辑接口_aliexpress.draft.product.edit.md) |
| 半托管商品详情查询 | `GET/POST` | `aliexpress.pop.choice.product.query` | [AE-PopChoice-Product/005_半托管商品详情查询_aliexpress.pop.choice.product.query.md](apis/31_21439_ae-popchoice-product/005_半托管商品详情查询_aliexpress.pop.choice.product.query.md) |
| 半托管库存编辑接口 | `GET/POST` | `aliexpress.pop.choice.product.stocks.update` | [AE-PopChoice-Product/006_半托管库存编辑接口_aliexpress.pop.choice.product.stocks.update.md](apis/31_21439_ae-popchoice-product/006_半托管库存编辑接口_aliexpress.pop.choice.product.stocks.update.md) |
| 半托管预存信息查询 | `GET/POST` | `aliexpress.pop.choice.pre.product.query` | [AE-PopChoice-Product/007_半托管预存信息查询_aliexpress.pop.choice.pre.product.query.md](apis/31_21439_ae-popchoice-product/007_半托管预存信息查询_aliexpress.pop.choice.pre.product.query.md) |
| 商品半托管预存信息提交 | `GET/POST` | `aliexpress.pop.choice.pre.product.submit` | [AE-PopChoice-Product/008_商品半托管预存信息提交_aliexpress.pop.choice.pre.product.submit.md](apis/31_21439_ae-popchoice-product/008_商品半托管预存信息提交_aliexpress.pop.choice.pre.product.submit.md) |
| 商品可升级为半托管SKU信息查询 | `GET/POST` | `aliexpress.pop.choice.draft.query` | [AE-PopChoice-Product/009_商品可升级为半托管sku信息查询_aliexpress.pop.choice.draft.query.md](apis/31_21439_ae-popchoice-product/009_商品可升级为半托管sku信息查询_aliexpress.pop.choice.draft.query.md) |
| 商家半托管基本信息查询 | `GET` | `aliexpress.pop.choice.info.query` | [AE-PopChoice-Product/010_商家半托管基本信息查询_aliexpress.pop.choice.info.query.md](apis/31_21439_ae-popchoice-product/010_商家半托管基本信息查询_aliexpress.pop.choice.info.query.md) |
| 已预存商品列表查询 | `GET` | `aliexpress.pop.choice.collected.products.list` | [AE-PopChoice-Product/011_已预存商品列表查询_aliexpress.pop.choice.collected.products.list.md](apis/31_21439_ae-popchoice-product/011_已预存商品列表查询_aliexpress.pop.choice.collected.products.list.md) |
| 查询半托管已加入/待加入商品列表 | `GET` | `aliexpress.pop.choice.products.list` | [AE-PopChoice-Product/012_查询半托管已加入-待加入商品列表_aliexpress.pop.choice.products.list.md](apis/31_21439_ae-popchoice-product/012_查询半托管已加入-待加入商品列表_aliexpress.pop.choice.products.list.md) |

## International Supply Chain-Business Finance

Category ID: `21459`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 业财收入物流结算流水查询 | `GET/POST` | `com.alibaba.aidc.settlement.facada.fcbill.query.order` | [International Supply Chain-Business Finance/001_业财收入物流结算流水查询_com.alibaba.aidc.settlement.facada.fcbill.query.or.md](apis/32_21459_international-supply-chain-business-finance/001_业财收入物流结算流水查询_com.alibaba.aidc.settlement.facada.fcbill.query.or.md) |

## AE_DSA

Category ID: `21460`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| DSA Ads Data Query | `GET/POST` | `global.dsa.ads.query` | [AE_DSA/001_dsa-ads-data-query_global.dsa.ads.query.md](apis/33_21460_ae_dsa/001_dsa-ads-data-query_global.dsa.ads.query.md) |
| DSA Item Data Query | `GET/POST` | `global.dsa.item.query` | [AE_DSA/002_dsa-item-data-query_global.dsa.item.query.md](apis/33_21460_ae_dsa/002_dsa-item-data-query_global.dsa.item.query.md) |
| DSA Punish Data Query | `GET/POST` | `global.dsa.pc.query` | [AE_DSA/003_dsa-punish-data-query_global.dsa.pc.query.md](apis/33_21460_ae_dsa/003_dsa-punish-data-query_global.dsa.pc.query.md) |

## AE-UIC-IPAY

Category ID: `21461`

| Title | Method | Path | File |
| --- | --- | --- | --- |

## quality-check

Category ID: `21462`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| brandcheck.tuling.image.add | `HSF` | `/aliexpress/brandcheck/tuling/image/add` | [quality-check/001_brandcheck.tuling.image.add_aliexpress-brandcheck-tuling-image-add.md](apis/35_21462_quality-check/001_brandcheck.tuling.image.add_aliexpress-brandcheck-tuling-image-add.md) |
| brandcheck.tuling.image.check | `HSF` | `/aliexpress/brandcheck/tuling/image/check` | [quality-check/002_brandcheck.tuling.image.check_aliexpress-brandcheck-tuling-image-check.md](apis/35_21462_quality-check/002_brandcheck.tuling.image.check_aliexpress-brandcheck-tuling-image-check.md) |
| brandcheck.tuling.packagecheck | `HSF` | `/aliexpress/brandcheck/tuling/package/check` | [quality-check/003_brandcheck.tuling.packagecheck_aliexpress-brandcheck-tuling-package-check.md](apis/35_21462_quality-check/003_brandcheck.tuling.packagecheck_aliexpress-brandcheck-tuling-package-check.md) |
| brandcheck.tuling.point.list | `HSF` | `/aliexpress/brandcheck/tuling/point/list` | [quality-check/004_brandcheck.tuling.point.list_aliexpress-brandcheck-tuling-point-list.md](apis/35_21462_quality-check/004_brandcheck.tuling.point.list_aliexpress-brandcheck-tuling-point-list.md) |
| brandcheck.tuling.result.detail.query | `HSF` | `/aliexpress/brandcheck/tuling/result/detail/query` | [quality-check/005_brandcheck.tuling.result.detail.query_aliexpress-brandcheck-tuling-result-detail-query.md](apis/35_21462_quality-check/005_brandcheck.tuling.result.detail.query_aliexpress-brandcheck-tuling-result-detail-query.md) |
| test.tuling.packagecheck | `HSF` | `/test/tuling/packagecheck` | [quality-check/006_test.tuling.packagecheck_test-tuling-packagecheck.md](apis/35_21462_quality-check/006_test.tuling.packagecheck_test-tuling-packagecheck.md) |
| testforae | `HSF` | `/reverse/test/api/test` | [quality-check/007_testforae_reverse-test-api-test.md](apis/35_21462_quality-check/007_testforae_reverse-test-api-test.md) |

## AE-Product task

Category ID: `21463`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| AI运费模板运费更新 | `GET/POST` | `aliexpress.product.freight.price.save` | [AE-Product task/001_ai运费模板运费更新_aliexpress.product.freight.price.save.md](apis/36_21463_ae-product-task/001_ai运费模板运费更新_aliexpress.product.freight.price.save.md) |
| 分页查询商品任务 | `GET/POST` | `aliexpress.product.task.product.list` | [AE-Product task/002_分页查询商品任务_aliexpress.product.task.product.list.md](apis/36_21463_ae-product-task/002_分页查询商品任务_aliexpress.product.task.product.list.md) |
| 完成价格任务 | `POST` | `aliexpress.product.price.task.finish` | [AE-Product task/003_完成价格任务_aliexpress.product.price.task.finish.md](apis/36_21463_ae-product-task/003_完成价格任务_aliexpress.product.price.task.finish.md) |
| 完成运费模板任务 | `POST` | `aliexpress.product.freight.task.finish` | [AE-Product task/004_完成运费模板任务_aliexpress.product.freight.task.finish.md](apis/36_21463_ae-product-task/004_完成运费模板任务_aliexpress.product.freight.task.finish.md) |
| 实时价格诊断 | `GET/POST` | `aliexpress.product.freight.price.detail` | [AE-Product task/005_实时价格诊断_aliexpress.product.freight.price.detail.md](apis/36_21463_ae-product-task/005_实时价格诊断_aliexpress.product.freight.price.detail.md) |
| 查询价格任务 | `GET/POST` | `aliexpress.product.price.task.detail` | [AE-Product task/006_查询价格任务_aliexpress.product.price.task.detail.md](apis/36_21463_ae-product-task/006_查询价格任务_aliexpress.product.price.task.detail.md) |
| 查询商品任务类型 | `GET/POST` | `aliexpress.product.task.type.query` | [AE-Product task/007_查询商品任务类型_aliexpress.product.task.type.query.md](apis/36_21463_ae-product-task/007_查询商品任务类型_aliexpress.product.task.type.query.md) |
| 查询当前类目支持的物流属性 | `GET/POST` | `aliexpress.category.logistic.attribute.query` | [AE-Product task/008_查询当前类目支持的物流属性_aliexpress.category.logistic.attribute.query.md](apis/36_21463_ae-product-task/008_查询当前类目支持的物流属性_aliexpress.category.logistic.attribute.query.md) |
| 获取全球监管属性 | `GET/POST` | `aliexpress.product.property.selectRegulatoryAttributesOptions` | [AE-Product task/009_获取全球监管属性_aliexpress.product.property.selectregulatoryattrib.md](apis/36_21463_ae-product-task/009_获取全球监管属性_aliexpress.product.property.selectregulatoryattrib.md) |
| 计算外露运费计费规则 | `GET/POST` | `aliexpress.product.price.line.calculate` | [AE-Product task/010_计算外露运费计费规则_aliexpress.product.price.line.calculate.md](apis/36_21463_ae-product-task/010_计算外露运费计费规则_aliexpress.product.price.line.calculate.md) |

## CSP-Seller

Category ID: `21387`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Obtain seller account list | `GET` | `global.seller.relation.query` | [CSP-Seller/001_obtain-seller-account-list_global.seller.relation.query.md](apis/37_21387_csp-seller/001_obtain-seller-account-list_global.seller.relation.query.md) |

## CSP-Category

Category ID: `21388`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 统一与渠道类目HScode预测接口 | `GET/POST` | `global.hscode.forecast.query` | [CSP-Category/001_统一与渠道类目hscode预测接口_global.hscode.forecast.query.md](apis/38_21388_csp-category/001_统一与渠道类目hscode预测接口_global.hscode.forecast.query.md) |
| 统一类目属性信息查询 | `GET` | `global.category.attributes.list` | [CSP-Category/002_统一类目属性信息查询_global.category.attributes.list.md](apis/38_21388_csp-category/002_统一类目属性信息查询_global.category.attributes.list.md) |
| 统一类目树查询 | `GET` | `global.category.tree.list` | [CSP-Category/003_统一类目树查询_global.category.tree.list.md](apis/38_21388_csp-category/003_统一类目树查询_global.category.tree.list.md) |

## CSP-Merchandise

Category ID: `21389`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 分页查询统一商品列表 | `GET` | `global.products.list` | [CSP-Merchandise/001_分页查询统一商品列表_global.products.list.md](apis/39_21389_csp-merchandise/001_分页查询统一商品列表_global.products.list.md) |
| 创建全球商品铺货任务 | `GET/POST` | `global.publish.task.create` | [CSP-Merchandise/002_创建全球商品铺货任务_global.publish.task.create.md](apis/39_21389_csp-merchandise/002_创建全球商品铺货任务_global.publish.task.create.md) |
| 查询全球商品所铺的渠道商品列表 | `GET/POST` | `global.product.published.channels.list` | [CSP-Merchandise/003_查询全球商品所铺的渠道商品列表_global.product.published.channels.list.md](apis/39_21389_csp-merchandise/003_查询全球商品所铺的渠道商品列表_global.product.published.channels.list.md) |
| 查询铺货任务状态 | `GET` | `global.publish.task.query` | [CSP-Merchandise/004_查询铺货任务状态_global.publish.task.query.md](apis/39_21389_csp-merchandise/004_查询铺货任务状态_global.publish.task.query.md) |
| 统一商品上架 | `POST` | `global.product.online` | [CSP-Merchandise/005_统一商品上架_global.product.online.md](apis/39_21389_csp-merchandise/005_统一商品上架_global.product.online.md) |
| 统一商品下架 | `POST` | `global.product.offline` | [CSP-Merchandise/006_统一商品下架_global.product.offline.md](apis/39_21389_csp-merchandise/006_统一商品下架_global.product.offline.md) |
| 统一商品价格编辑 | `POST` | `global.product.price.update` | [CSP-Merchandise/007_统一商品价格编辑_global.product.price.update.md](apis/39_21389_csp-merchandise/007_统一商品价格编辑_global.product.price.update.md) |
| 统一商品发布 | `POST` | `global.product.create` | [CSP-Merchandise/008_统一商品发布_global.product.create.md](apis/39_21389_csp-merchandise/008_统一商品发布_global.product.create.md) |
| 统一商品库存编辑 | `POST` | `global.product.stock.update` | [CSP-Merchandise/009_统一商品库存编辑_global.product.stock.update.md](apis/39_21389_csp-merchandise/009_统一商品库存编辑_global.product.stock.update.md) |
| 统一商品查询 | `GET` | `global.product.query` | [CSP-Merchandise/010_统一商品查询_global.product.query.md](apis/39_21389_csp-merchandise/010_统一商品查询_global.product.query.md) |
| 统一商品编辑 | `POST` | `global.product.update` | [CSP-Merchandise/011_统一商品编辑_global.product.update.md](apis/39_21389_csp-merchandise/011_统一商品编辑_global.product.update.md) |

## CSP-Media Center

Category ID: `21402`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 上传图片到媒体中心 | `POST` | `global.mediacenter.image.upload` | [CSP-Media Center/001_上传图片到媒体中心_global.mediacenter.image.upload.md](apis/40_21402_csp-media-center/001_上传图片到媒体中心_global.mediacenter.image.upload.md) |
| 分页查询指定视频文件 | `GET` | `global.mediacenter.video.listpage` | [CSP-Media Center/002_分页查询指定视频文件_global.mediacenter.video.listpage.md](apis/40_21402_csp-media-center/002_分页查询指定视频文件_global.mediacenter.video.listpage.md) |
| 分页查询文件夹下图片信息 | `GET` | `global.mediacenter.image.listpage` | [CSP-Media Center/003_分页查询文件夹下图片信息_global.mediacenter.image.listpage.md](apis/40_21402_csp-media-center/003_分页查询文件夹下图片信息_global.mediacenter.image.listpage.md) |
| 删除单个视频 | `POST` | `global.mediacenter.video.delete` | [CSP-Media Center/004_删除单个视频_global.mediacenter.video.delete.md](apis/40_21402_csp-media-center/004_删除单个视频_global.mediacenter.video.delete.md) |
| 删除媒体中心的图片 | `POST` | `global.mediacenter.image.delete` | [CSP-Media Center/005_删除媒体中心的图片_global.mediacenter.image.delete.md](apis/40_21402_csp-media-center/005_删除媒体中心的图片_global.mediacenter.image.delete.md) |
| 图片转存其他渠道 | `POST` | `global.mediacenter.image.channel.transfer` | [CSP-Media Center/006_图片转存其他渠道_global.mediacenter.image.channel.transfer.md](apis/40_21402_csp-media-center/006_图片转存其他渠道_global.mediacenter.image.channel.transfer.md) |
| 查询单个视频信息 | `GET` | `global.mediacenter.video.getbystoragename` | [CSP-Media Center/007_查询单个视频信息_global.mediacenter.video.getbystoragename.md](apis/40_21402_csp-media-center/007_查询单个视频信息_global.mediacenter.video.getbystoragename.md) |
| 查询媒体中心容量信息 | `GET` | `global.mediacenter.baseinfo.get` | [CSP-Media Center/008_查询媒体中心容量信息_global.mediacenter.baseinfo.get.md](apis/40_21402_csp-media-center/008_查询媒体中心容量信息_global.mediacenter.baseinfo.get.md) |
| 查询文件夹信息 | `GET` | `global.mediacenter.folder.query` | [CSP-Media Center/009_查询文件夹信息_global.mediacenter.folder.query.md](apis/40_21402_csp-media-center/009_查询文件夹信息_global.mediacenter.folder.query.md) |
| 根据path查询图片信息 | `GET` | `global.mediacenter.image.listbypath` | [CSP-Media Center/010_根据path查询图片信息_global.mediacenter.image.listbypath.md](apis/40_21402_csp-media-center/010_根据path查询图片信息_global.mediacenter.image.listbypath.md) |
| 视频转存其他渠道 | `POST` | `global.mediacenter.video.channel.transfer` | [CSP-Media Center/011_视频转存其他渠道_global.mediacenter.video.channel.transfer.md](apis/40_21402_csp-media-center/011_视频转存其他渠道_global.mediacenter.video.channel.transfer.md) |
| 转存视频到媒体中心 | `POST` | `global.mediacenter.video.uploadbyurl` | [CSP-Media Center/012_转存视频到媒体中心_global.mediacenter.video.uploadbyurl.md](apis/40_21402_csp-media-center/012_转存视频到媒体中心_global.mediacenter.video.uploadbyurl.md) |

## MIRAVIA-Merchandise

Category ID: `21390`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Miravia商品上架 | `POST` | `arise.product.online` | [MIRAVIA-Merchandise/001_miravia商品上架_arise.product.online.md](apis/41_21390_miravia-merchandise/001_miravia商品上架_arise.product.online.md) |
| Miravia商品下架 | `POST` | `arise.product.offline` | [MIRAVIA-Merchandise/002_miravia商品下架_arise.product.offline.md](apis/41_21390_miravia-merchandise/002_miravia商品下架_arise.product.offline.md) |
| Miravia商品价格编辑 | `POST` | `arise.product.price.update` | [MIRAVIA-Merchandise/003_miravia商品价格编辑_arise.product.price.update.md](apis/41_21390_miravia-merchandise/003_miravia商品价格编辑_arise.product.price.update.md) |
| Miravia商品发布 | `POST` | `arise.product.create` | [MIRAVIA-Merchandise/004_miravia商品发布_arise.product.create.md](apis/41_21390_miravia-merchandise/004_miravia商品发布_arise.product.create.md) |
| Miravia商品库存编辑 | `POST` | `arise.product.stock.update` | [MIRAVIA-Merchandise/005_miravia商品库存编辑_arise.product.stock.update.md](apis/41_21390_miravia-merchandise/005_miravia商品库存编辑_arise.product.stock.update.md) |
| Miravia商品查询 | `GET` | `arise.product.query` | [MIRAVIA-Merchandise/006_miravia商品查询_arise.product.query.md](apis/41_21390_miravia-merchandise/006_miravia商品查询_arise.product.query.md) |
| Miravia商品编辑 | `POST` | `arise.product.update` | [MIRAVIA-Merchandise/007_miravia商品编辑_arise.product.update.md](apis/41_21390_miravia-merchandise/007_miravia商品编辑_arise.product.update.md) |
| 分页查询渠道商品列表 | `GET/POST` | `arise.products.list` | [MIRAVIA-Merchandise/008_分页查询渠道商品列表_arise.products.list.md](apis/41_21390_miravia-merchandise/008_分页查询渠道商品列表_arise.products.list.md) |

## MIRAVIA-Seller

Category ID: `21391`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Arise制造商信息分页查询 | `GET/POST` | `arise.merchant.manufacture.list` | [MIRAVIA-Seller/001_arise制造商信息分页查询_arise.merchant.manufacture.list.md](apis/42_21391_miravia-seller/001_arise制造商信息分页查询_arise.merchant.manufacture.list.md) |
| Arise商家欧盟责任人列表 | `GET/POST` | `arise.merchant.msr.list` | [MIRAVIA-Seller/002_arise商家欧盟责任人列表_arise.merchant.msr.list.md](apis/42_21391_miravia-seller/002_arise商家欧盟责任人列表_arise.merchant.msr.list.md) |
| 商家有权限发布的渠道品牌列表查询 | `GET` | `arise.seller.brands.list` | [MIRAVIA-Seller/003_商家有权限发布的渠道品牌列表查询_arise.seller.brands.list.md](apis/42_21391_miravia-seller/003_商家有权限发布的渠道品牌列表查询_arise.seller.brands.list.md) |

## MIRAVIA-Category

Category ID: `21392`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| arise类目资质信息查询 | `GET/POST` | `arise.category.qualifications.list` | [MIRAVIA-Category/001_arise类目资质信息查询_arise.category.qualifications.list.md](apis/43_21392_miravia-category/001_arise类目资质信息查询_arise.category.qualifications.list.md) |
| 商家有权限发布的渠道类目树查询 | `GET` | `arise.category.tree.list` | [MIRAVIA-Category/002_商家有权限发布的渠道类目树查询_arise.category.tree.list.md](apis/43_21392_miravia-category/002_商家有权限发布的渠道类目树查询_arise.category.tree.list.md) |
| 渠道类目属性信息查询 | `GET` | `arise.category.attributes.list` | [MIRAVIA-Category/003_渠道类目属性信息查询_arise.category.attributes.list.md](apis/43_21392_miravia-category/003_渠道类目属性信息查询_arise.category.attributes.list.md) |

## MIRAVIA-订单

Category ID: `21394`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 1 | `GET/POST` | `arise.order.list.query` | [MIRAVIA-订单/001_1_arise.order.list.query.md](apis/44_21394_miravia-订单/001_1_arise.order.list.query.md) |
| Miravia订单设置备注 | `GET/POST` | `arise.order.memo.set` | [MIRAVIA-订单/002_miravia订单设置备注_arise.order.memo.set.md](apis/44_21394_miravia-订单/002_miravia订单设置备注_arise.order.memo.set.md) |
| Miravia订单详情查询 | `GET/POST` | `arise.order.detail.query` | [MIRAVIA-订单/003_miravia订单详情查询_arise.order.detail.query.md](apis/44_21394_miravia-订单/003_miravia订单详情查询_arise.order.detail.query.md) |

## MIRAVIA-Logistics

Category ID: `21395`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| Miravia包裹声明发货 | `POST` | `arise.logistics.pkg.shipment.declare` | [MIRAVIA-Logistics/001_miravia包裹声明发货_arise.logistics.pkg.shipment.declare.md](apis/45_21395_miravia-logistics/001_miravia包裹声明发货_arise.logistics.pkg.shipment.declare.md) |
| Miravia包裹确认妥投 | `POST` | `arise.logistics.pkg.delivery.confirm` | [MIRAVIA-Logistics/002_miravia包裹确认妥投_arise.logistics.pkg.delivery.confirm.md](apis/45_21395_miravia-logistics/002_miravia包裹确认妥投_arise.logistics.pkg.delivery.confirm.md) |
| Miravia包裹确认揽收 | `POST` | `arise.logistics.pkg.collection.confirm` | [MIRAVIA-Logistics/003_miravia包裹确认揽收_arise.logistics.pkg.collection.confirm.md](apis/45_21395_miravia-logistics/003_miravia包裹确认揽收_arise.logistics.pkg.collection.confirm.md) |
| Miravia物流确认妥投状态 | `POST` | `arise.logistics.shipment.confirm` | [MIRAVIA-Logistics/004_miravia物流确认妥投状态_arise.logistics.shipment.confirm.md](apis/45_21395_miravia-logistics/004_miravia物流确认妥投状态_arise.logistics.shipment.confirm.md) |

## MIRAVIA-逆向订单

Category ID: `21401`

| Title | Method | Path | File |
| --- | --- | --- | --- |
| 响应Cancellation逆向单（同意或拒绝） | `GET/POST` | `arise.reverse.order.cancel.response` | [MIRAVIA-逆向订单/001_响应cancellation逆向单-同意或拒绝_arise.reverse.order.cancel.response.md](apis/46_21401_miravia-逆向订单/001_响应cancellation逆向单-同意或拒绝_arise.reverse.order.cancel.response.md) |
| 操作逆向单 | `GET/POST` | `arise.reverse.order.return.update` | [MIRAVIA-逆向订单/002_操作逆向单_arise.reverse.order.return.update.md](apis/46_21401_miravia-逆向订单/002_操作逆向单_arise.reverse.order.return.update.md) |
| 获取商家拒绝原因列表 | `GET/POST` | `arise.reverse.order.reason.list` | [MIRAVIA-逆向订单/003_获取商家拒绝原因列表_arise.reverse.order.reason.list.md](apis/46_21401_miravia-逆向订单/003_获取商家拒绝原因列表_arise.reverse.order.reason.list.md) |
| 逆向单搜索 | `GET/POST` | `arise.reverse.order.query` | [MIRAVIA-逆向订单/004_逆向单搜索_arise.reverse.order.query.md](apis/46_21401_miravia-逆向订单/004_逆向单搜索_arise.reverse.order.query.md) |
