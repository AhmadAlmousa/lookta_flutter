# request to change product online/offline status

- Category: AE-Aliexpress-Direct-Product (21449)
- Path: `aliexpress.local.service.product.status.update`
- Method: `GET/POST`
- Doc ID: `1637`
- Latest update: 2024-06-25 13:52:19
- View count at download: 1993
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21449&path=aliexpress.local.service.product.status.update&methodType=GET%2FPOST

## Description

request to change online/offline status for overseas product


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
| channel_seller_id | String | Yes | refer to global.seller.relation.query |
| product_id | String | Yes | product id |
| channel | String | Yes | refer to global.seller.relation.query |
| product_opt_type | String | Yes | ON_SHELF/OFF_SHELF |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| product_id | Number | No | product id |
| success | Boolean | No | if operation success |
| errorMessage | String | No | err msg |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "aliexpress_local_service_product_status_update_response": {
 "success": "true",
 "product_id": "123",
 "errorMessage": "null"
 }
}
- title: default demo example
- responseCode: {
 "code": "0",
 "success": "true",
 "product_id": "123",
 "errorMessage": "null",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "product_id",
      "demo": "123",
      "required": false,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093722,
      "apiId": "302002",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productId",
      "parentId": 4093721,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"商品id\"},{\"en_US\":\"product id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "success",
      "demo": "true",
      "required": false,
      "paramType": "3",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093723,
      "apiId": "302002",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4093721,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否成功\"},{\"en_US\":\"if operation success\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "errorMessage",
      "demo": "null",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093724,
      "apiId": "302002",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorMessage",
      "parentId": 4093721,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"错误信息\"},{\"en_US\":\"err msg\"}]"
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
      "demo": "2678881002",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093712,
      "apiId": "302002",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4093709,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = LOCAL_SERVICE 的海外托管店铺 channel_seller_id\"},{\"en_US\":\"refer to global.seller.relation.query\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "product_id",
      "demo": "123",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093713,
      "apiId": "302002",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productId",
      "parentId": 4093709,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"商品id\"},{\"en_US\":\"product id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel",
      "demo": "AE_GLOBAL",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093716,
      "apiId": "302002",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channel",
      "parentId": 4093709,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"refer to global.seller.relation.query\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "product_opt_type",
      "demo": "ON_SHELF",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4093719,
      "apiId": "302002",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productOptType",
      "parentId": 4093709,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"ON_SHELF/OFF_SHELF\"},{\"en_US\":\"ON_SHELF/OFF_SHELF\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.local.service.product.status.update\");\nrequest.addApiParameter(\"channel_seller_id\", \"2678881002\");\nrequest.addApiParameter(\"product_id\", \"123\");\nrequest.addApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.addApiParameter(\"product_opt_type\", \"ON_SHELF\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.local.service.product.status.update');\n$request->addApiParam('channel_seller_id','2678881002');\n$request->addApiParam('product_id','123');\n$request->addApiParam('channel','AE_GLOBAL');\n$request->addApiParam('product_opt_type','ON_SHELF');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.local.service.product.status.update\");\nrequest.AddApiParameter(\"channel_seller_id\", \"2678881002\");\nrequest.AddApiParameter(\"product_id\", \"123\");\nrequest.AddApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.AddApiParameter(\"product_opt_type\", \"ON_SHELF\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.local.service.product.status.update')\nrequest.add_api_parameter(\"channel_seller_id\", \"2678881002\")\nrequest.add_api_parameter(\"product_id\", \"123\")\nrequest.add_api_parameter(\"channel\", \"AE_GLOBAL\")\nrequest.add_api_parameter(\"product_opt_type\", \"ON_SHELF\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.local.service.product.status.update')\nrequest.add_api_param('channel_seller_id', '2678881002')\nrequest.add_api_param('product_id', '123')\nrequest.add_api_param('channel', 'AE_GLOBAL')\nrequest.add_api_param('product_opt_type', 'ON_SHELF')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.local.service.product.status.update' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814169004' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=2678881002' \\\n-d 'product_id=123' \\\n-d 'channel=AE_GLOBAL' \\\n-d 'product_opt_type=ON_SHELF' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2298,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"aliexpress_local_service_product_status_update_response\": {\n    \"success\": \"true\",\n    \"product_id\": \"123\",\n    \"errorMessage\": \"null\"\n  }\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"success\": \"true\",\n  \"product_id\": \"123\",\n  \"errorMessage\": \"null\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1637,
    "lastModified": "2024-06-25 13:52:19",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1993,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1637,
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
          "id": 2299
        },
        "title": "request to change product online/offline status",
        "path": "aliexpress.local.service.product.status.update",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "product_id",
                  "demo": "123",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093722,
                  "apiId": "302002",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productId",
                  "parentId": 4093721,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"商品id\"},{\"en_US\":\"product id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "success",
                  "demo": "true",
                  "required": false,
                  "paramType": "3",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093723,
                  "apiId": "302002",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4093721,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否成功\"},{\"en_US\":\"if operation success\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "errorMessage",
                  "demo": "null",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093724,
                  "apiId": "302002",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorMessage",
                  "parentId": 4093721,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"错误信息\"},{\"en_US\":\"err msg\"}]"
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
                  "demo": "2678881002",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093712,
                  "apiId": "302002",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4093709,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = LOCAL_SERVICE 的海外托管店铺 channel_seller_id\"},{\"en_US\":\"refer to global.seller.relation.query\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "product_id",
                  "demo": "123",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093713,
                  "apiId": "302002",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productId",
                  "parentId": 4093709,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"商品id\"},{\"en_US\":\"product id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel",
                  "demo": "AE_GLOBAL",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093716,
                  "apiId": "302002",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channel",
                  "parentId": 4093709,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"refer to global.seller.relation.query\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "product_opt_type",
                  "demo": "ON_SHELF",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4093719,
                  "apiId": "302002",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productOptType",
                  "parentId": 4093709,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"ON_SHELF/OFF_SHELF\"},{\"en_US\":\"ON_SHELF/OFF_SHELF\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.local.service.product.status.update\");\nrequest.addApiParameter(\"channel_seller_id\", \"2678881002\");\nrequest.addApiParameter(\"product_id\", \"123\");\nrequest.addApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.addApiParameter(\"product_opt_type\", \"ON_SHELF\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.local.service.product.status.update');\n$request->addApiParam('channel_seller_id','2678881002');\n$request->addApiParam('product_id','123');\n$request->addApiParam('channel','AE_GLOBAL');\n$request->addApiParam('product_opt_type','ON_SHELF');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.local.service.product.status.update\");\nrequest.AddApiParameter(\"channel_seller_id\", \"2678881002\");\nrequest.AddApiParameter(\"product_id\", \"123\");\nrequest.AddApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.AddApiParameter(\"product_opt_type\", \"ON_SHELF\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.local.service.product.status.update')\nrequest.add_api_parameter(\"channel_seller_id\", \"2678881002\")\nrequest.add_api_parameter(\"product_id\", \"123\")\nrequest.add_api_parameter(\"channel\", \"AE_GLOBAL\")\nrequest.add_api_parameter(\"product_opt_type\", \"ON_SHELF\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.local.service.product.status.update')\nrequest.add_api_param('channel_seller_id', '2678881002')\nrequest.add_api_param('product_id', '123')\nrequest.add_api_param('channel', 'AE_GLOBAL')\nrequest.add_api_param('product_opt_type', 'ON_SHELF')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.local.service.product.status.update' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814169004' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=2678881002' \\\n-d 'product_id=123' \\\n-d 'channel=AE_GLOBAL' \\\n-d 'product_opt_type=ON_SHELF' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2298,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"aliexpress_local_service_product_status_update_response\": {\n    \"success\": \"true\",\n    \"product_id\": \"123\",\n    \"errorMessage\": \"null\"\n  }\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"success\": \"true\",\n  \"product_id\": \"123\",\n  \"errorMessage\": \"null\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2298
        },
        "endpointParams": {
          "data": [],
          "id": 2299
        },
        "lastModified": "2024-06-25 13:52:19",
        "parameters": {
          "data": [
            {
              "treeId": 4093712,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 2299,
              "type": "String",
              "required": true,
              "desc": "refer to global.seller.relation.query"
            },
            {
              "treeId": 4093713,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 2299,
              "type": "String",
              "required": true,
              "desc": "product id"
            },
            {
              "treeId": 4093716,
              "data": [],
              "children": [],
              "name": "channel",
              "id": 2299,
              "type": "String",
              "required": true,
              "desc": "refer to global.seller.relation.query"
            },
            {
              "treeId": 4093719,
              "data": [],
              "children": [],
              "name": "product_opt_type",
              "id": 2299,
              "type": "String",
              "required": true,
              "desc": "ON_SHELF/OFF_SHELF"
            }
          ],
          "id": 2299
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1993,
        "desc": "request to change online/offline status for overseas product",
        "outputParameters": {
          "data": [
            {
              "treeId": 4093722,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 2301,
              "type": "Number",
              "required": false,
              "desc": "product id"
            },
            {
              "treeId": 4093723,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2301,
              "type": "Boolean",
              "required": false,
              "desc": "if operation success"
            },
            {
              "treeId": 4093724,
              "data": [],
              "children": [],
              "name": "errorMessage",
              "id": 2301,
              "type": "String",
              "required": false,
              "desc": "err msg"
            }
          ],
          "id": 2301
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
