# Query merchant's profile

- Category: AE-Seller (20895)
- Path: `aliexpress.merchant.profile.get`
- Method: `GET/POST`
- Doc ID: `476`
- Latest update: 2022-03-28 19:57:41
- View count at download: 5476
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20895&path=aliexpress.merchant.profile.get&methodType=GET%2FPOST

## Description

Query merchant's profile, such as the current quantity of goods in the store, settlement currency, etc


## Endpoint Parameters

_None documented._


## Common Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| app_key | String | Yes | Unique app ID issued by AE Open Platform console when you apply for an app category |
| timestamp | String | Yes | The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time |
| access_token | String | Yes | API interface call credentials |
| sign_method | String | Yes | The HMAC hash algorithm you are using to calculate your signature |
| sign | String | Yes | Part of the authentication process that is used for identifying and verifying who is sending a request (click here (https://developers.aliexpress.com/doc.htm?docId=107468&docType=1) for details) |


## Request Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| channel_seller_id | Number | No | channel seller id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| profile | Object | No | 卖家资料 |
| &nbsp;&nbsp;&nbsp;seller_id | Number | No | 卖家sellerId 纯数字 |
| &nbsp;&nbsp;&nbsp;online_store_product_number | String | No | 当前店铺商品数量(在线） |
| &nbsp;&nbsp;&nbsp;auth_store_product_number | String | No | 当前店铺商品数量(审核中） |
| &nbsp;&nbsp;&nbsp;limit_store_product_number | String | No | 店铺最大商品数量限制。 发品前请做好前置校验 ，商家在线和审核中的商品数量加合要小于店铺最大商品数量限制。 limit_store_product_number > online_store_product_number + auth_store_product_number |
| &nbsp;&nbsp;&nbsp;supply_price_tax_type | String | No | SUPPLY_PRICE_WITH_TAX/SUPPLY_PRICE_WITHOUT_TAX |
| &nbsp;&nbsp;&nbsp;country | String | No | 卖家所属国家 |
| &nbsp;&nbsp;&nbsp;quotation_currency | String | No | 卖家可以使用的报价币种 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| isv.invalid-authorization-account | The account which gives the authorization doesn't exist. Please check the authorization account. | Check whether this account is available |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_merchant_profile_get_response": {
 "profile": {
 "country": "CN",
 "limit_store_product_number": "3000",
 "quotation_currency": "USD",
 "supply_price_tax_type": "SUPPLY_PRICE_WITH_TAX",
 "online_store_product_number": "1000",
 "seller_id": "200042360",
 "auth_store_product_number": "12"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "profile": {
 "country": "CN",
 "limit_store_product_number": "3000",
 "quotation_currency": "USD",
 "supply_price_tax_type": "SUPPLY_PRICE_WITH_TAX",
 "online_store_product_number": "1000",
 "seller_id": "200042360",
 "auth_store_product_number": "12"
 },
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "profile",
      "demo": "n/a",
      "required": false,
      "paramType": "4",
      "mappingValue": "result->profile",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "seller_id",
          "demo": "200042360",
          "required": false,
          "paramType": "2",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188362,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "sellerId",
          "parentId": 4188361,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"卖家sellerId 纯数字\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "online_store_product_number",
          "demo": "1000",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188363,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "onlineStoreProductNumber",
          "parentId": 4188361,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"当前店铺商品数量(在线）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "auth_store_product_number",
          "demo": "12",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188364,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "authStoreProductNumber",
          "parentId": 4188361,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"当前店铺商品数量(审核中）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "limit_store_product_number",
          "demo": "3000",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188365,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "limitStoreProductNumber",
          "parentId": 4188361,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"店铺最大商品数量限制。 发品前请做好前置校验 ，商家在线和审核中的商品数量加合要小于店铺最大商品数量限制。 limit_store_product_number > online_store_product_number + auth_store_product_number\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "supply_price_tax_type",
          "demo": "SUPPLY_PRICE_WITH_TAX",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188369,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "supplyPriceTaxType",
          "parentId": 4188361,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"SUPPLY_PRICE_WITH_TAX：含税供货价; SUPPLY_PRICE_WITHOUT_TAX：不含税供货价\"},{\"en_US\":\"SUPPLY_PRICE_WITH_TAX/SUPPLY_PRICE_WITHOUT_TAX\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "country",
          "demo": "CN",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->target->country",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188366,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "country",
          "parentId": 4188361,
          "dataSecurityLevel": "c1",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"卖家所属国家\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "quotation_currency",
          "demo": "USD",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->target->quotation_currency",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4188367,
          "apiId": "303871",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "quotationCurrency",
          "parentId": 4188361,
          "dataSecurityLevel": "c1",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"卖家可以使用的报价币种\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4188361,
      "apiId": "303871",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "target",
      "parentId": 4188357,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.merchant.MerchantProfile",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"卖家资料\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel_seller_id",
      "demo": "12345",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4188368,
      "apiId": "303871",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4188355,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道卖家ID\"},{\"en_US\":\"channel seller id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.profile.get\");\nrequest.addApiParameter(\"channel_seller_id\", \"12345\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.profile.get');\n$request->addApiParam('channel_seller_id','12345');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.profile.get\");\nrequest.AddApiParameter(\"channel_seller_id\", \"12345\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.profile.get')\nrequest.add_api_parameter(\"channel_seller_id\", \"12345\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.profile.get')\nrequest.add_api_param('channel_seller_id', '12345')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.merchant.profile.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814463613' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=12345' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 97,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_merchant_profile_get_response\": {\n    \"profile\": {\n      \"country\": \"CN\",\n      \"limit_store_product_number\": \"3000\",\n      \"quotation_currency\": \"USD\",\n      \"supply_price_tax_type\": \"SUPPLY_PRICE_WITH_TAX\",\n      \"online_store_product_number\": \"1000\",\n      \"seller_id\": \"200042360\",\n      \"auth_store_product_number\": \"12\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"profile\": {\n    \"country\": \"CN\",\n    \"limit_store_product_number\": \"3000\",\n    \"quotation_currency\": \"USD\",\n    \"supply_price_tax_type\": \"SUPPLY_PRICE_WITH_TAX\",\n    \"online_store_product_number\": \"1000\",\n    \"seller_id\": \"200042360\",\n    \"auth_store_product_number\": \"12\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
}
```


## Raw API Detail JSON

```json
{
  "metadata": {},
  "data": {
    "score": "",
    "sdkDownloadsLink": "https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip",
    "suggestionList": [],
    "id": 476,
    "lastModified": "2022-03-28 19:57:41",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 5476,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 476,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "The account which gives the authorization doesn't exist. Please check the authorization account.",
              "code": "isv.invalid-authorization-account",
              "data": [],
              "solution": "Check whether this account is available",
              "id": 99
            }
          ],
          "id": 99
        },
        "commonParameters": {
          "data": [
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "app_key",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "Unique app ID issued by AE Open Platform console when you apply for an app category"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "timestamp",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "access_token",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "API interface call credentials"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "sign_method",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "The HMAC hash algorithm you are using to calculate your signature"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "sign",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "Part of the authentication process that is used for identifying and verifying who is sending a request (click <a target='_blank' href='https://developers.aliexpress.com/doc.htm?docId=107468&docType=1'>here</a> for details)"
            }
          ],
          "id": 98
        },
        "title": "Query merchant's profile",
        "path": "aliexpress.merchant.profile.get",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "profile",
                  "demo": "n/a",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "result->profile",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "seller_id",
                      "demo": "200042360",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188362,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "sellerId",
                      "parentId": 4188361,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"卖家sellerId 纯数字\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "online_store_product_number",
                      "demo": "1000",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188363,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "onlineStoreProductNumber",
                      "parentId": 4188361,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"当前店铺商品数量(在线）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "auth_store_product_number",
                      "demo": "12",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188364,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "authStoreProductNumber",
                      "parentId": 4188361,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"当前店铺商品数量(审核中）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "limit_store_product_number",
                      "demo": "3000",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188365,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "limitStoreProductNumber",
                      "parentId": 4188361,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"店铺最大商品数量限制。 发品前请做好前置校验 ，商家在线和审核中的商品数量加合要小于店铺最大商品数量限制。 limit_store_product_number > online_store_product_number + auth_store_product_number\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "supply_price_tax_type",
                      "demo": "SUPPLY_PRICE_WITH_TAX",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188369,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "supplyPriceTaxType",
                      "parentId": 4188361,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"SUPPLY_PRICE_WITH_TAX：含税供货价; SUPPLY_PRICE_WITHOUT_TAX：不含税供货价\"},{\"en_US\":\"SUPPLY_PRICE_WITH_TAX/SUPPLY_PRICE_WITHOUT_TAX\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "country",
                      "demo": "CN",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->target->country",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188366,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "country",
                      "parentId": 4188361,
                      "dataSecurityLevel": "c1",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"卖家所属国家\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "quotation_currency",
                      "demo": "USD",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->target->quotation_currency",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4188367,
                      "apiId": "303871",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "quotationCurrency",
                      "parentId": 4188361,
                      "dataSecurityLevel": "c1",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"卖家可以使用的报价币种\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4188361,
                  "apiId": "303871",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "target",
                  "parentId": 4188357,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.merchant.MerchantProfile",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"卖家资料\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel_seller_id",
                  "demo": "12345",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4188368,
                  "apiId": "303871",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4188355,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道卖家ID\"},{\"en_US\":\"channel seller id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.profile.get\");\nrequest.addApiParameter(\"channel_seller_id\", \"12345\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.profile.get');\n$request->addApiParam('channel_seller_id','12345');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.profile.get\");\nrequest.AddApiParameter(\"channel_seller_id\", \"12345\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.profile.get')\nrequest.add_api_parameter(\"channel_seller_id\", \"12345\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.profile.get')\nrequest.add_api_param('channel_seller_id', '12345')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.merchant.profile.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814463613' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=12345' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 97,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_merchant_profile_get_response\": {\n    \"profile\": {\n      \"country\": \"CN\",\n      \"limit_store_product_number\": \"3000\",\n      \"quotation_currency\": \"USD\",\n      \"supply_price_tax_type\": \"SUPPLY_PRICE_WITH_TAX\",\n      \"online_store_product_number\": \"1000\",\n      \"seller_id\": \"200042360\",\n      \"auth_store_product_number\": \"12\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"profile\": {\n    \"country\": \"CN\",\n    \"limit_store_product_number\": \"3000\",\n    \"quotation_currency\": \"USD\",\n    \"supply_price_tax_type\": \"SUPPLY_PRICE_WITH_TAX\",\n    \"online_store_product_number\": \"1000\",\n    \"seller_id\": \"200042360\",\n    \"auth_store_product_number\": \"12\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 97
        },
        "endpointParams": {
          "data": [],
          "id": 98
        },
        "lastModified": "2022-03-28 19:57:41",
        "parameters": {
          "data": [
            {
              "treeId": 4188368,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 98,
              "type": "Number",
              "required": false,
              "desc": "channel seller id"
            }
          ],
          "id": 98
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 5476,
        "desc": "Query merchant's profile, such as the current quantity of goods in the store, settlement currency, etc",
        "outputParameters": {
          "data": [
            {
              "treeId": 4188361,
              "data": [],
              "children": [
                {
                  "treeId": 4188362,
                  "data": [],
                  "children": [],
                  "name": "seller_id",
                  "id": 599,
                  "type": "Number",
                  "required": false,
                  "desc": "卖家sellerId 纯数字"
                },
                {
                  "treeId": 4188363,
                  "data": [],
                  "children": [],
                  "name": "online_store_product_number",
                  "id": 599,
                  "type": "String",
                  "required": false,
                  "desc": "当前店铺商品数量(在线）"
                },
                {
                  "treeId": 4188364,
                  "data": [],
                  "children": [],
                  "name": "auth_store_product_number",
                  "id": 599,
                  "type": "String",
                  "required": false,
                  "desc": "当前店铺商品数量(审核中）"
                },
                {
                  "treeId": 4188365,
                  "data": [],
                  "children": [],
                  "name": "limit_store_product_number",
                  "id": 599,
                  "type": "String",
                  "required": false,
                  "desc": "店铺最大商品数量限制。 发品前请做好前置校验 ，商家在线和审核中的商品数量加合要小于店铺最大商品数量限制。 limit_store_product_number > online_store_product_number + auth_store_product_number"
                },
                {
                  "treeId": 4188369,
                  "data": [],
                  "children": [],
                  "name": "supply_price_tax_type",
                  "id": 599,
                  "type": "String",
                  "required": false,
                  "desc": "SUPPLY_PRICE_WITH_TAX/SUPPLY_PRICE_WITHOUT_TAX"
                },
                {
                  "treeId": 4188366,
                  "data": [],
                  "children": [],
                  "name": "country",
                  "id": 599,
                  "type": "String",
                  "required": false,
                  "desc": "卖家所属国家"
                },
                {
                  "treeId": 4188367,
                  "data": [],
                  "children": [],
                  "name": "quotation_currency",
                  "id": 599,
                  "type": "String",
                  "required": false,
                  "desc": "卖家可以使用的报价币种"
                }
              ],
              "name": "profile",
              "id": 599,
              "type": "Object",
              "required": false,
              "desc": "卖家资料"
            }
          ],
          "id": 599
        }
      }
    ]
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
