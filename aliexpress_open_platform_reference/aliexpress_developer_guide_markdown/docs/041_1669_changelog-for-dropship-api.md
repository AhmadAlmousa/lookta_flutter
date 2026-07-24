# Changelog For DropShip API

- Doc ID: `1669`
- Category path: Open Platform / DropShippers API Developer
- Latest update: 2026-04-07 00:55:21
- View count at download: 5468
- Author: 晨恺
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1669

April 6，2026

**【Updated Field Validation Rules for South Africa】**

Expected release date: April 15, 2026.

**APIs Affected: [aliexpress.ds.order.create] and [aliexpress.trade.buy.placeorder]**

Validation Rule for the following Key Fields :

**1. For local customers:**

**[is_foreigner]: **Required,** **input "false"

**[passport_no]: **Required, Passport_no Format for Local Citizens

1. Length: Must be 13 digits.
2. 3rd & 4th Digits (Month): Represents the month of birth, ranging from 01 to 12.
3. 5th & 6th Digits (Day): Represents the day of birth, ranging from 01 to 31. This must be consistent with the number of days in the corresponding month (e.g., the maximum value for February is 28 or 29, depending on the leap year).
4. 11th Digit: Must be either 0 or 1.
5. Remaining Digits: Other positions consist of random digits from 0-9.

**2. For foreigners:**

**[is_foreigner]: **Required, input "true"

**[foreigner_passport_no]: **Required, foreigner_passport_no Format for foreigners

1. Length: 6-14 digits

November 26，2025

******【New Field Validation Rules for Saudi Arabia】**

This update is scheduled for release on December 4, 2025. Please make the necessary changes promptly. When the shipping country of an order is Saudi Arabia, the "nat_addr" field must be added.

**APIs Affected: [aliexpress.ds.order.create] and [aliexpress.trade.buy.placeorder]**

[aliexpress.ds.order.create]

Path: ds_extend_request > trade_extra_param > nat_addr

[aliexpress.trade.buy.placeorder]

Path: param_place_order_request4_open_api_d_t_o.ds_extend_request > trade_extra_param > nat_addr

Validation Rules:

• New Field: [nat_addr]

ꔷ Validation: 8 characters, 4 uppercase letters + 4 digits

ꔷ Characters 1–4: A–Z (province/city/district + random letters). Any lowercase input will be converted to uppercase.

ꔷ Characters 5–8: 0000–9999 (building number)

Example of [nat_addr]: RAHA3443

##

## Aug 27, 2025

**【Updated Field Validation Rules for Israel/Argentina -September 4th】**

**<Key Details>**

**APIs Affected: [aliexpress.ds.order.create] and [aliexpress.trade.buy.placeorder]**

Validation Rule for the following Key Fields :

**1.Validation Rules for Israel**

• Field:

[is_foreigner]: For local customers, input "false" to [is_foreigner]

[passport_no]: Submit the tax ID number

[foreigner_passport_no]: Submit the tax ID number

ꔷ Validation: Israeli ID Number (9 digits)

**2.Validation Rules for Argentina**

• Field:

[is_foreigner]: For local customers, input "false" to [is_foreigner]

[passport_no]: Submit the tax ID number

[foreigner_passport_no]: Submit the tax ID number

ꔷ Validation: Requires 11 numeric digits with hyphens "-". Format example: 20-12345678-6

##

## Aug 5th 2025

**【Updated Field Validation Rules for US/MX/Algeria/South Africa/Argentina - Effective August 7th】**

APIs Affected: [aliexpress.ds.order.create] and [aliexpress.trade.buy.placeorder]

Validation Rule for the following Key Fields :

1.Validation Rules for US

• Field: [province]

ꔷ Validation: For the [province] field, please do not enter "Other".

2.Validation Rules for MX

• Field: [address2]

ꔷ Validation: Optional. Up to 60 characters allowed.

3.Validation Rules for Algeria/South Africa

• Field: [full_name]

ꔷ Validation: The [full_name] must include a space between the first name and last name.

4.Validation Rules for Argentina

• Field: [mobile_no]

ꔷ Validation: Numeric only. 10-digit character validation.

##

## Apr 27th 2025

Dear Partners,

AliExpress has updated the Estimated Import Charges. You can retrieve the latest estimates via the AliExpress Dropshipping API >** [aliexpress.ds.product.get] **starting from April 27, 2025, at 20:00 (GMT+8:00).

Below are the key rules:

ꔷ If the **[Estimated import charges]** field is empty, the product price from **[aliexpress.ds.product.get] **already includes the Estimated Import Charges.

ꔷ If the [**Estimated import charges] **field shows a specific amount, the product price from** [aliexpress.ds.product.get]** does not include Import Charges.

Important Notes:

ꔷ The Dropshipping API does not calculate Estimated Sales Tax, which you will need to estimate independently.

ꔷ The final Import Charges will be based on the actual charges displayed at the time of order placement.

**Please ensure you retrieve and review the updated data to provide accurate pricing to your customers.**

## Apr 10th 2025

**【Notification of Updated Order Creation Rules for Arabic Languages Support in Saudi Arabia】**

We will soon support order placement with recipients' information in Arabic in Saudi Arabia through the Dropshipping API, effective on April 15th. Below are the detailed rules:

<Key Details>

APIs Affected: **[aliexpress.ds.order.create] **and** [aliexpress.trade.buy.placeorder]**

Validation Rule for the following Key Fields :

1. **[full_name]** &** [contact_person]**

ꔷ Ensure fields contain at least one English space. The part before the space will be treated as the First Name, and the part after as the Last Name.

ꔷ Allowed Characters: ASCII (0-127), Arabic characters (0600-06FF, 0750-077F, FB50-FDFF, FE70-FEFF), numbers, and other characters.

ꔷ Length: 2–128 characters

2. **[phone_country]**

ꔷ Allowed Characters: Numbers (0-9), spaces, plus sign (+), parentheses (( )), hyphens (-), and forward slashes (/).

ꔷ Length: 1–8 characters.

3.** [mobile_no]**

ꔷ Format: Numbers (0-9) and hyphens (-).

ꔷ Validation: Must be a 9-digit number starting with 5.

4. **[province] & [city]**

ꔷ Allowed Characters: ASCII (0-127), Arabic characters (0600-06FF, 0750-077F, FB50-FDFF, FE70-FEFF), numbers, and other characters.

ꔷ Length: 2–64 characters.

5. **[zip]**

ꔷ Allowed Characters: Numbers (0-9), spaces, and hyphens (-).

ꔷ Length: 1–10 characters.

6. **[address]**

ꔷ Allowed Characters: ASCII (0-127), Arabic characters (0600-06FF, 0750-077F, FB50-FDFF, FE70-FEFF), numbers, and other characters.

ꔷ Length: 5–256 characters.

7. **[address2]**

ꔷ Allowed Characters: ASCII (0-127), Arabic characters (0600-06FF, 0750-077F, FB50-FDFF, FE70-FEFF), numbers, and other characters.

## Apr 07th 2025

**【Stricter Validation Rules for [city] Field in Brazil】**

Starting April 10, 2025, the platform will enforce **[zip] **field validation for Brazil-bound orders, as required by Brazilian customs. Orders with incorrect information will fail.

<Key Details>

1. APIs Affected: **[aliexpress.ds.order.create]** and **[aliexpress.trade.buy.placeorder]**

2. Fields Affected: **[city] **

3. Validation Rule: The **[city] **field must contain the actual delivery city of the order, passing the value **[Other]** in the** [city] **field will result in order placement failure.

## Mar 19th 2025

**【Stricter Validation Rules for Order Address Fields in Brazil】**

Dear Partners,

Starting March 25, 2025, the platform will enforce [zip] and [province] validation for Brazil-bound orders, as required by Brazilian customs. Orders with incorrect information will fail.

<Key Details>

1. APIs Affected: [aliexpress.ds.order.create]

2. Fields Affected: [zip] and [province]

## Feb 11th 2025

**【Mandatory CPF & Full Name Validation for Brazil Orders】**

Effective Date: February 12, 2025

To comply with Brazilian customs requirements, the platform will enforce strict validation of the recipient's **[full_name] **and **[cpf]** for orders shipped to **Brazil**. Orders with inaccurate information will fail.

1.** APIs Affected: **

• [aliexpress.ds.order.create]

• [aliexpress.trade.buy.placeorder]

2. **Validation Rules:**

• The platform's validation rules for **[full_name]** and **[cpf] **will align with the Brazilian government's official standards.

• Reference: https://servicos.receita.fazenda.gov.br/servicos/cpf/consultasituacao/ConsultaPublica.asp

## Jan 02th 2025

 To enhance the order placement experience for users on our platform, we are implementing revisions to the validation rules for orders shipped to the United States, specifically for the fields of **[Name] **and **[Address]**. Please ensure that all necessary adjustments are completed by January 15, 2025, to avoid order placement disruptions.

 The affected APIs are: **[aliexpress.trade.buy.placeorder]** and **[aliexpress.ds.order.create]**.

 The specific validation rules are as follows:

1.  1.1When invoking the aforementioned APIs, ensure that the fields **[contact_person] **and **[full_name] **contain at least one English space. The system will utilize this space to identify the first name and last name.
2. 1.2 The length of the **[contact_person] **and [full_name] fields must be between 2 and 32 characters.
3. 1.3 When invoking the aforementioned APIs, ensure the **[address] **field has a length of 5 to 35 characters.

We appreciate your prompt attention to these changes to ensure a smooth transition.

## Dec 31th 2024

1. We have switched search engine which supports aliexpress.ds.text.search and aliexpress.ds.feed.itemids.get endpoints. After the switch, the effective delay of itemids.get API would be reduced to one day. However, the search filters for key ship_line、nday_profit、comments、score would be no longer available.Happy new year ：）

## Dec 26th 2024

1. Add "selectionName" in aliexpress.ds.text.search API param, which can specify particular selection you want to search within.

## Dec 5th,2024

 To improve customs clearance success rates for shipments to **Australia** and** New Zealand**, we are updating the validation rules for the [full_name] field in orders destined for these countries. These changes will take effect on December 5th. Non-compliant orders will be blocked, leading to order placement failure.

1. Validation Field: When using the **[aliexpress.trade.buy.placeorder]** or **[aliexpress.ds.order.create] **interfaces, ensure the [full_name] field is properly formatted.

 The [full_name] field must contain an English space separating the first name and last name.

1. The [full_name] field must not be empty.

1. The length must be between 2 and 128 characters.

1. Only English letters (A-Z) are allowed.

## Nov 18th,2024

 **Choice item Free Shipping: **Choice item Free Shipping is now available when placing orders via the API.

When the products in the order meet the conditions for free shipping, it will be automatically applied without manual selection. After a successful order, you can get the specific discount amount through the** [shipping_discount_fee]** field in **[aliexpress.trade.ds.order.get]**

Before placing an order, you can use [aliexpress.ds.freight.query] to check whether the current product can qualify for the free shipping promotion and the threshold amount for free shipping. When the value of [mayHavePFS] is Y, it indicates that the product can qualify for the free shipping promotion on the current route. You can check the specific free shipping threshold for the product on that route through the [free_shipping_threshold] field, for example, if the product price exceeds $10, it can enjoy free shipping.

**Business dropshipping price：**

The dropshipping pricing for business has been fully upgraded for business customers, offering dropshipping prices that are cheaper than retail prices. If you would like to obtain a detailed product list for Category B tiered pricing, please contact our business operations team at: ae_ds_supporter_team@aliexpress.com (mailto:ae_ds_supporter_team@aliexpress.com).

here are details for get the price:

**Product Query**: **aliexpress.ds.product.get**

Customers do not need to understand the promotion logic and can still use [offer_sale_price] as the purchase price for a single item. If multiple items are purchased at once and reach the [min_quantity] in the [wholesale price], you can refer to the [wholesale_price] as the purchase price.

**Order Interface**: **aliexpress.ds.order.create**

No changes have been made. After placing an order, the applicable marketing activities will be calculated, and the final transaction price returned by the order interface will be used.

## Nov 15th,2024

1. Fixed the issue of not being able to obtain product videos "media_url" [aliexpress.ds.product.get].

## Oct 17th,2024

1.  Starting October 22, 2024, for orders with a Spanish delivery address, the recipient's phone number must be exactly 9 digits. Orders with phone numbers not exactly 9 digits long will fail.Therefore, we kindly request that your platform implement the corresponding validation mechanism for phone number digit count before the aforementioned date, ensuring that all orders with a Spanish delivery address adhere strictly to the requirement of a 9-digit recipient phone number. (aliexpress.ds.order.create & aliexpress.trade.buy.placeorder)

## Oct 09th,2024

1.  Add "remove_personal_benefit", in aliexpress.ds.product.get API param. If you carry this param and set it to true, you would get price without any crowd type promotion.

## Sep 19th, 2024

1.  Add "limit_strategy", in aliexpress.ds.product.get API, which indicates the product promotion limit strategy. "create_order_fail" means if your account have reached the promotion amount limit, you can not place order anymore. Meanwhile, "back_to_normal_price" or null means you can still place order with normal price after that.
2.  Add "pay_timeout_second" in aliexpress.ds.trade.order.get, which means how long the order will be expired and canceled after the order is created. The number is in seconds. For example, if you get the value of 86400, it means that the order will be canceled in 1 day if you don't pay it

## Sep 18th, 2024

1. Add "buy_amount_limit_set_by_promotion", in aliexpress.ds.product.get API. Which indicates the max limit amount of promotion.

## Agu 30th, 2024

1. Release text search API to support keyword searching of products
2. Release membership benefit query API for getting your membership benefit profile

##

## Agu 27th, 2024

1. Fixed Order WebHook, document for order webhook: https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.43c059b2yAL3XN&nodeId=27493&docId=118729#/?docId=1679
2. Release API to query if a buyer can pay through API
3. Fixed some inventory bug in aliexpress.ds.product.get

## Agu 13th, 2024

1. Add "price_include_tax", in aliexpress.ds.product.get API. Which indicates if the current price has include the tax.
2. Add "wholesale_price_tiers" to present price tiers:
3. min_quantity: for the threshold
4. wholesale_price: for the price if you can meet the threshold
5. discount

##

## Aug 8th, 2024

1. Fix bugs in aliexpress.ds.freight.query, to return accurate available delivery method, freight fee, freight days, and available stock


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><span style=\"background-color: rgb(255, 255, 255); font-size: 16px;\">April 6，2026</span></p><p><strong>【Updated Field Validation Rules for South Africa】</strong></p><p>Expected release date: April 15, 2026.</p><p><strong>APIs Affected: [aliexpress.ds.order.create] and [aliexpress.trade.buy.placeorder]</strong></p><p>Validation Rule for the following Key Fields :&nbsp;</p><p><strong>1. For local customers:</strong></p><p><strong>[is_foreigner]: </strong>Required,<strong> </strong>input \"false\" </p><p><strong>[passport_no]: </strong>Required, Passport_no Format for Local Citizens</p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Length: Must be 13 digits.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>3rd &amp; 4th Digits (Month): Represents the month of birth, ranging from 01 to 12.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>5th &amp; 6th Digits (Day): Represents the day of birth, ranging from 01 to 31. This must be consistent with the number of days in the corresponding month (e.g., the maximum value for February is 28 or 29, depending on the leap year).</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>11th Digit: Must be either 0 or 1.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Remaining Digits: Other positions consist of random digits from 0-9.</li></ol><p><strong>2. For foreigners:</strong></p><p><strong>[is_foreigner]: </strong>Required, input \"true\"</p><p><strong>[foreigner_passport_no]: </strong>Required, foreigner_passport_no Format for foreigners</p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Length: 6-14 digits</li></ol><p><br></p><p><br></p><p><br></p><p><br></p><p><br></p><p><span style=\"background-color: rgb(255, 255, 255); font-size: 16px; color: rgb(13, 18, 57);\">November 26，2025</span></p><p><strong style=\"background-color: rgb(255, 255, 255); font-size: 16px; color: rgb(13, 18, 57);\"><span class=\"ql-cursor\">﻿﻿﻿</span></strong><strong>【New&nbsp;Field&nbsp;Validation&nbsp;Rules&nbsp;for&nbsp;Saudi&nbsp;Arabia】</strong></p><p>This&nbsp;update&nbsp;is&nbsp;scheduled&nbsp;for&nbsp;release&nbsp;on&nbsp;December&nbsp;4,&nbsp;2025.&nbsp;Please&nbsp;make&nbsp;the&nbsp;necessary&nbsp;changes&nbsp;promptly.&nbsp;When&nbsp;the&nbsp;shipping&nbsp;country&nbsp;of&nbsp;an&nbsp;order&nbsp;is&nbsp;Saudi&nbsp;Arabia,&nbsp;the&nbsp;\"nat_addr\"&nbsp;field&nbsp;must&nbsp;be&nbsp;added.</p><p><strong>APIs&nbsp;Affected:&nbsp;[aliexpress.ds.order.create]&nbsp;and&nbsp;[aliexpress.trade.buy.placeorder]</strong></p><p>[aliexpress.ds.order.create]</p><p>Path:&nbsp;ds_extend_request&nbsp;&gt;&nbsp;trade_extra_param&nbsp;&gt;&nbsp;nat_addr</p><p>[aliexpress.trade.buy.placeorder]</p><p>Path:&nbsp;param_place_order_request4_open_api_d_t_o.ds_extend_request&nbsp;&gt;&nbsp;trade_extra_param&nbsp;&gt;&nbsp;nat_addr</p><p>Validation&nbsp;Rules:</p><p>•&nbsp;New&nbsp;Field:&nbsp;[nat_addr]</p><p>ꔷ&nbsp;Validation:&nbsp;8&nbsp;characters,&nbsp;4&nbsp;uppercase&nbsp;letters&nbsp;+&nbsp;4&nbsp;digits</p><p>ꔷ&nbsp;Characters&nbsp;1–4:&nbsp;A–Z&nbsp;(province/city/district&nbsp;+&nbsp;random&nbsp;letters).&nbsp;Any&nbsp;lowercase&nbsp;input&nbsp;will&nbsp;be&nbsp;converted&nbsp;to&nbsp;uppercase.</p><p>ꔷ&nbsp;Characters&nbsp;5–8:&nbsp;0000–9999&nbsp;(building&nbsp;number)</p><p>Example&nbsp;of&nbsp;[nat_addr]:&nbsp;RAHA3443</p><p><br></p><h2><br></h2><h2>Aug 27, 2025</h2><p><strong>【Updated Field Validation Rules for Israel/Argentina -September&nbsp;4th】</strong></p><p><strong>&lt;Key Details&gt;</strong></p><p><strong>APIs Affected: [aliexpress.ds.order.create] and [aliexpress.trade.buy.placeorder]</strong></p><p>Validation Rule for the following Key Fields :&nbsp;</p><p><strong>1.Validation Rules for Israel</strong></p><p>• Field: </p><p>[is_foreigner]: For local customers, input \"false\" to [is_foreigner]</p><p>[passport_no]: Submit the tax ID number</p><p>[foreigner_passport_no]: Submit the tax ID number</p><p>ꔷ Validation:  Israeli ID Number (9 digits)</p><p><br></p><p><strong>2.Validation Rules for Argentina</strong></p><p>• Field: </p><p>[is_foreigner]: For local customers, input \"false\" to [is_foreigner]</p><p>[passport_no]: Submit the tax ID number</p><p>[foreigner_passport_no]: Submit the tax ID number</p><p>ꔷ Validation: Requires 11 numeric digits with hyphens \"-\". Format example: 20-12345678-6</p><h2><br></h2><h2>Aug 5th 2025</h2><p class=\"ql-indent-1\"><strong>【Updated&nbsp;Field&nbsp;Validation&nbsp;Rules&nbsp;for&nbsp;US/MX/Algeria/South&nbsp;Africa/Argentina&nbsp;-&nbsp;Effective&nbsp;August&nbsp;7th】</strong></p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\">APIs&nbsp;Affected:&nbsp;[aliexpress.ds.order.create]&nbsp;and&nbsp;[aliexpress.trade.buy.placeorder]</p><p class=\"ql-indent-1\">Validation&nbsp;Rule&nbsp;for&nbsp;the&nbsp;following&nbsp;Key&nbsp;Fields&nbsp;:&nbsp;</p><p class=\"ql-indent-1\">1.Validation&nbsp;Rules&nbsp;for&nbsp;US</p><p class=\"ql-indent-1\">•&nbsp;Field:&nbsp;[province]</p><p class=\"ql-indent-1\">ꔷ&nbsp;Validation:&nbsp;For&nbsp;the&nbsp;[province]&nbsp;field,&nbsp;please&nbsp;do&nbsp;not&nbsp;enter&nbsp;\"Other\".</p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\">2.Validation&nbsp;Rules&nbsp;for&nbsp;MX</p><p class=\"ql-indent-1\">•&nbsp;Field:&nbsp;[address2]</p><p class=\"ql-indent-1\">ꔷ&nbsp;Validation:&nbsp;Optional.&nbsp;Up&nbsp;to&nbsp;60&nbsp;characters&nbsp;allowed.</p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\">3.Validation&nbsp;Rules&nbsp;for&nbsp;Algeria/South&nbsp;Africa</p><p class=\"ql-indent-1\">•&nbsp;Field:&nbsp;[full_name]&nbsp;</p><p class=\"ql-indent-1\">ꔷ&nbsp;Validation:&nbsp;The&nbsp;[full_name]&nbsp;must&nbsp;include&nbsp;a&nbsp;space&nbsp;between&nbsp;the&nbsp;first&nbsp;name&nbsp;and&nbsp;last&nbsp;name.</p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\">4.Validation&nbsp;Rules&nbsp;for&nbsp;Argentina</p><p class=\"ql-indent-1\">•&nbsp;Field:&nbsp;[mobile_no]</p><p class=\"ql-indent-1\">ꔷ&nbsp;Validation:&nbsp;Numeric&nbsp;only.&nbsp;10-digit&nbsp;character&nbsp;validation.</p><p><br></p><h2><br></h2><h2>Apr  27th 2025</h2><p class=\"ql-indent-1\">Dear Partners,</p><p class=\"ql-indent-1\">AliExpress has updated the&nbsp;Estimated Import Charges. You can retrieve the latest estimates via the&nbsp;AliExpress Dropshipping API&nbsp;&gt;<strong> [aliexpress.ds.product.get] </strong>starting from April 27, 2025,&nbsp;at 20:00 (GMT+8:00). </p><p class=\"ql-indent-1\">Below are the key rules:</p><p class=\"ql-indent-1\">ꔷ If the&nbsp;<strong>[Estimated import charges]</strong>&nbsp;field is empty, the product price from <strong>[aliexpress.ds.product.get] </strong>already includes the Estimated Import Charges.</p><p class=\"ql-indent-1\">ꔷ If the&nbsp;[<strong>Estimated import charges]&nbsp;</strong>field shows a specific amount, the product price from<strong> [aliexpress.ds.product.get]</strong> does not include Import Charges.</p><p class=\"ql-indent-1\">Important Notes:</p><p class=\"ql-indent-1\">ꔷ The Dropshipping API does not calculate&nbsp;Estimated Sales Tax, which you will need to estimate independently.</p><p class=\"ql-indent-1\">ꔷ The final Import Charges will be based on the actual charges displayed at the time of order placement.</p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\"><strong>Please ensure you retrieve and review the updated data to provide accurate pricing to your customers.</strong></p><h2>Apr  10th 2025</h2><p class=\"ql-indent-1\"><strong style=\"color: rgb(0, 0, 0);\">【Notification&nbsp;of&nbsp;Updated&nbsp;Order&nbsp;Creation&nbsp;Rules&nbsp;for&nbsp;Arabic&nbsp;Languages&nbsp;Support&nbsp;in&nbsp;Saudi&nbsp;Arabia】</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">We&nbsp;will&nbsp;soon&nbsp;support&nbsp;order&nbsp;placement&nbsp;with&nbsp;recipients'&nbsp;information&nbsp;in&nbsp;Arabic&nbsp;in&nbsp;Saudi&nbsp;Arabia&nbsp;through&nbsp;the&nbsp;Dropshipping&nbsp;API,&nbsp;effective&nbsp;on&nbsp;April&nbsp;15th.&nbsp;Below&nbsp;are&nbsp;the&nbsp;detailed&nbsp;rules:</span></p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">&lt;Key&nbsp;Details&gt;</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">APIs&nbsp;Affected:&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[aliexpress.ds.order.create]&nbsp;</strong><span style=\"color: rgb(0, 0, 0);\">and</span><strong style=\"color: rgb(0, 0, 0);\">&nbsp;[aliexpress.trade.buy.placeorder]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">Validation&nbsp;Rule&nbsp;for&nbsp;the&nbsp;following&nbsp;Key&nbsp;Fields&nbsp;:&nbsp;</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">1.&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[full_name]</strong><span style=\"color: rgb(0, 0, 0);\">&nbsp;&amp;</span><strong style=\"color: rgb(0, 0, 0);\">&nbsp;[contact_person]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Ensure&nbsp;fields&nbsp;contain&nbsp;at&nbsp;least&nbsp;one&nbsp;English&nbsp;space.&nbsp;The&nbsp;part&nbsp;before&nbsp;the&nbsp;space&nbsp;will&nbsp;be&nbsp;treated&nbsp;as&nbsp;the&nbsp;First&nbsp;Name,&nbsp;and&nbsp;the&nbsp;part&nbsp;after&nbsp;as&nbsp;the&nbsp;Last&nbsp;Name.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Allowed&nbsp;Characters:&nbsp;ASCII&nbsp;(0-127),&nbsp;Arabic&nbsp;characters&nbsp;(0600-06FF,&nbsp;0750-077F,&nbsp;FB50-FDFF,&nbsp;FE70-FEFF),&nbsp;numbers,&nbsp;and&nbsp;other&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Length:&nbsp;2–128&nbsp;characters</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">2.&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[phone_country]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Allowed&nbsp;Characters:&nbsp;Numbers&nbsp;(0-9),&nbsp;spaces,&nbsp;plus&nbsp;sign&nbsp;(+),&nbsp;parentheses&nbsp;((&nbsp;)),&nbsp;hyphens&nbsp;(-),&nbsp;and&nbsp;forward&nbsp;slashes&nbsp;(/).</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Length:&nbsp;1–8&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">3.</span><strong style=\"color: rgb(0, 0, 0);\">&nbsp;[mobile_no]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Format:&nbsp;Numbers&nbsp;(0-9)&nbsp;and&nbsp;hyphens&nbsp;(-).</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Validation:&nbsp;Must&nbsp;be&nbsp;a&nbsp;9-digit&nbsp;number&nbsp;starting&nbsp;with&nbsp;5.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">4.&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[province]&nbsp;&amp;&nbsp;[city]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Allowed&nbsp;Characters:&nbsp;ASCII&nbsp;(0-127),&nbsp;Arabic&nbsp;characters&nbsp;(0600-06FF,&nbsp;0750-077F,&nbsp;FB50-FDFF,&nbsp;FE70-FEFF),&nbsp;numbers,&nbsp;and&nbsp;other&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Length:&nbsp;2–64&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">5.&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[zip]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Allowed&nbsp;Characters:&nbsp;Numbers&nbsp;(0-9),&nbsp;spaces,&nbsp;and&nbsp;hyphens&nbsp;(-).</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Length:&nbsp;1–10&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">6.&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[address]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Allowed&nbsp;Characters:&nbsp;ASCII&nbsp;(0-127),&nbsp;Arabic&nbsp;characters&nbsp;(0600-06FF,&nbsp;0750-077F,&nbsp;FB50-FDFF,&nbsp;FE70-FEFF),&nbsp;numbers,&nbsp;and&nbsp;other&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Length:&nbsp;5–256&nbsp;characters.</span></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">7.&nbsp;</span><strong style=\"color: rgb(0, 0, 0);\">[address2]</strong></p><p class=\"ql-indent-1\"><span style=\"color: rgb(0, 0, 0);\">ꔷ&nbsp;Allowed&nbsp;Characters:&nbsp;ASCII&nbsp;(0-127),&nbsp;Arabic&nbsp;characters&nbsp;(0600-06FF,&nbsp;0750-077F,&nbsp;FB50-FDFF,&nbsp;FE70-FEFF),&nbsp;numbers,&nbsp;and&nbsp;other&nbsp;characters.</span></p><p><br></p><h2>Apr  07th 2025</h2><p class=\"ql-indent-1\"><strong>【Stricter Validation Rules for [city] Field in Brazil】</strong></p><p class=\"ql-indent-1\">Starting April 10, 2025, the platform will enforce <strong>[zip] </strong>field validation for Brazil-bound orders, as required by Brazilian customs. Orders with incorrect information will fail.</p><p class=\"ql-indent-1\">&lt;Key Details&gt;</p><p class=\"ql-indent-1\">1. APIs Affected: <strong>[aliexpress.ds.order.create]</strong> and <strong>[aliexpress.trade.buy.placeorder]</strong></p><p class=\"ql-indent-1\">2. Fields Affected: <strong>[city]&nbsp;</strong></p><p class=\"ql-indent-1\">3. Validation Rule: The <strong>[city]&nbsp;</strong>field must contain the actual delivery city of the order, passing the value&nbsp;<strong>[Other]</strong>&nbsp;in the<strong>&nbsp;[city]&nbsp;</strong>field will result in order placement failure.</p><h2>Mar 19th 2025</h2><p class=\"ql-indent-1\"><strong>【Stricter Validation Rules for Order Address Fields in Brazil】</strong></p><p class=\"ql-indent-1\">Dear Partners,</p><p class=\"ql-indent-1\">Starting March 25, 2025, the platform will enforce [zip] and [province] validation for Brazil-bound orders, as required by Brazilian customs. Orders with incorrect information will fail.</p><p class=\"ql-indent-1\">&lt;Key Details&gt;</p><p class=\"ql-indent-1\">1. APIs Affected: [aliexpress.ds.order.create]</p><p class=\"ql-indent-1\">2.&nbsp;Fields Affected: [zip] and [province]</p><h2>Feb 11th 2025</h2><p class=\"ql-indent-1\"><strong>【Mandatory CPF &amp; Full Name Validation for Brazil Orders】</strong></p><p class=\"ql-indent-1\">Effective Date: February 12, 2025</p><p class=\"ql-indent-1\">To comply with Brazilian customs requirements, the platform will enforce strict validation of the recipient's <strong>[full_name] </strong>and <strong>[cpf]</strong> for orders shipped to <strong>Brazil</strong>. Orders with inaccurate information will fail.</p><p class=\"ql-indent-1\">1.<strong> APIs Affected:&nbsp;</strong></p><p class=\"ql-indent-1\">• [aliexpress.ds.order.create]</p><p class=\"ql-indent-1\">• [aliexpress.trade.buy.placeorder]</p><p class=\"ql-indent-1\">2. <strong>Validation Rules:</strong></p><p class=\"ql-indent-1\">• The platform's validation rules for <strong>[full_name]</strong> and <strong>[cpf] </strong>will align with the Brazilian government's official standards.</p><p class=\"ql-indent-1\">• Reference: https://servicos.receita.fazenda.gov.br/servicos/cpf/consultasituacao/ConsultaPublica.asp</p><h2>Jan 02th 2025</h2><p class=\"ql-indent-1\">    To enhance the order placement experience for users on our platform, we are implementing revisions to the validation rules for orders shipped to the United States, specifically for the fields of <strong>[Name] </strong>and <strong>[Address]</strong>. Please ensure that all necessary adjustments are completed by January 15, 2025, to avoid order placement disruptions.</p><p class=\"ql-indent-1\"> The affected APIs are: <strong>[aliexpress.trade.buy.placeorder]</strong> and <strong>[aliexpress.ds.order.create]</strong>.</p><p class=\"ql-indent-1\"> The specific validation rules are as follows:</p><ol><li data-list=\"bullet\" class=\"ql-indent-1\"><span class=\"ql-ui\" contenteditable=\"false\"></span> 1.1When invoking the aforementioned APIs, ensure that the fields <strong>[contact_person] </strong>and <strong>[full_name] </strong>contain at least one English space. The system will utilize this space to identify the first name and last name.</li><li data-list=\"bullet\" class=\"ql-indent-1\"><span class=\"ql-ui\" contenteditable=\"false\"></span>1.2 The length of the <strong>[contact_person] </strong>and [full_name] fields must be between 2 and 32 characters.</li><li data-list=\"bullet\" class=\"ql-indent-1\"><span class=\"ql-ui\" contenteditable=\"false\"></span>1.3 When invoking the aforementioned APIs, ensure the <strong>[address] </strong>field has a length of 5 to 35 characters.</li></ol><p class=\"ql-indent-1\">We appreciate your prompt attention to these changes to ensure a smooth transition.</p><h2>Dec 31th 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>We have switched search engine which supports aliexpress.ds.text.search and aliexpress.ds.feed.itemids.get endpoints. After the switch, the effective delay of itemids.get API would be reduced to one day. However, the search filters for key ship_line、nday_profit、comments、score would be no longer available.<span style=\"color: rgb(255, 255, 255);\">Happy new year ：）</span></li></ol><h2>Dec 26th 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(0, 0, 0);\">Add \"selectionName\" in aliexpress.ds.text.search API param, which can specify particular selection you want to search within.</span></li></ol><h2>Dec  5th,2024</h2><p>\tTo improve customs clearance success rates for shipments to <strong>Australia</strong> and<strong> New Zealand</strong>, we are updating the validation rules for the [full_name] field in orders destined for these countries. These changes will take effect on December 5th. Non-compliant orders will be blocked, leading to order placement failure.</p><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Validation Field: When using the <strong>[aliexpress.trade.buy.placeorder]</strong> or <strong>[aliexpress.ds.order.create] </strong>interfaces, ensure the [full_name] field is properly formatted.</li></ol><p>\t\tThe [full_name] field must contain an English space separating the first name and last name.</p><p><br></p><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span>The [full_name] field must not be empty.</li></ol><p><br></p><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span>The length must be between 2 and 128 characters.</li></ol><p><br></p><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Only English letters (A-Z) are allowed.</li></ol><h2>Nov 18th,2024</h2><p>\t<strong>Choice item Free Shipping: </strong>Choice item Free Shipping is now available when placing orders via the API. </p><p><br></p><p>When the products in the order meet the conditions for free shipping, it will be automatically applied without manual selection. After a successful order, you can get the specific discount amount through the<strong> [shipping_discount_fee]</strong> field in <strong>[aliexpress.trade.ds.order.get]</strong></p><p><br></p><p>Before placing an order, you can use [aliexpress.ds.freight.query] to check whether the current product can qualify for the free shipping promotion and the threshold amount for free shipping. When the value of [mayHavePFS] is Y, it indicates that the product can qualify for the free shipping promotion on the current route. You can check the specific free shipping threshold for the product on that route through the [free_shipping_threshold] field, for example, if the product price exceeds $10, it can enjoy free shipping.</p><p><br></p><p><strong>Business dropshipping price：</strong></p><p><br></p><p>The dropshipping pricing for business has been fully upgraded for business customers, offering dropshipping prices that are cheaper than retail prices. If you would like to obtain a detailed product list for Category B tiered pricing, please contact our business operations team at: <a href=\"mailto:ae_ds_supporter_team@aliexpress.com\" rel=\"noopener noreferrer\" target=\"_blank\">ae_ds_supporter_team@aliexpress.com</a>.</p><p><br></p><p>here are details for get the price:</p><p><br></p><p><strong>Product Query</strong>: <strong>aliexpress.ds.product.get</strong></p><p>Customers do not need to understand the promotion logic and can still use [offer_sale_price] as the purchase price for a single item. If multiple items are purchased at once and reach the [min_quantity] in the [wholesale price], you can refer to the [wholesale_price] as the purchase price.</p><p><br></p><p><strong>Order Interface</strong>: <strong>aliexpress.ds.order.create</strong></p><p>No changes have been made. After placing an order, the applicable marketing activities will be calculated, and the final transaction price returned by the order interface will be used.</p><h2>Nov 15th,2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Fixed the issue of not being able to obtain product videos \"media_url\" [aliexpress.ds.product.get].</li></ol><h2>Oct  17th,2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>\tStarting October 22, 2024, for orders with a Spanish delivery address, the recipient's phone number must be exactly 9 digits. Orders with phone numbers not exactly 9 digits long will fail.Therefore, we kindly request that your platform implement the corresponding validation mechanism for phone number digit count before the aforementioned date, ensuring that all orders with a Spanish delivery address adhere strictly to the requirement of a 9-digit recipient phone number. (aliexpress.ds.order.create &amp; aliexpress.trade.buy.placeorder)</li></ol><h2>Oct  09th,2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>\tAdd \"remove_personal_benefit\", in aliexpress.ds.product.get API param. If you carry this param and set it to true, you would get price without any crowd type promotion.</li></ol><h2>Sep 19th, 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>\tAdd \"limit_strategy\", in aliexpress.ds.product.get API, which indicates the product promotion limit strategy. \"create_order_fail\" means if your account have reached the promotion amount limit, you can not place order anymore. Meanwhile, \"back_to_normal_price\" or null means you can still place order with normal price after that.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>    Add \"pay_timeout_second\" in aliexpress.ds.trade.order.get, which means how long the order will be expired and canceled after the order is created. The number is in seconds. For example, if you get the value of 86400, it means that the order will be canceled in 1 day if you don't pay it</li></ol><h2>Sep 18th, 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Add \"buy_amount_limit_set_by_promotion\", in aliexpress.ds.product.get API. Which indicates the max limit amount of promotion.</li></ol><p><br></p><h2>Agu 30th, 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Release text search API to support keyword searching of products</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Release membership benefit query API for getting your membership benefit profile </li></ol><h2><br></h2><h2>Agu 27th, 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Fixed Order WebHook, document for order webhook: https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.43c059b2yAL3XN&amp;nodeId=27493&amp;docId=118729#/?docId=1679</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Release API to query if a buyer can pay through API</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Fixed some inventory bug in aliexpress.ds.product.get</li></ol><p><br></p><h2>Agu 13th, 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Add \"price_include_tax\", in aliexpress.ds.product.get API. Which indicates if the current price has include the tax.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Add \"wholesale_price_tiers\" to present price tiers:</li><li data-list=\"bullet\" class=\"ql-indent-1\"><span class=\"ql-ui\" contenteditable=\"false\"></span>min_quantity: for the threshold </li><li data-list=\"bullet\" class=\"ql-indent-1\"><span class=\"ql-ui\" contenteditable=\"false\"></span>wholesale_price: for the price if you can meet the threshold</li><li data-list=\"bullet\" class=\"ql-indent-1\"><span class=\"ql-ui\" contenteditable=\"false\"></span>discount</li></ol><h2><br></h2><h2>Aug 8th, 2024</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Fix bugs in aliexpress.ds.freight.query, to return accurate available delivery method, freight fee, freight days, and available stock</li></ol>",
    "cnTags": [],
    "cnTitle": "",
    "gmtModified": 1775494521000,
    "author": "晨恺",
    "cnContent": "",
    "gmtCreate": 1723174101000,
    "enTags": [],
    "parentId": 301,
    "enTitle": "Changelog For DropShip API",
    "id": 1669,
    "lastModified": "2026-04-07 00:55:21",
    "views": 5468
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
