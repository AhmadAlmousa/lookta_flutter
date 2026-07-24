# Place order error

- Doc ID: `1775`
- Category path: Open Platform / DropShippers API Developer / FAQ
- Latest update: 2025-02-11 10:55:18
- View count at download: 1529
- Author: WB01227502
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1775

# Applicable APIs

`aliexpress.trade.buy.placeorder`

`aliexpress.ds.order.create`

# Applicable error code

`"error_code": "B_DROPSHIPPER_DELIVERY_ADDRESS_VALIDATE_FAIL"`

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL"error_msg": "Please select a State/Province/County","error_msg": "Please enter a City",

# Check steps

1. Check that your `"country"` field is correct. It should be a two-letter country code. Please refer to: Country Code Documentation (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.456459b2MAmd59&nodeId=27493&docId=118729#/?docId=1604)
2. Demo：`"country": "US",`
3. Check that your `"zip"` field is legal. It should be the corresponding zipcode of the country.
4. Demo：`"zip": "08360",`
5. Check if your `"province"` & `"city"` are correct. You can use the API: aliexpress.ds.address.get to get all available province/city information for a given country. Please refer to: API Document (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.456459b2MAmd59&nodeId=27493&docId=118729#/?docId=1599)
6. Demo：`"province": "New Jersey","city": "Vineland",`

# Verify Address

You can use the address filling form on the AliExpress order page to verify whether your address is correct. If you can confirm, it means your address is available and can be used as an input parameter. Link (https://www.aliexpress.com/p/trade/confirm.html?objectId=1005006454451334&from=aliexpress&countryCode=US&shippingCompany=CAINIAO_STANDARD&provinceCode=922865760000000000&cityCode=922865765760000000&aeOrderFrom=main_detail&skuAttr=200000795%3A193%23no%20switch%3B249%3A200006305%234w%28max100w%29&skuId=12000037255569170&skucustomAttr=&quantity=1&spm=a2g0o.detail.0.0&curPageLogUid=1738898297502_0sA2qR&pdpBuyParams=%7B%22pdpBusinessMode%22%3A%22wholesale%22%7D&addressId=4100198298419&gatewayAdapt=4itemAdapt)

Step1:Select your country

![image](https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1738910811122-fd26300f-5a28-42ff-a476-f33d92c5a380.png)

Step2:Enter your address or zipcode.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1738911055809-fe3405bf-7fee-4101-881b-c86bb7c81143.png)

Step3:Compare the correct address of the page automatically loaded

![image](https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1738911224329-4339b396-63da-4745-88bb-f7645e0dd94e.png)

Step4:Finish your address parameter

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL"country": "US","zip": "08360","province": "New Jersey","city": "Vineland",

# Develop

You can also use browser tools to capture elements on the page to ensure the accuracy of the province & city results you input. Please refer to the image below.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1739241129201-08d8d9db-500d-4526-9d4e-b467dc2a4b50.png)


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<h1><span style=\"font-size: 28px;\">Applicable APIs</span></h1><p><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">aliexpress.trade.buy.placeorder</code></p><p><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">aliexpress.ds.order.create</code></p><h1><span style=\"font-size: 28px;\">Applicable error code</span></h1><p><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"error_code\": \"B_DROPSHIPPER_DELIVERY_ADDRESS_VALIDATE_FAIL\"</code></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"error_msg\"</span>: <span class=\"ql-token hljs-string\">\"Please select a State/Province/County\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"error_msg\"</span>: <span class=\"ql-token hljs-string\">\"Please enter a City\"</span>,</div></div><h1><span style=\"font-size: 28px;\">Check steps</span></h1><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Check that your </span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"country\"</code><span style=\"font-size: 16px;\"> field is correct. It should be a two-letter country code. Please refer to: </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.456459b2MAmd59&amp;nodeId=27493&amp;docId=118729#/?docId=1604\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 16px;\">Country Code Documentation</a></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Demo：</span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"country\": \"US\",</code></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Check that your </span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"zip\"</code><span style=\"font-size: 16px;\"> field is legal. It should be the corresponding zipcode of the country.</span></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Demo：</span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"zip\": \"08360\",</code></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Check if your </span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"province\"</code><span style=\"font-size: 16px;\"> &amp; </span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"city\"</code><span style=\"font-size: 16px;\"> are correct. You can use the API: aliexpress.ds.address.get to get all available province/city information for a given country. Please refer to: </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.456459b2MAmd59&amp;nodeId=27493&amp;docId=118729#/?docId=1599\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 16px;\">API Document</a></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 16px;\">Demo：</span><code style=\"background-color: rgba(0, 0, 0, 0.06); font-size: 16px;\">\"province\": \"New Jersey\",\"city\": \"Vineland\",</code></li></ol><h1><span style=\"font-size: 28px;\">Verify Address</span></h1><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\">You can use the address filling form on the AliExpress order page to verify whether your address is correct. If you can confirm, it means your address is available and can be used as an input parameter. </span><a href=\"https://www.aliexpress.com/p/trade/confirm.html?objectId=1005006454451334&amp;from=aliexpress&amp;countryCode=US&amp;shippingCompany=CAINIAO_STANDARD&amp;provinceCode=922865760000000000&amp;cityCode=922865765760000000&amp;aeOrderFrom=main_detail&amp;skuAttr=200000795%3A193%23no%20switch%3B249%3A200006305%234w%28max100w%29&amp;skuId=12000037255569170&amp;skucustomAttr=&amp;quantity=1&amp;spm=a2g0o.detail.0.0&amp;curPageLogUid=1738898297502_0sA2qR&amp;pdpBuyParams=%7B%22pdpBusinessMode%22%3A%22wholesale%22%7D&amp;addressId=4100198298419&amp;gatewayAdapt=4itemAdapt\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 16px;\">Link</a><span style=\"font-size: 16px;\"> </span></p><p class=\"ql-indent-1\"><br></p><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\">Step1:Select your country</span></p><p class=\"ql-indent-1\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1738910811122-fd26300f-5a28-42ff-a476-f33d92c5a380.png\" width=\"577\"></p><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\">Step2:Enter your address or zipcode.</span></p><p class=\"ql-indent-1\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1738911055809-fe3405bf-7fee-4101-881b-c86bb7c81143.png\" width=\"571\"></p><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\">Step3:Compare the correct address of the page automatically loaded</span></p><p class=\"ql-indent-1\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1738911224329-4339b396-63da-4745-88bb-f7645e0dd94e.png\" width=\"565\"></p><p class=\"ql-indent-1\"><span style=\"font-size: 16px;\">Step4:Finish your address parameter</span></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"country\"</span>: <span class=\"ql-token hljs-string\">\"US\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"zip\"</span>: <span class=\"ql-token hljs-string\">\"08360\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"province\"</span>: <span class=\"ql-token hljs-string\">\"New Jersey\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"city\"</span>: <span class=\"ql-token hljs-string\">\"Vineland\"</span>,</div></div><h1><span style=\"font-size: 28px;\">Develop</span></h1><p><span style=\"font-size: 16px; color: rgb(51, 51, 51);\">You can also use browser tools to capture elements on the page to ensure the accuracy of the province &amp; city results you input. Please refer to the image below.</span></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2025/png/35656464/1739241129201-08d8d9db-500d-4526-9d4e-b467dc2a4b50.png\" width=\"619\"></p>",
    "cnTags": [],
    "cnTitle": "Place order error",
    "gmtModified": 1739242518000,
    "author": "WB01227502",
    "cnContent": "",
    "gmtCreate": 1738912800000,
    "enTags": [],
    "parentId": 312,
    "enTitle": "Place order error",
    "id": 1775,
    "lastModified": "2025-02-11 10:55:18",
    "views": 1529
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
