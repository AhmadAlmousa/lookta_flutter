# AliExpress商货绑定API

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.item.bind`
- Method: `post`
- Doc ID: `1254`
- Latest update: 2023-04-11 11:58:06
- View count at download: 1839
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.item.bind&methodType=post

## Description

商品绑定货品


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
| param0 | Object | Yes | 1 |
| &nbsp;&nbsp;&nbsp;item_id | Number | Yes | 商品id |
| &nbsp;&nbsp;&nbsp;channel_seller_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |
| &nbsp;&nbsp;&nbsp;channel | String | Yes | 渠道（可以在这个API中查询：global.seller.relation.query） |
| &nbsp;&nbsp;&nbsp;sc_item_id | Number | Yes | 货品id |
| &nbsp;&nbsp;&nbsp;sku_id | Number | Yes | skuId |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 1 |
| &nbsp;&nbsp;&nbsp;data | String | Yes | 业务处理 |
| &nbsp;&nbsp;&nbsp;err_code | String | Yes | 错误码 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 网络层面的结果 |
| &nbsp;&nbsp;&nbsp;err_message | String | Yes | 错误信息 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| SCITEM_BIND_BIZ_OVER_MAX_BIND_QUANTITY | Limit 1 product to a maximum of 2 products/SKU, you have exceeded the limit | Please choose other scitem |
| SCITEM_RELATION_BIZ_RELATION_NO_FOUND_ERROR | The commercial relationship data does not exist. Please confirm that the product/item ID is accurate | Please confirm if the product information is accurate |
| SCITEM_LIFE_CYCLE_UN_NORMAL | The current product lifecycle is in an archived state and cannot be bound to a product | Please choose other scitem |
| HAS_BIND_SCITEM | The current product has already been bound to a product | No need to bind or update other products |
| ITEM_NOT_SALE | The current SKU is not available for sale, and it is not allowed to bind merchant products | Please choose other scitem |
| ITEM_NOT_EXIST | The product does not exist | Please confirm if the product ID is correct |
| SCITEM_IN_WAIT_CONFIRM | Current ScItem is in pending completion status and cannot be bound to merchandise | Please re-enter the information after verification and attempt the operation again. |
| SC_ITEM_BIND_BIZ_BIND_JIT_WARE_FORBID | Current ScItem is under JIT sales restriction and cannot be bound to commercial goods | Please re-enter the information after verification and attempt the operation again. |
| LOGISTICS_ATTRIBUTES_CF_CONTRABAND_NOT_BIND | This logistics attribute is in embargo status and binding is prohibited | Please re-enter the information after verification and attempt the operation again. |
| NULL_SCITEM_BIND_CFS_ITEM_ERROR | Scitem with empty stocking type && empty stocking mode cannot be bound to 4PL stocking type products | Please re-enter the information after verification and attempt the operation again. |
| ITEM_OTHER_SKU_BOUND | SKU already exists under the current product with SCITEM ID. Multiple SKUs cannot be bound to the same SCITEM. | Please re-enter the information after verification and attempt the operation again. |
| SCITEM_BIND_BIZ_CHOICE_BIND_ERROR | Non-Choice products cannot be linked to Choice SCITEMs. | Illegal operation, please re-enter the information after verification and attempt the operation again. |
| SCITEM_QUERY_SYS_ERROR | SCITEM query service error. | Please try again later. |
| SCITEM_RELATION_BIZ_RETRY_ERROR | Commercial Goods Relationship Management Service is currently busy. Please try again later. | Please try again later. |
| SCITEM_RELATION_QUERY_IC_HSF_TIME_OUT_ERROR | Commercial Goods Relationship Query: IC timeout. Please try again later. | Please try again later. |
| QUERY_ITEM_INFO_IC_ERROR | IC Product Query error: No product matches the input. Please verify the goods details. | Please re-enter the information after verification and attempt the operation again. |
| QUERY_SCITEM_FAILED | Product ID query failed. Please try again later. | Please try again later. |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_ascp_item_bind_response": {
 "result": {
 "data": "false",
 "success": "false",
 "err_code": "ITEM_NOT_EXIST",
 "err_message": "商品不存在"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "data": "false",
 "success": "false",
 "err_code": "ITEM_NOT_EXIST",
 "err_message": "商品不存在"
 },
 "code": "0",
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
      "paramName": "result",
      "demo": "1",
      "required": true,
      "paramType": "4",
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
          "paramName": "data",
          "demo": "false",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037418,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4037417,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"业务处理\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "err_code",
          "demo": "ITEM_NOT_EXIST",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037419,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errCode",
          "parentId": 4037417,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "success",
          "demo": "false",
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037420,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4037417,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"网络层面的结果\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "err_message",
          "demo": "商品不存在",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037421,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errMessage",
          "parentId": 4037417,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4037417,
      "apiId": "300751",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.alibaba.cola.dto.SingleResponse",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"1\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "param0",
      "demo": "1",
      "required": true,
      "paramType": "Object",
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
          "paramName": "item_id",
          "demo": "1",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037193,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "itemId",
          "parentId": 4037192,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"商品id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel_seller_id",
          "demo": "1",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037195,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelSellerId",
          "parentId": 4037192,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel",
          "demo": "1",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037198,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channel",
          "parentId": 4037192,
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
          "paramName": "sc_item_id",
          "demo": "1",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4037199,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "scItemId",
          "parentId": 4037192,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"货品id\"}]"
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
          "id": 4037202,
          "apiId": "300751",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "skuId",
          "parentId": 4037192,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"skuId\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4037192,
      "apiId": "300751",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.alibaba.ae.scitem.center.client.request.ScItemRelationOperateRequest",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"1\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.item.bind\");\nrequest.addApiParameter(\"param0\", \"{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.item.bind');\n$request->addApiParam('param0','{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.item.bind\");\nrequest.AddApiParameter(\"param0\", \"{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.item.bind')\nrequest.add_api_parameter(\"param0\", \"{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.item.bind')\nrequest.add_api_param('param0', '{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.item.bind' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814295785' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22item_id%22%3A%221%22%2C%22channel_seller_id%22%3A%221%22%2C%22channel%22%3A%221%22%2C%22sku_id%22%3A%221%22%2C%22sc_item_id%22%3A%221%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1660,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_item_bind_response\": {\n    \"result\": {\n      \"data\": \"false\",\n      \"success\": \"false\",\n      \"err_code\": \"ITEM_NOT_EXIST\",\n      \"err_message\": \"商品不存在\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": \"false\",\n    \"success\": \"false\",\n    \"err_code\": \"ITEM_NOT_EXIST\",\n    \"err_message\": \"商品不存在\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1254,
    "lastModified": "2023-04-11 11:58:06",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1839,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "post",
        "docId": 1254,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Limit 1 product to a maximum of 2 products/SKU, you have exceeded the limit",
              "code": "SCITEM_BIND_BIZ_OVER_MAX_BIND_QUANTITY",
              "data": [],
              "solution": "Please choose other scitem",
              "id": 1662
            },
            {
              "codeDesc": "The commercial relationship data does not exist. Please confirm that the product/item ID is accurate",
              "code": "SCITEM_RELATION_BIZ_RELATION_NO_FOUND_ERROR",
              "data": [],
              "solution": "Please confirm if the product information is accurate",
              "id": 1662
            },
            {
              "codeDesc": "The current product lifecycle is in an archived state and cannot be bound to a product",
              "code": "SCITEM_LIFE_CYCLE_UN_NORMAL",
              "data": [],
              "solution": "Please choose other scitem",
              "id": 1662
            },
            {
              "codeDesc": "The current product has already been bound to a product",
              "code": "HAS_BIND_SCITEM",
              "data": [],
              "solution": "No need to bind or update other products",
              "id": 1662
            },
            {
              "codeDesc": "The current SKU is not available for sale, and it is not allowed to bind merchant products",
              "code": "ITEM_NOT_SALE",
              "data": [],
              "solution": "Please choose other scitem",
              "id": 1662
            },
            {
              "codeDesc": "The product does not exist",
              "code": "ITEM_NOT_EXIST",
              "data": [],
              "solution": "Please confirm if the product ID is correct",
              "id": 1662
            },
            {
              "codeDesc": "Current ScItem is in pending completion status and cannot be bound to merchandise",
              "code": "SCITEM_IN_WAIT_CONFIRM",
              "data": [],
              "solution": "Please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "Current ScItem is under JIT sales restriction and cannot be bound to commercial goods",
              "code": "SC_ITEM_BIND_BIZ_BIND_JIT_WARE_FORBID",
              "data": [],
              "solution": "Please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "This logistics attribute is in embargo status and binding is prohibited",
              "code": "LOGISTICS_ATTRIBUTES_CF_CONTRABAND_NOT_BIND",
              "data": [],
              "solution": "Please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "Scitem with empty stocking type && empty stocking mode cannot be bound to 4PL stocking type products",
              "code": "NULL_SCITEM_BIND_CFS_ITEM_ERROR",
              "data": [],
              "solution": "Please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "SKU already exists under the current product with SCITEM ID. Multiple SKUs cannot be bound to the same SCITEM.",
              "code": "ITEM_OTHER_SKU_BOUND",
              "data": [],
              "solution": "Please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "Non-Choice products cannot be linked to Choice SCITEMs.",
              "code": "SCITEM_BIND_BIZ_CHOICE_BIND_ERROR",
              "data": [],
              "solution": "Illegal operation, please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "SCITEM query service error.",
              "code": "SCITEM_QUERY_SYS_ERROR",
              "data": [],
              "solution": "Please try again later.",
              "id": 1662
            },
            {
              "codeDesc": "Commercial Goods Relationship Management Service is currently busy. Please try again later.",
              "code": "SCITEM_RELATION_BIZ_RETRY_ERROR",
              "data": [],
              "solution": "Please try again later.",
              "id": 1662
            },
            {
              "codeDesc": "Commercial Goods Relationship Query: IC timeout. Please try again later.",
              "code": "SCITEM_RELATION_QUERY_IC_HSF_TIME_OUT_ERROR",
              "data": [],
              "solution": "Please try again later.",
              "id": 1662
            },
            {
              "codeDesc": "IC Product Query error: No product matches the input. Please verify the goods details.",
              "code": "QUERY_ITEM_INFO_IC_ERROR",
              "data": [],
              "solution": "Please re-enter the information after verification and attempt the operation again.",
              "id": 1662
            },
            {
              "codeDesc": "Product ID query failed. Please try again later.",
              "code": "QUERY_SCITEM_FAILED",
              "data": [],
              "solution": "Please try again later.",
              "id": 1662
            }
          ],
          "id": 1662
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
          "id": 1661
        },
        "title": "AliExpress商货绑定API",
        "path": "aliexpress.ascp.item.bind",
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
                  "paramName": "result",
                  "demo": "1",
                  "required": true,
                  "paramType": "4",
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
                      "paramName": "data",
                      "demo": "false",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037418,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4037417,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"业务处理\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "err_code",
                      "demo": "ITEM_NOT_EXIST",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037419,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errCode",
                      "parentId": 4037417,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "success",
                      "demo": "false",
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037420,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4037417,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"网络层面的结果\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "err_message",
                      "demo": "商品不存在",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037421,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errMessage",
                      "parentId": 4037417,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4037417,
                  "apiId": "300751",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.alibaba.cola.dto.SingleResponse",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"1\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "param0",
                  "demo": "1",
                  "required": true,
                  "paramType": "Object",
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
                      "paramName": "item_id",
                      "demo": "1",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037193,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "itemId",
                      "parentId": 4037192,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"商品id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel_seller_id",
                      "demo": "1",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037195,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelSellerId",
                      "parentId": 4037192,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel",
                      "demo": "1",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037198,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channel",
                      "parentId": 4037192,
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
                      "paramName": "sc_item_id",
                      "demo": "1",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4037199,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "scItemId",
                      "parentId": 4037192,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"货品id\"}]"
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
                      "id": 4037202,
                      "apiId": "300751",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "skuId",
                      "parentId": 4037192,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"skuId\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4037192,
                  "apiId": "300751",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.alibaba.ae.scitem.center.client.request.ScItemRelationOperateRequest",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"1\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.item.bind\");\nrequest.addApiParameter(\"param0\", \"{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.item.bind');\n$request->addApiParam('param0','{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.item.bind\");\nrequest.AddApiParameter(\"param0\", \"{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.item.bind')\nrequest.add_api_parameter(\"param0\", \"{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.item.bind')\nrequest.add_api_param('param0', '{\\\"item_id\\\":\\\"1\\\",\\\"channel_seller_id\\\":\\\"1\\\",\\\"channel\\\":\\\"1\\\",\\\"sku_id\\\":\\\"1\\\",\\\"sc_item_id\\\":\\\"1\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.item.bind' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814295785' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22item_id%22%3A%221%22%2C%22channel_seller_id%22%3A%221%22%2C%22channel%22%3A%221%22%2C%22sku_id%22%3A%221%22%2C%22sc_item_id%22%3A%221%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1660,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_item_bind_response\": {\n    \"result\": {\n      \"data\": \"false\",\n      \"success\": \"false\",\n      \"err_code\": \"ITEM_NOT_EXIST\",\n      \"err_message\": \"商品不存在\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": \"false\",\n    \"success\": \"false\",\n    \"err_code\": \"ITEM_NOT_EXIST\",\n    \"err_message\": \"商品不存在\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1660
        },
        "endpointParams": {
          "data": [],
          "id": 1661
        },
        "lastModified": "2023-04-11 11:58:06",
        "parameters": {
          "data": [
            {
              "treeId": 4037192,
              "data": [],
              "children": [
                {
                  "treeId": 4037193,
                  "data": [],
                  "children": [],
                  "name": "item_id",
                  "id": 1661,
                  "type": "Number",
                  "required": true,
                  "desc": "商品id"
                },
                {
                  "treeId": 4037195,
                  "data": [],
                  "children": [],
                  "name": "channel_seller_id",
                  "id": 1661,
                  "type": "Number",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                },
                {
                  "treeId": 4037198,
                  "data": [],
                  "children": [],
                  "name": "channel",
                  "id": 1661,
                  "type": "String",
                  "required": true,
                  "desc": "渠道（可以在这个API中查询：global.seller.relation.query）"
                },
                {
                  "treeId": 4037199,
                  "data": [],
                  "children": [],
                  "name": "sc_item_id",
                  "id": 1661,
                  "type": "Number",
                  "required": true,
                  "desc": "货品id"
                },
                {
                  "treeId": 4037202,
                  "data": [],
                  "children": [],
                  "name": "sku_id",
                  "id": 1661,
                  "type": "Number",
                  "required": true,
                  "desc": "skuId"
                }
              ],
              "name": "param0",
              "id": 1661,
              "type": "Object",
              "required": true,
              "desc": "1"
            }
          ],
          "id": 1661
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1839,
        "desc": "商品绑定货品",
        "outputParameters": {
          "data": [
            {
              "treeId": 4037417,
              "data": [],
              "children": [
                {
                  "treeId": 4037418,
                  "data": [],
                  "children": [],
                  "name": "data",
                  "id": 1663,
                  "type": "String",
                  "required": true,
                  "desc": "业务处理"
                },
                {
                  "treeId": 4037419,
                  "data": [],
                  "children": [],
                  "name": "err_code",
                  "id": 1663,
                  "type": "String",
                  "required": true,
                  "desc": "错误码"
                },
                {
                  "treeId": 4037420,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1663,
                  "type": "Boolean",
                  "required": true,
                  "desc": "网络层面的结果"
                },
                {
                  "treeId": 4037421,
                  "data": [],
                  "children": [],
                  "name": "err_message",
                  "id": 1663,
                  "type": "String",
                  "required": true,
                  "desc": "错误信息"
                }
              ],
              "name": "result",
              "id": 1663,
              "type": "Object",
              "required": true,
              "desc": "1"
            }
          ],
          "id": 1663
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
