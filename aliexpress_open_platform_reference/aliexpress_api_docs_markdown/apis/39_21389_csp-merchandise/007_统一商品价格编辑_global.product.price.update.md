# 统一商品价格编辑

- Category: CSP-Merchandise (21389)
- Path: `global.product.price.update`
- Method: `post`
- Doc ID: `1046`
- Latest update: 2022-09-08 20:24:50
- View count at download: 887
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21389&path=global.product.price.update&methodType=post

## Description

统一商品价格编辑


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
| product_id | Number | Yes | 统一商品id |
| channel_sku_list | Object[] | Yes | 渠道sku价格列表 |
| &nbsp;&nbsp;&nbsp;channel_seller_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query） |
| &nbsp;&nbsp;&nbsp;sku_discount_price | String | Yes | 渠道商品日常促销价 |
| &nbsp;&nbsp;&nbsp;channel | String | Yes | 渠道（可以在这个API中查询：global.seller.relation.query） |
| &nbsp;&nbsp;&nbsp;sku_price | String | Yes | 渠道商品价格 |
| &nbsp;&nbsp;&nbsp;sku_id | Number | Yes | sku_id 。统一商品查询结果channel_sku_list中对应的sku_id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| product_id | Number | Yes | 编辑成功的商品id |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "global_product_price_update_response": {
 "product_id": "109657610"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "product_id": "109657610",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "product_id",
      "demo": "109657610",
      "required": true,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4010687,
      "apiId": "300163",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productId",
      "parentId": 4010686,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"编辑成功的商品id\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "product_id",
      "demo": "109657610",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4010675,
      "apiId": "300163",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productId",
      "parentId": 4010673,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"统一商品id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "3",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel_sku_list",
      "demo": "[     {         \"channel_seller_id\":4000000176001,         \"sku_discount_price\":\"555\",         \"channel\":\"ARISE_ES\",         \"sku_price\":\"555\",         \"sku_id\":2068481433685995     },     {         \"channel_seller_id\":2667241624,         \"sku_discount_price\":\"666\",         \"channel\":\"AE_GLOBAL\",         \"sku_price\":\"666\",         \"sku_id\":12000029435224001     } ]",
      "required": true,
      "paramType": "Object[]",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel_seller_id",
          "demo": "4000000176001",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4010678,
          "apiId": "300163",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelSellerId",
          "parentId": 4010677,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "sku_discount_price",
          "demo": "111.00",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4010679,
          "apiId": "300163",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuDiscountPrice",
          "parentId": 4010677,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道商品日常促销价\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel",
          "demo": "ARISE_ES",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4010680,
          "apiId": "300163",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channel",
          "parentId": 4010677,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "sku_price",
          "demo": "222.00",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4010681,
          "apiId": "300163",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuPrice",
          "parentId": 4010677,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道商品价格\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "sku_id",
          "demo": "2068481433685995",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4010683,
          "apiId": "300163",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuId",
          "parentId": 4010677,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"sku_id 。统一商品查询结果channel_sku_list中对应的sku_id\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4010677,
      "apiId": "300163",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSkuList",
      "parentId": 4010673,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.util.List<com.alibaba.csp.api.client.item.dto.common.CspChannelSkuApiDTO>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道sku价格列表\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"global.product.price.update\");\nrequest.addApiParameter(\"product_id\", \"109657610\");\nrequest.addApiParameter(\"channel_sku_list\", \"[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('global.product.price.update');\n$request->addApiParam('product_id','109657610');\n$request->addApiParam('channel_sku_list','[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"global.product.price.update\");\nrequest.AddApiParameter(\"product_id\", \"109657610\");\nrequest.AddApiParameter(\"channel_sku_list\", \"[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('global.product.price.update')\nrequest.add_api_parameter(\"product_id\", \"109657610\")\nrequest.add_api_parameter(\"channel_sku_list\", \"[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('global.product.price.update')\nrequest.add_api_param('product_id', '109657610')\nrequest.add_api_param('channel_sku_list', '[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'global.product.price.update' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814720547' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'product_id=109657610' \\\n-d 'channel_sku_list=%5B%7B%22sku_discount_price%22%3A%22111.00%22%2C%22sku_price%22%3A%22222.00%22%2C%22channel_seller_id%22%3A%224000000176001%22%2C%22channel%22%3A%22ARISE_ES%22%2C%22sku_id%22%3A%222068481433685995%22%7D%5D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1243,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"global_product_price_update_response\": {\n    \"product_id\": \"109657610\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"product_id\": \"109657610\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1046,
    "lastModified": "2022-09-08 20:24:50",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 887,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "post",
        "docId": 1046,
        "errorCodes": {
          "data": [],
          "id": null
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
          "id": 1244
        },
        "title": "统一商品价格编辑",
        "path": "global.product.price.update",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "product_id",
                  "demo": "109657610",
                  "required": true,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4010687,
                  "apiId": "300163",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productId",
                  "parentId": 4010686,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"编辑成功的商品id\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "product_id",
                  "demo": "109657610",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4010675,
                  "apiId": "300163",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productId",
                  "parentId": 4010673,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"统一商品id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "3",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel_sku_list",
                  "demo": "[     {         \"channel_seller_id\":4000000176001,         \"sku_discount_price\":\"555\",         \"channel\":\"ARISE_ES\",         \"sku_price\":\"555\",         \"sku_id\":2068481433685995     },     {         \"channel_seller_id\":2667241624,         \"sku_discount_price\":\"666\",         \"channel\":\"AE_GLOBAL\",         \"sku_price\":\"666\",         \"sku_id\":12000029435224001     } ]",
                  "required": true,
                  "paramType": "Object[]",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel_seller_id",
                      "demo": "4000000176001",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4010678,
                      "apiId": "300163",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelSellerId",
                      "parentId": 4010677,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "sku_discount_price",
                      "demo": "111.00",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4010679,
                      "apiId": "300163",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuDiscountPrice",
                      "parentId": 4010677,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道商品日常促销价\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel",
                      "demo": "ARISE_ES",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4010680,
                      "apiId": "300163",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channel",
                      "parentId": 4010677,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "sku_price",
                      "demo": "222.00",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4010681,
                      "apiId": "300163",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuPrice",
                      "parentId": 4010677,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道商品价格\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "sku_id",
                      "demo": "2068481433685995",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4010683,
                      "apiId": "300163",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuId",
                      "parentId": 4010677,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"sku_id 。统一商品查询结果channel_sku_list中对应的sku_id\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4010677,
                  "apiId": "300163",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSkuList",
                  "parentId": 4010673,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.util.List<com.alibaba.csp.api.client.item.dto.common.CspChannelSkuApiDTO>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道sku价格列表\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"global.product.price.update\");\nrequest.addApiParameter(\"product_id\", \"109657610\");\nrequest.addApiParameter(\"channel_sku_list\", \"[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('global.product.price.update');\n$request->addApiParam('product_id','109657610');\n$request->addApiParam('channel_sku_list','[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"global.product.price.update\");\nrequest.AddApiParameter(\"product_id\", \"109657610\");\nrequest.AddApiParameter(\"channel_sku_list\", \"[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('global.product.price.update')\nrequest.add_api_parameter(\"product_id\", \"109657610\")\nrequest.add_api_parameter(\"channel_sku_list\", \"[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('global.product.price.update')\nrequest.add_api_param('product_id', '109657610')\nrequest.add_api_param('channel_sku_list', '[{\\\"sku_discount_price\\\":\\\"111.00\\\",\\\"sku_price\\\":\\\"222.00\\\",\\\"channel_seller_id\\\":\\\"4000000176001\\\",\\\"channel\\\":\\\"ARISE_ES\\\",\\\"sku_id\\\":\\\"2068481433685995\\\"}]')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'global.product.price.update' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814720547' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'product_id=109657610' \\\n-d 'channel_sku_list=%5B%7B%22sku_discount_price%22%3A%22111.00%22%2C%22sku_price%22%3A%22222.00%22%2C%22channel_seller_id%22%3A%224000000176001%22%2C%22channel%22%3A%22ARISE_ES%22%2C%22sku_id%22%3A%222068481433685995%22%7D%5D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1243,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"global_product_price_update_response\": {\n    \"product_id\": \"109657610\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"product_id\": \"109657610\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1243
        },
        "endpointParams": {
          "data": [],
          "id": 1244
        },
        "lastModified": "2022-09-08 20:24:50",
        "parameters": {
          "data": [
            {
              "treeId": 4010675,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 1244,
              "type": "Number",
              "required": true,
              "desc": "统一商品id"
            },
            {
              "treeId": 4010677,
              "data": [],
              "children": [
                {
                  "treeId": 4010678,
                  "data": [],
                  "children": [],
                  "name": "channel_seller_id",
                  "id": 1244,
                  "type": "Number",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）"
                },
                {
                  "treeId": 4010679,
                  "data": [],
                  "children": [],
                  "name": "sku_discount_price",
                  "id": 1244,
                  "type": "String",
                  "required": true,
                  "desc": "渠道商品日常促销价"
                },
                {
                  "treeId": 4010680,
                  "data": [],
                  "children": [],
                  "name": "channel",
                  "id": 1244,
                  "type": "String",
                  "required": true,
                  "desc": "渠道（可以在这个API中查询：global.seller.relation.query）"
                },
                {
                  "treeId": 4010681,
                  "data": [],
                  "children": [],
                  "name": "sku_price",
                  "id": 1244,
                  "type": "String",
                  "required": true,
                  "desc": "渠道商品价格"
                },
                {
                  "treeId": 4010683,
                  "data": [],
                  "children": [],
                  "name": "sku_id",
                  "id": 1244,
                  "type": "Number",
                  "required": true,
                  "desc": "sku_id 。统一商品查询结果channel_sku_list中对应的sku_id"
                }
              ],
              "name": "channel_sku_list",
              "id": 1244,
              "type": "Object[]",
              "required": true,
              "desc": "渠道sku价格列表"
            }
          ],
          "id": 1244
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 887,
        "desc": "统一商品价格编辑",
        "outputParameters": {
          "data": [
            {
              "treeId": 4010687,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 1246,
              "type": "Number",
              "required": true,
              "desc": "编辑成功的商品id"
            }
          ],
          "id": 1246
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
