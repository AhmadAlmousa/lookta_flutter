# Operate products in batch action

- Doc ID: `1757`
- Category path: Open Platform / Overseas Developers / Business API guide(Important) / Product Management
- Latest update: 2024-12-17 15:53:24
- View count at download: 1777
- Author: 伊忱
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1757

# **Operate products with batch api**

![image](https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-12-17 15.51.04_1734421875116__Tbv3.png)

## **API List**

| API | Link |
| --- | --- |
| aliexpress.solution.product.list.get | https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&path=aliexpress.solution.product.list.get&methodType=GET/POST |
| aliexpress.solution.product.info.get | https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&path=aliexpress.solution.product.info.get&methodType=GET/POST |
| aliexpress.solution.batch.product.price.update | https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&path=aliexpress.solution.batch.product.price.update&methodType=GET/POST |
| aliexpress.solution.batch.product.delete | https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&path=aliexpress.solution.batch.product.delete&methodType=GET/POST |
| aliexpress.solution.batch.product.inventory.update | https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&path=aliexpress.solution.batch.product.inventory.update&methodType=GET/POST |

### **Request Reference:**

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL// update prices{ "product_id": 1005003120048613, "multi_country_price_configuration": { "price_type": "absolute", "country_price_list": [ { "sku_price_by_country_list": [ { "price": "15", "discount_price": "13.99", "sku_code": "abc123" } ], "ship_to_country": "FR" } ] }, "multiple_sku_update_list": [ { "price": "19.99", "discount_price": "14.99", "sku_code": "abc123" } ]}
//update inventory{ "product_id":1005003120048613, "multiple_sku_update_list":[ { "inventory":5, "sku_code":"abc123" } ]}


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<h1><strong style=\"font-size: 24px;\">Operate products with batch api</strong></h1><p><br></p><p><img src=\"https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-12-17 15.51.04_1734421875116__Tbv3.png\"></p><h2><strong>API List</strong></h2><p><br></p><div class=\"quill-better-table-wrapper\"><table class=\"quill-better-table\" style=\"width: 1143px;\"><colgroup><col width=\"284\"><col width=\"859\"></colgroup><tbody><tr data-row=\"row-4tkw\"><td data-row=\"row-4tkw\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-4tkw\" data-cell=\"cell-wl48\" data-rowspan=\"1\" data-colspan=\"1\">API</p></td><td data-row=\"row-4tkw\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-4tkw\" data-cell=\"cell-rxym\" data-rowspan=\"1\" data-colspan=\"1\">Link</p></td></tr><tr data-row=\"row-fqvx\"><td data-row=\"row-fqvx\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-fqvx\" data-cell=\"cell-zcrd\" data-rowspan=\"1\" data-colspan=\"1\">aliexpress.solution.product.list.get</p></td><td data-row=\"row-fqvx\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-fqvx\" data-cell=\"cell-cym8\" data-rowspan=\"1\" data-colspan=\"1\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&amp;path=aliexpress.solution.product.list.get&amp;methodType=GET/POST</p></td></tr><tr data-row=\"row-6fei\"><td data-row=\"row-6fei\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-6fei\" data-cell=\"cell-slgj\" data-rowspan=\"1\" data-colspan=\"1\">aliexpress.solution.product.info.get</p></td><td data-row=\"row-6fei\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-6fei\" data-cell=\"cell-guj5\" data-rowspan=\"1\" data-colspan=\"1\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&amp;path=aliexpress.solution.product.info.get&amp;methodType=GET/POST</p></td></tr><tr data-row=\"row-vd0m\"><td data-row=\"row-vd0m\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-vd0m\" data-cell=\"cell-zsw5\" data-rowspan=\"1\" data-colspan=\"1\">aliexpress.solution.batch.product.price.update</p></td><td data-row=\"row-vd0m\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-vd0m\" data-cell=\"cell-49cm\" data-rowspan=\"1\" data-colspan=\"1\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&amp;path=aliexpress.solution.batch.product.price.update&amp;methodType=GET/POST</p></td></tr><tr data-row=\"row-dblr\"><td data-row=\"row-dblr\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-dblr\" data-cell=\"cell-udq3\" data-rowspan=\"1\" data-colspan=\"1\">aliexpress.solution.batch.product.delete</p></td><td data-row=\"row-dblr\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-dblr\" data-cell=\"cell-yzbj\" data-rowspan=\"1\" data-colspan=\"1\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&amp;path=aliexpress.solution.batch.product.delete&amp;methodType=GET/POST</p></td></tr><tr data-row=\"row-8ld5\"><td data-row=\"row-8ld5\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-8ld5\" data-cell=\"cell-nsxz\" data-rowspan=\"1\" data-colspan=\"1\">aliexpress.solution.batch.product.inventory.update</p></td><td data-row=\"row-8ld5\" rowspan=\"1\" colspan=\"1\"><p class=\"qlbt-cell-line\" data-row=\"row-8ld5\" data-cell=\"cell-dt85\" data-rowspan=\"1\" data-colspan=\"1\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.613b3b531P6afi#/api?cid=20904&amp;path=aliexpress.solution.batch.product.inventory.update&amp;methodType=GET/POST</p></td></tr></tbody></table></div><p><br></p><p><br></p><h3><strong style=\"font-size: 14px;\">Request Reference:</strong></h3><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"plain\">// update prices</div><div class=\"ql-code-block\" data-language=\"plain\">{</div><div class=\"ql-code-block\" data-language=\"json\">  \"product_id\": 1005003120048613,</div><div class=\"ql-code-block\" data-language=\"json\">  \"multi_country_price_configuration\": {</div><div class=\"ql-code-block\" data-language=\"json\">    \"price_type\": \"absolute\",</div><div class=\"ql-code-block\" data-language=\"json\">    \"country_price_list\": [</div><div class=\"ql-code-block\" data-language=\"json\">      {</div><div class=\"ql-code-block\" data-language=\"plain\">        \"sku_price_by_country_list\": [</div><div class=\"ql-code-block\" data-language=\"json\">          {</div><div class=\"ql-code-block\" data-language=\"json\">            \"price\": \"15\",</div><div class=\"ql-code-block\" data-language=\"json\">            \"discount_price\": \"13.99\",</div><div class=\"ql-code-block\" data-language=\"json\">            \"sku_code\": \"abc123\"</div><div class=\"ql-code-block\" data-language=\"json\">          }</div><div class=\"ql-code-block\" data-language=\"json\">        ],</div><div class=\"ql-code-block\" data-language=\"json\">        \"ship_to_country\": \"FR\"</div><div class=\"ql-code-block\" data-language=\"json\">      }</div><div class=\"ql-code-block\" data-language=\"json\">    ]</div><div class=\"ql-code-block\" data-language=\"json\">  },</div><div class=\"ql-code-block\" data-language=\"json\">  \"multiple_sku_update_list\": [</div><div class=\"ql-code-block\" data-language=\"json\">    {</div><div class=\"ql-code-block\" data-language=\"json\">      \"price\": \"19.99\",</div><div class=\"ql-code-block\" data-language=\"json\">      \"discount_price\": \"14.99\",</div><div class=\"ql-code-block\" data-language=\"json\">      \"sku_code\": \"abc123\"</div><div class=\"ql-code-block\" data-language=\"json\">    }</div><div class=\"ql-code-block\" data-language=\"json\">  ]</div><div class=\"ql-code-block\" data-language=\"json\">}</div><div class=\"ql-code-block\" data-language=\"json\"><br></div><div class=\"ql-code-block\" data-language=\"json\">//update inventory</div><div class=\"ql-code-block\" data-language=\"json\">{</div><div class=\"ql-code-block\" data-language=\"json\">    \"product_id\":1005003120048613,</div><div class=\"ql-code-block\" data-language=\"json\">    \"multiple_sku_update_list\":[</div><div class=\"ql-code-block\" data-language=\"json\">        {</div><div class=\"ql-code-block\" data-language=\"json\">            \"inventory\":5,</div><div class=\"ql-code-block\" data-language=\"json\">            \"sku_code\":\"abc123\"</div><div class=\"ql-code-block\" data-language=\"json\">        }</div><div class=\"ql-code-block\" data-language=\"json\">    ]</div><div class=\"ql-code-block\" data-language=\"json\">}</div></div><p><br></p><p><br></p>",
    "cnTags": [],
    "cnTitle": "",
    "gmtModified": 1734422004000,
    "author": "伊忱",
    "cnContent": "",
    "gmtCreate": 1734422004000,
    "enTags": [],
    "parentId": 289,
    "enTitle": "Operate products in batch action",
    "id": 1757,
    "lastModified": "2024-12-17 15:53:24",
    "views": 1777
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
