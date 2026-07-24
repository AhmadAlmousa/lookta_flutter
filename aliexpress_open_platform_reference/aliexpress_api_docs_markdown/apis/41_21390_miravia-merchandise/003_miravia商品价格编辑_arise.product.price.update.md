# Miravia商品价格编辑

- Category: MIRAVIA-Merchandise (21390)
- Path: `arise.product.price.update`
- Method: `post`
- Doc ID: `1055`
- Latest update: 2022-09-09 13:27:44
- View count at download: 1264
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21390&path=arise.product.price.update&methodType=post

## Description

Miravia商品价格编辑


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
| channel_seller_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query） |
| product_id | Number | Yes | 渠道商品id |
| channel | String | Yes | 渠道 （可以在这个API中查询：global.seller.relation.query） |
| sku_price_model_list | Object[] | Yes | 价格模块 |
| &nbsp;&nbsp;&nbsp;sku_discount_price | String | No | sku日常促销价 |
| &nbsp;&nbsp;&nbsp;sku_price | String | Yes | sku价格 |
| &nbsp;&nbsp;&nbsp;sku_id | Number | Yes | sku_id 需要与商品查询中的sku_id 保持一致 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| product_id | Number | Yes | 商品id |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "arise_product_price_update_response": {
 "product_id": "1355777589512672"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "product_id": "1355777589512672",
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
      "demo": "1355777589512672",
      "required": true,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4009969,
      "apiId": "300143",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productId",
      "parentId": 4009967,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"商品id\"}]"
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
      "id": 4009945,
      "apiId": "300143",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4009943,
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
      "paramName": "product_id",
      "demo": "1355777589512672",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4009946,
      "apiId": "300143",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productId",
      "parentId": 4009943,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道商品id\"}]"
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
      "id": 4009950,
      "apiId": "300143",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channel",
      "parentId": 4009943,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道 （可以在这个API中查询：global.seller.relation.query）\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "3",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "sku_price_model_list",
      "demo": "[       {         \"sku_discount_price\": \"123\",         \"sku_price\": \"123\",         \"sku_id\": 2068481409047008       }     ]",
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
          "paramName": "sku_discount_price",
          "demo": "1",
          "required": false,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4009952,
          "apiId": "300143",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuDiscountPrice",
          "parentId": 4009951,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"sku日常促销价\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "sku_price",
          "demo": "1",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4009953,
          "apiId": "300143",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuPrice",
          "parentId": 4009951,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"sku价格\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "sku_id",
          "demo": "1",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4009954,
          "apiId": "300143",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuId",
          "parentId": 4009951,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"sku_id 需要与商品查询中的sku_id 保持一致\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4009951,
      "apiId": "300143",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "skuPriceModelList",
      "parentId": 4009943,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.util.List<com.alibaba.csp.channel.api.client.item.dto.common.SkuPriceModel>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"价格模块\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"arise.product.price.update\");\nrequest.addApiParameter(\"channel_seller_id\", \"4000000176001\");\nrequest.addApiParameter(\"product_id\", \"1355777589512672\");\nrequest.addApiParameter(\"channel\", \"ARISE_ES\");\nrequest.addApiParameter(\"sku_price_model_list\", \"[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('arise.product.price.update');\n$request->addApiParam('channel_seller_id','4000000176001');\n$request->addApiParam('product_id','1355777589512672');\n$request->addApiParam('channel','ARISE_ES');\n$request->addApiParam('sku_price_model_list','[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"arise.product.price.update\");\nrequest.AddApiParameter(\"channel_seller_id\", \"4000000176001\");\nrequest.AddApiParameter(\"product_id\", \"1355777589512672\");\nrequest.AddApiParameter(\"channel\", \"ARISE_ES\");\nrequest.AddApiParameter(\"sku_price_model_list\", \"[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('arise.product.price.update')\nrequest.add_api_parameter(\"channel_seller_id\", \"4000000176001\")\nrequest.add_api_parameter(\"product_id\", \"1355777589512672\")\nrequest.add_api_parameter(\"channel\", \"ARISE_ES\")\nrequest.add_api_parameter(\"sku_price_model_list\", \"[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('arise.product.price.update')\nrequest.add_api_param('channel_seller_id', '4000000176001')\nrequest.add_api_param('product_id', '1355777589512672')\nrequest.add_api_param('channel', 'ARISE_ES')\nrequest.add_api_param('sku_price_model_list', '[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'arise.product.price.update' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814747710' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=4000000176001' \\\n-d 'product_id=1355777589512672' \\\n-d 'channel=ARISE_ES' \\\n-d 'sku_price_model_list=%5B%7B%22sku_discount_price%22%3A%221%22%2C%22sku_price%22%3A%221%22%2C%22sku_id%22%3A%221%22%7D%5D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1307,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"arise_product_price_update_response\": {\n    \"product_id\": \"1355777589512672\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"product_id\": \"1355777589512672\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1055,
    "lastModified": "2022-09-09 13:27:44",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1264,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "post",
        "docId": 1055,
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
          "id": 1308
        },
        "title": "Miravia商品价格编辑",
        "path": "arise.product.price.update",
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
                  "demo": "1355777589512672",
                  "required": true,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4009969,
                  "apiId": "300143",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productId",
                  "parentId": 4009967,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"商品id\"}]"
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
                  "id": 4009945,
                  "apiId": "300143",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4009943,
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
                  "paramName": "product_id",
                  "demo": "1355777589512672",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4009946,
                  "apiId": "300143",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productId",
                  "parentId": 4009943,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道商品id\"}]"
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
                  "id": 4009950,
                  "apiId": "300143",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channel",
                  "parentId": 4009943,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道 （可以在这个API中查询：global.seller.relation.query）\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "3",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "sku_price_model_list",
                  "demo": "[       {         \"sku_discount_price\": \"123\",         \"sku_price\": \"123\",         \"sku_id\": 2068481409047008       }     ]",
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
                      "paramName": "sku_discount_price",
                      "demo": "1",
                      "required": false,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4009952,
                      "apiId": "300143",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuDiscountPrice",
                      "parentId": 4009951,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"sku日常促销价\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "sku_price",
                      "demo": "1",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4009953,
                      "apiId": "300143",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuPrice",
                      "parentId": 4009951,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"sku价格\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "sku_id",
                      "demo": "1",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4009954,
                      "apiId": "300143",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuId",
                      "parentId": 4009951,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"sku_id 需要与商品查询中的sku_id 保持一致\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4009951,
                  "apiId": "300143",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "skuPriceModelList",
                  "parentId": 4009943,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.util.List<com.alibaba.csp.channel.api.client.item.dto.common.SkuPriceModel>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"价格模块\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"arise.product.price.update\");\nrequest.addApiParameter(\"channel_seller_id\", \"4000000176001\");\nrequest.addApiParameter(\"product_id\", \"1355777589512672\");\nrequest.addApiParameter(\"channel\", \"ARISE_ES\");\nrequest.addApiParameter(\"sku_price_model_list\", \"[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('arise.product.price.update');\n$request->addApiParam('channel_seller_id','4000000176001');\n$request->addApiParam('product_id','1355777589512672');\n$request->addApiParam('channel','ARISE_ES');\n$request->addApiParam('sku_price_model_list','[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"arise.product.price.update\");\nrequest.AddApiParameter(\"channel_seller_id\", \"4000000176001\");\nrequest.AddApiParameter(\"product_id\", \"1355777589512672\");\nrequest.AddApiParameter(\"channel\", \"ARISE_ES\");\nrequest.AddApiParameter(\"sku_price_model_list\", \"[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('arise.product.price.update')\nrequest.add_api_parameter(\"channel_seller_id\", \"4000000176001\")\nrequest.add_api_parameter(\"product_id\", \"1355777589512672\")\nrequest.add_api_parameter(\"channel\", \"ARISE_ES\")\nrequest.add_api_parameter(\"sku_price_model_list\", \"[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('arise.product.price.update')\nrequest.add_api_param('channel_seller_id', '4000000176001')\nrequest.add_api_param('product_id', '1355777589512672')\nrequest.add_api_param('channel', 'ARISE_ES')\nrequest.add_api_param('sku_price_model_list', '[{\\\"sku_discount_price\\\":\\\"1\\\",\\\"sku_price\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\"}]')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'arise.product.price.update' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814747710' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=4000000176001' \\\n-d 'product_id=1355777589512672' \\\n-d 'channel=ARISE_ES' \\\n-d 'sku_price_model_list=%5B%7B%22sku_discount_price%22%3A%221%22%2C%22sku_price%22%3A%221%22%2C%22sku_id%22%3A%221%22%7D%5D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1307,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"arise_product_price_update_response\": {\n    \"product_id\": \"1355777589512672\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"product_id\": \"1355777589512672\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1307
        },
        "endpointParams": {
          "data": [],
          "id": 1308
        },
        "lastModified": "2022-09-09 13:27:44",
        "parameters": {
          "data": [
            {
              "treeId": 4009945,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 1308,
              "type": "Number",
              "required": true,
              "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）"
            },
            {
              "treeId": 4009946,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 1308,
              "type": "Number",
              "required": true,
              "desc": "渠道商品id"
            },
            {
              "treeId": 4009950,
              "data": [],
              "children": [],
              "name": "channel",
              "id": 1308,
              "type": "String",
              "required": true,
              "desc": "渠道 （可以在这个API中查询：global.seller.relation.query）"
            },
            {
              "treeId": 4009951,
              "data": [],
              "children": [
                {
                  "treeId": 4009952,
                  "data": [],
                  "children": [],
                  "name": "sku_discount_price",
                  "id": 1308,
                  "type": "String",
                  "required": false,
                  "desc": "sku日常促销价"
                },
                {
                  "treeId": 4009953,
                  "data": [],
                  "children": [],
                  "name": "sku_price",
                  "id": 1308,
                  "type": "String",
                  "required": true,
                  "desc": "sku价格"
                },
                {
                  "treeId": 4009954,
                  "data": [],
                  "children": [],
                  "name": "sku_id",
                  "id": 1308,
                  "type": "Number",
                  "required": true,
                  "desc": "sku_id 需要与商品查询中的sku_id 保持一致"
                }
              ],
              "name": "sku_price_model_list",
              "id": 1308,
              "type": "Object[]",
              "required": true,
              "desc": "价格模块"
            }
          ],
          "id": 1308
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1264,
        "desc": "Miravia商品价格编辑",
        "outputParameters": {
          "data": [
            {
              "treeId": 4009969,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 1310,
              "type": "Number",
              "required": true,
              "desc": "商品id"
            }
          ],
          "id": 1310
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
