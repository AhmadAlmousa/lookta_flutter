# How to use API Pay

- Doc ID: `1640`
- Category path: Open Platform / DropShippers API Developer / FAQ
- Latest update: 2025-02-12 10:34:44
- View count at download: 6907
- Author: WB01227502
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1640

# Active you PayPal account to AE

## whitelist your appKey

 If you need to enable the automatic payment function, please provide the following information and send it to the DS business team. We will review and enable the automatic payment whitelist for you.

**ds-api@aliexpress.com**

account:

1. Your Key Markets
2.  Your AliExpress BuyerAccount used for API payment；
3.  Your PayPal Account used for API payment（bind to AliExpress）；
4. Your User ID (AliExpress)
5. Your Login ID (AliExpress)

**After you have activated the automatic payment whitelist, please visit here to activate it. [Link] ( https://inbusiness.aliexpress.com/app/super-buyer/want-shop/autoPay)**

![image.png](https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491644250-046335a6-9f6c-44da-8f09-5f6a2c4d0458.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0)

Click on "Apply"

# Agreement

![image.png](https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491667918-81e1117c-3edd-4e86-be84-f5f086435e5a.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0)

![image.png](https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491683108-eca1333f-fecd-4bab-ba21-18d84f11fe4f.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0)

![image.png](https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491692828-7bfb2f37-b76d-46df-b365-a5b3ac07c79e.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0)

![image.png](https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491700782-ef0416be-86c9-4286-91d2-d3059554b818.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0)

After you active it, the status will be displayed as:

![image.png](https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491729020-ac3104ba-3e6b-4db3-bde7-9b624126e854.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0)

# Supported Currency

"USD"

## Supported Countries

| Country | CountryName |
| --- | --- |
| NO | Norway |
| DE | Germany |
| BE | Belgium |
| PT | Portugal |
| JP | Japan |
| DK | Denmark |
| LT | Lithuania |
| LU | Luxembourg |
| LV | Latvia |
| FR | France |
| NZ | New Zealand |
| HU | Hungary |
| BR | Brazil |
| SE | Sweden |
| UK | United Kingdom |
| IE | Ireland |
| CA | Canada |
| US | United States of America |
| EE | Estonia |
| IL | Israel |
| AE | United Arab Emirates |
| CH | Switzerland |
| IS | Iceland |
| IT | Italy |
| MX | Mexico |
| ES | Spain |
| AT | Austria |
| AU | Australia |
| NL | Netherlands |
| GB | United Kingdom of Great Britain and Northern Ireland |

#

# Place Order and Pay in DS API

API document:

https://openservice.aliexpress.com/doc/api.htm#/api?cid=21038&path=aliexpress.ds.order.create&methodType=GET/POST (https://openservice.aliexpress.com/doc/api.htm#/api?cid=21038&path=aliexpress.ds.order.create&methodType=GET/POST)

Set ds_extend_request as:

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL{ "payment": { "pay_currency": "USD", "try_to_pay": true } }

1. if try_to_pay == false, we will not try to pay your orders.
2. please leave pay_currency as USD, in the future, we will try to support all currency that can be used in PayPal

# Error

There are 2 steps in our API, step 1 to create order for you, step 2 pay those orders that newly created.

If create order fail, you will get original faild info

if order create successfully, but pay faild. You will get status: success, orderId list, but error msg that tell you payment faild reasons.

Example of order created but payment fail:

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL{"aliexpress_ds _order_create _response": {"result": {"error_msg": "OrderCreated, autoPay fail:APIPayFail","is_ success": true,"order_list": {"number": [8190439416163295]}}}}


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<h1><span style=\"font-size: 28px;\">Active you PayPal account to AE</span></h1><h2><span style=\"font-size: 24px;\">whitelist your appKey</span></h2><p><br></p><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\"> If you need to enable the automatic payment function, please provide the following information and send it to the DS business team. We will review and enable the automatic payment whitelist for you.</span></p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-2\"><strong style=\"background-color: rgb(187, 187, 187); font-size: 18px; color: rgb(0, 0, 0);\">ds-api@aliexpress.com</strong></p><p class=\"ql-indent-2\"><br></p><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\">account:</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Your Key Markets</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\"> Your AliExpress BuyerAccount used for API payment；</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\"> Your PayPal Account used for API payment（bind to AliExpress）；</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Your User ID (AliExpress)</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Your Login ID (AliExpress)</span></li></ol><p><strong style=\"font-size: 16px;\">After you have activated the automatic payment whitelist, please visit here to activate it. <a href=\" https://inbusiness.aliexpress.com/app/super-buyer/want-shop/autoPay\" rel=\"noopener noreferrer\" target=\"_blank\">[Link]</a></strong></p><p><br></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491644250-046335a6-9f6c-44da-8f09-5f6a2c4d0458.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0\" alt=\"image.png\"></p><p><span style=\"font-size: 16px;\">Click on \"Apply\"</span></p><h1><span style=\"font-size: 28px;\">Agreement</span></h1><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491667918-81e1117c-3edd-4e86-be84-f5f086435e5a.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0\" alt=\"image.png\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491683108-eca1333f-fecd-4bab-ba21-18d84f11fe4f.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0\" alt=\"image.png\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491692828-7bfb2f37-b76d-46df-b365-a5b3ac07c79e.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0\" alt=\"image.png\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491700782-ef0416be-86c9-4286-91d2-d3059554b818.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0\" alt=\"image.png\"></p><p><span style=\"font-size: 16px;\">After you active it, the status will be displayed as:</span></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2024/png/321763/1719491729020-ac3104ba-3e6b-4db3-bde7-9b624126e854.png?x-oss-process=image%2Fformat%2Cwebp%2Fresize%2Cw_1500%2Climit_0\" alt=\"image.png\"></p><h1>Supported Currency</h1><p><span style=\"font-size: 18px;\">\"USD\"</span></p><h2>Supported Countries</h2><p><br></p><div class=\"quill-better-table-wrapper\"><table class=\"quill-better-table\" style=\"width: 487px;\"><colgroup><col width=\"75\"><col width=\"412\"></colgroup><tbody><tr data-row=\"1\"><td data-row=\"1\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"1\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">Country</p></td><td data-row=\"1\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"1\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\"> CountryName</p></td></tr><tr data-row=\"2\"><td data-row=\"2\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"2\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">NO</p></td><td data-row=\"2\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"2\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Norway</p></td></tr><tr data-row=\"3\"><td data-row=\"3\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"3\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">DE</p></td><td data-row=\"3\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"3\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Germany</p></td></tr><tr data-row=\"4\"><td data-row=\"4\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"4\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">BE</p></td><td data-row=\"4\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"4\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Belgium</p></td></tr><tr data-row=\"5\"><td data-row=\"5\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"5\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">PT</p></td><td data-row=\"5\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"5\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Portugal</p></td></tr><tr data-row=\"6\"><td data-row=\"6\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"6\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">JP</p></td><td data-row=\"6\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"6\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Japan</p></td></tr><tr data-row=\"7\"><td data-row=\"7\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"7\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">DK</p></td><td data-row=\"7\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"7\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Denmark</p></td></tr><tr data-row=\"8\"><td data-row=\"8\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"8\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">LT</p></td><td data-row=\"8\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"8\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Lithuania</p></td></tr><tr data-row=\"9\"><td data-row=\"9\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"9\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">LU</p></td><td data-row=\"9\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"9\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Luxembourg</p></td></tr><tr data-row=\"10\"><td data-row=\"10\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"10\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">LV</p></td><td data-row=\"10\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"10\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Latvia</p></td></tr><tr data-row=\"11\"><td data-row=\"11\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"11\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">FR</p></td><td data-row=\"11\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"11\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">France</p></td></tr><tr data-row=\"12\"><td data-row=\"12\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"12\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">NZ</p></td><td data-row=\"12\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"12\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">New Zealand</p></td></tr><tr data-row=\"13\"><td data-row=\"13\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"13\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">HU</p></td><td data-row=\"13\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"13\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Hungary</p></td></tr><tr data-row=\"14\"><td data-row=\"14\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"14\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">BR</p></td><td data-row=\"14\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"14\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Brazil</p></td></tr><tr data-row=\"15\"><td data-row=\"15\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"15\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">SE</p></td><td data-row=\"15\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"15\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Sweden</p></td></tr><tr data-row=\"16\"><td data-row=\"16\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"16\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">UK</p></td><td data-row=\"16\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"16\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">United Kingdom</p></td></tr><tr data-row=\"17\"><td data-row=\"17\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"17\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">IE</p></td><td data-row=\"17\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"17\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Ireland</p></td></tr><tr data-row=\"18\"><td data-row=\"18\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"18\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">CA</p></td><td data-row=\"18\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"18\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Canada</p></td></tr><tr data-row=\"19\"><td data-row=\"19\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"19\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">US</p></td><td data-row=\"19\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"19\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">United States of America</p></td></tr><tr data-row=\"20\"><td data-row=\"20\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"20\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">EE</p></td><td data-row=\"20\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"20\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Estonia</p></td></tr><tr data-row=\"21\"><td data-row=\"21\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"21\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">IL</p></td><td data-row=\"21\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"21\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Israel</p></td></tr><tr data-row=\"22\"><td data-row=\"22\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"22\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">AE</p></td><td data-row=\"22\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"22\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">United Arab Emirates</p></td></tr><tr data-row=\"23\"><td data-row=\"23\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"23\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">CH</p></td><td data-row=\"23\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"23\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Switzerland</p></td></tr><tr data-row=\"24\"><td data-row=\"24\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"24\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">IS</p></td><td data-row=\"24\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"24\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Iceland</p></td></tr><tr data-row=\"25\"><td data-row=\"25\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"25\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">IT</p></td><td data-row=\"25\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"25\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Italy</p></td></tr><tr data-row=\"26\"><td data-row=\"26\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"26\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">MX</p></td><td data-row=\"26\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"26\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Mexico</p></td></tr><tr data-row=\"27\"><td data-row=\"27\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"27\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">ES</p></td><td data-row=\"27\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"27\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Spain</p></td></tr><tr data-row=\"28\"><td data-row=\"28\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"28\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">AT</p></td><td data-row=\"28\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"28\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Austria</p></td></tr><tr data-row=\"29\"><td data-row=\"29\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"29\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">AU</p></td><td data-row=\"29\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"29\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Australia</p></td></tr><tr data-row=\"30\"><td data-row=\"30\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"30\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">NL</p></td><td data-row=\"30\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"30\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">Netherlands</p></td></tr><tr data-row=\"31\"><td data-row=\"31\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"31\" data-cell=\"1\" data-rowspan=\"1\" data-colspan=\"1\">GB</p></td><td data-row=\"31\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"31\" data-cell=\"2\" data-rowspan=\"1\" data-colspan=\"1\">United Kingdom of Great Britain and Northern Ireland</p></td></tr></tbody></table></div><p><br></p><h1><br></h1><h1><span style=\"font-size: 28px;\">Place Order and Pay in DS API</span></h1><p><span style=\"font-size: 16px;\">API document: </span></p><p><a href=\"https://openservice.aliexpress.com/doc/api.htm#/api?cid=21038&amp;path=aliexpress.ds.order.create&amp;methodType=GET/POST\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 16px;\">https://openservice.aliexpress.com/doc/api.htm#/api?cid=21038&amp;path=aliexpress.ds.order.create&amp;methodType=GET/POST</a></p><p><span style=\"font-size: 16px;\">Set </span><span style=\"font-size: 16px; color: rgb(59, 60, 59);\">ds_extend_request as:</span></p><p><br></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"java\">{ <span class=\"ql-token hljs-string\">\"payment\": { \"pay_currency\": \"USD\", \"try_to_pay\": true } }</span></div></div><p><br></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">if try_to_pay == false, we will not try to pay your orders.</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">please leave pay_currency as USD, in the future, we will try to support all currency that can be used in PayPal</span></li></ol><p><br></p><p><br></p><h1><span style=\"font-size: 28px;\">Error</span></h1><p><span style=\"font-size: 16px;\">There are 2 steps in our API, step 1 to create order for you, step 2 pay those orders that newly created.</span></p><p><span style=\"font-size: 16px;\">If create order fail, you will get original faild info</span></p><p><span style=\"font-size: 16px;\">if order create successfully, but pay faild. You will get status: success, orderId list, but error msg that tell you payment faild reasons.</span></p><p><span style=\"font-size: 16px;\">Example of order created but payment fail:</span></p><p><br></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"java\">{</div><div class=\"ql-code-block ql-indent-1\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"aliexpress_ds _order_create _response\": {</span></div><div class=\"ql-code-block ql-indent-2\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"result\": {</span></div><div class=\"ql-code-block ql-indent-3\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"error_msg\": \"OrderCreated, autoPay fail:APIPayFail\",</span></div><div class=\"ql-code-block ql-indent-3\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"is_ success\": true,</span></div><div class=\"ql-code-block ql-indent-3\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"order_list\": {</span></div><div class=\"ql-code-block ql-indent-4\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"number\": [8190439416163295]</span></div><div class=\"ql-code-block ql-indent-3\" data-language=\"java\">}</div><div class=\"ql-code-block ql-indent-2\" data-language=\"java\">}</div><div class=\"ql-code-block ql-indent-1\" data-language=\"java\">}</div><div class=\"ql-code-block\" data-language=\"java\">}</div></div><p><br></p>",
    "cnTags": [],
    "cnTitle": "How to use API Pay",
    "gmtModified": 1739327684000,
    "author": "WB01227502",
    "cnContent": "",
    "gmtCreate": 1719554972000,
    "enTags": [],
    "parentId": 312,
    "enTitle": "How to use API Pay",
    "id": 1640,
    "lastModified": "2025-02-12 10:34:44",
    "views": 6907
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
